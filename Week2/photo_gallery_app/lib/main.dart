// lib/main.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';

void main() {
  runApp(const PhotoGalleryApp());
}

class PhotoGalleryApp extends StatelessWidget {
  const PhotoGalleryApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My Gallery',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const GalleryScreen(),
    );
  }
}

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});
  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  List<File> photos = [];
  final ImagePicker picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    loadPhotos();
  }

  Future<void> loadPhotos() async {
    final dir = await getApplicationDocumentsDirectory();
    final galleryDir = Directory('${dir.path}/my_gallery');
    if (!await galleryDir.exists()) {
      await galleryDir.create(recursive: true);
      setState(() => photos = []);
      return;
    }

    final files = galleryDir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.jpg') || f.path.endsWith('.png'))
        .toList()
      ..sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));

    setState(() => photos = files);
  }

  Future<void> takePhoto() async {
    final permission = await Permission.camera.request();
    if (!permission.isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cần cấp quyền camera để chụp ảnh')),
      );
      return;
    }

    final XFile? image = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
    );

    if (image != null) await saveAndRefresh(image);
  }

  Future<void> pickFromGallery() async {
    final permission = await Permission.photos.request();
    if (!permission.isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cần cấp quyền thư viện ảnh')),
      );
      return;
    }

    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (image != null) await saveAndRefresh(image);
  }

  Future<void> saveAndRefresh(XFile image) async {
    final dir = await getApplicationDocumentsDirectory();
    final galleryDir = Directory('${dir.path}/my_gallery');
    if (!await galleryDir.exists()) await galleryDir.create(recursive: true);

    final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
    final savedFile = await File(image.path).copy('${galleryDir.path}/$fileName');

    setState(() {
      photos.insert(0, savedFile);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã lưu ảnh vào thư viện!')),
    );
  }

  Future<void> deletePhoto(File file) async {
    await file.delete();
    setState(() {
      photos.remove(file);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thư viện ảnh của tôi'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: photos.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.photo_library_outlined, size: 100, color: Colors.grey[400]),
                  const SizedBox(height: 20),
                  const Text('Chưa có ảnh nào', style: TextStyle(fontSize: 20)),
                  const Text('Nhấn nút + để bắt đầu chụp'),
                ],
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: photos.length,
              itemBuilder: (context, index) {
                final photo = photos[index];
                return Dismissible(
                  key: Key(photo.path),
                  direction: DismissDirection.vertical,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.center,
                    child: const Icon(Icons.delete, color: Colors.white, size: 40),
                  ),
                  onDismissed: (_) => deletePhoto(photo),
                  child: GestureDetector(
                    onTap: () => showDialog(
                      context: context,
                      builder: (_) => Dialog(
                        child: Image.file(photo, fit: BoxFit.contain),
                      ),
                    ),
                    child: Hero(
                      tag: photo.path,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(photo, fit: BoxFit.cover),
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showModalBottomSheet(
          context: context,
          builder: (_) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.camera_alt),
                  title: const Text('Chụp ảnh mới'),
                  onTap: () {
                    Navigator.pop(context);
                    takePhoto();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.photo),
                  title: const Text('Chọn từ thư viện'),
                  onTap: () {
                    Navigator.pop(context);
                    pickFromGallery();
                  },
                ),
              ],
            ),
          ),
        ),
        child: const Icon(Icons.add_a_photo),
      ),
    );
  }
}