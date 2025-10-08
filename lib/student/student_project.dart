import 'package:flutter/material.dart';
import 'package:learning_app/student/submissions_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MyProjects extends StatefulWidget {
  final String studentId;

  const MyProjects({super.key, required this.studentId});

  @override
  State<MyProjects> createState() => _MyProjectsState();
}

class _MyProjectsState extends State<MyProjects> {
  final SupabaseClient supabase = Supabase.instance.client;

  String _getStatusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return '🟢 Completed';
      case 'in progress':
        return '🟡 In Progress';
      case 'submitted':
        return '🔵 Submitted';
      default:
        return '🔴 Pending';
    }
  }

  Future<void> _showSubmissionDialog(String projectName) async {
    final linkController = TextEditingController();
    final user = supabase.auth.currentUser;
    if (user == null) return;

    // Fetch the student's group ID
    final response = await supabase
        .from('group_members')
        .select('group_id')
        .eq('student_id', user.id)
        .maybeSingle();

    final groupIdRaw = response?['group_id'];
    if (groupIdRaw == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No group found for this student")),
        );
      }
      return;
    }
    final groupId = groupIdRaw.toString();

    // Show GitHub submission dialog
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Submit for Project: $projectName"),
        content: TextField(
          controller: linkController,
          decoration: const InputDecoration(
            labelText: "GitHub Link",
            hintText: "Enter your GitHub project link here",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Send"),
          ),
        ],
      ),
    );

    if (result == true && linkController.text.trim().isNotEmpty) {
      final githubLink = linkController.text.trim();

      // Insert submission record
      await supabase.from('submissions').insert({
        'student_id': user.id,
        'group_id': groupId,
        'project_name': projectName,
        'github_link': githubLink,
        'submitted_at': DateTime.now().toIso8601String(),
      });

      // Update project status
      await supabase
          .from('projects')
          .update({'status': 'submitted'})
          .eq('group_id', groupId)
          .eq('title', projectName);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Submission successful!")),
        );
      }
    } else if (result == true) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please enter a GitHub link")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;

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
      body: FutureBuilder(
        future: supabase
            .from('group_members')
            .select('group_id')
            .eq('student_id', widget.studentId)
            .maybeSingle(),
        builder: (context, groupSnap) {
          // Show exact Future error on UI
          if (groupSnap.hasError) {
            return Center(
              child: Text('Error fetching group: ${groupSnap.error}', style: const TextStyle(color: Colors.red)),
            );
          }

          if (groupSnap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!groupSnap.hasData || groupSnap.data == null) {
            return const Center(
              child: Text(
                "You haven't joined any group yet.",
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            );
          }

          final rawGroupId = groupSnap.data!['group_id'];
          if (rawGroupId == null) {
            return const Center(
              child: Text(
                "You haven't joined any group yet.",
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
            );
          }
          final groupId = rawGroupId.toString();

          return StreamBuilder<List<Map<String, dynamic>>>(
            stream: supabase
                .from('projects')
                .stream(primaryKey: ['id'])
                .eq('group_id', groupId)
                .order('deadline', ascending: true),
            builder: (context, snapshot) {
              // Show exact Stream error on UI
              if (snapshot.hasError) {
                return Center(
                  child: Text('Error fetching projects: ${snapshot.error}', style: const TextStyle(color: Colors.red)),
                );
              }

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
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 14),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              "Deadline: $deadline",
                              style: const TextStyle(
                                  color: Colors.orangeAccent, fontSize: 13),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _getStatusLabel(status),
                              style: const TextStyle(fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      onTap: () => _showSubmissionDialog(title),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepOrange,
        child: const Icon(Icons.subject, size: 30),
        onPressed: () {
          if (user != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SubmissionsPage(studentId: user.id),
              ),
            );
          }
        },
      ),
    );
  }
}

