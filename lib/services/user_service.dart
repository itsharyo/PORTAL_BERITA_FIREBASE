import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:portal_berita_app/models/user_profile_model.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _userCollection = 'user';

  // Mendapatkan Data Profil
  Stream<UserProfileModel?> getUserProfile(String uid) {
    return _firestore.collection(_userCollection).doc(uid).snapshots().map((
      doc,
    ) {
      if (doc.exists) {
        return UserProfileModel.fromFirestore(doc.data()!, doc.id);
      }
      return null;
    });
  }

  // Update Data Profil
  Future<void> updateUserProfile(UserProfileModel profile) async {
    await _firestore
        .collection(_userCollection)
        .doc(profile.uid)
        .set(profile.toMap());
  }

  // Hapus Dokumen Profil (Ini harus dipanggil setelah deleteUser dari Auth)
  Future<void> deleteUserProfile(String uid) async {
    await _firestore.collection(_userCollection).doc(uid).delete();
  }
}
