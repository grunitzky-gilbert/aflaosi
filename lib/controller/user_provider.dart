// Inside a provider class (e.g., UserProvider or StoreProvider)
import 'package:aflaosi/models/user_model.dart';
import 'package:flutter/material.dart';

class userProvider with ChangeNotifier {
  user_model? _currentUser;
  user_model? get currentUser => _currentUser;

  void updateUser(user_model newUser) {
    _currentUser = newUser;
    notifyListeners(); // This instantly triggers the HomePage to redraw with the new user data
  }
}