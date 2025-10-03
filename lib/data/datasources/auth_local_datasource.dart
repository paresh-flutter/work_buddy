import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/auth_data_model.dart';

abstract class AuthLocalDataSource {
  Future<AuthDataModel?> getCachedAuthData();
  Future<void> cacheAuthData(AuthDataModel authData);
  Future<void> clearAuthData();
  Future<String?> getStoredToken();
  Future<void> storeToken(String token);
  Future<void> clearToken();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  static const String _authDataKey = 'auth_data';
  static const String _tokenKey = 'auth_token';
  
  final SharedPreferences _prefs;
  
  AuthLocalDataSourceImpl(this._prefs);

  @override
  Future<AuthDataModel?> getCachedAuthData() async {
    try {
      final authDataJson = _prefs.getString(_authDataKey);
      if (authDataJson != null) {
        final authDataMap = json.decode(authDataJson) as Map<String, dynamic>;
        return AuthDataModel.fromJson(authDataMap);
      }
      return null;
    } catch (e) {
      print('Error getting cached auth data: $e');
      return null;
    }
  }

  @override
  Future<void> cacheAuthData(AuthDataModel authData) async {
    try {
      final authDataJson = json.encode(authData.toJson());
      await _prefs.setString(_authDataKey, authDataJson);
      await _prefs.setString(_tokenKey, authData.token);
    } catch (e) {
      print('Error caching auth data: $e');
      throw Exception('Failed to cache auth data');
    }
  }

  @override
  Future<void> clearAuthData() async {
    try {
      await _prefs.remove(_authDataKey);
      await _prefs.remove(_tokenKey);
    } catch (e) {
      print('Error clearing auth data: $e');
      throw Exception('Failed to clear auth data');
    }
  }

  @override
  Future<String?> getStoredToken() async {
    try {
      return _prefs.getString(_tokenKey);
    } catch (e) {
      print('Error getting stored token: $e');
      return null;
    }
  }

  @override
  Future<void> storeToken(String token) async {
    try {
      await _prefs.setString(_tokenKey, token);
    } catch (e) {
      print('Error storing token: $e');
      throw Exception('Failed to store token');
    }
  }

  @override
  Future<void> clearToken() async {
    try {
      await _prefs.remove(_tokenKey);
    } catch (e) {
      print('Error clearing token: $e');
      throw Exception('Failed to clear token');
    }
  }
}
