
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ApiTestScreen extends StatefulWidget {
  const ApiTestScreen({super.key});

  @override
  State<ApiTestScreen> createState() => _ApiTestScreenState();
}

class _ApiTestScreenState extends State<ApiTestScreen> {
  final ApiService apiService = ApiService();

  List books = [];
  String message = 'Press the button to test the API.';
  bool isLoading = false;

  // Sends a request to the backend to check the API connection.
  Future<void> testConnection() async {
    setState(() {
      isLoading = true;
      message = 'Connecting to server...';
    });

    try {
      // Get the book list from the backend.
      final result = await apiService.getData('/api/books');

      setState(() {
        books = result;
        message = 'Connected successfully! Found ${books.length} books.';
      });
    } catch (error) {
      // Display an error message if the connection fails.
      setState(() {
        message = 'Connection failed: $error';
      });
    }

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('API Connection Test'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: isLoading ? null : testConnection,
              child: const Text('Test API Connection'),
            ),
            const SizedBox(height: 16),
            // Display the books received from the API.
            Expanded(
              child: ListView.builder(
                itemCount: books.length,
                itemBuilder: (context, index) {
                  final book = books[index];

                  return ListTile(
                    title: Text(book['title'] ?? ''),
                    subtitle: Text(book['author'] ?? ''),
                    trailing: Text(book['id'] ?? ''),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
