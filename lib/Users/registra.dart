// ignore_for_file: use_build_context_synchronously

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sacco_online/Home/chat_home.dart';
import 'package:sacco_online/designs.dart';

class Registra extends StatefulWidget {
  const Registra({super.key});

  @override
  State<Registra> createState() => _RegistraState();
}

class _RegistraState extends State<Registra> {
  final user = FirebaseAuth.instance.currentUser;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _secndNameController = TextEditingController();
  bool isLoading = false;
  String error = '';
  final TextEditingController _phone = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        color: backgroundColor,
        child: Center(
          child: Column(
            children: [
              Text(
                'User Information',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
              ),

              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'First Name',
                    
                labelStyle: TextStyle(color: Colors.white), // label color
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: Colors.white,
                  ), // border when not focused
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: Colors.white,
                  ), // border when focused
                ),
                  border: OutlineInputBorder(),
                ),
              ),
              TextField(
                controller: _secndNameController,
                decoration: const InputDecoration(
                  labelText: 'Second Name',
                    
                labelStyle: TextStyle(color: Colors.white), // label color
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: Colors.white,
                  ), // border when not focused
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: Colors.white,
                  ), // border when focused
                ),
                  border: OutlineInputBorder(),
                ),
              ),
              TextField(
                controller: _phone,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                    
                labelStyle: TextStyle(color: Colors.white), // label color
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: Colors.white,
                  ), // border when not focused
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: Colors.white,
                  ), // border when focused
                ),
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final firstName = _nameController.text.trim();
          final scndName = _secndNameController.text.trim();
          final number = _phone.text.trim();

          final user = FirebaseAuth.instance.currentUser;

          if (firstName.isEmpty || user == null) {
            setState(() => error = "Name cannot be empty");
            return;
          }

          setState(() {
            isLoading = true;
            error = '';
          });

          try {
            final groupRef = FirebaseFirestore.instance
                .collection('user')
                .doc();

            await groupRef.set({
              'first_name': firstName,
              'second_name': scndName,
              'email': user.email,
              'role': "member",
              'phone': number,
              'uid': user.uid,
              'icon': '',
              'createdAt': FieldValue.serverTimestamp(),
            });
          } catch (e) {
            setState(() => error = e.toString());
          } finally {
            setState(() => isLoading = false);
          }
          // Handle registration logic here
          // For example, you can save the data to Firestore or any other database

          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ChatHome()),
          );
        },
        tooltip: 'Register',
        child: const Icon(Icons.save),
      ),
    );
  }
}
