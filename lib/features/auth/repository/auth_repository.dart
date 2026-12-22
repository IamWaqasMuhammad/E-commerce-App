import 'package:e_commerce_app/core/constants/auth_config.dart';
import 'package:e_commerce_app/core/models/user_model.dart';
import 'package:e_commerce_app/core/services/app_store_service.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Result envelope returned by [AuthRepository] operations.
class AuthActionResult {
  const AuthActionResult({
    required this.success,
    required this.message,
    this.requiresEmailConfirmation = false,
    this.isCancelled = false,
  });

  final bool success;
  final String message;
  final bool requiresEmailConfirmation;
  final bool isCancelled;
}

/// Contract for Email/Password and Google authentication operations.
abstract class AuthRepository {
  bool hasActiveSession();

  void syncActiveUserToStore();

  Future<AuthActionResult> signInWithEmail({
    required String email,
    required String password,
  });

  Future<AuthActionResult> signUpWithEmail({
    required String fullName,
    required String email,
    required String password,
  });

  Future<AuthActionResult> signInWithGoogle();

  Future<AuthActionResult> sendPasswordResetEmail({required String email});

  Future<void> signOut();
}

/// Supabase-backed authentication repository supporting Email/Password and Google only.
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._store);

  final AppStoreService _store;

  String? get activeUserId =>
      hasActiveSession() ? _clientOrNull?.auth.currentUser?.id : null;

  Stream<AuthState> get authChanges =>
      Supabase.instance.client.auth.onAuthStateChange;

  SupabaseClient? get _clientOrNull {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  @override
  bool hasActiveSession() {
    final client = _clientOrNull;
    if (client == null) return false;
    final session = client.auth.currentSession;
    return session != null && !session.isExpired;
  }

  Future<void> refreshExpiredSession() async {
    final auth = _clientOrNull?.auth;
    if (auth == null || auth.currentSession?.isExpired != true) return;

    if (auth.currentSession?.refreshToken == null) {
      await auth.signOut();
      return;
    }

    try {
      await auth.refreshSession();
    } on AuthException {
      // Supabase clears a rejected session. Transient errors leave it intact.
      if (auth.currentSession != null) rethrow;
    }
  }

  @override
  void syncActiveUserToStore() {
    final user = _clientOrNull?.auth.currentUser;
    if (user == null) return;
    _applyUserToStore(user);
  }

  @override
  Future<AuthActionResult> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final client = _clientOrNull;
    if (client == null) {
      return const AuthActionResult(
        success: false,
        message: 'Supabase client is not initialized.',
      );
    }

    try {
      final response = await client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );

      final user = response.user;
      if (user != null) {
        _applyUserToStore(user, fallbackProvider: 'email');
      }

      return AuthActionResult(
        success: response.session != null,
        message: response.session != null
            ? 'Signed in to Zayra (${email.trim()}).'
            : 'Please verify your email before signing in.',
      );
    } on AuthException catch (error) {
      return AuthActionResult(
        success: false,
        message: _friendlyAuthMessage(error.message),
      );
    } catch (_) {
      return const AuthActionResult(
        success: false,
        message:
            'Unable to reach Zayra servers. Check your connection and try again.',
      );
    }
  }

  @override
  Future<AuthActionResult> signUpWithEmail({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final client = _clientOrNull;
    if (client == null) {
      return const AuthActionResult(
        success: false,
        message: 'Supabase client is not initialized.',
      );
    }

    final cleanedName = fullName.trim();
    final cleanedEmail = email.trim();

    try {
      final response = await client.auth.signUp(
        email: cleanedEmail,
        password: password,
        emailRedirectTo: AuthConfig.redirectUrl,
        data: <String, dynamic>{'full_name': cleanedName, 'name': cleanedName},
      );

      final user = response.user;
      if (user != null && response.session != null) {
        _applyUserToStore(
          user,
          fallbackName: cleanedName,
          fallbackProvider: 'email',
        );
      }

      final needsConfirmation = response.session == null;
      return AuthActionResult(
        success: true,
        requiresEmailConfirmation: needsConfirmation,
        message: needsConfirmation
            ? 'Account created! Please check $cleanedEmail to confirm your address before signing in.'
            : 'Welcome to Zayra, $cleanedName.',
      );
    } on AuthException catch (error) {
      return AuthActionResult(
        success: false,
        message: _friendlyAuthMessage(error.message),
      );
    } catch (_) {
      return const AuthActionResult(
        success: false,
        message: 'Unable to create your account right now. Please try again.',
      );
    }
  }

  @override
  Future<AuthActionResult> signInWithGoogle() async {
    final client = _clientOrNull;
    if (client == null) {
      return const AuthActionResult(
        success: false,
        message: 'Supabase client is not initialized.',
      );
    }

    try {
      // Native Google ID-token sign-in when Web Client ID is configured.
      if (_useNativeGoogle) {
        final googleSignIn = GoogleSignIn(
          serverClientId: AuthConfig.googleWebClientId,
        );

        final googleUser = await googleSignIn.signIn();
        if (googleUser == null) {
          return const AuthActionResult(
            success: false,
            isCancelled: true,
            message: 'Google sign-in was cancelled.',
          );
        }

        final googleAuth = await googleUser.authentication;
        final idToken = googleAuth.idToken;
        if (idToken == null) {
          return const AuthActionResult(
            success: false,
            message: 'Google did not return a valid ID token.',
          );
        }

        final response = await client.auth.signInWithIdToken(
          provider: OAuthProvider.google,
          idToken: idToken,
          accessToken: googleAuth.accessToken,
        );

        final user = response.user;
        if (user != null) {
          final displayName = googleUser.displayName ?? _resolveUserName(user);
          _applyUserToStore(
            user,
            fallbackName: displayName,
            fallbackProvider: 'google',
          );
        }

        return AuthActionResult(
          success: response.session != null,
          message: response.session != null
              ? 'Signed in with Google.'
              : 'Google sign-in did not create an active session. Please try again.',
        );
      }

      // Fallback to Supabase-hosted Google OAuth flow (Web, Desktop, or unconfigured native ID).
      final launched = await client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: kIsWeb ? null : AuthConfig.redirectUrl,
      );

      if (!launched) {
        return const AuthActionResult(
          success: false,
          message: 'Could not launch Google sign-in.',
        );
      }

      return const AuthActionResult(
        success: true,
        message: 'Continuing with Google authentication...',
      );
    } on AuthException catch (error) {
      return AuthActionResult(
        success: false,
        message: _friendlyAuthMessage(error.message),
      );
    } catch (_) {
      return const AuthActionResult(
        success: false,
        message: 'Google sign-in could not be completed. Please try again.',
      );
    }
  }

  @override
  Future<AuthActionResult> sendPasswordResetEmail({
    required String email,
  }) async {
    final client = _clientOrNull;
    if (client == null) {
      return const AuthActionResult(
        success: false,
        message: 'Supabase client is not initialized.',
      );
    }

    final cleanedEmail = email.trim();
    try {
      await client.auth.resetPasswordForEmail(
        cleanedEmail,
        redirectTo: kIsWeb ? null : AuthConfig.redirectUrl,
      );
      return AuthActionResult(
        success: true,
        message: 'Recovery instructions sent to $cleanedEmail.',
      );
    } on AuthException catch (error) {
      return AuthActionResult(
        success: false,
        message: _friendlyAuthMessage(error.message),
      );
    } catch (_) {
      return const AuthActionResult(
        success: false,
        message:
            'Could not dispatch reset email. Check your network connection.',
      );
    }
  }

  @override
  Future<void> signOut() async {
    try {
      if (_useNativeGoogle) {
        await GoogleSignIn().signOut();
      }
    } catch (_) {
      // Ignore native Google sign-out errors if user signed in via email.
    }

    await _clientOrNull?.auth.signOut();
  }

  bool get _useNativeGoogle =>
      !kIsWeb &&
      defaultTargetPlatform == TargetPlatform.android &&
      AuthConfig.googleWebClientId.isNotEmpty;

  void _applyUserToStore(
    User user, {
    String? fallbackName,
    String? fallbackProvider,
  }) {
    final resolvedName = fallbackName?.isNotEmpty == true
        ? fallbackName!
        : _resolveUserName(user);
    final resolvedProvider =
        (user.appMetadata['provider'] as String?) ??
        fallbackProvider ??
        'email';

    if (_store.userProfile.value.id == user.id) return;
    _store.userProfile.value = UserModel(
      id: user.id,
      name: resolvedName,
      email: user.email ?? '',
      authProvider: resolvedProvider,
    );
  }

  String _resolveUserName(User user) {
    final metadata = user.userMetadata ?? <String, dynamic>{};
    final fullName = (metadata['full_name'] as String?)?.trim();
    if (fullName != null && fullName.isNotEmpty) return fullName;

    final name = (metadata['name'] as String?)?.trim();
    if (name != null && name.isNotEmpty) return name;

    final email = user.email ?? '';
    if (email.contains('@')) {
      return email.split('@').first;
    }
    return 'Guest';
  }

  String _friendlyAuthMessage(String raw) {
    final lower = raw.toLowerCase();
    if (lower.contains('invalid login credentials')) {
      return 'Invalid email or password. Please check your credentials.';
    }
    if (lower.contains('email not confirmed')) {
      return 'Please confirm your email address via the link in your inbox.';
    }
    if (lower.contains('already registered') ||
        lower.contains('user already')) {
      return 'An account with this email already exists. Try signing in.';
    }
    if (lower.contains('rate limit') || lower.contains('too many')) {
      return 'Too many attempts. Please wait a moment and try again.';
    }
    return raw;
  }
}
