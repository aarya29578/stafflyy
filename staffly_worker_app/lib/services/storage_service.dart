import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

class StorageService {
  final FirebaseStorage _firebaseStorage = FirebaseStorage.instance;

  // Upload Profile Picture
  Future<String> uploadProfilePicture(String userId, File imageFile) async {
    try {
      final ref = _firebaseStorage.ref().child(
        'workers/$userId/profile_picture/${DateTime.now().millisecondsSinceEpoch}.jpg',
      );

      await ref.putFile(imageFile);
      return await ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to upload profile picture: $e');
    }
  }

  // Upload KYC Document
  Future<String> uploadKYCDocument(
    String userId,
    String documentType,
    File documentFile,
  ) async {
    try {
      final ref = _firebaseStorage.ref().child(
        'workers/$userId/kyc/$documentType/${DateTime.now().millisecondsSinceEpoch}.pdf',
      );

      await ref.putFile(documentFile);
      return await ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to upload KYC document: $e');
    }
  }

  // Upload Selfie
  Future<String> uploadSelfie(String userId, File imageFile) async {
    try {
      final ref = _firebaseStorage.ref().child(
        'workers/$userId/selfie/${DateTime.now().millisecondsSinceEpoch}.jpg',
      );

      await ref.putFile(imageFile);
      return await ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to upload selfie: $e');
    }
  }

  // Delete File
  Future<void> deleteFile(String filePath) async {
    try {
      final ref = _firebaseStorage.refFromURL(filePath);
      await ref.delete();
    } catch (e) {
      throw Exception('Failed to delete file: $e');
    }
  }

  // Get Download URL
  Future<String> getDownloadURL(String filePath) async {
    try {
      final ref = _firebaseStorage.refFromURL(filePath);
      return await ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to get download URL: $e');
    }
  }
}
