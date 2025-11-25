import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:timezone/data/latest.dart' as tz;

import 'core/app.dart';
import 'core/di/injection_container.dart' as di;
import 'core/utils/demo_user_setup.dart';
import 'core/utils/auth_test_helper.dart';
import 'firebase_options.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    systemNavigationBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light, // Light icons on status bar (change to Brightness.dark if your status bar bg is light)
    systemNavigationBarIconBrightness: Brightness.light, // Light icons on nav bar
  ));

  // Initialize timezone data
  tz.initializeTimeZones();
  
  // Initialize Hive
  await Hive.initFlutter();
  
  // Initialize dependency injection
  await di.init();
  
  // Initialize notifications
  await _initializeNotifications();
  
  // Setup demo users for testing (only in debug mode)
  if (kDebugMode) {
    try {
      print('Main: Setting up demo users...');
      await DemoUserSetup.ensureDemoUsersExist();
      
      print('Main: Checking auth state...');
      await AuthTestHelper.checkAuthState();
      
      print('Main: Listing Firestore users...');
      await AuthTestHelper.listFirestoreUsers();
      
      print('Main: Testing login with admin credentials...');
      await AuthTestHelper.testLogin('admin@workbuddy.com', 'admin123');
      
    } catch (e) {
      print('Main: Demo user setup failed: $e');
    }
  }
  
  runApp(const WorkBuddyApp());
}

Future<void> _initializeNotifications() async {
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');
  
  const DarwinInitializationSettings initializationSettingsIOS =
      DarwinInitializationSettings(
    requestAlertPermission: true,
    requestBadgePermission: true,
    requestSoundPermission: true,
  );
  
  const InitializationSettings initializationSettings =
      InitializationSettings(
    android: initializationSettingsAndroid,
    iOS: initializationSettingsIOS,
  );
  
  await flutterLocalNotificationsPlugin.initialize(initializationSettings);
}
