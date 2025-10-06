import 'package:flutter/material.dart';
import 'package:learning_app/student/discussion.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MyProjects extends StatefulWidget {
  final String studentId; // Student ID from Supabase Auth

  const MyProjects({super.key, required this.studentId});

  @override
  State<MyProjects> createState() => _MyProjectsState();
}

class _MyProjectsState extends State<MyProjects> {
  final SupabaseClient supabase = Supabase.instance.client;

  String _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return '🟢 Completed';
      case 'in progress':
        return '🟡 In Progress';
      default:
        return '🔴 Pending';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        title: const Text(
          "My Assigned Projects",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),

      // StreamBuilder for real-time updates
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: supabase
            .from('projects')
            .stream(primaryKey: ['id'])
            .eq('student_id', widget.studentId)
            .order('deadline', ascending: true),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting ||
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final projects = snapshot.data!;
          if (projects.isEmpty) {
            return const Center(
              child: Text(
                "No projects assigned yet.",
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
            );
          }

          return ListView.builder(
            itemCount: projects.length,
            itemBuilder: (context, index) {
              final project = projects[index];
              final title = project['title'] ?? 'Untitled Project';
              final description =
                  project['description'] ?? 'No description provided.';
              final status = project['status'] ?? 'Pending';
              final deadline = project['deadline'] ?? 'No deadline';

              return Card(
                color: const Color(0xFF1E1E1E),
                margin:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  title: Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          description,
                          style:
                              const TextStyle(color: Colors.white70, fontSize: 14),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "Deadline: $deadline",
                          style: const TextStyle(
                              color: Colors.orangeAccent, fontSize: 13),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _getStatusColor(status),
                          style: const TextStyle(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
            floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepOrange,
        child: const Icon(Icons.chat_bubble, size: 30),
onPressed: () async {
  final user = Supabase.instance.client.auth.currentUser;
  final response = await Supabase.instance.client
      .from('group_members')
      .select('group_id')
      .eq('student_id', user!.id)
      .maybeSingle();

  final groupId = response?['group_id'];

  if (groupId != null) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QAPage(groupId: groupId),
      ),
    );
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("No group found for this student")),
    );
  }
},

      ),
    );
  }
}
