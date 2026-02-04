import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sacco_online/Chat/CreateGroup/create_group.dart';
import 'package:sacco_online/Home/chat_home.dart';
import 'package:sacco_online/designs.dart';

class OnBoarding extends StatefulWidget {
  const OnBoarding({super.key});

  @override
  State<OnBoarding> createState() => _OnBoardingState();
}

class _OnBoardingState extends State<OnBoarding> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Welcome to Sacco Online")),
      body: Row(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          InkWell(
            onTap: () {
               final user = FirebaseAuth.instance.currentUser;


          Navigator.push(context, MaterialPageRoute(builder: (context) => CreateGroup(uid:  user!.uid)));
        
            },
            child: Container(
              height: 170,
              width: 150,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Container(
                    height: 60,
                    width: 60,
                    decoration: BoxDecoration(
                      color: moneyColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.group, size: 40,color: Colors.white,),
                  ),
                  const Text(
                    "Create A Sacco",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const Text("Get started", textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
          InkWell(
            onTap: () {
               Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => 
            ChatHome(),
                          
                        ),
                      );
               },
            child: Container(
              height: 170,
              width: 150,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Container(
                    height: 60,
                    width: 60,
                    decoration: BoxDecoration(
                      color: moneyColor,
                      
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.group_add, size: 40, color: Colors.white),
                  ),
                  const Text(
                    "Join A Sacco",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const Text("Get started", textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
