import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/wallet.dart';

class WalletService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<Wallet>> getWalletsStream() {
    return _firestore
        .collection('wallets')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Wallet.fromFirestore(doc)).toList(),
        );
  }

  Future<List<Wallet>> getWallets() async {
    try {
      final snapshot = await _firestore.collection('wallets').get();
      return snapshot.docs.map((doc) => Wallet.fromFirestore(doc)).toList();
    } catch (e) {
      rethrow;
    }
  }
}
