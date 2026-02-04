// ignore_for_file: use_build_context_synchronously, deprecated_member_use

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sacco_online/designs.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

// 🎨 Imports from your project (assumed to be correct)
import 'package:sacco_online/Finance/momo.dart';

// 🎨 --- Or, use a self-contained color theme ---
// If 'designs.dart' isn't working, uncomment these colors
// const Color kPrimaryColor = Color(0xFF1E88E5); // Vibrant Blue
// const Color kPrimaryLight = Color(0xFF64B5F6); // Lighter Blue
// const Color kDarkBackgroundColor = Color(0xFF121212);
// const Color kCardColor = Color(0xFF1E1E1E);
// const Color kSuccessColor = Color(0xFF4CAF50);
// const Color kTextColor = Colors.white;
// const Color backgroundColor = kDarkBackgroundColor; // Use this if 'designs.dart' is removed

class LoanRequestScreen extends StatefulWidget {
  final String groupId;
  final String groupName;
  final double moneyIn;
  final String clientName;
  final List<dynamic> members;
  final bool isAdmin;

  const LoanRequestScreen({
    super.key,
    required this.groupId,
    required this.groupName,
    required this.moneyIn,
    required this.clientName,
    required this.members,
    required this.isAdmin,
  });

  @override
  State<LoanRequestScreen> createState() => _LoanRequestScreenState();
}

class _LoanRequestScreenState extends State<LoanRequestScreen> {
  // --- Original Controllers ---
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();

