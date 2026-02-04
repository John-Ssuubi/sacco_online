import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sacco_online/Chat/AddUser/add_user.dart';
import 'package:sacco_online/designs.dart';

class CreateGroup extends StatefulWidget {
  final String uid;
  const CreateGroup({required this.uid, super.key});

  @override
  State<CreateGroup> createState() => _CreateGroupState();
}

class _CreateGroupState extends State<CreateGroup> {
  final _groupNameController = TextEditingController();
  final _groupDescriptionController = TextEditingController();
  final _minSavingsController = TextEditingController();
  final _loanMultiplierController = TextEditingController();
  final _loanInterestController = TextEditingController();

  bool isLoading = false;
  String error = '';
  String img = '';
  final picker = ImagePicker();
  List<File> selectedImages = [];
  List<GroupMember> selectedmembersId = [];
  List<String> membersId = [];

  Future<void> createGroupFunction() async {
    final groupName = _groupNameController.text.trim();
    final groupDescription = _groupDescriptionController.text.trim();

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

      final nameSnapshot = await FirebaseFirestore.instance
          .collection('user')
          .where('uid', isEqualTo: user.uid)
          .limit(1)
          .get();

      String firstName = nameSnapshot.docs.first['first_name'] ?? '';
      String secondName = nameSnapshot.docs.first['second_name'] ?? '';
      String dateAdded = FieldValue.serverTimestamp().toString();

      selectedmembersId.add(
        GroupMember(firstName, secondName, user.uid, 'Admin', dateAdded),
      );

      membersId.add(user.uid);

      await groupRef.set({
        'group_name': groupName,
        'admin': user.uid,
        'createdBy': user.uid,
        'members': selectedmembersId.map((m) => m.toMap()).toList(),
        'memberIds': membersId,
        'adminIdList': [user.uid],
        'recent_message_sener': '',
        'recent_message_time': '',
        'recent_message': '',
        'recent_massage_time': FieldValue.serverTimestamp(),
        'rules': {'autoApproveWithdraws': false, 'maxWithdrawAmount': 50000},
        'description': groupDescription.isNotEmpty ? groupDescription : groupName,
        'icon': img.isNotEmpty ? img : '',
        'createdAt': FieldValue.serverTimestamp(),
        'moneyIn': 0.0,
        'minSavingsToGetLoan': double.tryParse(_minSavingsController.text) ?? 0.0,
        'loanInterest': double.tryParse(_loanInterestController.text) ?? 0.0,
        'loanMultiplier': double.tryParse(_loanMultiplierController.text) ?? 1.0,
      });

      // ignore: use_build_context_synchronously
      Navigator.pop(context
      );
    } catch (e) {
      setState(() => error = e.toString());
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Create a Group', style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            icon: const Icon(Icons.check, color: Colors.white),
            onPressed: isLoading ? null : createGroupFunction,
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // Group Info Card
                  Card(
                    color: Colors.white10,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Group Information', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 10),
                          _buildTextField(_groupNameController, 'Group Name'),
                          _buildTextField(_groupDescriptionController, 'Group Description', maxLines: 7),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Loan Settings
                  Card(
                    color: Colors.white10,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Loan Settings', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 10),
                          _buildTextField(_minSavingsController, 'Minimum Savings to get Loan', keyboard: TextInputType.number),
                          _buildTextField(_loanMultiplierController, 'Loan Multiple (e.g. 3)', keyboard: TextInputType.number),
                          _buildTextField(_loanInterestController, 'Loan Interest (e.g. 5%)', keyboard: TextInputType.number),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Members
                  Card(
                    color: Colors.white10,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Select Members', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 10),
                          SizedBox(
                            height: 250,
                            child: StreamBuilder<QuerySnapshot>(
                              stream: FirebaseFirestore.instance.collection('user').snapshots(),
                              builder: (context, snapshot) {
                                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                                final users = snapshot.data!.docs.where((doc) => doc.id != currentUserId);

                                return ListView(
                                  children: users.map((userDoc) {
                                    final userId = userDoc['uid'];
                                    final name = userDoc['first_name'] ?? 'No name';
                                    final secondName = userDoc['second_name'] ?? '';
                                    final dateAdded = DateTime.now().toString();
                                    final groupMember = GroupMember(name, secondName, userId, 'Member', dateAdded);
                                    final isSelected = selectedmembersId.any((m) => m.id == userId);

                                    return ListTile(
                                      title: Text("$name $secondName", style: whitetxtstyle),
                                      trailing: Icon(
                                        isSelected ? Icons.check_box : Icons.check_box_outline_blank,
                                        color: isSelected ? Colors.green : Colors.white54,
                                      ),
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
                                    );
                                  }).toList(),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (error.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(error, style: const TextStyle(color: Colors.red)),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label,
      {TextInputType keyboard = TextInputType.text, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboard,
        style: whitetxtstyle,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: whitetxtstyle,
          filled: true,
          fillColor: Colors.white12,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.white24),
          ),
        ),
      ),
    );
  }
}
