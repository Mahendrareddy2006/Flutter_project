import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class Course {
  final String name;
  final String url;
  const Course({required this.name, required this.url});
}

final List<Course> courses = [
  Course(name: 'Python PlayGround', url: 'https://www.programiz.com/python-programming/online-compiler/'),
  Course(name: 'Dart PlayGround', url: 'https://dartpad.dev/'),
  Course(name: 'C++', url: 'https://www.onlinegdb.com/online_c++_compiler'),
  
];

class Playground extends StatelessWidget {
  const Playground({super.key});

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Text(
              'Coading Practice',
              style: TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.bold),
            )
          ],
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        itemCount: courses.length,
        itemBuilder: (context, index) {
          final course = courses[index];
          return ListTile(
            title: Text(course.name),
            trailing: _buildLogoForCourse(course.name),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            tileColor: Colors.white,
            onTap: () => _launchURL(course.url),
          );
        },
        separatorBuilder: (_, __) => const SizedBox(height: 12),
      ),
      backgroundColor: Colors.grey.shade100,
      
    );
  }
}
Widget _buildLogoForCourse(String courseName) {
  switch(courseName) {
    case 'Python PlayGround':
      return  Image.asset(
  'assets/python-logo-png-720x340_7d6af8d1_transparent_202123.png.png',
  width: 80,
  height: 80,
);
    case 'Dart PlayGround':
      return Image.asset(
  'assets/dart-programming-language-logo-png_seeklogo-339178.webp',
  width: 60,
  height: 60,
);
    case 'C++':
      return Image.asset(
  'assets/C++-01.webp',
  width: 50,
  height: 50,
);
    default:
      return Icon(Icons.help_outline);
  }
}
