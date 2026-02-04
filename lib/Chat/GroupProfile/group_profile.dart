// ignore_for_file: non_constant_identifier_names

import 'package:flutter/material.dart';
import 'package:sacco_online/Chat/AddUser/add_user.dart';
import 'package:sacco_online/designs.dart';

class GroupProfilePage extends StatefulWidget {
  final String groupName;
  final String groupDescription;
  final List<dynamic> members; // [{ "name": "John", "avatar": "url" }]
  final String group_id; 
  const GroupProfilePage({
    super.key,
    required this.groupName,
    required this.groupDescription,
    required this.members, required this.group_id,
  });

  @override
  State<GroupProfilePage> createState() => _GroupProfilePageState();
}

class _GroupProfilePageState extends State<GroupProfilePage> {
  @override
  Widget build(BuildContext context) {
    
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
       appBar: AppBar(
        backgroundColor: backgroundColor,
         leading: InkWell(
          child: Icon(Icons.arrow_back, color: Colors.white),
          onTap: () {
            Navigator.pop(context);
          },
        ),
        title: Text("Group Info", style: whitetxtstyle,),
        // backgroundColor: backgroundColor,
        elevation: 0,
      ),
      body: Builder(
        builder: (context) {
          // if () {}
          return Container(
            color: backgroundColor,
            child: SingleChildScrollView(
              
              child: Column(
                children: [
                  // Group Avatar & Name
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                    color: backgroundColor,
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 45,
                          backgroundColor: Colors.black,
                          child: const Icon(Icons.group, size: 50, color: Colors.blueAccent),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          widget.groupName,
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          widget.groupDescription,
                          style: const TextStyle(fontSize: 14, color: Colors.white),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: () {},
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white, ),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          ),
                          icon: const Icon(Icons.edit, size: 18),
                          label: const Text("Edit", style: TextStyle(color: Colors.white),),
                        ),
                      ],
                    ),
                  ),
            
                  const SizedBox(height: 16),
            
                  // Options (Mute, Add Members, etc.)
                
                
                  Card(
                    color: backgroundColor,
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.notifications, color: Colors.white,),
                          title: Text("Mute Notifications", style: whitetxtstyle,),
                          trailing: Switch(value: true, onChanged: (val) {}),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.person_add,
                          color: Colors.white,
                          ),
                          title: Text("Add Members", style: whitetxtstyle,),
                          onTap: () {
                            Navigator.push(context, MaterialPageRoute(builder: (context) =>  UserSelectionPage(groupId: widget.group_id,)));
                          },
                        ),
                      ],
                    ),
                  ),
            
                  const SizedBox(height: 16),
            
                  // Members List
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Text("Members (${widget.members.length})", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    color: backgroundColor,
                    child: ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: widget.members.length,
                      itemBuilder: (context, index)  {
                        final member = widget.members[index]['name'] ?? 'No Name';
                        final memberSecondName = widget.members[index]['second_name'] ?? '';
                        final role = widget.members[index]['role'] ?? 'member';
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.blueAccent,
                            child: Text(member[0]),
                          ),
                          title: Text('$member $memberSecondName', style: whitetxtstyle,),
                          subtitle:  Text(role, style: whitetxtstyle),
                          trailing: IconButton(
                            icon: const Icon(Icons.more_vert, color: Colors.white,),
                            onPressed: () {},
                          ),
                        );
                        // nWn6IFYCcnhqZFt1RG7ceCTbWKk2
                      },
                    ),
                  ),
            
                  const SizedBox(height: 24),
            
                  // Danger Zone
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        minimumSize: const Size.fromHeight(45),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.exit_to_app, color: Colors.white,),
                      label: const Text("Leave Group", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),),
                      onPressed: () {},
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        }
      ),
    );
  }
}
