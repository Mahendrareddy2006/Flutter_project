import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SubmissionsPage extends StatefulWidget {
  final String studentId;

  const SubmissionsPage({super.key, required this.studentId});

  @override
  State<SubmissionsPage> createState() => _SubmissionsPageState();
}

class _SubmissionsPageState extends State<SubmissionsPage> {
  final SupabaseClient supabase = Supabase.instance.client;

  // Stream submissions for this student
  Stream<List<Map<String, dynamic>>> get _submissionsStream => supabase
      .from('submissions')
      .stream(primaryKey: ['id'])
      .eq('student_id', widget.studentId)
      .order('submitted_at', ascending: false);

  // Fetch feedback for a submission (if any) from the backend
  Future<String?> _getFeedback(String submissionId) async {
    final res = await supabase
        .from('feedbacks') // Assuming feedbacks table with submission_id foreign key
        .select('feedback')
        .eq('submission_id', submissionId)
        .maybeSingle();

    return res?['feedback'];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Submissions"),
        backgroundColor: Colors.black87,
        foregroundColor: Colors.white,
      ),
      backgroundColor: Colors.grey[900],
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _submissionsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          final submissions = snapshot.data ?? [];
          if (submissions.isEmpty) {
            return const Center(
                child: Text("No submissions found.",
                    style: TextStyle(color: Colors.white70, fontSize: 16)));
          }
          return ListView.builder(
            itemCount: submissions.length,
            itemBuilder: (context, index) {
              final submission = submissions[index];
              final projectName = submission['project_name'] ?? "Untitled Project";
              final githubLink = submission['github_link'] ?? "No link provided";
              final status = submission['status'] ?? 'pending';
              final submissionId = submission['id'] ?? '';

              return Card(
                color: const Color(0xFF1E1E1E),
                margin:
                    const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0)),
                child: ListTile(
                  title: Text(
                    projectName,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("GitHub: $githubLink",
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                              decoration: TextDecoration.underline,
                            )),
                        const SizedBox(height: 6),
                        Text("Status: ${status[0].toUpperCase()}${status.substring(1)}",
                            style: TextStyle(
                                fontSize: 13,
                                color: status.toLowerCase() == 'submitted'
                                    ? Colors.blueAccent
                                    : Colors.orangeAccent)),
                      ],
                    ),
                  ),
trailing: ElevatedButton(
  child: const Text("Feedback"),
  onPressed: () {
    final feedback = submission['feedback'];
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Instructor Feedback",style: TextStyle(color: Colors.blueAccent),),
        content: Text(
          feedback ?? "No feedback given yet.",
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  },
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
