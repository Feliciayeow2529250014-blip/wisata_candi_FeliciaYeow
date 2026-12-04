import 'dart:io';

import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wisata_candi/widgets/edit_fullname_dialog.dart';

import '../widgets/profile_info_item.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool isSignedIn = false;
  String fullName = '';
  String userName = '';
  int favoriteCandiCount = 0;

  // Variabel untuk gambar profil (Tugas Integrasi Kamera & Galeri)
  String _imageFile = '';
  final picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    loadUserData();
    _loadProfileImage();
  }

  // Memuat path foto profil dari SharedPreferences
  Future<void> _loadProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    final savedPath = prefs.getString('profile_image_path') ?? '';

    if (savedPath.isNotEmpty && File(savedPath).existsSync()) {
      if (!mounted) return;
      setState(() {
        _imageFile = savedPath;
      });
    }
  }

  // Mengambil gambar dari kamera atau galeri & menyimpan path-nya
  Future<void> _getImage(ImageSource source) async {
    final pickedFile = await picker.pickImage(source: source);
    if (pickedFile != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profile_image_path', pickedFile.path);

      if (!mounted) return;
      setState(() {
        _imageFile = pickedFile.path;
      });
    }
  }

  // Menampilkan pilihan sumber gambar (Gallery / Camera)
  void _showPicker() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text(
                'Image Source',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.of(context).pop();
                _getImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Camera'),
              onTap: () {
                Navigator.of(context).pop();
                _getImage(ImageSource.camera);
              },
            ),
          ],
        );
      },
    );
  }

  // Mengambil data pengguna dari SharedPreferences
  Future<void> loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final signedIn = prefs.getBool('isSignedIn') ?? false;

    if (!signedIn) {
      if (!mounted) return;
      setState(() {
        isSignedIn = false;
        fullName = '';
        userName = '';
        favoriteCandiCount = 0;
      });
      return;
    }

    try {
      final keyString = prefs.getString('key') ?? '';
      final ivString = prefs.getString('iv') ?? '';
      final encryptedName = prefs.getString('fullname') ?? '';
      final encryptedUsername = prefs.getString('username') ?? '';

      if (keyString.isEmpty ||
          ivString.isEmpty ||
          encryptedName.isEmpty ||
          encryptedUsername.isEmpty) {
        return;
      }

      final key = encrypt.Key.fromBase64(keyString);
      final iv = encrypt.IV.fromBase64(ivString);
      final encrypter = encrypt.Encrypter(encrypt.AES(key));

      final decryptedName = encrypter.decrypt64(encryptedName, iv: iv);
      final decryptedUsername = encrypter.decrypt64(encryptedUsername, iv: iv);

      if (!mounted) return;

      setState(() {
        isSignedIn = true;
        fullName = decryptedName;
        userName = decryptedUsername;
      });

      await loadFavoriteCount();
      await _loadProfileImage();
    } catch (e) {
      debugPrint('Gagal mengambil data pengguna: $e');
    }
  }

  Future<void> loadFavoriteCount() async {
    final prefs = await SharedPreferences.getInstance();
    final signedIn = prefs.getBool('isSignedIn') ?? false;

    if (!signedIn) {
      if (!mounted) return;
      setState(() {
        favoriteCandiCount = 0;
      });
      return;
    }

    final keys = prefs.getKeys();
    int count = 0;

    for (final key in keys) {
      if (key.startsWith('favorite_') && prefs.getBool(key) == true) {
        count++;
      }
    }

    if (!mounted) return;

    setState(() {
      favoriteCandiCount = count;
    });
  }

  void signIn() async {
    await Navigator.pushNamed(context, '/signin');

    if (!mounted) return;
    await loadUserData();
  }

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isSignedIn', false);

    if (!mounted) return;

    setState(() {
      isSignedIn = false;
      fullName = '';
      userName = '';
      favoriteCandiCount = 0;
    });
  }

  Future<void> editFullName() async {
    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return EditFullNameDialog(initialName: fullName);
      },
    );

    if (!mounted || newName == null || newName.trim().isEmpty) {
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final keyString = prefs.getString('key') ?? '';
      final ivString = prefs.getString('iv') ?? '';

      if (keyString.isEmpty || ivString.isEmpty) {
        throw Exception('Encryption key atau IV tidak ditemukan');
      }

      final key = encrypt.Key.fromBase64(keyString);
      final iv = encrypt.IV.fromBase64(ivString);
      final encrypter = encrypt.Encrypter(encrypt.AES(key));

      final encryptedName = encrypter.encrypt(newName.trim(), iv: iv);
      await prefs.setString('fullname', encryptedName.base64);

      if (!mounted) return;

      setState(() {
        fullName = newName.trim();
      });

      debugPrint('Nama berhasil diperbarui');
    } catch (e) {
      debugPrint('Gagal mengubah nama: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Stack(
          children: [
            Container(
              height: 200,
              width: double.infinity,
              color: Colors.deepPurple,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 200 - 50),
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Colors.deepPurple,
                                width: 2,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: CircleAvatar(
                              radius: 50,
                              backgroundImage:
                                  (isSignedIn &&
                                      _imageFile.isNotEmpty &&
                                      File(_imageFile).existsSync())
                                  ? FileImage(File(_imageFile)) as ImageProvider
                                  : const AssetImage(
                                      'images/placeholder_image.png',
                                    ),
                            ),
                          ),
                          if (isSignedIn)
                            IconButton(
                              onPressed: _showPicker,
                              icon: Icon(
                                Icons.camera_alt,
                                color: Colors.deepPurple[50],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Divider(color: Colors.deepPurple[100]),
                  const SizedBox(height: 4),
                  ProfileInfoItem(
                    icon: Icons.lock,
                    label: 'Pengguna',
                    value: userName,
                    iconColor: Colors.amber,
                  ),
                  const SizedBox(height: 4),
                  Divider(color: Colors.deepPurple[100]),
                  const SizedBox(height: 4),
                  Material(
                    color: Colors.transparent,
                    child: ProfileInfoItem(
                      icon: Icons.person,
                      label: 'Nama',
                      value: fullName,
                      showEditIcon: isSignedIn,
                      onEditPressed: editFullName,
                      iconColor: Colors.blue,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Divider(color: Colors.deepPurple[100]),
                  const SizedBox(height: 4),
                  ProfileInfoItem(
                    icon: Icons.favorite,
                    label: 'Favorit',
                    value: isSignedIn && favoriteCandiCount > 0
                        ? favoriteCandiCount.toString()
                        : '',
                    iconColor: Colors.red,
                  ),
                  const SizedBox(height: 4),
                  Divider(color: Colors.deepPurple[100]),
                  const SizedBox(height: 20),
                  isSignedIn
                      ? TextButton(
                          onPressed: signOut,
                          child: const Text('Sign Out'),
                        )
                      : TextButton(
                          onPressed: signIn,
                          child: const Text('Sign In'),
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
