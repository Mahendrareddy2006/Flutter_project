import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:learning_app/instructor/schedule_cards.dart';
import 'package:learning_app/instructor/discussion_screen.dart';
import 'package:learning_app/instructor/group_screen.dart';
import 'package:learning_app/instructor/submission_page.dart';

class InstructorHomeScreen extends StatefulWidget {
  const InstructorHomeScreen({super.key});

  @override
  State<InstructorHomeScreen> createState() => _InstructorHomeScreenState();
}

class _InstructorHomeScreenState extends State<InstructorHomeScreen> {
  final SupabaseClient supabase = Supabase.instance.client;
  late Stream<List<Map<String, dynamic>>> scheduleStream;

  int _currentIndex = 0;
  late final List<Widget> _screens;
  final user = Supabase.instance.client.auth.currentUser;

  @override
  void initState() {
    super.initState();

    // ✅ Proper date range filter for today
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);

    scheduleStream = supabase
        .from('schedule')
        .stream(primaryKey: ['id'])
        .gte('created_at', startOfDay.toIso8601String())
        .order('time', ascending: true);

    // ✅ Screens for bottom navigation
    _screens = [
      _buildHomeContent(),
      const InstructorGroupsScreen(),
      user == null
          ? const Scaffold(body: Center(child: Text("Not logged in")))
          : DiscussionPage(
              groupId: '4e52dfca-1f94-42cf-93b6-04fd20ee212d',
              instructorId: user!.id,
            ),
      InstructorSubmissionsOverview(instructorId: user!.id),
    ];
  }

  static const List<String> _types = [
    'Homework',
    'Project',
    'Assignment',
    'Test',
    'Other'
  ];

  static const Map<String, Color> _colorNameMap = {
    'red': Colors.red,
    'blue': Colors.blue,
    'orange': Colors.orange,
    'green': Colors.green,
    'deeporange': Colors.deepOrange,
    'purple': Colors.purple,
    'pink': Colors.pink,
  };

  Future<void> _editScheduleDialog([Map<String, dynamic>? existing]) async {
    String type = existing?['type'] ?? _types.first;
    final titleController = TextEditingController(text: existing?['title']);
    final hallController = TextEditingController(text: existing?['hall']);
    final timeController = TextEditingController(text: existing?['time']);
    String colorName = existing?['color'] ?? 'blue';

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit Schedule"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: type,
                items: _types
                    .map((e) =>
                        DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (val) => type = val ?? type,
                decoration: const InputDecoration(labelText: 'Type'),
              ),
              TextField(
                controller: titleController,
                decoration:
                    const InputDecoration(labelText: 'Title'),
              ),
              TextField(
                controller: timeController,
                decoration: const InputDecoration(
                    labelText: 'Time (e.g. 5 days left, 9 hours left)'),
              ),
              TextField(
                controller: hallController,
                decoration:
                    const InputDecoration(labelText: 'Hall / Location'),
              ),
              DropdownButtonFormField<String>(
                value: colorName,
                items: _colorNameMap.keys
                    .map((e) => DropdownMenuItem(
                        value: e, child: Text(e)))
                    .toList(),
                onChanged: (val) => colorName = val ?? colorName,
                decoration: const InputDecoration(labelText: 'Color'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () => Navigator.pop(context, false),
          ),
          ElevatedButton(
            child: const Text("Save"),
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );

    if (result == true) {
      final map = {
        'type': type,
        'title': titleController.text.trim(),
        'time': timeController.text.trim(),
        'hall': hallController.text.trim(),
        'color': colorName,
        'created_at': DateTime.now().toIso8601String(),
      };

      if (existing == null) {
        await supabase.from('schedule').insert(map);
      } else {
        await supabase
            .from('schedule')
            .update(map)
            .eq('id', existing['id']);
      }
    }
  }

  // ✅ Extracted home screen body into a widget (used in _screens list)
  Widget _buildHomeContent() {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Instructor Home"),
        elevation: 1,
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 10),
            const ScheduleCards(),
            const SizedBox(height: 12),
            Image.asset(
              "assets/generated-image (1).png",
              height: 240,
              fit: BoxFit.cover,
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.edit, color: Colors.white),
                  label: const Text(
                    "Add Schedule",
                    style: TextStyle(color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrange,
                  ),
                  onPressed: () => _editScheduleDialog(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.deepOrange,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_filled), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.group), label: "Groups"),
          BottomNavigationBarItem(icon: Icon(Icons.forum), label: "Discussions"),
          BottomNavigationBarItem(icon: Icon(Icons.subject), label: "Submissions"),
        ],
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}
