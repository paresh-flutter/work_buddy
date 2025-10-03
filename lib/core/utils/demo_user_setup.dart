import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DemoUserSetup {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Creates demo users for testing the application
  static Future<void> createDemoUsers() async {
    final demoUsers = [
      {
        'email': 'admin@workbuddy.com',
        'password': 'admin123',
        'firstName': 'Admin',
        'lastName': 'User',
        'role': 'admin',
        'department': 'Administration',
        'position': 'System Administrator',
      },
      {
        'email': 'manager@workbuddy.com',
        'password': 'manager123',
        'firstName': 'Manager',
        'lastName': 'User',
        'role': 'manager',
        'department': 'Management',
        'position': 'Project Manager',
      },
      {
        'email': 'staff@workbuddy.com',
        'password': 'staff123',
        'firstName': 'Staff',
        'lastName': 'User',
        'role': 'staff',
        'department': 'Development',
        'position': 'Software Developer',
      },
    ];

    for (final userData in demoUsers) {
      try {
        print('DemoUserSetup: Checking/creating demo user: ${userData['email']}');
        
        // Check if user already exists in Firebase Auth by trying to sign in
        try {
          final existingUser = await _auth.signInWithEmailAndPassword(
            email: userData['email']!,
            password: userData['password']!,
          );
          
          if (existingUser.user != null) {
            print('DemoUserSetup: User ${userData['email']} already exists in Firebase Auth');
            await _auth.signOut(); // Sign out after checking
            
            // Check if Firestore document exists
            final userDoc = await _firestore.collection('users').doc(existingUser.user!.uid).get();
            if (!userDoc.exists) {
              print('DemoUserSetup: Creating missing Firestore document for ${userData['email']}');
              await _firestore.collection('users').doc(existingUser.user!.uid).set({
                'id': existingUser.user!.uid,
                'email': userData['email'],
                'firstName': userData['firstName'],
                'lastName': userData['lastName'],
                'role': userData['role'],
                'department': userData['department'],
                'position': userData['position'],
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
            }
            continue;
          }
        } catch (signInError) {
          print('DemoUserSetup: User ${userData['email']} does not exist, creating...');
        }

        // Create Firebase Auth user
        final userCredential = await _auth.createUserWithEmailAndPassword(
          email: userData['email']!,
          password: userData['password']!,
        );

        if (userCredential.user != null) {
          // Create user document in Firestore
          await _firestore.collection('users').doc(userCredential.user!.uid).set({
            'id': userCredential.user!.uid,
            'email': userData['email'],
            'firstName': userData['firstName'],
            'lastName': userData['lastName'],
            'role': userData['role'],
            'department': userData['department'],
            'position': userData['position'],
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

          print('DemoUserSetup: Successfully created demo user: ${userData['email']}');
          await _auth.signOut(); // Sign out after creating
        }
      } catch (e) {
        print('DemoUserSetup: Error with demo user ${userData['email']}: $e');
        // Continue with next user even if one fails
      }
    }
  }

  /// Checks if demo users exist and creates them if they don't
  static Future<void> ensureDemoUsersExist() async {
    try {
      final usersCollection = await _firestore.collection('users').get();
      
      if (usersCollection.docs.isEmpty) {
        print('No users found in database, creating demo users...');
        await createDemoUsers();
      } else {
        print('Users already exist in database');
      }
    } catch (e) {
      print('Error checking for demo users: $e');
    }
  }

  /// Deletes all demo users (for testing purposes)
  static Future<void> deleteDemoUsers() async {
    final demoEmails = [
      'admin@workbuddy.com',
      'manager@workbuddy.com',
      'staff@workbuddy.com',
    ];

    for (final email in demoEmails) {
      try {
        // Find user in Firestore
        final userQuery = await _firestore
            .collection('users')
            .where('email', isEqualTo: email)
            .get();

        for (final doc in userQuery.docs) {
          await doc.reference.delete();
          print('Deleted Firestore document for: $email');
        }

        // Note: Firebase Auth users need to be deleted from Firebase Console
        // or using Admin SDK, as client SDK can only delete current user
      } catch (e) {
        print('Error deleting demo user $email: $e');
      }
    }
  }
}
