import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pointycastle/export.dart' as pc;
import 'package:pointycastle/asn1.dart';

import 'package:sako_cafe/features/auth/domain/entities/user_profile_entity.dart';

class UserProfileRepositoryImpl {
  final FirebaseFirestore _firestore;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  UserProfileRepositoryImpl(this._firestore);

  /// 🔐 تُستدعى بعد تسجيل الدخول مباشرة لضمان وجود البيانات والمفاتيح
  Future<void> ensureUserProfile(UserProfileEntity user) async {
    final docRef = _firestore.collection('users').doc(user.uid);
    final doc = await docRef.get();

    String? privateKeyPem =
        await _secureStorage.read(key: 'private_key_${user.uid}');
    String? publicKeyPem;

    // 1. معالجة المفاتيح
    if (privateKeyPem == null) {
      // إذا لم يوجد مفتاح خاص محلياً، ننشئ زوج مفاتيح جديد
      final keyPair = _generateRSAKeyPair();
      final publicKey = keyPair.publicKey as pc.RSAPublicKey;
      final privateKey = keyPair.privateKey as pc.RSAPrivateKey;

      publicKeyPem = _encodePublicKeyToPem(publicKey);
      privateKeyPem = _encodePrivateKeyToPem(privateKey);

      await _secureStorage.write(
          key: 'private_key_${user.uid}', value: privateKeyPem);
    } else {
      // إذا وجد المفتاح الخاص، نحاول جلب المفتاح العام من قاعدة البيانات
      if (doc.exists) {
        publicKeyPem = doc.data()?['publicKey'] as String?;
      }
    }

    // 2. تحديث البيانات في Firestore
    // نستخدم set مع merge لضمان عدم حذف البيانات القديمة وتحديث الحالة
    await docRef.set({
      'uid': user.uid,
      'displayName': user.displayName,
      'email': user.email,
      'photoUrl': user.photoUrl,
      if (publicKeyPem != null) 'publicKey': publicKeyPem,
      'isOnline': true,
      'lastSeen': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// 🟢 تحديث حالة الاتصال (متصل / غير متصل)
  Future<void> updateUserPresence(String uid, bool isOnline) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'isOnline': isOnline,
        'lastSeen': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint("Error updating presence: $e");
    }
  }

  // --- RSA Key Generation & Encoding Helpers ---

  String _encodePublicKeyToPem(pc.RSAPublicKey publicKey) {
    final sequence = ASN1Sequence()
      ..add(ASN1Integer(publicKey.modulus))
      ..add(ASN1Integer(publicKey.publicExponent));
    final base64Key = base64.encode(sequence.encode());
    return '-----BEGIN RSA PUBLIC KEY-----\n$base64Key\n-----END RSA PUBLIC KEY-----';
  }

  String _encodePrivateKeyToPem(pc.RSAPrivateKey privateKey) {
    final sequence = ASN1Sequence()
      ..add(ASN1Integer(BigInt.zero))
      ..add(ASN1Integer(privateKey.modulus))
      ..add(ASN1Integer(privateKey.publicExponent))
      ..add(ASN1Integer(privateKey.privateExponent))
      ..add(ASN1Integer(privateKey.p))
      ..add(ASN1Integer(privateKey.q))
      ..add(ASN1Integer(
          privateKey.privateExponent! % (privateKey.p! - BigInt.one)))
      ..add(ASN1Integer(
          privateKey.privateExponent! % (privateKey.q! - BigInt.one)))
      ..add(ASN1Integer(privateKey.q!.modInverse(privateKey.p!)));
    final base64Key = base64.encode(sequence.encode());
    return '-----BEGIN RSA PRIVATE KEY-----\n$base64Key\n-----END RSA PRIVATE KEY-----';
  }

  pc.AsymmetricKeyPair<pc.PublicKey, pc.PrivateKey> _generateRSAKeyPair() {
    final keyGenerator = pc.RSAKeyGenerator();
    final secureRandom = pc.FortunaRandom();
    final random = Random.secure();
    final seed =
        Uint8List.fromList(List.generate(32, (_) => random.nextInt(255)));
    secureRandom.seed(pc.KeyParameter(seed));

    keyGenerator.init(pc.ParametersWithRandom(
        pc.RSAKeyGeneratorParameters(BigInt.parse('65537'), 2048, 64),
        secureRandom));
    return keyGenerator.generateKeyPair();
  }
}
