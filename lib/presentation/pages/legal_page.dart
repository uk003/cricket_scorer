import 'package:flutter/material.dart';

class LegalPage extends StatelessWidget {
  const LegalPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Legal")),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Privacy Policy",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              "This privacy policy governs your use of the software application Cricket Scorer created by UK Apps. The Application captures cricket match data as input by you. We do not collect personal identifiable information automatically.",
            ),
            SizedBox(height: 24),
            Text(
              "Terms of Service",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              "By using this application, you agree to not use it for unlawful purposes. The scoring data is stored securely using Firebase services.",
            ),
          ],
        ),
      ),
    );
  }
}
