import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class InstructorSubmissionsOverview extends StatefulWidget {
  final String instructorId;

  const InstructorSubmissionsOverview({super.key, required this.instructorId});

  @override
  State<InstructorSubmissionsOverview> createState() => _InstructorSubmissionsOverviewState();
}

class _InstructorSubmissionsOverviewState extends State<InstructorSubmissionsOverview> {
  final SupabaseClient supabase = Supabase.instance.client;

  // Stream to get students who have submissions, their group names and submission status
Stream<List<Map<String, dynamic>>> get _studentsStream => supabase
  .from('submissions')
  .stream(primaryKey: ['id'])
  .order('submitted_at', ascending: false);


  // Helper to get user name for a student id
  Future<String> _getStudentName(String studentId) async {
    final userProfile = await supabase.from('profiles').select('name').eq('id', studentId).maybeSingle();
    return userProfile?['name'] ?? "Unknown Student";
  }

  // Helper to get group name when group_id may be missing or be a scalar id
  Future<String> _getGroupName(dynamic groupField) async {
    try {
      if (groupField == null) return 'No Group';
      // If the field is already an object with a name
      if (groupField is Map && groupField['name'] != null) return groupField['name'];
      // If it's a scalar id, fetch the group
      final groupId = groupField is String ? groupField : groupField.toString();
      final group = await supabase.from('groups').select('name').eq('id', groupId).maybeSingle();
      return group?['name'] ?? 'No Group';
    } catch (_) {
      return 'No Group';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Submissions',style: TextStyle(color: Colors.white),),
        backgroundColor: Colors.black87,
      ),
      backgroundColor: Colors.grey[900],
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _studentsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final students = snapshot.data ?? [];
          if (students.isEmpty) {
            return const Center(
                child: Text('No submissions found.', style: TextStyle(color: Colors.white70)));
          }

          return ListView.builder(
            itemCount: students.length,
            itemBuilder: (context, index) {
              final student = students[index];
              final studentId = student['student_id'];
              final group = student['group_id'];
              final statusRaw = student['status'];
              final status = (statusRaw is String && statusRaw.isNotEmpty) ? statusRaw : 'pending';

              return FutureBuilder<List<dynamic>>(
                future: Future.wait([_getStudentName(studentId), _getGroupName(group)]),
                builder: (context, nameSnap) {
                  final data = nameSnap.data;
                  final studentName = data != null && data.isNotEmpty ? (data[0] as String) : 'Unknown Student';
                  final groupName = data != null && data.length > 1 ? (data[1] as String) : 'No Group';

                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    color: Colors.grey[850],
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    child: ListTile(
                      title: Text('Group: $groupName', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      subtitle: Text('Name: $studentName\nStatus: ${status[0].toUpperCase()}${status.substring(1)}',
                        style: const TextStyle(color: Colors.orangeAccent)),
                      onTap: () {
                        // Navigate or show the detailed submission page for this student
                        Navigator.push(context, MaterialPageRoute(
                          builder: (_) => InstructorSubmissionsPage(studentId: studentId)
                        ));
                      },
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}


// 2. The detailed submissions page for a student


class InstructorSubmissionsPage extends StatelessWidget {
  final String studentId;

  const InstructorSubmissionsPage({super.key, required this.studentId});

  String formatDate(dynamic dt) {
    if (dt == null) return '';
    try {
      final date = DateTime.parse(dt.toString());
      return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} "
          "${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}";
    } catch (_) {
      return dt.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Submissions Detail',style: TextStyle(color: Colors.white),),
        backgroundColor: Colors.black87,
      ),
      backgroundColor: Colors.grey[900],
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: supabase
            .from('submissions')
            .stream(primaryKey: ['id'])
            .eq('student_id', studentId)
            .order('submitted_at', ascending: false),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final submissions = snapshot.data ?? [];
          if (submissions.isEmpty) {
            return const Center(
              child: Text('No submissions yet.', style: TextStyle(color: Colors.white70)),
            );
          }
          return ListView.builder(
            itemCount: submissions.length,
            itemBuilder: (context, index) {
              final sub = submissions[index];
              final submissionId = sub['id'];
              final projectName = sub['project_name'] ?? "Untitled Project";
              final githubLink = sub['github_link'] ?? "No link";
              final status = sub['status'] ?? 'pending';
              final existingFeedback = sub['feedback'] ?? '';
              final submittedAt = sub['submitted_at'];
              final formattedDate = formatDate(submittedAt);


              return Card(
                color: const Color(0xFF1E1E1E),
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  title: Text(
                    projectName,
                    style: const TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: () async {
                          final url = Uri.tryParse(githubLink);
                          if (url != null && await canLaunchUrl(url)) {
                            await launchUrl(url, mode: LaunchMode.externalApplication);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Could not launch URL")),
                            );
                          }
                        },
                        child: Text(
                          'GitHub: $githubLink',
                          style: const TextStyle(
                            color: Colors.blueAccent,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                      Text('Status: ${status[0].toUpperCase()}${status.substring(1)}',
                          style: const TextStyle(color: Colors.orangeAccent)),
                      Text('Submitted at: $formattedDate', style: const TextStyle(color: Colors.orangeAccent)),
                      const SizedBox(height: 6),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(255, 254, 70, 14),
                        ),
                        child: Text(existingFeedback.isEmpty ? 'Give Feedback' : 'Edit Feedback',style: TextStyle(color: Colors.white),),
                        onPressed: () async {
                          final feedbackController =
                              TextEditingController(text: existingFeedback);

                          final result = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text("Provide Feedback"),
                              content: TextField(
                                controller: feedbackController,
                                decoration: const InputDecoration(
                                  labelText: "Feedback",
                                ),
                                maxLines: 3,
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context, false),
                                  child: const Text("Cancel"),
                                ),
                                ElevatedButton(
                                  onPressed: () =>
                                      Navigator.pop(context, true),
                                  child: const Text("Send"),
                                ),
                              ],
                            ),
                          );

                          if (result == true) {
                            final text = feedbackController.text.trim();
                            await supabase
                                .from('submissions')
                                .update({'feedback': text})
                                .eq('id', submissionId);

                            // ignore: use_build_context_synchronously
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text(
                                      text.isEmpty
                                        ? "Feedback removed."
                                        : "Feedback sent!")),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

