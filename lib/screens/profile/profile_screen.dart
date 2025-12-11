import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:portal_berita_app/models/user_profile_model.dart';
import 'package:portal_berita_app/services/auth_service.dart';
import 'package:portal_berita_app/services/user_service.dart';

class ProfileScreen extends StatelessWidget {
  final String uid;
  const ProfileScreen({super.key, required this.uid});

  void _deleteAccount(BuildContext context, UserProfileModel profile) async {
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Hapus Akun'),
            content: const Text(
              'Anda yakin ingin menghapus akun ini secara permanen? Tindakan ini tidak dapat dibatalkan.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Batal'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Hapus', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ) ??
        false;

    if (confirmed) {
      try {
        // Hapus dokumen profil di Firestore
        await UserService().deleteUserProfile(profile.uid);
        // Hapus user di Firebase Auth (ini juga akan logout)
        await AuthService().deleteUser();
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Gagal menghapus akun: $e')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamProvider<UserProfileModel?>.value(
      value: UserService().getUserProfile(uid),
      initialData: null,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Profil Saya'),
          actions: [
            Consumer<UserProfileModel?>(
              builder: (context, profile, child) {
                if (profile == null) return const SizedBox();
                return PopupMenuButton<String>(
                  onSelected: (value) async {
                    if (value == 'logout') {
                      await AuthService().signOut();
                    } else if (value == 'delete') {
                      _deleteAccount(context, profile);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'logout',
                      child: Row(
                        children: [
                          Icon(Icons.logout, color: Colors.blue),
                          SizedBox(width: 8),
                          Text('Logout'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_forever, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Hapus Akun'),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
        body: Consumer<UserProfileModel?>(
          builder: (context, profile, child) {
            if (profile == null) {
              return const Center(child: CircularProgressIndicator());
            }
            return ProfileForm(profile: profile);
          },
        ),
      ),
    );
  }
}

class ProfileForm extends StatefulWidget {
  final UserProfileModel profile;
  const ProfileForm({super.key, required this.profile});

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _imageUrlController;
  final _userService = UserService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.displayName);
    _imageUrlController = TextEditingController(
      text: widget.profile.profilePicUrl,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  // Validasi URL sederhana
  String? _validateUrl(String? value) {
    if (value == null || value.isEmpty) return null;
    final urlRegex = RegExp(r'^(http|https):\/\/[^ "]+$');
    if (!urlRegex.hasMatch(value)) {
      return 'Masukkan URL yang valid (diawali http/https).';
    }
    return null;
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    if (!mounted) return;

    setState(() => _isLoading = true);

    final String? newImageUrl = _imageUrlController.text.trim().isEmpty
        ? null
        : _imageUrlController.text.trim();

    try {
      // Update model lokal dan Firestore
      final updatedProfile = UserProfileModel(
        uid: widget.profile.uid,
        email: widget.profile.email,
        displayName: _nameController.text.trim(),
        profilePicUrl: newImageUrl,
      );

      await _userService.updateUserProfile(updatedProfile);

      // Update display name di Firebase Auth
      await AuthService().updateDisplayName(_nameController.text.trim());

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil berhasil diperbarui!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal memperbarui profil: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _changePassword() async {
    final newPassword = await showDialog<String>(
      context: context,
      builder: (context) {
        final newPasswordController = TextEditingController();
        return AlertDialog(
          title: const Text('Ganti Kata Sandi'),
          content: TextField(
            controller: newPasswordController,
            decoration: const InputDecoration(
              labelText: 'Kata Sandi Baru (minimal 6 karakter)',
            ),
            obscureText: true,
            onSubmitted: (value) => Navigator.pop(context, value),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.pop(context, newPasswordController.text),
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    if (newPassword != null && newPassword.length >= 6) {
      try {
        await AuthService().changePassword(newPassword);
        if (mounted)
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Kata Sandi berhasil diubah!')),
          );
      } catch (e) {
        if (mounted)
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Gagal mengubah sandi. Mungkin Anda perlu login ulang.',
              ),
            ),
          );
      }
    } else if (newPassword != null && newPassword.isNotEmpty) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Kata Sandi minimal 6 karakter.')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentImageUrl = _imageUrlController.text;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            // TAMPILAN FOTO PROFIL (Hanya dari URL)
            CircleAvatar(
              radius: 60,
              backgroundColor: Colors.grey[200],
              backgroundImage:
                  (currentImageUrl.isNotEmpty &&
                      currentImageUrl.startsWith('http'))
                  ? NetworkImage(currentImageUrl) as ImageProvider
                  : null,
              child: (currentImageUrl.isEmpty)
                  ? const Icon(Icons.person, size: 60, color: Colors.grey)
                  : null,
            ),
            const SizedBox(height: 10),

            // INPUT URL FOTO PROFIL
            TextFormField(
              controller: _imageUrlController,
              decoration: const InputDecoration(
                labelText: 'URL Foto Profil (Opsional)',
                hintText: 'Masukkan URL gambar...',
                prefixIcon: Icon(Icons.link),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.url,
              validator: _validateUrl,
              onChanged: (value) {
                setState(() {});
              },
            ),

            const SizedBox(height: 30),

            // Input Nama
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nama Lengkap/Tampilan',
                prefixIcon: Icon(Icons.person_outline),
                border: OutlineInputBorder(),
              ),
              validator: (val) =>
                  val!.isEmpty ? 'Nama tidak boleh kosong.' : null,
            ),
            const SizedBox(height: 20),

            // Email (Hanya Tampilan)
            TextFormField(
              initialValue: widget.profile.email,
              readOnly: true,
              decoration: InputDecoration(
                labelText: 'Email',
                prefixIcon: const Icon(Icons.email),
                border: const OutlineInputBorder(),
                filled: true,
                fillColor: Colors.grey[200],
              ),
            ),
            const SizedBox(height: 40),

            // Tombol Simpan Profil
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: _saveProfile,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child: const Text('SIMPAN PERUBAHAN NAMA & URL FOTO'),
                  ),

            const SizedBox(height: 20),

            // Tombol Ganti Sandi
            OutlinedButton(
              onPressed: _changePassword,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                side: const BorderSide(color: Colors.blue),
              ),
              child: const Text(
                'GANTI KATA SANDI',
                style: TextStyle(color: Colors.blue),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
