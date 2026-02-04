// ignore_for_file: use_build_context_synchronously

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sacco_online/Finance/momo.dart';
import 'package:sacco_online/designs.dart';

class SendMoneyScreen extends StatefulWidget {
  final String groupId;
  final String groupName;
  final double moneyIn;
  const SendMoneyScreen({
    super.key,
    required this.groupId,
    required this.groupName,
    required this.moneyIn,
  });

  @override
  State<SendMoneyScreen> createState() => _SendMoneyScreenState();
}

class _SendMoneyScreenState extends State<SendMoneyScreen> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  final TextEditingController _reasonController = TextEditingController();

  Future<void> moneyIn(
    double amount,
    String reason,
    String phone,
    String status,
  ) async {
    final user = FirebaseAuth.instance.currentUser!;

    final docRef = FirebaseFirestore.instance
        .collection('group') // your collection name
        .doc(widget.groupId); // your document ID

    // This will add a new field or update it if it already exists
    final messageData = {
      'senderId': 'sacco_online',
      'senderName': 'Sacco Online',
      'text': '$amount has been sent to your MoMo account',
      'sentAt': FieldValue.serverTimestamp(),
      'type': 'text',
    };

    final moneyIn = {
      'status': status,
      'phone': phone,
      'amount': amount,
      'sentAt': FieldValue.serverTimestamp(),
      'reason': reason,
      'clientId': user.uid,
    };

    await docRef.update({
      'recent_message_sener': 'Sacco Online',
      'recent_massage': '$amount has been sent to your MoMo account',
      'recent_massage_time': FieldValue.serverTimestamp(),
    });

    await docRef.update({
    'memberBalances.${user.uid}': FieldValue.increment(amount),
  });
    

    await FirebaseFirestore.instance
        .collection('group')
        .doc(widget.groupId)
        .collection('moneyIn') // 👈 Subcollection
        .add(moneyIn);

 await FirebaseFirestore.instance
        .collection('group')
        .doc(widget.groupId)
        .collection('messages') // 👈 Subcollection
        .add(messageData);

    await docRef.update({'moneyIn': amount + widget.moneyIn});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        leading: InkWell(
          child: Icon(Icons.arrow_back, color: Colors.white),
          onTap: () {
            Navigator.pop(context);
          },
        ),
        title: const Text('Send Money', style: TextStyle(color: Colors.white)),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            TextField(
              controller: _amountController,
              style: TextStyle(color: Colors.white),
              decoration: InputDecoration(                
                labelText: 'Enter Amount',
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
              ),
              keyboardType: TextInputType.number,
              onChanged: (value) {
                if (kDebugMode) {
                  print(double.parse(value) + widget.moneyIn);
                }
              },

            ),
            TextField(
              controller: _phoneController,
              style: TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Enter Your MoMo Number',
                labelStyle: TextStyle(color: Colors.white),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white),
                ),
              ),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: _reasonController,
              style: TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Enter Reason',
                labelStyle: TextStyle(color: Colors.white),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white),
                ),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () async {
                // Show loading indicator
                showDialog(
                  context: context,
                  barrierDismissible: false, // prevents closing while loading
                  builder: (context) {
                    return AlertDialog(
                      content: Row(
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(width: 20),
                          Text("Processing..."),
                        ],
                      ),
                    );
                  },
                );

                try {
                  final momoservice = MoMoService();
                  final depositStatus = await momoservice.collectPayment(
                    phoneNumber: _phoneController.text,

                    // phoneNumber: '256770000001',
                    amount: double.parse(_amountController.text),
                    currency: 'EUR',
                    payeeNote: 'Thank you',
                    payerMessage: _reasonController.text,
                  );
                  moneyIn(
                    double.parse(_amountController.text),
                    _reasonController.text,
                    _phoneController.text,
                    depositStatus,
                  );
                  if (kDebugMode) {
                    print(depositStatus);
                  }

                  // Close loading dialog
                  Navigator.of(context).pop();

                  // Show deposit status
                  await showDialog(
                    context: context,
                    builder: (context) {
                      return AlertDialog(
                        title: Text(
                          'Send Money Status',
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        content: Text(depositStatus),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: Text('OK'),
                          ),
                        ],
                      );
                    },
                  );
                } catch (e) {
                  Navigator.of(context).pop(); // Close loading if error occurs
                  // Show error dialog
                  await showDialog(
                    context: context,
                    builder: (context) {
                      return AlertDialog(
                        title: Text("Error"),
                        content: Text("Failed to send money:"),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: Text('OK'),
                          ),
                        ],
                      );
                    },
                  );
                }

                setState(() {});
                _amountController.clear();
                _reasonController.clear();
                _phoneController.clear();
              },
              label: Text('Send Money'),
              icon: Icon(Icons.arrow_upward),
            ),
          ],
        ),
      ),
    );
  }
}
