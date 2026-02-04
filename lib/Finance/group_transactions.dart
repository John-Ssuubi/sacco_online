// ignore_for_file: library_private_types_in_public_api, use_build_context_synchronously

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
// import 'package:http/http.dart';
import 'package:intl/intl.dart';
import 'package:sacco_online/Chat/GroupProfile/group_profile.dart';
import 'package:sacco_online/Finance/pending_withdraw.dart';
import 'package:sacco_online/designs.dart';

// ignore: must_be_immutable
class GroupTransactions extends StatefulWidget {
  String groupId;
  final String userId;
  String? groupName;
  List<dynamic> members;
  String? description;
  AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> membersSnap;
  final bool isAdmin;
  final double moneyIn;
  GroupTransactions({
    required this.groupId,
    required this.groupName,
    required this.description,
    required this.members,
    required this.membersSnap,
    required this.isAdmin,
    super.key,
    required this.moneyIn, required this.userId,
  });

  @override
  State<GroupTransactions> createState() => _GroupTransactionsState();
}

class _GroupTransactionsState extends State<GroupTransactions> {
  // final List<Map<String, dynamic>> _messages = [
  //   ({"text": 'Hi', "user_name": 'you', "time_sent": '13:28', "isUser": true}),
  //   ({
  //     "text": 'Hwz u',
  //     "user_name": 'you',
  //     "time_sent": '13:28',
  //     "isUser": true,
  //   }),
  //   ({
  //     "text": 'gud evening',
  //     "user_name": 'you',
  //     "time_sent": '13:28',
  //     "isUser": true,
  //   }),
  //   ({
  //     "text": 'text',
  //     "user_name": 'Ssenabulya',
  //     "time_sent": '13:18',
  //     "isUser": false,
  //   }),
  // ];

  Widget _buildMessage(QueryDocumentSnapshot<Map<String, dynamic>> msg) {
    bool isUser = msg['clientId'] == FirebaseAuth.instance.currentUser?.uid;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        children: [
          isUser
              ? Text(
                  'you',
                  style: TextStyle(color: isUser ? Colors.white : Colors.white),
                )
              : Text(
                  msg['clientId'],
                  style: TextStyle(color: isUser ? Colors.white : Colors.white),
                ),
          Container(
            margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
            padding: const EdgeInsets.all(12),
            constraints: const BoxConstraints(maxWidth: 250),
            decoration: BoxDecoration(
              color: isUser ? Colors.indigo[300] : const Color.fromARGB(255, 82, 82, 82),
            
               borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              '${msg['amount']} ${msg['status']}',
              style: TextStyle(color: isUser ? Colors.white : Colors.white),
            ),
          ),
          Text(
            msg['sentAt']?.toDate().toLocal().toString().substring(11, 16) ??
                '',
            style: TextStyle(color: isUser ? Colors.white : Colors.white),
          ),
        ],
      ),
    );
  }

  final formatter = NumberFormat.currency(
    locale: 'en_US', // or 'en_UG' for Uganda style
    symbol: 'UGX ', // change to your currency symbol
    decimalDigits: 0, // set to 0 if you don’t want cents
  );

  int notificationCount = 2;
  @override
  Widget build(BuildContext context) {
    // final currentUid = FirebaseAuth.instance.currentUser!.uid
    //                 .trim();
    String formatted = formatter.format(widget.moneyIn);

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
        title: InkWell(
          child: Text(
            widget.groupName ?? 'GroupTransactions',
            style: TextStyle(color: Colors.white),
          ),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => GroupProfilePage(
                  groupName: widget.groupName.toString(),
                  groupDescription: widget.description ?? '',
                  members: widget.members,
                  group_id: widget.groupId,
                  // membersSnap: widget.membersSnap ,
                ),
              ),
            );
          },
        ),
        actions: [
          Row(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: StreamBuilder(
                  stream: FirebaseFirestore.instance
                      .collection('group')
                      .doc(widget.groupId)
                      .collection('withdrawRequests')
                      .snapshots(),

                  builder: (context, snapshot) {
                    final requests = snapshot.data!.docs;

                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: const CircularProgressIndicator());
                    } else if (snapshot.hasError) {
                      return Text('Error: ${snapshot.error}');
                    } else if (!snapshot.hasData || requests.isEmpty) {
                      return const Icon(Icons.notifications, color: Colors.white);
                    }

                    return InkWell(
                      child: Stack(
                        clipBehavior: Clip.none, // allows badge to overflow
                        children: [
                          Icon(
                            Icons.notifications,
                            size: 30,
                            color: Colors.white,
                          ),
                          if (requests.isNotEmpty)
                            Positioned(
                              right: -2,
                              top: -2,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                                constraints: const BoxConstraints(
                                  minWidth: 18,
                                  minHeight: 18,
                                ),
                                child: Center(
                                  child: Text(
                                    notificationCount > 99
                                        ? '99+'
                                        : '${requests.length}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      onTap: () {
                        
                    
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PendingWithdraw(
                              snap: requests,
                              groupId: widget.groupId,
                              moneyIn: widget.moneyIn,
                              isAdmin: widget.isAdmin,

                              // groupName: widget.groupName ?? 'Group',
                              // members: widget.members,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
      body: SizedBox(
        width: double.infinity,
        // color: Colors.amber,
        child: Column(
          children: [
            SizedBox(
              height: 100,
              child: Center(
                child: Column(
                  children: [
                    Text(
                      'Balance:',
                      style: TextStyle(fontSize: 25, color: Colors.white),
                    ),
                    Text(
                      formatted.toString(),
                      style: TextStyle(fontSize: 25, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('group')
                    .doc(widget.groupId)
                    .collection('moneyIn').where('clientId', arrayContains: widget.userId)
                    .orderBy('sentAt', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {

                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: const CircularProgressIndicator());
                    } else if (snapshot.hasError) {
                      return Text('Error: ${snapshot.error}');
                    } else if (!snapshot.hasData) {
                      return const Text('No transactions found');
                    }
                  final moneyInDocs = snapshot.data!.docs;

                  return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: FirebaseFirestore.instance
                        .collection('group')
                        .doc(widget.groupId)
                        .collection('moneyOut')
                        .orderBy('sentAt', descending: true)
                        .snapshots(),
                    builder: (context, snapshotMoneyOut) {
                      if (!snapshotMoneyOut.hasData) {
                        return const CircularProgressIndicator();
                      }

                      final moneyOutDocs = snapshotMoneyOut.data!.docs;

                      // Merge the two lists
                      final allTransactions = [...moneyInDocs, ...moneyOutDocs];

                      // Sort by timestamp
                      allTransactions.sort((a, b) {
                        final timeA = (a['sentAt'] as Timestamp).toDate();
                        final timeB = (b['sentAt'] as Timestamp).toDate();
                        return timeB.compareTo(timeA); // descending
                      });

                      return ListView.builder(
                        reverse: true,
                        itemCount: allTransactions.length,
                        itemBuilder: (context, index) {
                          final msg = allTransactions[index];
                          return _buildMessage(msg);
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
