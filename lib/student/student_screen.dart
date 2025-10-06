import 'package:flutter/material.dart';
import 'package:learning_app/student/discussion.dart';
import 'package:learning_app/student/course.dart';
import 'package:learning_app/student/playground.dart';
import 'package:learning_app/student/student_profile.dart';
import 'package:learning_app/student/student_project.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  int _currentIndex = 0;

  Future<List<Map<String, dynamic>>> fetchSchedule() async {
    final response = await Supabase.instance.client
        .from('schedule')
        .select()
        .order('created_at', ascending: true);

    // Safe casting to List<Map<String, dynamic>>
    return List<Map<String, dynamic>>.from(response);
  }

  final user = Supabase.instance.client.auth.currentUser;
Map<String, dynamic>? response;
String? groupId;

@override
void initState() {
  super.initState();
  _fetchGroupId();
}

Future<void> _fetchGroupId() async {
  response = await Supabase.instance.client
      .from('group_members')
      .select('group_id')
      .eq('student_id', user!.id)
      .maybeSingle();

  setState(() {
    groupId = response?['group_id'];
  });
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF0C1B3A),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children:  [
            Text(
              "Your Schedule",
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              "Today",
              style: TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                  fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10,)
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person, color: Colors.white),
            onPressed: () {Navigator.push(context, MaterialPageRoute(builder: (context)=>ProfilePage()));},
          ),
          IconButton(
            icon: const Icon(Icons.message_rounded, color: Colors.white),
            onPressed: () {
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _schedulePage(),
          MyProjectScreen(),
          Playground(),
          QAPage(groupId: groupId ?? '')
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        selectedItemColor: const Color(0xFF6C63FF),
        unselectedItemColor: Colors.grey,
        backgroundColor: const Color(0xFF0C1B3A),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.flag), label: "My Projects"),
          BottomNavigationBarItem(
              icon: Icon(Icons.extension), label: "Playground"),
          BottomNavigationBarItem(icon: Icon(Icons.book), label: "Discussions"),
        ],
      ),
    );
  }

  Widget _schedulePage() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: fetchSchedule(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
              child: Text("Error: ${snapshot.error}",
                  style: const TextStyle(color: Colors.red)));
        }

        final data = snapshot.data ?? [];

        if (data.isEmpty) {
          return const Center(
              child: Text("No schedule available",
                  style: TextStyle(color: Colors.black)));
        }

        return Padding(
          padding: const EdgeInsets.only(top: 16),
          child:Column(
  children: [
    SizedBox(
      height: 180, // height for the horizontal list
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(16),
        itemCount: data.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final item = data[index];
          return _buildScheduleCard(
            item['type'] ?? "N/A",
            item['title'] ?? "N/A",
            item['time'] ?? "N/A",
            item['hall'] ?? "N/A",
            _mapColor(item['color'] ?? "grey"),
          );
        },
      ),
    ),
    const SizedBox(height: 16), // space between list and image
    Image.asset(
      "assets/generated-image (1).png",
      height: 240,
      fit: BoxFit.cover,
    ),
    const SizedBox(height: 12),
    const Text(
      "Trust Us!",
      style: TextStyle(
          fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
    ),
    const SizedBox(height: 6),
    const Text(
      "Spending time solving problems or practicing now is a smart move",
      textAlign: TextAlign.center,
      style: TextStyle(color: Colors.black54, fontSize: 14),
    ),
  ],
)

        );
      },
    );
  }

  Widget _buildScheduleCard(
      String type, String title, String time, String hall, Color dotColor) {
    return Container(
      width: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFF6C63FF), width: 2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(type.toUpperCase(),
                    style: const TextStyle(
                        color: Color(0xFF6C63FF),
                        fontWeight: FontWeight.bold,
                        fontSize: 12)),
                const Spacer(),
                Icon(Icons.circle, color: dotColor, size: 12),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black),
            ),
            const SizedBox(height: 8),
            Text(
              time,
              style: const TextStyle(color: Colors.black87, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Text(
              hall,
              style: const TextStyle(color: Colors.black54, fontSize: 12),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Color _mapColor(String colorName) {
    switch (colorName.toLowerCase()) {
      case "green":
        return Colors.green;
      case "orange":
        return Colors.orange;
      case "blue":
        return Colors.blue;
      case "red":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
