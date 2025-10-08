import 'package:flutter/material.dart';
import 'package:learning_app/auth/login_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://xdnhwdmhugbxmwkuvusy.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inhkbmh3ZG1odWdieG13a3V2dXN5Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTY3MTU1MzQsImV4cCI6MjA3MjI5MTUzNH0.mcecK6p-jorJPdKLiY6xRAEhQQJDt-Z1rjXKfUQtgMQ',
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    
    final user = Supabase.instance.client.auth.currentUser;
    final studentId = user?.id ?? '';
    return MaterialApp(
      title: 'Learning App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.deepOrange,
        brightness: Brightness.light,
      ),
      home: LoginScreen()
    );
  }
}
