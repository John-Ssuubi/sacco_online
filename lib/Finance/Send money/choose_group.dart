import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sacco_online/Chat/GroupProfile/group_profile.dart';
import 'package:sacco_online/Finance/Send%20money/send_money_screen.dart';
import 'package:sacco_online/designs.dart';

class ChooseGroup extends StatefulWidget {
  const ChooseGroup({super.key});

  @override
  State<ChooseGroup> createState() => _ChooseGroupState();
}

class _ChooseGroupState extends State<ChooseGroup> {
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
        title: Text('Choose Group', style: TextStyle(color: Colors.white)),
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('group')
            .where('memberIds', arrayContains: user.uid)
            // .orderBy('createdAt', descending: false)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Container(
              color: moneyColor,
              child: CircularProgressIndicator(),
            );
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No groups found'));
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
                  return InkWell(
                    child: ListTile(
                      leading: Padding(
                        // padding: const EdgeInsets.all(8.0),
                        padding: const EdgeInsets.only(bottom: 0.5, top: 0.5),
                        
                        child: InkWell(
                          child: const Icon(Icons.group),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => GroupProfilePage(
                                  group_id: group.id,
                                  groupName: group['group_name'],
                                  members: List<dynamic>.from(
                                    group['members'] ?? [],
                                  ),
                                  groupDescription:
                                      group['description'] ?? '',
                                  // membersSnap: snapshot,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      title: Text(group['group_name'], style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),),
                      subtitle: Row(children: [Text('${group['moneyIn']}', style: TextStyle(color: Colors.grey),)]),
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => SendMoneyScreen(
                            groupId: group.id,
                            groupName: group['group_name'],
                            moneyIn: (group['moneyIn'] ?? 0.0).toDouble(),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            );
          }
        },
      ),
    );
  }
}
