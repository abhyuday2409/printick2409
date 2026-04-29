import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AppAuthProvider extends ChangeNotifier{
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? user;
  bool isLoading = true;

  AppAuthProvider() {
    _auth.authStateChanges().listen((u) {
      user = u;
      isLoading = false;
      notifyListeners();
    });
  }

  Future<void> validateUser() async {
    try {
      await _auth.currentUser?.reload();
      user = _auth.currentUser;
    } catch (e) {
      user = null;
      await _auth.signOut();
    }
    notifyListeners();
  }
}