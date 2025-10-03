import '../models/auth_data_model.dart';
import '../../core/services/firebase_auth_service.dart';

abstract class AuthRemoteDataSource {
  Future<AuthDataModel> login({required String email, required String password});
  Future<AuthDataModel> register({required String name, required String email, required String password, required String role});
  Future<void> logout();
  Future<AuthDataModel?> getCurrentUser();
  Future<AuthDataModel> refreshToken(String refreshToken);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuthService _firebaseAuthService;

  AuthRemoteDataSourceImpl(this._firebaseAuthService);

  @override
  Future<AuthDataModel> login({required String email, required String password}) async {
    try {
      print('AuthRemoteDataSource: Attempting Firebase login for: $email');
      final result = await _firebaseAuthService.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      print('AuthRemoteDataSource: Firebase login successful');
      return result;
    } catch (e) {
      print('AuthRemoteDataSource: Firebase login failed: $e');
      throw Exception('Login failed: ${e.toString()}');
    }
  }

  @override
  Future<AuthDataModel> register({required String name, required String email, required String password, required String role}) async {
    try {
      final nameParts = name.split(' ');
      final firstName = nameParts.first;
      final lastName = nameParts.length > 1 ? nameParts.skip(1).join(' ') : '';
      
      return await _firebaseAuthService.registerWithEmailAndPassword(
        email: email,
        password: password,
        firstName: firstName,
        lastName: lastName,
        role: role,
        department: 'General',
        position: 'New Employee',
      );
    } catch (e) {
      throw Exception('Registration failed: ${e.toString()}');
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _firebaseAuthService.signOut();
    } catch (e) {
      throw Exception('Logout failed: ${e.toString()}');
    }
  }

  @override
  Future<AuthDataModel?> getCurrentUser() async {
    try {
      return await _firebaseAuthService.getCurrentUserData();
    } catch (e) {
      return null;
    }
  }

  @override
  Future<AuthDataModel> refreshToken(String refreshToken) async {
    try {
      return await _firebaseAuthService.refreshToken();
    } catch (e) {
      throw Exception('Token refresh failed: ${e.toString()}');
    }
  }
}
