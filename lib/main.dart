import 'package:flutter/material.dart';
import 'package:learning_app/instructor/discussion_screen.dart';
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

    return MaterialApp(
      home: user == null
          ? const Scaffold(body: Center(child: Text("Not logged in")))
          : DiscussionPage(
              groupId: '4e52dfca-1f94-42cf-93b6-04fd20ee212d',       
              instructorId: user.id,          
            ),
    );
  }
}
