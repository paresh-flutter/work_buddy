import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../data/models/user_model.dart';
import '../../data/models/auth_data_model.dart';

class FirebaseAuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user
  User? get currentUser => _firebaseAuth.currentUser;

  // Auth state changes stream
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  // Sign in with email and password
  Future<AuthDataModel> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      print('FirebaseAuthService: Attempting sign in for: $email');
      
      final UserCredential result = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (result.user == null) {
        throw Exception('Failed to sign in');
      }

      print('FirebaseAuthService: Firebase auth successful, getting user document');

      // Get user data from Firestore
      final userDoc = await _firestore
          .collection('users')
          .doc(result.user!.uid)
          .get();

      if (!userDoc.exists) {
        print('FirebaseAuthService: User document not found, creating default profile');
        // Create a default user profile if it doesn't exist
        await _createDefaultUserProfile(result.user!, email);
        final newUserDoc = await _firestore.collection('users').doc(result.user!.uid).get();
        final userData = newUserDoc.data()!;
        print('FirebaseAuthService: Raw new user data from Firestore: $userData');
        
        // Ensure all required fields have default values for new user
        final safeUserData = {
          'id': userData['id'] ?? '',
          'email': userData['email'] ?? '',
          'firstName': userData['firstName'] ?? 'Unknown',
          'lastName': userData['lastName'] ?? 'User',
          'role': userData['role'] ?? 'staff',
          'department': userData['department'] ?? 'General',
          'position': userData['position'],
          'managerId': userData['managerId'],
          'profileImageUrl': userData['profileImageUrl'],
          'phoneNumber': userData['phoneNumber'],
          'joinDate': userData['createdAt'] != null 
            ? (userData['createdAt'] as Timestamp).toDate().toIso8601String()
            : DateTime.now().toIso8601String(),
          'isActive': userData['isActive'] ?? true,
          'lastLoginAt': userData['lastLoginAt'] != null 
            ? (userData['lastLoginAt'] as Timestamp).toDate().toIso8601String()
            : null,
          'employeeDetails': userData['employeeDetails'],
          'refreshToken': userData['refreshToken'],
        };
        
        final userModel = UserModel.fromJson(safeUserData);
        
        // Get ID token
        final idToken = await result.user!.getIdToken();

        return AuthDataModel(
          user: userModel,
          token: idToken ?? '',
          refreshToken: result.user!.refreshToken ?? '',
          expiresAt: DateTime.now().add(const Duration(hours: 1)),
        );
      }

      final userData = userDoc.data()!;
      print('FirebaseAuthService: Raw user data from Firestore: $userData');
      
      // Ensure all required fields have default values
      final safeUserData = {
        'id': userData['id'] ?? '',
        'email': userData['email'] ?? '',
        'firstName': userData['firstName'] ?? 'Unknown',
        'lastName': userData['lastName'] ?? 'User',
        'role': userData['role'] ?? 'staff',
        'department': userData['department'] ?? 'General',
        'position': userData['position'],
        'managerId': userData['managerId'],
        'profileImageUrl': userData['profileImageUrl'],
        'phoneNumber': userData['phoneNumber'],
        'joinDate': userData['createdAt'] != null 
          ? (userData['createdAt'] as Timestamp).toDate().toIso8601String()
          : DateTime.now().toIso8601String(),
        'isActive': userData['isActive'] ?? true,
        'lastLoginAt': userData['lastLoginAt'] != null 
          ? (userData['lastLoginAt'] as Timestamp).toDate().toIso8601String()
          : null,
        'employeeDetails': userData['employeeDetails'],
        'refreshToken': userData['refreshToken'],
      };
      
      print('FirebaseAuthService: Safe user data: $safeUserData');
      final userModel = UserModel.fromJson(safeUserData);

      // Get ID token
      final idToken = await result.user!.getIdToken();

      print('FirebaseAuthService: Sign in completed successfully');

      return AuthDataModel(
        user: userModel,
        token: idToken ?? '',
        refreshToken: result.user!.refreshToken ?? '',
        expiresAt: DateTime.now().add(const Duration(hours: 1)),
      );
    } on FirebaseAuthException catch (e) {
      print('FirebaseAuthService: Firebase auth exception: ${e.code} - ${e.message}');
      throw _handleAuthException(e);
    } catch (e) {
      print('FirebaseAuthService: Sign in failed: $e');
      throw Exception('Sign in failed: ${e.toString()}');
    }
  }

  // Register with email and password
  Future<AuthDataModel> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String role,
    required String department,
    String? position,
    String? phoneNumber,
  }) async {
    try {
      final UserCredential result = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (result.user == null) {
        throw Exception('Failed to create user');
      }

      // Create user document in Firestore
      final userModel = UserModel(
        id: result.user!.uid,
        email: email,
        firstName: firstName,
        lastName: lastName,
        role: role,
        department: department,
        position: position,
        phoneNumber: phoneNumber,
        joinDate: DateTime.now(),
        isActive: true,
        lastLoginAt: DateTime.now(),
      );

      await _firestore
          .collection('users')
          .doc(result.user!.uid)
          .set(userModel.toJson());

      // Update display name
      await result.user!.updateDisplayName('$firstName $lastName');

      // Get ID token
      final idToken = await result.user!.getIdToken();

      return AuthDataModel(
        user: userModel,
        token: idToken ?? '',
        refreshToken: result.user!.refreshToken ?? '',
        expiresAt: DateTime.now().add(const Duration(hours: 1)),
      );
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw Exception('Registration failed: ${e.toString()}');
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
    } catch (e) {
      throw Exception('Sign out failed: ${e.toString()}');
    }
  }

  // Get current user data
  Future<AuthDataModel?> getCurrentUserData() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) return null;

      // Get user data from Firestore
      final userDoc = await _firestore
          .collection('users')
          .doc(user.uid)
          .get();

      if (!userDoc.exists) return null;

      final userData = userDoc.data()!;
      final userModel = UserModel.fromJson(userData);

      // Get fresh ID token
      final idToken = await user.getIdToken();

      return AuthDataModel(
        user: userModel,
        token: idToken ?? '',
        refreshToken: user.refreshToken ?? '',
        expiresAt: DateTime.now().add(const Duration(hours: 1)),
      );
    } catch (e) {
      throw Exception('Failed to get current user: ${e.toString()}');
    }
  }

  // Refresh token
  Future<AuthDataModel> refreshToken() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        throw Exception('No user signed in');
      }

      // Force refresh token
      await user.reload();
      final freshUser = _firebaseAuth.currentUser!;

      // Get user data from Firestore
      final userDoc = await _firestore
          .collection('users')
          .doc(freshUser.uid)
          .get();

      if (!userDoc.exists) {
        throw Exception('User data not found');
      }

      final userData = userDoc.data()!;
      final userModel = UserModel.fromJson(userData);

      // Get fresh ID token
      final idToken = await freshUser.getIdToken(true);

      return AuthDataModel(
        user: userModel,
        token: idToken ?? '',
        refreshToken: freshUser.refreshToken ?? '',
        expiresAt: DateTime.now().add(const Duration(hours: 1)),
      );
    } catch (e) {
      throw Exception('Token refresh failed: ${e.toString()}');
    }
  }

  // Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw Exception('Password reset failed: ${e.toString()}');
    }
  }

  // Update user profile
  Future<void> updateUserProfile({
    required String userId,
    required Map<String, dynamic> updates,
  }) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .update(updates);
    } catch (e) {
      throw Exception('Profile update failed: ${e.toString()}');
    }
  }

  // Create default user profile
  Future<void> _createDefaultUserProfile(User user, String email) async {
    try {
      await _firestore.collection('users').doc(user.uid).set({
        'id': user.uid,
        'email': email,
        'firstName': 'Demo',
        'lastName': 'User',
        'role': _getDemoRole(email),
        'department': 'General',
        'position': 'Employee',
        'managerId': null,
        'profileImageUrl': null,
        'phoneNumber': null,
        'isActive': true,
        'lastLoginAt': null,
        'employeeDetails': null,
        'refreshToken': null,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error creating default user profile: $e');
      throw Exception('Failed to create user profile');
    }
  }

  // Get demo role based on email
  String _getDemoRole(String email) {
    if (email.contains('admin')) return 'admin';
    if (email.contains('manager')) return 'manager';
    return 'staff';
  }

  // Handle Firebase Auth exceptions
  Exception _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return Exception('No user found with this email address.');
      case 'wrong-password':
        return Exception('Incorrect password.');
      case 'email-already-in-use':
        return Exception('An account already exists with this email address.');
      case 'weak-password':
        return Exception('Password is too weak.');
      case 'invalid-email':
        return Exception('Invalid email address.');
      case 'user-disabled':
        return Exception('This user account has been disabled.');
      case 'too-many-requests':
        return Exception('Too many requests. Please try again later.');
      case 'operation-not-allowed':
        return Exception('This operation is not allowed.');
      default:
        return Exception('Authentication failed: ${e.message}');
    }
  }
}
