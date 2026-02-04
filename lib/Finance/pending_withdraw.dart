// ignore_for_file: use_build_context_synchronously

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sacco_online/Finance/momo.dart';
import 'package:sacco_online/designs.dart';

class PendingWithdraw extends StatefulWidget {
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> snap;
  final String groupId;
  final double moneyIn;
  final bool isAdmin;

  const PendingWithdraw({
    super.key,
    required this.isAdmin,
    required this.snap,
    required this.groupId,
    required this.moneyIn,
  });
  @override
  State<PendingWithdraw> createState() => _PendingWithdrawState();
}

class _PendingWithdrawState extends State<PendingWithdraw> {
  // Example data
  final List<Map<String, dynamic>> pending = [
    {"clientName": "John Doe", "amount": 50000, "requestedAt": "2025-09-30"},
    {"clientName": "Jane Smith", "amount": 120000, "requestedAt": "2025-09-29"},
    {
      "clientName": "Michael Johnson",
      "amount": 75000,
      "requestedAt": "2025-09-28",
    },
  ];

  String formatCash(num amount) {
    if (amount >= 1000000) {
      return "${(amount / 1000000).toStringAsFixed(1)}M";
    } else if (amount >= 1000) {
      return "${(amount / 1000).toStringAsFixed(0)}k";
    } else {
      return amount.toString();
    }
  }

  Future<void> moneyOut(
    double amount,
    // String reason,
    String name,
    String phone,
    String status,
  ) async {
    final user = FirebaseAuth.instance.currentUser!;

    {
      final docRef = FirebaseFirestore.instance
          .collection('group') // your collection name
          .doc(widget.groupId); // your document ID

      // This will add a new field or update it if it already exists
      final messageData = {
        'senderId': 'sacco_online',
        'senderName': 'Sacco Online',
        'text':
            "Withdraw for $name has been approved. $amount has been withdrawn from your the Sacco's account",
        'sentAt': FieldValue.serverTimestamp(),
        'type': 'text',
      };

      final moneyOut = {
        'status': status,
        'phone': phone,
        'amount': amount,
        'sentAt': FieldValue.serverTimestamp(),
        'clientId': user.uid,
        // 'reason': reason,
      };

      await docRef.update({
        'recent_message_sener': 'Sacco Online',
        'recent_massage':
            "Withdraw for $name has been approved. $amount has been withdrawn from your the Sacco's account",
        'recent_massage_time': FieldValue.serverTimestamp(),
      });

      await FirebaseFirestore.instance
          .collection('group')
          .doc(widget.groupId)
          .collection('messages') // 👈 Subcollection
          .add(messageData);

      await FirebaseFirestore.instance
          .collection('group')
          .doc(widget.groupId)
          .collection('moneyOut') // 👈 Subcollection
          .add(moneyOut);

      await docRef.update({'moneyIn': widget.moneyIn - amount});
      
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        leading: InkWell(
          child: Icon(Icons.arrow_back, color: Colors.white),
          onTap: () {
            Navigator.pop(context);
          },
        ),
        backgroundColor: backgroundColor,

        title: const Text(
          "Pending Loan Approvals",
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: widget.snap.length,
        itemBuilder: (context, index) {
          final request = widget.snap[index];
          return Card(
            color: moneyColor,
            margin: const EdgeInsets.symmetric(vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundColor: Colors.blueAccent,
                    child: Text(
                      request["clientName"][0],
                      style: const TextStyle(color: Colors.white, fontSize: 20),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          request["clientName"],
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          formatCash(request["amount"]),
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          request["requestedAt"].toString(),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Builder(
                    builder: (context) {
                      if (!widget.isAdmin) {
                        return Container(); // Return empty container if not admin
                      }
                      return Row(
                        children: [
                          IconButton(
                            onPressed: () async {
                      
                                
                      
                              // Show loading indicator
                              showDialog(
                                context: context,
                                barrierDismissible:
                                    false, // prevents closing while loading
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
                                {
                                  final momoservice = MoMoService();
                                  final depositStatus = await momoservice
                                      .disburseToMember(
                                        // phoneNumber: _phoneController.text,
                                        phoneNumber: '256770000001',
                                        amount: request["amount"],
                                        currency: 'EUR',
                                        payeeNote: 'Thank you',
                                        // payerMessage: _reasonController.text,
                                      );
                      
                                  moneyOut(
                                    request["amount"],
                                    request["clientName"],
                                    "256770000001",
                                    depositStatus,
                                  );
                                  await request.reference.delete();    
                                  // widget
                              setState(() {
                                
                              });
                      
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
                                          'Withdraw Money Status',
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        content: Text(depositStatus),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.of(context).pop(),
                                            child: Text('OK'),
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                }
                              } catch (e) {
                                Navigator.of(
                                  context,
                                ).pop(); // Close loading if error occurs
                                // Show error dialog
                                await showDialog(
                                  context: context,
                                  builder: (context) {
                                    return AlertDialog(
                                      title: Text("Error"),
                                      content: Text("Failed to send money: $e"),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.of(context).pop(),
                                          child: Text('OK'),
                                        ),
                                      ],
                                    );
                                  },
                                );
                              }
                      
                              setState(() {});
                            },
                            icon: const Icon(Icons.check, color: Colors.white),
                          ),
                          IconButton(
                            onPressed: () async {
                              // Reject action
                              await widget.snap[index].reference.delete();
                              setState(() {
                                
                              });
                            },
                            icon: const Icon(Icons.close, color: Colors.red),
                          ),
                        ],
                      );
                    }
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
