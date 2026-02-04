// ignore_for_file: avoid_print

import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sacco_online/Finance/Send%20money/choose_group.dart';
import 'package:sacco_online/Finance/WithdrawMoney/choose_group_withdraw.dart';
import 'package:sacco_online/Finance/group_transactions.dart';
import 'package:sacco_online/Finance/momo.dart';
import 'package:sacco_online/Home/OnBoarding/on_boarding.dart';
import 'package:sacco_online/designs.dart';
// import 'package:sacco_online/userTransactions.dart';

class MainFinanceScreen extends StatefulWidget {
  const MainFinanceScreen({super.key});

  @override
  State<MainFinanceScreen> createState() => _MainFinanceScreenState();
}

class _MainFinanceScreenState extends State<MainFinanceScreen> {
  //   Future<void> sendMoMoPayment({
  //   required double amount,
  //   required String phoneNumber,
  // }) async {
  //   // Replace 'yourproject' with 'sacco-online' as per your project ID
  //   final url = Uri.parse('https://us-central1-sacco-online.cloudfunctions.net/sendMoMoPayment');

  //   // Payload data that your Cloud Function expects
  //   final Map<String, dynamic> requestBody = {
  //     'amount': amount,
  //     'phoneNumber': phoneNumber,
  //     // Add any other necessary data your function requires
  //   };

  //   // --- IMPORTANT: Handling Authentication ---
  //   // If your Cloud Function is secured to only allow authenticated users,
  //   // you'll need to get the Firebase Auth ID Token and pass it in the headers.
  //   String? idToken;
  //   try {
  //     final user = FirebaseAuth.instance.currentUser;
  //     if (user != null) {
  //       idToken = await user.getIdToken();
  //     }
  //   } catch (e) {
  //     print('Error getting Firebase Auth ID Token: $e');
  //     // Handle error, maybe the user isn't logged in
  //     return;
  //   }
  //   // --- End Authentication Handling ---

  //   try {
  //     final response = await http.post(
  //       url,
  //       headers: {
  //         'Content-Type': 'application/json',
  //         // Pass the ID token if it exists (for secured functions)
  //         if (idToken != null) 'Authorization': 'Bearer $idToken',
  //       },
  //       body: jsonEncode(requestBody), // Encode the Dart Map to a JSON string
  //     );

  //     // Check the response status
  //     if (response.statusCode == 200) {
  //       // Success! Parse the response from your Cloud Function
  //       final responseData = jsonDecode(response.body);
  //       print('Payment successful! Response: $responseData');
  //       // You can now process responseData (e.g., show success message, update UI)
  //     } else {
  //       // Handle errors from the Cloud Function (e.g., 400 Bad Request, 500 Internal Server Error)
  //       print('Payment failed with status: ${response.statusCode}');
  //       print('Response body: ${response.body}');
  //       // You might want to parse the error message from the response body
  //       throw Exception('Failed to process payment: ${response.body}');
  //     }
  //   } catch (e) {
  //     // Handle network errors (e.g., no internet connection)
  //     print('Error making payment request: $e');
  //     throw Exception('Failed to connect to payment service: $e');
  //   }
  // }

  // // How you might call this function from your UI:
  // // ElevatedButton(
  // //   onPressed: () async {
  // //     try {
  // //       await sendMoMoPayment(amount: 500.0, phoneNumber: '2547XXXXXXXX');
  // //       // Show a success snackbar or navigate
  // //     } catch (e) {
  // //       // Show an error snackbar
  // //       print('Error: $e');
  // //     }
  // //   },
  // //   child: const Text('Make MoMo Payment'),
  // // ),

  //   Future<void> _sendPayment() async {
  //     final firebaseAuth = FirebaseAuth.instance;
  //     final user = firebaseAuth.currentUser;
  //     if (user == null) {
  //       print("❌ No user signed in");
  //       return;
  //     }

  //     final idToken = await user.getIdToken();

  //     final response = await http.post(
  //       Uri.parse(
  //         "https://us-central1-sacco-online.cloudfunctions.net/sendMoMoPayment",
  //       ),
  //       headers: {
  //         "Authorization": "Bearer $idToken",
  //         "Content-Type": "application/json",
  //       },
  //       body: jsonEncode({
  //         "amount": 500,
  //         "currency": "UGX",
  //         "memberId": user.uid,
  //       }),
  //     );

