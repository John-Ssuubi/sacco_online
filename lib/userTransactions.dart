// ignore_for_file: file_names

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

Stream<List<QuerySnapshot<Object?>>> userTransactionsStream(User? user) {
  var instance = FirebaseFirestore.instance
      .collection('group')
      .where('memberIds', arrayContains: user?.uid)
      .snapshots()
      .asyncMap((groupSnapshot) async {
        List<QuerySnapshot> moneyInSnapshots = [];

        for (var groupDoc in groupSnapshot.docs) {
          var moneyInSnapshot = await groupDoc.reference
              .collection('moneyIn')
              .where('clientId', arrayContains: user?.uid)
              .get();

          moneyInSnapshots.add(moneyInSnapshot);
        }

        return moneyInSnapshots;
      });
  return instance;
}

Stream<QuerySnapshot> userGroupsStream(User? user) {
  return FirebaseFirestore.instance
      .collection('group')
      .where('memberIds', arrayContains: user?.uid)
      .snapshots();
}
