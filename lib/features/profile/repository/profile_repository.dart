import 'package:e_commerce_app/core/models/order_model.dart';
import 'package:e_commerce_app/core/models/user_model.dart';
import 'package:e_commerce_app/core/services/atelier_store_service.dart';
import 'package:e_commerce_app/features/auth/repository/auth_repository.dart';

/// Encapsulates profile retrieval, edits, order history, and Supabase/Google sign-out.
class ProfileRepository {
  ProfileRepository(this._store, this._authRepository);

  final AtelierStoreService _store;
  final AuthRepository _authRepository;

  Future<UserModel> fetchProfile() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (_authRepository.hasActiveSession()) {
      _authRepository.syncActiveUserToStore();
    }
    return _store.userProfile.value;
  }

  Future<List<OrderModel>> fetchOrders() async {
    return _store.orders.toList();
  }

  Future<UserModel> updateProfile({
    required String name,
    required String phone,
    required String location,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    _store.updateUserProfile(name: name, phone: phone, location: location);
    return _store.userProfile.value;
  }

  Future<void> signOut() async {
    await _authRepository.signOut();
  }
}
