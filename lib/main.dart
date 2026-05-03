import 'package:flutter/material.dart';
import 'package:flutter_job_mailer/app_theme.dart';
import 'package:flutter_job_mailer/home_screen.dart'; 

void main() {
  runApp(const JobMailerApp());
}

class JobMailerApp extends StatelessWidget {
  const JobMailerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FlutterHire — Job Mailer',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const HomeScreen(),
    );
  }
}
