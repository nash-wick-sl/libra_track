
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/database_helper.dart';
import 'add_member_screen.dart';

class MembersScreen extends StatefulWidget {
  const MembersScreen({super.key});

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  final ApiService apiService = ApiService();
  final DatabaseHelper database = DatabaseHelper();

  String searchText = '';
  List<Map<String, dynamic>> members = [];
  bool isLoading = true;
  bool isOffline = false;

  @override
  void initState() {
    super.initState();
    loadMembers();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> loadMembers() async {
    try {
      // Get members from the backend and save them in SQLite.
      final data = await apiService.getData('/api/members');

      await database.saveMembers(
        List<Map<String, dynamic>>.from(data),
      );

      members = List<Map<String, dynamic>>.from(data);
      isOffline = false;
    } catch (e) {
      // Load previously saved members if the backend is unavailable.
      members = await database.getMembers();
      isOffline = true;
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });

    if (isOffline) {
      showMessage(
        members.isEmpty
            ? 'No saved members available offline'
            : 'Showing saved members offline',
      );
    }
  }

  Future<void> openMemberScreen({Map<String, dynamic>? member}) async {
    // Prevent adding, editing or deleting members while offline.
    if (isOffline) {
      showMessage('You cannot change members while offline');
      return;
    }

    // Open the form for adding a new member or editing an existing one.
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => AddMemberScreen(
          existingIds: members.map((m) => m['id'] as String).toList(),
          member: member,
        ),
      ),
    );

    if (!mounted || result == null) return;

    try {
      String message;

      // Send the selected member operation to the backend.
      if (result['action'] == 'delete') {
        await apiService.deleteData('/api/members/${result['id']}');
        message = 'Member deleted successfully';
      } else if (member == null) {
        await apiService.postData('/api/members', result);
        message = 'Member added successfully';
      } else {
        await apiService.putData('/api/members/${member['id']}', {
          'name': result['name'],
          'email': result['email'],
          'phone': result['phone'],
          'status': result['status'],
        });
        message = 'Member updated successfully';
      }

      await loadMembers();

      if (mounted) showMessage(message);
    } catch (e) {
      if (mounted) showMessage('Operation failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Filter members using their name or student ID.
    final query = searchText.toLowerCase();

    final filteredMembers = members.where((member) {
      return member['name'].toString().toLowerCase().contains(query) ||
          member['id'].toString().toLowerCase().contains(query);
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
            if (isOffline)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                margin: const EdgeInsets.only(bottom: 12),
                color: Colors.orange[100],
                child: const Text(
                  'Offline mode - Showing saved members',
                  textAlign: TextAlign.center,
                ),
              ),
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
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filteredMembers.isEmpty
                  ? const Center(child: Text('No members found'))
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
      floatingActionButton: isOffline
          ? null
          : FloatingActionButton(
        onPressed: () => openMemberScreen(),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  // Display the member's details in a reusable card.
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
                    Text('Phone: ${member['phone']}'),
                    const SizedBox(height: 8),
                    Text(
                      member['status'].toString(),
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
