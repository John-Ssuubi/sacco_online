// ignore_for_file: use_build_context_synchronously

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sacco_online/Chat/GroupProfile/group_profile.dart';
import 'package:sacco_online/Finance/WithdrawMoney/withdraw_money_screen.dart';
import 'package:sacco_online/designs.dart';

class ChooseGroupWithdraw extends StatefulWidget {
  const ChooseGroupWithdraw({super.key});

  @override
  State<ChooseGroupWithdraw> createState() => _ChooseGroupWithdrawState();
}

class _ChooseGroupWithdrawState extends State<ChooseGroupWithdraw> {
  final User? user = FirebaseAuth.instance.currentUser;

  @override
  Widget build(BuildContext context) {
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('You must be logged in.')),
      );
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        leading: InkWell(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        title: const Text('Choose Group', style: TextStyle(color: Colors.white)),
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('group')
            .where('memberIds', arrayContains: user!.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No groups found'));
          }

          final groups = snapshot.data!.docs;

          return ListView.builder(
            itemCount: groups.length,
            itemBuilder: (context, index) {
              final group = groups[index];
              final groupName = group['group_name'];
              final moneyIn = (group['moneyIn'] ?? 0).toDouble();

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2.0),
                child: Card(
                  color: Colors.grey[900],
                  child: ListTile(
                    leading: InkWell(
                      child: const Icon(Icons.group, color: Colors.white),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => GroupProfilePage(
                              group_id: group.id,
                              groupName: groupName,
                              members:
                                  List<dynamic>.from(group['members'] ?? []),
                              groupDescription:
                                  group['description'] ?? 'No description',
                            ),
                          ),
                        );
                      },
                    ),
                    title: Text(
                      groupName,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    subtitle: Text(
                      'Total Savings: UGX ${moneyIn.toStringAsFixed(0)}',
                      style: const TextStyle(color: Colors.grey),
                    ),
                    onTap: () async {
                      try {
                        // Fetch user info
                        final userSnapshot = await FirebaseFirestore.instance
                            .collection('user')
                            .where('uid', isEqualTo: user!.uid)
                            .limit(1)
                            .get();

                        if (userSnapshot.docs.isEmpty) {
                          throw Exception("User data not found.");
                        }

                        final usrName = userSnapshot.docs.first['first_name'];

                        // Check if admin
                        final List<dynamic> adminList =
                            group['adminIdList'] ?? [];
                        final bool isAdmin = adminList.contains(user!.uid);

                        // Fetch group document
                        final groupDoc = await FirebaseFirestore.instance
                            .collection('group')
                            .doc(group.id)
                            .get();

                        if (!groupDoc.exists) return;

                        final data =
                            groupDoc.data() ?? {};

                        final memberBalances =
                            (data['memberBalances'] ?? {}) as Map<String, dynamic>;
                        final userBalance =
                            (memberBalances[user!.uid] ?? 0).toDouble();
                        final minSavingsToGetLoan =
                            (data['minSavingsToGetLoan'] ?? 0).toDouble();

                        final loanMultiple = (data['loanMultiplier'] ?? 0).toDouble();

                        // final loanInterest = (data['loanInterest'] ?? 0).toDouble();
                        
                        final loanLimit = userBalance * loanMultiple;


                        if (kDebugMode) {
                          print("User Balance: $userBalance");
                          print("Min Savings Required: $minSavingsToGetLoan");
                          print("Loan Limit: $loanLimit");
                        }

                        // 🔒 Check eligibility
                        if (userBalance < minSavingsToGetLoan) {
                          showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text("Withdraw Not Allowed"),
                              content: Text(
                                "Your balance is UGX ${userBalance.toStringAsFixed(0)}.\n"
                                "You need at least UGX ${minSavingsToGetLoan.toStringAsFixed(0)} to withdraw.",
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text("OK"),
                                ),
                              ],
                            ),
                          );
                        } else {
                          // ✅ Eligible — show loan limit info first
                          // showDialog(
                          //   context: context,
                          //   builder: (_) => AlertDialog(
                          //     title: const Text("Loan Eligibility"),
                          //     content: Text(
                          //       "Your savings: UGX ${userBalance.toStringAsFixed(0)}\n"
                          //       "You can borrow up to: UGX ${loanLimit.toStringAsFixed(0)} "
                          //       "($loanMultiple your savings)."
                          //       "At an interest rate of $loanInterest%.\n\n"
                          //       ,
                          //     ),
                          //     actions: [
                          //       TextButton(
                          //         child: const Text("Cancel"),
                          //         onPressed: () => Navigator.pop(context),
                          //       ),
                          //       TextButton(
                          //         child: const Text("Proceed"),
                          //         onPressed: () {
                                    Navigator.pop(context);
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => LoanRequestScreen(
                                          groupId: group.id,
                                          groupName: groupName,
                                          moneyIn: moneyIn,
                                          clientName: usrName,
                                          members: List<dynamic>.from(
                                            group['members'] ?? [],
                                          ),
                                          isAdmin: isAdmin,
                                          // You can pass the loanLimit too
                                        ),
                                      ),
                                    // );
                              //     },
                              //   ),
                              // ],
                            // ),
                          );
                        }
                      } catch (e) {
                        if (kDebugMode) print("Error: $e");
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error: $e')),
                        );
                      }
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
