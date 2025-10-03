import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthTestHelper {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Test login function to verify authentication works
  static Future<void> testLogin(String email, String password) async {
    try {
      print('AuthTestHelper: Testing login for $email');
      
      // Try to sign in
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      if (userCredential.user != null) {
        print('AuthTestHelper: Firebase Auth successful');
        
        // Check Firestore document
        final userDoc = await _firestore
            .collection('users')
            .doc(userCredential.user!.uid)
            .get();
            
        if (userDoc.exists) {
          print('AuthTestHelper: Firestore document exists');
          print('AuthTestHelper: User data: ${userDoc.data()}');
        } else {
          print('AuthTestHelper: Firestore document missing');
        }
        
        // Sign out
        await _auth.signOut();
        print('AuthTestHelper: Test completed successfully');
      }
    } catch (e) {
      print('AuthTestHelper: Test failed: $e');
    }
  }

  /// Get current Firebase Auth state
  static Future<void> checkAuthState() async {
    try {
      final currentUser = _auth.currentUser;
      print('AuthTestHelper: Current user: ${currentUser?.email ?? 'None'}');
      
      if (currentUser != null) {
        final userDoc = await _firestore
            .collection('users')
            .doc(currentUser.uid)
            .get();
            
        print('AuthTestHelper: Firestore doc exists: ${userDoc.exists}');
        if (userDoc.exists) {
          print('AuthTestHelper: User data: ${userDoc.data()}');
        }
      }
    } catch (e) {
      print('AuthTestHelper: Error checking auth state: $e');
    }
  }

  /// List all users in Firestore
  static Future<void> listFirestoreUsers() async {
    try {
      final usersSnapshot = await _firestore.collection('users').get();
      print('AuthTestHelper: Found ${usersSnapshot.docs.length} users in Firestore:');
      
      for (final doc in usersSnapshot.docs) {
        final data = doc.data();
        print('  - ${data['email']} (${data['role']})');
      }
    } catch (e) {
      print('AuthTestHelper: Error listing users: $e');
    }
  }
}
