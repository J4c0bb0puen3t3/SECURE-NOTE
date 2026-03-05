import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {

  Future<bool> login(String email, String password) async {
    try {
      // Hash the password
      var bytes = utf8.encode(password);
      var hashedPassword = sha256.convert(bytes).toString();

      // Fetch user data from Firestore
      final querySnapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('email', isEqualTo: email)
          .where('password', isEqualTo: hashedPassword)
          .get();

      // Check if user exists
      return querySnapshot.docs.isNotEmpty;

    } catch (error) {
      print('Login error: $error');
      return false;
    }
  }
   void logout() {
    // aquí podrías limpiar datos si luego usas sesión
  }
}