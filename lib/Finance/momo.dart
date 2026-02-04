// ignore_for_file: avoid_print

import 'dart:convert';
import 'package:uuid/uuid.dart';
import 'package:http/http.dart' as http;

class MoMoService {
  final String apiUser = '4acdc43a-d127-4b6e-8aa3-2929cb231d8b';
  final String apiKey = '173d88c8264748b5b1ff4d43fa301f3f';
  final String disbursementKey = '1a7dbf0f39194372895c8fe9735ab598';
  final String baseUrl =
      'https://sandbox.momodeveloper.mtn.com/disbursement/v1_0';
  final String apiUserCollection = '7eb46e4b-a227-4738-a7e2-1aac0e88a532';
  final String apiKeyCollection = '5d1b51355cac4f799b75600bcc535cc7';
  final String collectionKey = 'c79f54d3d6f449f9b06862e8b894333c';
  final String baseUrlCollection =
      'https://sandbox.momodeveloper.mtn.com/collection/v1_0';

  Future<String?> getAccessToken() async {
    final url = Uri.parse(
      'https://sandbox.momodeveloper.mtn.com/disbursement/token/',
    );
    final response = await http.post(
      url,
      headers: {
        'Authorization':
            'Basic ${base64Encode(utf8.encode('$apiUser:$apiKey'))}',
        'Ocp-Apim-Subscription-Key': disbursementKey,
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      print("ACCESS TOKEN: ${data['access_token']}");
      return data['access_token'];
    } else {
      print(
        'Failed to get access token: ${response.statusCode} ${response.body}',
      );
      return null;
    }
  }

  Future<String?> getAccessTokenCollection() async {
    final url = Uri.parse(
      'https://sandbox.momodeveloper.mtn.com/collection/token/',
    );
    final authHeader =
        'Basic ${base64Encode(utf8.encode('$apiUserCollection:$apiKeyCollection'))}';

    final response = await http.post(
      url,
      headers: {
        'Authorization': authHeader,
        'Ocp-Apim-Subscription-Key': collectionKey,
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['access_token'];
    } else {
      print('Failed to get access token: ${response.body}');
      return null;
    }
  }

  /// Check Disbursement Account Balance
  Future<String> checkBalance() async {
    final token = await getAccessToken();
    if (token == null) return 'Failed to get access token';

    final url = Uri.parse('$baseUrl/account/balance');
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'X-Target-Environment': 'sandbox',
        'Ocp-Apim-Subscription-Key': disbursementKey,
      },
    );

    print('Balance response: ${response.statusCode} ${response.body}');
    return response.body;
  }

  /// Transfer money (Disbursement equivalent of sending)
  // Future<void>  transferMoney(
  //   String phoneNumber,
  //   double amount,
  //   String referenceId,
  // ) async {
  //   final token = await getAccessToken();
  //   if (token == null) {
  //      print("❌ Failed to get token");
  //     return;
  //   }

  //   final url = Uri.parse('$baseUrl/transfer');
  //   final response = await http.post(
  //     url,
  //     headers: {
  //       'Authorization': 'Bearer $token',
  //       'X-Reference-Id': referenceId,
  //       'X-Target-Environment': 'sandbox',
  //       'Content-Type': 'application/json',
  //       'Ocp-Apim-Subscription-Key': disbursementKey,
  //     },
  //     body: jsonEncode({
  //       'amount': amount.toString(),
  //       'currency': 'UGX',
  //       'externalId': referenceId,
  //       'payee': {'partyIdType': 'MSISDN', 'partyId': phoneNumber},
  //       'payerMessage': 'Payout',
  //       'payeeNote': 'Thank you',
  //     }),
  //   );

