import 'package:cloud_firestore/cloud_firestore.dart';

class Wallet {
  final String id;
  final String type;
  final String address;

  Wallet({
    required this.id,
    required this.type,
    required this.address
  });

  factory Wallet.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Wallet(
      id: doc.id,
      type: data['type'] ?? '',
      address: data['address'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'type': type,
      'address': address,
    };
  }
}
