
import 'package:flutter/material.dart';
import 'add_member_screen.dart';

class MembersScreen extends StatefulWidget {
  const MembersScreen({super.key});

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {

  String searchText = '';

  List<Map<String, dynamic>> members = [
    {'id': 'STU001', 'name': 'Nimal Perera', 'email': 'nimal@gmail.com', 'phone': '0771234567', 'status': 'Active'},
    {'id': 'STU002', 'name': 'Kasun Silva', 'email': 'kasun@gmail.com', 'phone': '0772345678', 'status': 'Active'},
    {'id': 'STU003', 'name': 'Amal Fernando', 'email': 'amal@gmail.com', 'phone': '0773456789', 'status': 'Active'},
    {'id': 'STU004', 'name': 'Saman Kumara', 'email': 'saman@gmail.com', 'phone': '0774567890', 'status': 'Active'},
  ];

  // Open Add or Edit Member screen
  void openMemberScreen({Map<String, dynamic>? member}) async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => AddMemberScreen(
          existingIds: members.map((m) => m['id'] as String).toList(),
          member: member,
        ),
      ),
    );

    if (result != null) {
      setState(() {
        if (result['action'] == 'delete') {
          members.removeWhere((m) => m['id'] == result['id']);
        } else if (member == null) {
          members.add(result);
        } else {
          int index = members.indexWhere((m) => m['id'] == member['id']);

          if (index != -1) {
            members[index] = result;
          }
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {

    // Filter members by name or student ID
    List<Map<String, dynamic>> filteredMembers = members.where((member) {
      return member['name'].toString().toLowerCase().contains(searchText.toLowerCase()) ||
          member['id'].toString().toLowerCase().contains(searchText.toLowerCase());
    }).toList();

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
              onChanged: (value) {
                setState(() {
                  searchText = value;
                });
              },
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
              child: filteredMembers.isEmpty
                  ? const Center(
                child: Text('No members found'),
              )
                  : ListView.builder(
                itemCount: filteredMembers.length,
                itemBuilder: (context, index) {
                  return memberItem(filteredMembers[index]);
                },
              ),
            ),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () => openMemberScreen(),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  // Member item
  Widget memberItem(Map<String, dynamic> member) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),

      child: InkWell(
        onTap: () => openMemberScreen(member: member),
        borderRadius: BorderRadius.circular(12),

        child: Padding(
          padding: const EdgeInsets.all(14),

          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const CircleAvatar(
                backgroundColor: Colors.blue,
                child: Icon(Icons.person, color: Colors.white),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Text(
                      member['name'].toString(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      'Student ID: ${member['id']}',
                      style: const TextStyle(color: Colors.grey),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      'Email: ${member['email']}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 5),

                    Text(
                      'Phone: ${member['phone']}',
                    ),

                    const SizedBox(height: 8),

                    Text(
                      member['status'],
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
