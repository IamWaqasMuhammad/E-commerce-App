import 'dart:typed_data';

import 'package:e_commerce_app/core/models/order_model.dart';
import 'package:e_commerce_app/core/models/user_model.dart';
import 'package:e_commerce_app/core/services/app_store_service.dart';
import 'package:e_commerce_app/features/auth/repository/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Encapsulates profile retrieval, edits, order history, and Supabase/Google sign-out.
class ProfileRepository {
  ProfileRepository(this._store, this._authRepository, {SupabaseClient? client})
    : _client = client;

  factory ProfileRepository.connected(
    AppStoreService store,
    AuthRepository auth,
  ) => ProfileRepository(store, auth, client: Supabase.instance.client);

  final AppStoreService _store;
  final AuthRepository _authRepository;
  final SupabaseClient? _client;
  static const _profileFields = 'id,full_name,email,phone,location,avatar_url';
  static const _avatarBucket = 'profile-avatars';
  static const _avatarSizeLimit = 2 * 1024 * 1024;
  int _profileRevision = 0;

  Future<UserModel> fetchProfile() async {
    final client = _client;
    if (client == null) {
      _authRepository.syncActiveUserToStore();
      return _store.userProfile.value;
    }
    final account = client.auth.currentUser;
    if (account == null) throw StateError('Sign in to view your profile.');

    final revision = ++_profileRevision;
    final profiles = client.from('profiles');
    var row = await profiles
        .select(_profileFields)
        .eq('id', account.id)
        .maybeSingle();
    if (row == null && client.auth.currentUser?.id == account.id) {
      _authRepository.syncActiveUserToStore();
      final identity = _store.userProfile.value;
      final metadata = account.userMetadata;
      await profiles.upsert(
        {
          'id': account.id,
          'full_name': identity.name,
          'email': account.email,
          'avatar_url': metadata?['avatar_url'] ?? metadata?['picture'],
        },
        onConflict: 'id',
        ignoreDuplicates: true,
      );
      row = await profiles.select(_profileFields).eq('id', account.id).single();
    }
    if (row == null || client.auth.currentUser?.id != account.id) {
      throw StateError('Your account changed while loading the profile.');
    }
    if (revision == _profileRevision) {
      _store.userProfile.value = _toUserModel(row, account);
    }
    return _store.userProfile.value;
  }

  Future<List<OrderModel>> fetchOrders() async {
    return _store.orders.toList();
  }

  Future<Uint8List?> fetchProfilePhoto(String accountId) async {
    final client = _client;
    if (client == null || client.auth.currentUser?.id != accountId) return null;
    try {
      final bytes = await client.storage
          .from(_avatarBucket)
          .download('$accountId/avatar.png');
      return client.auth.currentUser?.id == accountId ? bytes : null;
    } on StorageException catch (error) {
      if (error.statusCode == '404') return null;
      rethrow;
    }
  }

  Future<void> uploadProfilePhoto(String accountId, Uint8List bytes) async {
    final client = _client;
    if (client == null || client.auth.currentUser?.id != accountId) {
      throw StateError('Sign in to change your profile photo.');
    }
    if (bytes.isEmpty || bytes.length > _avatarSizeLimit) {
      throw ArgumentError('The prepared photo must be 2 MiB or smaller.');
    }
    await client.storage
        .from(_avatarBucket)
        .uploadBinary(
          '$accountId/avatar.png',
          bytes,
          fileOptions: const FileOptions(
            contentType: 'image/png',
            cacheControl: '0',
            upsert: true,
          ),
        );
  }

  Future<UserModel> updateProfile({
    required String name,
    required String phone,
    required String location,
  }) async {
    final client = _client;
    if (client == null) {
      _store.updateUserProfile(name: name, phone: phone, location: location);
      return _store.userProfile.value;
    }
    final account = client.auth.currentUser;
    if (account == null) throw StateError('Sign in to edit your profile.');
    final row = await client
        .from('profiles')
        .update({
          'full_name': name.trim(),
          'phone': phone.trim(),
          'location': location.trim(),
        })
        .eq('id', account.id)
        .select(_profileFields)
        .single();
    if (client.auth.currentUser?.id != account.id) {
      throw StateError('Your account changed while saving the profile.');
    }
    _profileRevision++;
    _store.userProfile.value = _toUserModel(row, account);
    return _store.userProfile.value;
  }

  UserModel _toUserModel(Map<String, dynamic> row, User account) {
    final fullName = (row['full_name'] as String?)?.trim() ?? '';
    final current = _store.userProfile.value;
    final fallbackName = current.id == account.id ? current.name : 'Guest';
    return UserModel.fromJson({
      ...row,
      'name': fullName.isEmpty ? fallbackName : fullName,
      'email': row['email'] ?? account.email,
      'auth_provider': account.appMetadata['provider'],
    });
  }

  Future<void> signOut() async {
    await _authRepository.signOut();
  }
}
