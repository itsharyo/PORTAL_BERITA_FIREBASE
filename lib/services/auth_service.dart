import 'package:firebase_auth/firebase_auth.dart';
import 'package:portal_berita_app/models/user_profile_model.dart';
import 'package:portal_berita_app/services/user_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final UserService _userService = UserService();

  // Stream perubahan status autentikasi
  Stream<String?> get authStateChanges =>
      _auth.authStateChanges().map((user) => user?.uid);

  User? getCurrentUser() => _auth.currentUser;

  // Register
  Future<String?> register(
    String email,
    String password,
    String displayName,
  ) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = userCredential.user;

      if (user != null) {
        // Update display name di Firebase Auth
        await user.updateDisplayName(displayName);

        // Simpan profil di Firestore
        final userProfile = UserProfileModel(
          uid: user.uid,
          email: user.email!,
          displayName: displayName,
          profilePicUrl: null,
        );
        await _userService.updateUserProfile(userProfile);

        return user.uid;
      }
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  // Login
  Future<String?> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null; // Sukses
    } on FirebaseAuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  // Logout
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Ganti Nama Tampilan (di Auth)
  Future<void> updateDisplayName(String newName) async {
    await _auth.currentUser?.updateDisplayName(newName);
  }

  // Ganti Kata Sandi
  Future<void> changePassword(String newPassword) async {
    await _auth.currentUser?.updatePassword(newPassword);
  }

  // Hapus Akun (Final)
  Future<void> deleteUser() async {
    await _auth.currentUser?.delete();
  }

  // Mendapatkan Profil Pengguna (untuk StreamProvider)
  Stream<UserProfileModel?> getUserProfile(String uid) {
    return _userService.getUserProfile(uid);
  }
}
