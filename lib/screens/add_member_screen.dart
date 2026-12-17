
import 'package:flutter/material.dart';

class AddMemberScreen extends StatefulWidget {
  final List<String> existingIds;
  final Map<String, dynamic>? member;

  const AddMemberScreen({
    super.key,
    required this.existingIds,
    this.member,
  });

  @override
  State<AddMemberScreen> createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends State<AddMemberScreen> {
  final studentId = TextEditingController();
  final name = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();

  @override
  void initState() {
    super.initState();

    if (widget.member != null) {
      studentId.text = widget.member!['id'];
      name.text = widget.member!['name'];
      email.text = widget.member!['email'];
      phone.text = widget.member!['phone'];
    }
  }

  void saveMember() {
    if (studentId.text.trim().isEmpty ||
        name.text.trim().isEmpty ||
        email.text.trim().isEmpty ||
        phone.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    String id = studentId.text.trim();

    if (widget.existingIds.contains(id) && id != widget.member?['id']) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Student ID already exists')),
      );
      return;
    }

    Navigator.pop(context, {
      'id': id,
      'name': name.text.trim(),
      'email': email.text.trim(),
      'phone': phone.text.trim(),
      'status': widget.member?['status'] ?? 'Active',
    });
  }

  void deleteMember() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Member'),
        content: const Text('Are you sure you want to delete this member?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      Navigator.pop(context, {
        'action': 'delete',
        'id': widget.member!['id'],
      });
    }
  }

  @override
  void dispose() {
    studentId.dispose();
    name.dispose();
    email.dispose();
    phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isEditing = widget.member != null;

    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        title: Text(isEditing ? 'Edit Member' : 'Add New Member'),
        centerTitle: true,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const Text(
                'Member Information',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              const Text('Student ID'),
              const SizedBox(height: 8),
              TextField(
                controller: studentId,
                decoration: InputDecoration(
                  hintText: 'Enter student ID',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              const Text('Full Name'),
              const SizedBox(height: 8),
              TextField(
                controller: name,
                decoration: InputDecoration(
                  hintText: 'Enter full name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              const Text('Email'),
              const SizedBox(height: 8),
              TextField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  hintText: 'Enter email address',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              const Text('Phone Number'),
              const SizedBox(height: 8),
              TextField(
                controller: phone,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  hintText: 'Enter phone number',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: saveMember,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(
                    isEditing ? 'Save Changes' : 'Add Member',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),

              if (isEditing) ...[
                const SizedBox(height: 10),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: deleteMember,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Delete Member'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
