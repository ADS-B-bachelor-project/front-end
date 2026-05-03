import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdsbScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("ADS-B Tracker")),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('adsb')
            .doc('latest')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }

          var data = snapshot.data!.data() as Map<String, dynamic>;
          var messages = data['messages'];

          return ListView.builder(
            itemCount: messages.length,
            itemBuilder: (context, index) {
              var m = messages[index];

              return Card(
                margin: EdgeInsets.all(10),
                child: ListTile(
                  title: Text("ICAO: ${m['icao']}"),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Altitude: ${m['altitude_ft']} ft"),
                      Text("Lat: ${m['latitude']}"),
                      Text("Lon: ${m['longitude']}"),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}