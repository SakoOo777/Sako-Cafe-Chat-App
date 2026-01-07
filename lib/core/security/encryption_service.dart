import 'dart:convert';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:pointycastle/asymmetric/api.dart';

/// خدمة التشفير الهجين (Hybrid Encryption Service)
/// تقوم هذه الخدمة بتوليد مفاتيح AES وتشفير الرسائل،
/// ثم تشفير مفتاح AES نفسه باستخدام مفاتيح RSA (المفاتيح العامة للمستلم والأدمن).
class EncryptionService {
  // 1. توليد مفتاح AES عشوائي لجلسة المحادثة (256 بت)
  String generateRandomAESKey() {
    final key = encrypt.Key.fromSecureRandom(32);
    return base64.encode(key.bytes);
  }

  // 2. تشفير نص الرسالة باستخدام مفتاح AES (تشفير متماثل)
  String encryptMessageAES(String plainText, String base64Key) {
    final key = encrypt.Key.fromBase64(base64Key);
    final iv = encrypt.IV.fromSecureRandom(16); // توليد Vector عشوائي

    final encrypter = encrypt.Encrypter(encrypt.AES(key));
    final encrypted = encrypter.encrypt(plainText, iv: iv);

    // ندمج الـ IV مع البيانات المشفرة لسهولة التخزين وفك التشفير لاحقاً
    return "${base64.encode(iv.bytes)}:${encrypted.base64}";
  }

  // 3. فك تشفير الرسالة باستخدام مفتاح AES
  String decryptMessageAES(String encryptedCombined, String base64Key) {
    try {
      final parts = encryptedCombined.split(':');
      final iv = encrypt.IV.fromBase64(parts[0]);
      final encryptedData = encrypt.Encrypted.fromBase64(parts[1]);

      final key = encrypt.Key.fromBase64(base64Key);
      final encrypter = encrypt.Encrypter(encrypt.AES(key));

      return encrypter.decrypt(encryptedData, iv: iv);
    } catch (e) {
      throw Exception("فشل فك تشفير AES: $e");
    }
  }

  // 4. تشفير مفتاح AES باستخدام المفتاح العام RSA (تشفير غير متماثل)
  // يستخدم لإرسال مفتاح الجلسة للمستلم أو الأدمن بأمان
  String encryptAESKeyWithRSA(String aesKey, String pemPublicKey) {
    final parser = encrypt.RSAKeyParser();
    final publicKey = parser.parse(pemPublicKey) as RSAPublicKey;

    final encrypter = encrypt.Encrypter(encrypt.RSA(publicKey: publicKey));
    final encryptedKey = encrypter.encrypt(aesKey);

    return encryptedKey.base64;
  }

  // 5. فك تشفير مفتاح AES باستخدام المفتاح الخاص RSA الخاص بالمستخدم
  String decryptAESKeyWithRSA(String encryptedAESKey, String pemPrivateKey) {
    final parser = encrypt.RSAKeyParser();
    final privateKey = parser.parse(pemPrivateKey) as RSAPrivateKey;

    final encrypter = encrypt.Encrypter(encrypt.RSA(privateKey: privateKey));
    final decryptedKey =
        encrypter.decrypt(encrypt.Encrypted.fromBase64(encryptedAESKey));

    return decryptedKey;
  }
}
