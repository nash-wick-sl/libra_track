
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

    // Load the existing member details when editing a member.
    if (widget.member != null) {
      studentId.text = widget.member!['id'];
      name.text = widget.member!['name'];
      email.text = widget.member!['email'];
      phone.text = widget.member!['phone'];
    }
  }

  // Displays a message at the bottom of the screen.
  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void saveMember() {
    // Check that all required fields have been filled in.
    if (studentId.text.trim().isEmpty ||
        name.text.trim().isEmpty ||
        email.text.trim().isEmpty ||
        phone.text.trim().isEmpty) {
      showMessage('Please fill all fields');
      return;
    }

    String id = studentId.text.trim();

    // Prevent two members from having the same student ID.
    if (widget.existingIds.contains(id) && id != widget.member?['id']) {
      showMessage('Student ID already exists');
      return;
    }

    // Return the member details to the Members screen.
    Navigator.pop(context, {
      'id': id,
      'name': name.text.trim(),
      'email': email.text.trim(),
      'phone': phone.text.trim(),
      'status': widget.member?['status'] ?? 'Active',
    });
  }

  Future<void> deleteMember() async {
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

  // Reusable text field for the member information.
  Widget memberField(
      String label,
      TextEditingController controller,
      String hint, {
        TextInputType keyboardType = TextInputType.text,
        bool readOnly = false,
      }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          readOnly: readOnly,
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        const SizedBox(height: 15),
      ],
    );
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
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              memberField(
                'Student ID',
                studentId,
                'Enter student ID',
                readOnly: isEditing,
              ),
              memberField('Full Name', name, 'Enter full name'),
              memberField(
                'Email',
                email,
                'Enter email address',
                keyboardType: TextInputType.emailAddress,
              ),
              memberField(
                'Phone Number',
                phone,
                'Enter phone number',
                keyboardType: TextInputType.phone,
              ),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: saveMember,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(isEditing ? 'Save Changes' : 'Add Member'),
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
