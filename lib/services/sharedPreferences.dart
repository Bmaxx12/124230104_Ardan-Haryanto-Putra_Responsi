import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class SharedPreferencesService {
  static const String _usersKey = 'registered_users';
  static const String _loggedInUserKey = 'logged_in_user';


  Future<bool> registerUser(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
   
    List<Map<String, dynamic>> users = await getRegisteredUsers();
    
    bool userExists = users.any((user) => user['username'] == username);
    if (userExists) {
      return false;
    }
 
    users.add({'username': username, 'password': password});
  
    String usersJson = jsonEncode(users);
    return await prefs.setString(_usersKey, usersJson);
  }

  Future<List<Map<String, dynamic>>> getRegisteredUsers() async {
    final prefs = await SharedPreferences.getInstance();
    String? usersJson = prefs.getString(_usersKey);
    
    if (usersJson == null) {
      return [];
    }
    
    List<dynamic> usersList = jsonDecode(usersJson);
    return usersList.cast<Map<String, dynamic>>();
  }

  Future<bool> loginUser(String username, String password) async {
    List<Map<String, dynamic>> users = await getRegisteredUsers();
    
    bool isValid = users.any((user) => 
      user['username'] == username && user['password'] == password
    );
    
    if (isValid) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_loggedInUserKey, username);
      return true;
    }
    
    return false;
  }

  Future<String?> getLoggedInUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_loggedInUserKey);
  }

  Future<bool> logoutUser() async {
    final prefs = await SharedPreferences.getInstance();
    return await prefs.remove(_loggedInUserKey);
  }

  Future<bool> isLoggedIn() async {
    String? username = await getLoggedInUser();
    return username != null;
  }
}