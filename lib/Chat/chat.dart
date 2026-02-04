// ignore_for_file: library_private_types_in_public_api, use_build_context_synchronously

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sacco_online/Chat/GroupProfile/group_profile.dart';
import 'package:sacco_online/designs.dart';

// ignore: must_be_immutable
class Chat extends StatefulWidget {
  String groupId;
  String? groupName;
  List<dynamic> members;
  String? description;
  AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> membersSnap;
  final double moneyIn;
  Chat({
    required this.groupId,
    required this.groupName,
    required this.description,
    required this.members,
    required this.membersSnap,
    super.key,
    required this.moneyIn,
  });

  @override
  State<Chat> createState() => _ChatState();
}

class _ChatState extends State<Chat> {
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

  final TextEditingController _ctrl = TextEditingController();

  Future<void> sendMessage(String groupId, String text) async {
    final user = FirebaseAuth.instance.currentUser;

    final name = await FirebaseFirestore.instance
        .collection('user')
        .where('uid', isEqualTo: user?.uid)
        .limit(1)
        .get();
    String usrname = name.docs.first['first_name'];
    if (user == null) return;

    final messageData = {
      'senderId': user.uid,
      'senderName': usrname,
      'text': text,
      'sentAt': FieldValue.serverTimestamp(),
      'type': 'text',
    };

    await FirebaseFirestore.instance.collection('group').doc(groupId).update({
      'recent_message_sener': usrname,
      'recent_massage': text,
      'recent_massage_time': FieldValue.serverTimestamp(),
    });
    _ctrl.clear();

    await FirebaseFirestore.instance
        .collection('group')
        .doc(groupId)
        .collection('messages') // 👈 Subcollection
        .add(messageData); // auto-generates document ID
  }

    final formatter = NumberFormat.currency(
    locale: 'en_US', // or 'en_UG' for Uganda style
    symbol: 'UGX ', // change to your currency symbol
    decimalDigits: 0, // set to 0 if you don’t want cents
  );

  Widget _buildMessage(QueryDocumentSnapshot<Map<String, dynamic>> msg) {
    bool isUser = msg['senderId'] == FirebaseAuth.instance.currentUser?.uid;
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
                   msg['senderName'],
                  style: TextStyle(color: isUser ? Colors.white  : Colors.white),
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
              msg['text'],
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

  @override
  Widget build(BuildContext context) {
    String formatted = formatter.format(widget.moneyIn);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        leading: InkWell(child: Icon(Icons.arrow_back, color: Colors.white), onTap: () {
          Navigator.pop(context);
        },),
        title: InkWell(
          child: Text(widget.groupName ?? 'Chat', style: TextStyle(color: Colors.white),),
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
              IconButton(icon: const Icon(Icons.call, color: Colors.white), onPressed: () async {}),
              IconButton(
                icon: const Icon(Icons.more_vert, color: Colors.white),
                onPressed: () async {},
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
                    Text('Balance:', style: TextStyle(fontSize: 25, color: Colors.white )),
                    Text(
                      formatted.toString(),
                      style: TextStyle(fontSize: 25, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: StreamBuilder(
                stream: FirebaseFirestore.instance
                    .collection('group')
                    .doc(widget.groupId)
                    .collection('messages').orderBy('sentAt', descending: true)
                    .snapshots(),
                builder: (context, asyncSnapshot) {
                  if (asyncSnapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!asyncSnapshot.hasData ||
                      asyncSnapshot.data!.docs.isEmpty) {
                    return const Center(child: Text('No messages yet.'));
                  }
                  if (asyncSnapshot.hasError) {
                    return Center(child: Text('Error: ${asyncSnapshot.error}'));
                  } else {
                    final messages = asyncSnapshot.data!.docs;
                    return ListView.builder(
                      reverse: true,
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final msg = messages[index];
                        return _buildMessage(msg);
                      },
                    );
                  }
                },
              ),
            ),
            const Divider(height: 1),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              color: backgroundColor,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      decoration:  InputDecoration.collapsed(
                        hintText: 'Type a message...',
                         
                       
                      ),
                      onSubmitted: (value) => sendMessage,
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon:  Icon(
                          Icons.attach_file,
                          color: moneyColor,
                        ),
                        onPressed: () {},
                      ),
                      ValueListenableBuilder<TextEditingValue>(
                        valueListenable: _ctrl,
                        builder: (context, value, child) {
                          if (value.text.isEmpty) {
                            return IconButton(
                              icon:  Icon(Icons.mic, color: moneyColor),
                              onPressed: () {
                                // Handle mic press
                              },
                            );
                          } else {
                            return IconButton(
                              icon:  Icon(
                                Icons.arrow_forward_ios_sharp,
                                color: moneyColor,
                              ),
                              onPressed: () {
                                sendMessage(widget.groupId, _ctrl.text);
                                _ctrl.clear(); // clear after sending
                              },
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
