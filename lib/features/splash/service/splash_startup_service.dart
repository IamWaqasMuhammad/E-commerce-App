import 'dart:async';

import 'package:e_commerce_app/app/routes/app_routes.dart';
import 'package:e_commerce_app/core/services/app_store_service.dart';
import 'package:e_commerce_app/core/services/storage_service.dart';
import 'package:e_commerce_app/core/utils/helpers/feedback_helper.dart';
import 'package:e_commerce_app/features/auth/repository/auth_repository.dart';
import 'package:e_commerce_app/features/profile/repository/profile_repository.dart';
import 'package:e_commerce_app/features/settings/repository/notification_repository.dart';
import 'package:e_commerce_app/features/splash/repository/splash_repository.dart';
import 'package:e_commerce_app/features/wishlists/repository/wishlist_repository.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class SplashStartup {
  Future<bool> prepare();
}

/// Keeps account state in sync after the splash route has been disposed.
class SplashStartupService extends GetxService implements SplashStartup {
  SplashStartupService(this._repository, this._store, this._storage);

  final SplashRepository _repository;
  final AppStoreService _store;
  final StorageService _storage;

  SupabaseAuthRepository? _auth;
  late final ProfileRepository _profile;
  late final WishlistRepository _wishlist;
  late final NotificationRepository _notifications;
  StreamSubscription<AuthState>? _authSubscription;

  String? _activeAccount;
  Future<void> _cartReady = Future<void>.value();

  @override
  Future<bool> prepare() async {
    await _repository.connect();
    final auth = _auth ??= _initializeAccountServices();
    try {
      await auth.refreshExpiredSession().timeout(const Duration(seconds: 12));
    } on AuthRetryableFetchException {
      throw const SplashConnectionException();
    } on TimeoutException {
      throw const SplashConnectionException();
    }

    String? userId;
    do {
      userId = auth.activeUserId;
      await _useAccount(auth, userId);
    } while (userId != auth.activeUserId);
    return userId != null;
  }

  SupabaseAuthRepository _initializeAccountServices() {
    final auth = SupabaseAuthRepository(_store);
    Get.put<AuthRepository>(auth, permanent: true);
    _profile = ProfileRepository.connected(_store, auth);
    Get.put<ProfileRepository>(_profile, permanent: true);
    _wishlist = WishlistRepository.connected(_store);
    Get.put<WishlistRepository>(_wishlist, permanent: true);
    _notifications = NotificationRepository.connected();
    _authSubscription = auth.authChanges.listen(
      (state) => unawaited(_handleAuthChange(auth, state)),
      onError: (Object error) {
        debugPrint('Could not receive Supabase auth events.');
      },
    );
    return auth;
  }

  Future<void> _useAccount(SupabaseAuthRepository auth, String? userId) {
    if (_activeAccount == userId) return _cartReady;
    _activeAccount = userId;
    _wishlist.resetAccount();
    _store.recentSearches.clear();
    _store.orders.clear();
    if (userId == null) {
      _store.userProfile.value = AppStoreService.guestProfile;
    } else {
      auth.syncActiveUserToStore();
      unawaited(_loadAccountData(_profile.fetchProfile));
      unawaited(_loadAccountData(_wishlist.fetchWishlist));
    }
    unawaited(
      _loadAccountData(() => _notifications.watch(userId, _showNotification)),
    );
    _cartReady = _store.activateCart(userId, _storage);
    return _cartReady;
  }

  Future<void> _handleAuthChange(
    SupabaseAuthRepository auth,
    AuthState state,
  ) async {
    try {
      switch (state.event) {
        case AuthChangeEvent.signedOut:
          if (auth.activeUserId != null) return;
          await _useAccount(auth, null);
          final route = Get.currentRoute;
          if (auth.activeUserId == null &&
              route.isNotEmpty &&
              route != AppRoutes.splash &&
              route != AppRoutes.forgotPassword &&
              !_isAuthRoute(route)) {
            Get.offAllNamed<void>(AppRoutes.login);
          }
        case AuthChangeEvent.signedIn:
        case AuthChangeEvent.initialSession:
        case AuthChangeEvent.tokenRefreshed:
          final userId = auth.activeUserId;
          if (userId == null) return;
          await _useAccount(auth, userId);
          if (state.event != AuthChangeEvent.signedIn ||
              auth.activeUserId != userId) {
            return;
          }
          await _storage.setOnboardingCompleted(true);
          if (auth.activeUserId == userId && _isAuthRoute(Get.currentRoute)) {
            Get.offAllNamed<void>(AppRoutes.home);
          }
        default:
          break;
      }
    } catch (_) {
      debugPrint('Could not sync the active account.');
    }
  }

  bool _isAuthRoute(String route) =>
      route == AppRoutes.login ||
      route == AppRoutes.register ||
      route == AppRoutes.onboarding;

  void _showNotification(String title, String message) {
    if (_store.inAppNotifications.value &&
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed &&
        Get.context != null) {
      FeedbackHelper.showInfo(title, message);
    }
  }

  Future<void> _loadAccountData(Future<void> Function() load) async {
    try {
      await load();
    } catch (_) {
      debugPrint('Account data is temporarily unavailable.');
    }
  }

  @override
  void onClose() {
    unawaited(_authSubscription?.cancel());
    super.onClose();
  }
}
