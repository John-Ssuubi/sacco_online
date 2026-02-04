import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sacco_online/Chat/GroupProfile/group_profile.dart';
import 'package:sacco_online/Chat/chat.dart';
import 'package:sacco_online/Chat/CreateGroup/create_group.dart';
import 'package:sacco_online/Home/OnBoarding/on_boarding.dart';
import 'package:sacco_online/designs.dart';

class ChatHome extends StatefulWidget {
  const ChatHome({super.key});

  @override
  State<ChatHome> createState() => _ChatHomeState();
}

class _ChatHomeState extends State<ChatHome> {
      final groupRef = FirebaseFirestore.instance.collection('group').doc();

  final _groupNameController = TextEditingController();
  bool isLoading = false;
  String error = '';
  String img = '';
  final picker = ImagePicker();
  List<File> selectedImages = [];

  Future<void> createGroup() async {
    final groupName = _groupNameController.text.trim();
    final user = FirebaseAuth.instance.currentUser;

    if (groupName.isEmpty || user == null) {
      setState(() => error = "Group name cannot be empty");
      return;
    }

    setState(() {
      isLoading = true;
      error = '';
    });

    try {
      final groupRef = FirebaseFirestore.instance.collection('group').doc();

      await groupRef.set({
        'group_name': groupName,
        'admin': user.uid,
        'createdBy': user.uid,
        'members': [{
          'userId': user.uid,
          'name': user.uid,
        }],
        'memberIds': [user.uid],
        'recent_massage': 'Hi Everyone, welcome to $groupName',
        'recent_massage_time': FieldValue.serverTimestamp(),
        'rules': {'autoApproveWithdraws': false, 'maxWithdrawAmount': 50000},
        'description': 'This is a group for $groupName',
        'icon': img.isNotEmpty ? img : '',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      setState(() => error = e.toString());
    } finally {
      setState(() => isLoading = false);
    }
  }

  // void _showMyDialog(BuildContext context) {
  //   showDialog(
  //     context: context,
  //     builder: (BuildContext context) {
  //       return AlertDialog(
  //         title: Text('Confirmation'),
  //         content: Column(
  //           children: [
  //             TextField(
  //               controller: _groupNameController,
  //               decoration: const InputDecoration(labelText: 'Group Name'),
  //             ),
  //           ],
  //         ),
  //         actions: [
  //           TextButton(
  //             child: Text('Cancel'),
  //             onPressed: () => Navigator.of(context).pop(),
  //           ),
  //           isLoading
  //               ? const CircularProgressIndicator()
  //               : ElevatedButton(
  //                   onPressed: createGroup,
  //                   child: const Text('Create Group'),
  //                 ),
  //           if (error.isNotEmpty)
  //             Padding(
  //               padding: const EdgeInsets.only(top: 12),
  //               child: Text(error, style: const TextStyle(color: Colors.red)),
  //             ),
  //         ],
  //       );
  //     },
  //   );
  // }

  @override
  Widget build(BuildContext context) {

    final user = FirebaseAuth.instance.currentUser;
    if (kDebugMode) {
      print(user?.uid);
    }

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('You must be logged in.')),
      );
    }

    // final groupsQuery = FirebaseFirestore.instance
    //     .collection('groups')
    //     .where('members', arrayContains: user.uid)
    //     .orderBy('createdAt', descending: true);

    return Scaffold(
      appBar:  AppBar(
        backgroundColor: backgroundColor,
          title: Text('Sacco Online', style: TextStyle(color: Colors.white),),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
              },
            ),
          ],
        ),
      backgroundColor: backgroundColor,
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('group')
            .where('memberIds', arrayContains: user.uid)
            
            // .orderBy('createdAt', descending: false)
            .snapshots(),
        builder: (context, snapshot) {
          if (kDebugMode) {
            print(user.uid);
          }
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
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: ListView.builder(
                  itemCount: groups.length,
                  itemBuilder: (context, index) {
                    final group = groups[index];
                    return Padding(
                      padding: const EdgeInsets.only(top: 0.5, bottom: 0.5),
                      child: InkWell(
                        child: ListTile(
                          
                          leading: InkWell(child: const Icon(Icons.group, color: Colors.grey,), onTap: () {
                             Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => GroupProfilePage(
                                         group_id: group.id,
                                groupName: group['group_name'],
                                members: List<dynamic>.from(group['members'] ?? []),
                                groupDescription: group['description'] ?? '',
                                // membersSnap: snapshot,
                                        ),
                                      ),
                                    );
                          },),
                          title: Text(group['group_name'], style: TextStyle(color: Colors.white),),
                          subtitle: Row(
                            children: [
                              if (group['recent_message_sener'] == '')
                               Container() else const Icon(Icons.check, size: 15, color: Colors.grey,),
                              Text('${group['recent_message_sener'] ?? ''}: ${group['recent_massage'] ?? 'No messages yet'}', style: TextStyle(color: Colors.grey),),
                            ],
                          ),
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => Chat(
                                groupId: group.id,
                                groupName: group['group_name'],
                                members: List<dynamic>.from(group['members'] ?? []),
                                description: group['description'] ?? '',
                                membersSnap: snapshot,
                                moneyIn: (group['moneyIn'] ?? 0.0).toDouble(),
                              
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            );
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: moneyColor,
        onPressed: () {
          // _showMyDialog(context);
    final user = FirebaseAuth.instance.currentUser;


          Navigator.push(context, MaterialPageRoute(builder: (context) => CreateGroup(uid:  user!.uid)));
        },
        tooltip: 'Add Group',
        child: const Icon(Icons.add),
      ),
    );
  }
}
