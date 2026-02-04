// ignore_for_file: library_private_types_in_public_api, use_build_context_synchronously, non_constant_identifier_names

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sacco_online/designs.dart';

class UserSelectionPage extends StatefulWidget {
  final String groupId;

  const UserSelectionPage({super.key, required this.groupId});

  @override
  _UserSelectionPageState createState() => _UserSelectionPageState();
}

class _UserSelectionPageState extends State<UserSelectionPage> {
  List<GroupMember> selectedmembersId = [];
  List<String> membersId = [];


  @override
  Widget build(BuildContext context) {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;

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
        title: Text('Select Users', style: whitetxtstyle,),
        actions: [
          IconButton(
            icon: const Icon(Icons.done, color: Colors.white,),
            onPressed: addSelectedUsersToGroup,
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('user').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final users = snapshot.data!.docs.where((doc) => doc.id != currentUserId);

          return ListView(
            children: users.map((userDoc) {
              final userId = userDoc['uid'];
              final name = userDoc['first_name'] ?? 'No name';
              final nameSecond = userDoc['second_name'] ?? 'No name';
              final date_added = FieldValue.serverTimestamp().toString();

              final role = 'member';

              final groupMember = GroupMember(name, nameSecond, userId, role, date_added);
              final isSelected = selectedmembersId.contains(groupMember);

              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: Container(
                  color: moneyColor ,
                  child: ListTile(
                    
                    title: Text('$name $nameSecond'),
                    trailing: isSelected
                        ? const Icon(Icons.check_box, color: Colors.green)
                        : const Icon(Icons.check_box_outline_blank),
                    onTap: () {
                      setState(() {
                        if (isSelected) {
                          selectedmembersId.removeWhere((m) => m.id == userId);
                          membersId.remove(userId);
                        } else {
                          selectedmembersId.add(groupMember);
                          membersId.add(userId);
                        }
                      });
                    },
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }

  Future<void> addSelectedUsersToGroup() async {
    final groupRef = FirebaseFirestore.instance.collection('group').doc(widget.groupId);

    final membersToAdd = selectedmembersId.map((m) => m.toMap()).toList();

    await groupRef.update({
      // 'recent_message_sender': FirebaseAuth.instance.currentUser!.uid,
      'memberIds': FieldValue.arrayUnion(membersId),
      'members': FieldValue.arrayUnion(membersToAdd),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Users added to group')),
    );

    Navigator.pop(context);
  }
}

class GroupMember {
  final String name;
  final String second_name;
  final String id;
  final String role;
  final String date_added 
  ;

  GroupMember(this.name, this.second_name, this.id, this.role, this.date_added);

  Map<String, dynamic> toMap() {
    return {
      'userId': id,
      'name': name,
      'second_name': second_name,
      'role': role, // Default role
    };
  }

  @override
  bool operator ==(Object other) => other is GroupMember && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
