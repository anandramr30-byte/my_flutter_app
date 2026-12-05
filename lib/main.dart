import 'package:flutter/material.dart';

void main() {
  runApp(const MyCameraApp());
}

class MyCameraApp extends StatelessWidget {
  const MyCameraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Camera App',
      home: Scaffold(
        appBar: AppBar(
          title: const Text('My Camera App'),
        ),
        body: const Center(
          child: Text(
            'पहली स्क्रीन तैयार है!',
            style: TextStyle(fontSize: 20),
          ),
        ),
      ),
    );
  }
}