  //     if (response.statusCode == 200) {
  //       print("✅ Payment initiated: ${response.body}");
  //     } else {
  //       print("❌ Error: ${response.statusCode} - ${response.body}");
  //     }

  //   }

  String _response = 'No response yet.';

  // void _checkBlance() async {
  //   final momoService = MoMoService();
  //   final balance = await momoService.checkBalance();
  //   setState(() {
  //     _response = balance;
  //   });
  // }

  Future<void> pay() async {
    final momoservice = MoMoService();
    final depositStatus = await momoservice.collectPayment(
      phoneNumber: '256770000001',
      amount: 1000.0,
      currency: 'EUR',
      payeeNote: 'Thank you',
      payerMessage: 'Payment',
    );

    print(depositStatus);
    setState(() {
      _response = depositStatus;
    });
  }

  Future<void> transfer() async {
    final momoservice = MoMoService();
    final result = await momoservice.disburseToMember(
      phoneNumber: '46733123453', // ✅ MTN Sandbox test number
      currency: 'EUR', // ✅ Sandbox only accepts EUR
      amount: 1000.0,
    );

    // Show in console
    print(result);
  }

  final formatter = NumberFormat.currency(
    locale: 'en_US', // or 'en_UG' for Uganda style
    symbol: 'UGX ', // change to your currency symbol
    decimalDigits: 0, // set to 0 if you don’t want cents
  );

  // final MoMoService _momoService = MoMoService();