  //   if (response.statusCode == 202) {
  //     print('Transfer initiated successfully!');
  //   } else {
  //     print('Failed to transfer: ${response.statusCode} ${response.body}');
  //   }
  // }


Future<String> disburseToMember({
  required String phoneNumber, // Member's MSISDN e.g., 2567XXXXXXXX
  required double amount,
  String currency = 'EUR',
  String payerMessage = 'SACCO Withdrawal',
  String payeeNote = 'Withdrawal processed successfully',
}) async {
  // 1️⃣ Get a disbursement access token (implement this for your SACCO)
  final token = await getAccessToken();
  if (token == null) return '❌ Failed to get access token';

  // 2️⃣ Generate a unique reference ID
  final referenceId = const Uuid().v4();

  // 3️⃣ Disbursement endpoint (check your API docs)
  final url = Uri.parse('$baseUrl/transfer');

  // 4️⃣ Build request body
  final body = {
    'amount': amount.toString(),
    'currency': currency,
    'externalId': referenceId,
    'payee': {
      'partyIdType': 'MSISDN', // or 'PHONE_NUMBER' based on your API
      'partyId': phoneNumber,
    },
    'payerMessage': payerMessage,
    'payeeNote': payeeNote,
  };

print('Reference ID: $referenceId');
// print('Request Body: ${jsonEncode(body)}');  

  // 5️⃣ Send POST request
  try {
    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'X-Reference-Id': referenceId,
        'X-Target-Environment': 'sandbox', // or 'production'
        'Ocp-Apim-Subscription-Key': disbursementKey,
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body),
    );

    // 6️⃣ Handle response
    if (response.statusCode == 202) {
      return '✅ Disbursement request sent successfully! Reference ID: $referenceId';
    } else {
      return '❌ Failed to send disbursement: ${response.statusCode} ${response.body}';
    }
  } catch (e) {
    return '❌ Error sending disbursement: $e';
  }
}


  // Future<String> depositSandBox(String phoneNumber, double amount) async {
  //   final token = await getAccessToken();
  //   if (token == null) return 'Failed to get access token';

  //   final url = Uri.parse('https://sandbox.momodeveloper.mtn.com/sandbox/v1_0/deposit');
  //   final response = await http.post(
  //     url,
  //     headers: {
  //       'Authorization': 'Bearer $token',
  //       'X-Target-Environment': 'sandbox',
  //       'Content-Type': 'application/json',
  //       'Ocp-Apim-Subscription-Key': disbursementKey,
  //     },
  //     body: jsonEncode({
  //       'amount': amount.toString(),
  //       'currency': 'EUR',
  //       'externalId': '123456',
  //       'partyIdType': 'MSISDN',
  //       'partyId': phoneNumber,
  //       'payerMessage': 'Deposit',
  //       'payeeNote': 'Test deposit',
  //     }),
  //   );

  //   print('Deposit response: ${response.statusCode} ${response.body}');
  //   return response.body;
  // }
  /// Initiate Collection (Request to Pay)
  Future<String> collectPayment({
    required String phoneNumber, // payer MSISDN, e.g., 2567XXXXXXXX
    required double amount,
    String currency = 'UGX',
    String payerMessage = 'Payment',
    String payeeNote = 'Thank you',
  }) async {
    final token = await getAccessTokenCollection();
    if (token == null) return 'Failed to get access token';

    final refId = const Uuid().v4();
    final url = Uri.parse('$baseUrlCollection/requesttopay');

    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'X-Reference-Id': refId,
        'X-Target-Environment': 'sandbox',
        'Ocp-Apim-Subscription-Key': collectionKey,
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'amount': amount.toString(),
        'currency': currency,
        'externalId': refId,
        'payer': {'partyIdType': 'MSISDN', 'partyId': phoneNumber},
        'payerMessage': payerMessage,
        'payeeNote': payeeNote,
      }),
    );

    if (response.statusCode == 202) {
      return 'Request sent successfully! Reference ID: $refId';
    } else {
      return 'Failed to send request: ${response.statusCode} ${response.body}';
    }
  }

  
}
