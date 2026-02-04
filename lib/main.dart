import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:sacco_online/Auth/auth.dart';
import 'package:sacco_online/Home/tabs.dart';
import 'package:sacco_online/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();  
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sacco online',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: Tabs());
          } else if (snapshot.hasData) {
            return Tabs();
          } else {            
            return AuthScreen();
          }
        },
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      _counter++;
          });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text('You have pushed the button this many times:'),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}

// FloatingActionButton
// Import the functions you need from the SDKs you need


// import { initializeApp } from "firebase/app";
// import { getAnalytics } from "firebase/analytics";
// // TODO: Add SDKs for Firebase products that you want to use
// // https://firebase.google.com/docs/web/setup#available-libraries

// // Your web app's Firebase configuration
// // For Firebase JS SDK v7.20.0 and later, measurementId is optional
// const firebaseConfig = {
//   apiKey: "AIzaSyB5slytIFmA6HP5zu0C0dS91sEvAvjogNU",
//   authDomain: "sacco-online.firebaseapp.com",
//   projectId: "sacco-online",
//   storageBucket: "sacco-online.firebasestorage.app",
//   messagingSenderId: "1009235146975",
//   appId: "1:1009235146975:web:b2e7643022cc0a46a4d16a",
//   measurementId: "G-7NFH9PXXJV"
// };

// // Initialize Firebase
// const app = initializeApp(firebaseConfig);
// const analytics = getAnalytics(app);


// Firebase configuration file lib\firebase_options.dart generated successfully with the following Firebase apps:

// Platform  Firebase App Id
// web       1:1009235146975:web:b2e7643022cc0a46a4d16a
// android   1:1009235146975:android:d149b7f66d97de79a4d16a
// ios       1:1009235146975:ios:1c0acaae8b2c7883a4d16a
// macos     1:1009235146975:ios:1c0acaae8b2c7883a4d16a
// windows   1:1009235146975:web:3dc9283069087f31a4d16a

// Learn more about using this file and next steps from the documentation:  
//  > https://firebase.google.com/docs/flutter/setup