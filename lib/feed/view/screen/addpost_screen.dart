import 'dart:io';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:wander_gram/core/customwidget/custom_button.dart';
import 'package:wander_gram/core/customwidget/custom_textfield.dart';

class AddPostScreen extends StatefulWidget {
  const AddPostScreen({super.key});

  @override
  State<AddPostScreen> createState() => _AddPostScreenState();
}

class _AddPostScreenState extends State<AddPostScreen> {
  final TextEditingController _captionController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  File? _selectedImage;
  bool _isLoading = false;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _selectedImage = File(picked.path);
      });
    }
  }

  Future<void> _sharePost() async {
    if (_selectedImage == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Pehle photo select karo!')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 1 — Cloudinary mein image upload
      final cloudinary = CloudinaryPublic(
        'dxuiuoykn',
        'wandergram',
        cache: false,
      );
      final response = await cloudinary.uploadFile(
        CloudinaryFile.fromFile(_selectedImage!.path, folder: 'wandergram'),
      );
      final imageUrl = response.secureUrl;

      // 2 — Current user
      final user = FirebaseAuth.instance.currentUser;

      // 3 — Realtime Database mein post save
      final postRef = FirebaseDatabase.instance.ref('posts').push();
      await postRef.set({
        'userId': user?.uid ?? '',
        'username': user?.email?.split('@')[0] ?? 'user',
        'imageUrl': imageUrl,
        'caption': _captionController.text.trim(),
        'location': _locationController.text.trim(),
        'likes': [],
        'createdAt': DateTime.now().millisecondsSinceEpoch,
      });

      // 4 — Feed screen pe wapas jao
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }

    setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _captionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close, color: Colors.white),
        ),
        title: const Text(
          'New Post',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _sharePost,
            child: const Text(
              'Share',
              style: TextStyle(
                color: Color(0xff0095F6),
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                width: double.infinity,
                height: 300,
                color: const Color(0xff1A1A1A),
                child: _selectedImage != null
                    ? Image.file(
                        _selectedImage!,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: 300,
                      )
                    : const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_photo_alternate_outlined,
                            color: Colors.grey,
                            size: 60,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'Tap to add photo',
                            style: TextStyle(color: Colors.grey, fontSize: 16),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  CustomTextField(
                    controller: _captionController,
                    hintText: 'Write a caption...',
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    controller: _locationController,
                    hintText: 'Add location...',
                  ),
                  const SizedBox(height: 20),
                  CustomButton(
                    title: 'Share',
                    isLoading: _isLoading,
                    onPressed: _sharePost,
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
