import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:transportis_flutter/screen/image_screen.dart';

class UploadImageScreen extends StatefulWidget {
  @override
  State<UploadImageScreen> createState() => _UploadImageScreenState();
}

class _UploadImageScreenState extends State<UploadImageScreen> {

  File? imageFile;
  final picker = ImagePicker();

  Future pickImage() async {

    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        imageFile = File(picked.path);
      });
    }
  }

  Future uploadImage() async {

    if (imageFile == null) return;

    final fileName = DateTime.now().millisecondsSinceEpoch.toString();

    final ref = FirebaseStorage.instance
        .ref()
        .child("images/$fileName.jpg");

    await ref.putFile(imageFile!);

    final url = await ref.getDownloadURL();

    await FirebaseFirestore.instance
        .collection("images")
        .add({
      "url": url,
      "created_at": Timestamp.now()
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Imagen subida correctamente"))
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: AppBar(
        title: Text("Subir Imagen"),
      ),

      body: Column(
        children: [

          const SizedBox(height: 20),

          imageFile != null
              ? Image.file(imageFile!, height: 200)
              : Text("No hay imagen seleccionada"),

          const SizedBox(height: 20),

          ElevatedButton(
            onPressed: pickImage,
            child: Text("Seleccionar Imagen"),
          ),

          ElevatedButton(
            onPressed: uploadImage,
            child: Text("Subir a Firebase"),
          ),

          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ImagesScreen(),
                ),
              );
            },
            child: Text("Ver imágenes"),
          ),
        ],
      ),
    );
  }
}