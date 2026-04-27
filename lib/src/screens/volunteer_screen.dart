import 'package:flutter/material.dart';
import 'task_detail_screen.dart';

class VolunteerScreen extends StatelessWidget {

  // FAKE STREAM TO PREVIEW UI ON WEB WITHOUT FIREBASE CRASHES!
  Stream<List<Map<String, dynamic>>> _mockNeedsStream() async* {
    while (true) {
      yield [
        {
          'id': 'simulated_1',
          'category': 'Food Supply',
          'urgency': 8,
          'status': 'pending',
          'location': {'lat': 37.422, 'lng': -122.084}
        },
        {
          'id': 'simulated_2',
          'category': 'Medical Help',
          'urgency': 10,
          'status': 'pending',
          'location': {'lat': 37.425, 'lng': -122.086}
        }
      ];
      await Future.delayed(Duration(seconds: 3));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Volunteer Dashboard')),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _mockNeedsStream(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data ?? [];

          if (docs.isEmpty) {
            return Center(child: Text('No pending tasks currently.'));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index];

              return Card(
                margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  title: Text('Category: ${data['category']}'),
                  subtitle: Text('Urgency: ${data['urgency']}'),
                  trailing: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TaskDetailScreen(
                            taskData: data,
                            taskId: data['id'],
                          ),
                        ),
                      );
                    },
                    child: Text('View Details'),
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