  // --- UI State Variables ---
  final _formKey = GlobalKey<FormState>();
  double? _userSavings;
  double? _loanLimit;
  double? _loanMultiple;
  bool _loading = true;
  bool _isSubmitting = false;
  double? _interestRate;
  double _amountToPayBack = 0.0;
  DateTime _selectedDate =DateTime.now();
  // --------------------------------------------------
  // 🔹 Fetch user’s savings (Original Logic)
  // --------------------------------------------------
  Future<void> _fetchSavingsAndLimit() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() => _loading = false);
      return;
    }

    try {
      final groupDoc = await FirebaseFirestore.instance
          .collection('group')
          .doc(widget.groupId)
          .get();

      final data = groupDoc.data() ?? {};
      final memberBalances =
          (data['memberBalances'] ?? {}) as Map<String, dynamic>;
      final userBalance = (memberBalances[user.uid] ?? 0).toDouble();

      final loanMultiple = (data['loanMultiplier'] ?? 0.0)
          .toDouble(); // Default to 3x if not set
      final maxLoan = userBalance * loanMultiple;
      final loanInterest = (data['loanInterest'] ?? 0.0).toDouble();

      setState(() {
        _userSavings = userBalance.toDouble();
        _loanLimit = maxLoan;
        _loanMultiple = loanMultiple;
        _interestRate = loanInterest;
        _amountToPayBack =
            double.parse(_amountController.text) +
            (double.parse(_amountController.text) * (loanInterest / 100));
        _loading = false;
      });
    } 
   
    catch (e) {

      setState(() => _loading = false);
      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(
      //     content: Text('Error fetching savings data: $e'),
      //     backgroundColor: Colors.red,
      //   ),
      // );
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchSavingsAndLimit();
  }

  // --------------------------------------------------
  // 🔹 Member Requests Loan (Original Logic)
  // --------------------------------------------------
  Future<void> requestLoan(double amount) async {
    final docRef = FirebaseFirestore.instance
        .collection('group')
        .doc(widget.groupId);

    final loanRequest = {
      'isApproved': false,
      'clientName': widget.clientName,
      'amount': amount,
      'reason': _reasonController.text.trim(),
      'requestedAt': FieldValue.serverTimestamp(),
      'status': 'Pending',
    };

    await docRef.collection('loanRequests').add(loanRequest);

    final messageData = {
      'senderId': 'sacco_online',
      'senderName': 'Sacco Online',
      'text': "${widget.clientName} has requested a loan of UGX $amount.",
      'sentAt': FieldValue.serverTimestamp(),
      'type': 'text',
    };

    await docRef.update({
      'recent_message_sener': 'Sacco Online',
      'recent_message':
          "${widget.clientName} has requested a loan of UGX $amount.",
      'recent_message_time': FieldValue.serverTimestamp(),
    });

    await docRef.collection('messages').add(messageData);
  }

  // --------------------------------------------------
  // 🔹 Admin Disburses Loan (Original Logic)
  // --------------------------------------------------
  Future<void> disburseLoan(double amount, String phone, String status) async {
    final user = FirebaseAuth.instance.currentUser!;
    final docRef = FirebaseFirestore.instance
        .collection('group')
        .doc(widget.groupId);

    final messageData = {
      'senderId': 'sacco_online',
      'senderName': 'Sacco Online',
      'text': "${widget.clientName} has been given a loan of UGX $amount.",
      'sentAt': FieldValue.serverTimestamp(),
      'type': 'text',
    };

    final loanRecord = {
      'status': status,
      'phone': phone,
      'amount': amount,
      'disbursedAt': FieldValue.serverTimestamp(),
      'clientId': user.uid,
      'clientName': widget.clientName,
    };

    await docRef.update({
      'recent_message_sener': 'Sacco Online',
      'recent_message':
          "${widget.clientName} has been given a loan of UGX $amount.",
      'recent_message_time': FieldValue.serverTimestamp(),
    });

    await docRef.collection('messages').add(messageData);
    await docRef.collection('loans').add(loanRecord);

    await docRef.collection('members').doc(user.uid).set({
      'loanBalance': FieldValue.increment(amount),
    }, SetOptions(merge: true));
  }

  // --------------------------------------------------
  // 🔹 Dialog Helpers (For new UI)
  // --------------------------------------------------
  void _showErrorDialog(String title, String content) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showSuccessDialog(String title, String content) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close success dialog
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // 🔹 Submit Form (New logic to call original functions)
  // --------------------------------------------------
  Future<void> _submitForm() async {
    // Validate form fields
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      _showErrorDialog('Invalid Amount', 'Please enter a valid loan amount.');
      return;
    }

    // 🔒 Check loan limit
    if (amount > (_loanLimit ?? 0)) {
      _showErrorDialog(
        'Limit Exceeded',
        'You can only request up to UGX ${_loanLimit?.toStringAsFixed(0)} '
            '(${_loanMultiple}x your savings).',
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      if (!widget.isAdmin) {
        try {
          // ✅ Member requests a loan
          await requestLoan(amount);
          _showSuccessDialog(
            'Loan Request Sent',
            'Your loan request has been sent and is pending approval.',
          );
        } catch (e) {
          _showErrorDialog('An Error Occurred', e.toString());
        }
      } else {
        // ✅ Admin disburses loan
        final momoService = MoMoService(); // From your import
        final disburseStatus = await momoService.disburseToMember(
          phoneNumber: _phoneController.text.trim(),
          amount: amount,
          currency: 'UGX',
          payeeNote: _reasonController.text.trim().isEmpty
              ? 'Loan disbursement'
              : _reasonController.text.trim(),
        );

        await disburseLoan(
          amount,
          _phoneController.text.trim(),
          disburseStatus,
        );

        _showSuccessDialog('Loan Disbursement Status', disburseStatus);
      }

      // Reset fields on success
      _amountController.clear();
      _phoneController.clear();
      _reasonController.clear();
    } catch (e) {
      _showErrorDialog('An Error Occurred', e.toString());
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  // --------------------------------------------------
  // 🎨 UI BUILDER WIDGETS (New for beautiful UI)
  // --------------------------------------------------

  Widget _buildInfoCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      // Using Colors.grey[850] and Colors.greenAccent for compatibility
      // with your original color scheme.
      color: Colors.grey[850], // Similar to kCardColor
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    color: color,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoanTextField({
    required TextEditingController controller,
    required String labelText,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        style: const TextStyle(color: Colors.white),
        keyboardType: keyboardType,
        validator: validator,
        decoration: InputDecoration(
          labelText: labelText,
          labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
          prefixIcon: Icon(icon, color: Colors.blueAccent, size: 20),
          filled: true,
          fillColor: Colors.grey[850], // Similar to kCardColor
          // Use OutlineInputBorder to match your original style
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[800]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.blueAccent, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.red, width: 1),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.red, width: 2),
          ),
        ),
        onChanged: (value) {
          if (controller == _amountController) {
            final parsedAmount = double.tryParse(value);
            if (parsedAmount != null && _interestRate != null) {
              setState(() {
                _amountToPayBack =
                    parsedAmount + (parsedAmount * (_interestRate! / 100));
              });
            } else {
              setState(() {
                _amountToPayBack = 0.0;
              });
            }
          }
        },
      ),
    );
  }

  // --------------------------------------------------
  // ✨ MAIN BUILD METHOD (Refactored)
  // --------------------------------------------------
  @override
  Widget build(BuildContext context) {
    const Color kPrimaryColor = Colors.blueAccent;
    const Color kSuccessColor = Colors.greenAccent;

    return Scaffold(
      backgroundColor: backgroundColor, // From your designs.dart
      appBar: AppBar(
        backgroundColor: backgroundColor, // From your designs.dart
        elevation: 0,
        leading: InkWell(
          child: const Icon(Icons.arrow_back, color: Colors.white),
          onTap: () => Navigator.pop(context),
        ),
        title: Text(
          widget.isAdmin ? 'Disburse Loan' : 'Request Loan',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: _loading
            ? const Center(
                child: CircularProgressIndicator(color: kPrimaryColor),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 📊 Financial Info Cards
                      _buildInfoCard(
                        title: 'Your Total Savings',
                        value: 'UGX ${_userSavings?.toStringAsFixed(0) ?? '0'}',
                        icon: Icons.account_balance_wallet_rounded,
                        color: kPrimaryColor,
                      ),
                      const SizedBox(height: 12),
                      _buildInfoCard(
                        title: 'Maximum Loan Limit (${_loanMultiple ?? 0}X)',
                        value: 'UGX ${_loanLimit?.toStringAsFixed(0) ?? '0'}',
                        icon: Icons.shield,
                        color: kSuccessColor, // Your original success color
                      ),
                      const SizedBox(height: 12),
                      _buildInfoCard(
                        title:
                            'Amount to Pay at an Interest Rate of (${_interestRate ?? 0}X)',
                        value: 'UGX ${_amountToPayBack.toStringAsFixed(0)}',
                        icon: Icons.money_rounded,
                        color: kSuccessColor, // Your original success color
                      ),

                      const SizedBox(height: 30),

                      // --- Input Fields ---
                      _buildLoanTextField(
                        controller: _amountController,
                        labelText: 'Loan Amount (UGX)',
                        icon: Icons.monetization_on_rounded,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter an amount';
                          }
                          if (double.tryParse(value) == null) {
                            return 'Please enter a valid number';
                          }
                          return null;
                        },
                      ),

                      _buildLoanTextField(
                        controller: _phoneController,
                        labelText: 'MoMo/Mobile Money Number',
                        icon: Icons.phone_android_rounded,
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter a phone number';
                          }
                          return null;
                        },
                      ),

                      _buildLoanTextField(
                        controller: _reasonController,
                        labelText: 'Reason for Loan',
                        icon: Icons.description_rounded,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter a reason';
                          }

                          return null;
                        },
                      ),

                      // Choose payment date
                      InkWell(
                        child: Card(
                          color: Colors.grey[850], // Similar to kCardColor
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.date_range,
                                  color: Colors.blue,
                                  size: 30,
                                ),
                                const SizedBox(width: 16),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Repayment Date',
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.8),
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _selectedDate.toLocal().toString().split(
                                        ' ',
                                      )[0],
                                      style: TextStyle(
                                        color: Colors.blueGrey,
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),

                        onTap: () async {
                          final pickedDate = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now().add(
                              const Duration(days: 30),
                            ), // default 30 days from now
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(
                              const Duration(days: 365),
                            ), // max 1 year ahead
                          );
                          if (pickedDate != null) {
                            setState(() {
                              _selectedDate = pickedDate;
                            });
                          }
                        },
                      ),

                      const SizedBox(height: 40),

                      // --- Submit Button ---
                      SizedBox(
                        height: 55,
                        child: ElevatedButton.icon(
                          onPressed: _isSubmitting ? null : _submitForm,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kPrimaryColor,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: kPrimaryColor.withOpacity(
                              0.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 5,
                            textStyle: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          icon: _isSubmitting
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.send_rounded, size: 22),
                          label: Text(
                            widget.isAdmin ? 'DISBURSE LOAN' : 'SUBMIT REQUEST',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
