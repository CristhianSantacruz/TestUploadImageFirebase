import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ImagesScreen extends StatelessWidget {

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: AppBar(
        title: Text("Imágenes subidas"),
      ),

      body: StreamBuilder(

        stream: FirebaseFirestore.instance
            .collection("images")
            .snapshots(),

        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {

              final url = docs[index]['url'];

              return Padding(
                padding: const EdgeInsets.all(10),
                child: Image.network(url),
              );
            },
          );
        },
      ),
    );
  }
}