  Map<String, dynamic> get jsonResponse {
    try {
      return jsonDecode(_response) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text('Transactions', style: TextStyle(color: Colors.white)),
        backgroundColor: backgroundColor,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Text(
            //   "Available Balance: ${jsonResponse['availableBalance'] ?? ''} ${jsonResponse['currency'] ?? ''}",
            // ),
            // Text("This is the main screen for finance features."),
            Expanded(
              child: StreamBuilder(
                stream: FirebaseFirestore.instance
                    .collection('group')
                    .where('memberIds', arrayContains: user?.uid)
                    // .orderBy('createdAt', descending: false)
                    .snapshots(),
                builder: (context, snapshot) {
                  print(user?.uid);
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Container(
                      color: backgroundColor,
                      child: Center(child: CircularProgressIndicator()),
                    );
                  } else if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  } else if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return OnBoarding();
                  } else {
                    final groups = snapshot.data!.docs;
                    // var chartListSort = groups.sort((a, b) => groups[ind].compareTo(a.timestamp));
                    // final message = groups
                    return SizedBox(
                      width: double.infinity,
                      child: ListView.builder(
                        itemCount: groups.length,
                        itemBuilder: (context, index) {
                          final group = groups[index];

                          double amount = group['moneyIn'];
                          String formatted = formatter.format(amount);
                          return Padding(
                            padding: const EdgeInsets.only(
                              top: 0.5,
                              bottom: 0.5,
                            ),
                            child: InkWell(
                              child: ListTile(
                                leading: InkWell(
                                  child: const Icon(
                                    Icons.group,
                                    color: Colors.grey,
                                  ),
                                ),
                                title: Text(
                                  group['group_name'],
                                  style: whitetxtstyle,
                                ),
                                subtitle: Row(
                                  children: [
                                    Text(
                                      formatted,
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              onTap: () {
                                bool isAdmin = false;
                                List<dynamic> adminList =
                                    group['adminIdList'] ?? [];
                                if (adminList.contains(user?.uid)) {
                                  isAdmin = true;
                                }
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => GroupTransactions(
                                      userId: user!.uid,
                                      groupId: group.id,
                                      groupName: group['group_name'],
                                      members: List<dynamic>.from(
                                        group['members'] ?? [],
                                      ),
                                      description: group['description'] ?? '',
                                      membersSnap: snapshot,
                                      moneyIn: (group['moneyIn'] ?? 0.0)
                                          .toDouble(),
                                      isAdmin: isAdmin,
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    );
                  }
                },
              ),
            ),
            // Row(
            //   mainAxisAlignment: MainAxisAlignment.spaceEvenly,

            //   children: [
            //     InkWell(
            //       onTap: () {
            //         // Call the MoMo payment function
            //         //  _checkBlance();
            //         // pay();
            //         Navigator.push(
            //           context,
            //           MaterialPageRoute(builder: (context) => ChooseGroup()),
            //         );
            //         // await _momoService.transferMoney("256772123456", 1000.0, "unique-reference-id-123");
            //       },
            //       child: Container(
            //         height: 170,
            //         width: 150,
            //         decoration: BoxDecoration(
            //           color: Colors.white,
            //           borderRadius: BorderRadius.circular(10),
            //         ),
            //         child: Column(
            //           mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            //           children: [
            //             Container(
            //               height: 60,
            //               width: 60,
            //               decoration: BoxDecoration(
            //                 color: Colors.yellowAccent,
            //                 borderRadius: BorderRadius.circular(10),
            //               ),
            //             ),
            //             const Text(
            //               "MTN Mobile Money",
            //               style: TextStyle(
            //                 fontSize: 16,
            //                 fontWeight: FontWeight.bold,
            //               ),
            //             ),
            //             const Text("Send money", textAlign: TextAlign.center),
            //           ],
            //         ),
            //       ),
            //     ),
            //     InkWell(
            //       onTap: () async {
            //         // Call the MoMo payment function
            //         //  _checkBlance();
            //         // pay();
            //         // await transfer();

            //         // await _momoService.transferMoney("256772123456", 1000.0, "unique-reference-id-123");
            //       Navigator.push(
            //           context,
            //           MaterialPageRoute(builder: (context) => ChooseGroupWithdraw()),
            //         );
            //       },
            //       child: Container(
            //         height: 170,
            //         width: 150,
            //         decoration: BoxDecoration(
            //           color: Colors.white,
            //           borderRadius: BorderRadius.circular(10),
            //         ),
            //         child: Column(
            //           mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            //           children: [
            //             Container(
            //               height: 60,
            //               width: 60,
            //               decoration: BoxDecoration(
            //                 color: Colors.yellowAccent,
            //                 borderRadius: BorderRadius.circular(10),
            //               ),
            //             ),
            //             const Text(
            //               "MTN Mobile Money",
            //               style: TextStyle(
            //                 fontSize: 16,
            //                 fontWeight: FontWeight.bold,
            //               ),
            //             ),
            //             const Text(
            //               "Request withdrawal",
            //               textAlign: TextAlign.center,
            //             ),
            //           ],
            //         ),
            //       ),
            //     ),
            //   ],
            // ),
          ],
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.all(8.0),
        child: SizedBox(
          width: 125,
          child: Row(
            children: [
              //     SizedBox(
              // width: 20,
              // ),
              FloatingActionButton(
                child: const Icon(Icons.arrow_upward),
                onPressed: () {
                  showTextCard(context);
                },
                // onPressed: () {
                //   Navigator.push(
                //     context,
                //     MaterialPageRoute(builder: (context) => ChooseGroup()),
                //   );
                // },
              ),
              SizedBox(width: 10),
              FloatingActionButton(
                child: const Icon(Icons.arrow_downward),
                onPressed: () async {
                  // showTextCardWithdraw(context);
                  
                  
                 Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChooseGroupWithdraw(),
                      ),
                    );
                    
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> showTextCard(BuildContext context) async {
    return await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Choose Service Provider", style: whitetxtstyle),
          actionsAlignment: MainAxisAlignment.spaceEvenly,
          backgroundColor: backgroundColor,
          content: Container(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
            height: 300,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                InkWell(
                  child: Container(
                    height: 120,
                    width: 120,
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      image: DecorationImage(
                        image: AssetImage("assets/momo.png"),
                      ),
                    ),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => ChooseGroup()),
                    );
                  },
                ),
                const Text(
                  "MoMo",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  height: 120,
                  width: 120,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const Text(
                  "Airtel",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> showTextCardWithdraw(BuildContext context) async {
    return await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Choose Service Provider", style: whitetxtstyle),
          actionsAlignment: MainAxisAlignment.spaceEvenly,
          backgroundColor: backgroundColor,
          content: Container(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
            height: 300,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                InkWell(
                  child: Container(
                    height: 120,
                    width: 120,
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      image: DecorationImage(
                        image: AssetImage('assets/momo.png'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChooseGroupWithdraw(),
                      ),
                    );
                    
                  },
                ),
                const Text(
                  "MoMo",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  height: 120,
                  width: 120,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const Text(
                  "Airtel",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
