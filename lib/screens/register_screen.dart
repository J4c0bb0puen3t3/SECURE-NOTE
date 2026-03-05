import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  String errorMessage = '';
  bool isLoading = false;

  Future<void> register() async {
    try {
      String email = emailController.text.trim();
      String password = passwordController.text.trim();
      String? image;

      if (email.isEmpty || password.isEmpty) {
        setState(() {
          errorMessage = 'Completa todos los campos';
        });
        return;
      }

      setState(() {
        isLoading = true;
        errorMessage = '';
      });

      // Hash the password
      var bytes = utf8.encode(password);
      var hashedPassword = sha256.convert(bytes).toString();

      // Store in Firestore
      await FirebaseFirestore.instance.collection('users').doc().set({
        'email': email,
        'password': hashedPassword,
        'image': image,
      });

      if (!mounted) return;

      // Regresar al login
      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        errorMessage = error.toString();
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registro')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            if (errorMessage.isNotEmpty)
              Text(errorMessage, style: const TextStyle(color: Colors.red)),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            TextField(
              controller: passwordController,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: isLoading ? null : register,
              child: isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Registrar'),
            ),
          ],
        ),
      ),
    );
  }
}
