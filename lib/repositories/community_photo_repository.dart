import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/hostel_photo.dart';
import '../services/auth_service.dart';

/// Photos added by users. They are compressed small and stored as base64
/// text in Firestore: hostels/{hostelId}/photos/{photoId}.
class CommunityPhotoRepository {
  CommunityPhotoRepository._();
  static final CommunityPhotoRepository instance = CommunityPhotoRepository._();

  static const String prefix = 'community:';

  /// Decoded images, looked up by HostelImage using the photo's path.
  static final Map<String, Uint8List> _bytes = {};
  static Uint8List? bytesFor(String path) => _bytes[path];

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _col(String hostelId) =>
      _db.collection('hostels').doc(hostelId).collection('photos');

  Future<List<HostelPhoto>> photosFor(String hostelId) async {
    try {
      final snap = await _col(hostelId).orderBy('createdAt').get();
      final photos = <HostelPhoto>[];
      var order = 0;
      for (final d in snap.docs) {
        final data = d.data();
        final encoded = data['data'];
        if (encoded is! String) continue;
        final path = '$prefix$hostelId/${d.id}';
        _bytes.putIfAbsent(path, () => base64Decode(encoded));
        photos.add(HostelPhoto(
          path: path,
          category: PhotoCategory.community,
          order: order++,
          docId: d.id,
          hostelId: hostelId,
          ownerUid: data['uid'] as String?,
        ));
      }
      return photos;
    } catch (e) {
      debugPrint('Community photos unavailable: $e');
      return [];
    }
  }

  Future<void> addPhoto(String hostelId, Uint8List bytes) async {
    final user = AuthService.instance.currentUser;
    if (user == null) throw 'Please log in to add photos.';
    await _col(hostelId).add({
      'data': base64Encode(bytes),
      'uid': user.uid,
      'uploaderName': AuthService.instance.displayName,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deletePhoto(HostelPhoto photo) async {
    if (photo.hostelId == null || photo.docId == null) return;
    await _col(photo.hostelId!).doc(photo.docId).delete();
    _bytes.remove(photo.path);
  }
}
