import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sacco_online/Finance/main_finance_screen.dart';
import 'package:sacco_online/Home/chat_home.dart';
import 'package:sacco_online/designs.dart';

class Tabs extends StatelessWidget {
  Tabs({super.key});
  final user = FirebaseAuth.instance.currentUser;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3, // Number of tabs
      child: Scaffold(
        backgroundColor: backgroundColor,
        
        body: const TabBarView(
          children: [
            ChatHome(),
            // OnBoarding(),

            MainFinanceScreen(),
            Center(child: Text("Settings Page")),
          ],
        ),
        bottomNavigationBar:  TabBar(
          tabs: [
            Tab(icon: Icon(Icons.home, color: moneyColor,), text: "Home"),
            Tab(icon: Icon(Icons.payment, color: moneyColor), text: "Transactions"),
            Tab(icon: Icon(Icons.settings, color: moneyColor), text: "Explore"),
          ],
        ),
      ),
    );
  }
}
