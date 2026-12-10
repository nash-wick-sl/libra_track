
import 'package:flutter/material.dart';

class MembersScreen extends StatelessWidget {
  const MembersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        title: const Text('Manage Members'),
        centerTitle: true,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [

            // Search bar
            TextField(
              decoration: InputDecoration(
                hintText: 'Search members...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Member list
            Expanded(
              child: ListView(
                children: [

                  memberItem('Nimal Perera', 'STU001', 'Available'),
                  memberItem('Kasun Silva', 'STU002', 'Active'),
                  memberItem('Amal Fernando', 'STU003', 'Active'),
                  memberItem('Saman Kumara', 'STU004', 'Active'),

                ],
              ),
            ),
          ],
        ),
      ),

      // Add member button
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Add Member button clicked'),
            ),
          );
        },
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  // Member item
  Widget memberItem(String name, String studentId, String status) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),

      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Colors.blue,
          child: Icon(Icons.person, color: Colors.white),
        ),

        title: Text(
          name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        subtitle: Text('Student ID: $studentId'),

        trailing: Text(
          status,
          style: const TextStyle(
            color: Colors.green,
          ),
        ),
      ),
    );
  }
}
