import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DiscussionPage extends StatefulWidget {
  final String groupId;      // Group ID to filter questions
  final String instructorId; // Current instructor's ID

  const DiscussionPage({
    super.key,
    required this.groupId,
    required this.instructorId,
  });

  @override
  State<DiscussionPage> createState() =>
      _InstructorDiscussionPageState();
}

class _InstructorDiscussionPageState extends State<DiscussionPage> {
  final SupabaseClient supabase = Supabase.instance.client;

  // Stream of questions for this group
  Stream<List<Map<String, dynamic>>> get _questionsStream => supabase
      .from('questions')
      .stream(primaryKey: ['id'])
      .eq('group_id', widget.groupId)
      .order('asked_at', ascending: false);

  // Cache for student names
  final Map<String, String> _studentNamesCache = {};

  // Fetch student name from profiles table
  Future<String> _getStudentName(String studentId) async {
    if (_studentNamesCache.containsKey(studentId)) {
      return _studentNamesCache[studentId]!;
    }

    final profile = await supabase
        .from('profiles')
        .select('name')
        .eq('id', studentId)
        .maybeSingle();

    final name = profile?['name'] ?? "Unknown Student";
    _studentNamesCache[studentId] = name;
    return name;
  }

  // Reply to a question
  Future<void> _replyToQuestion(Map<String, dynamic> question) async {
    final controller = TextEditingController(text: question['answer'] ?? "");

    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Reply to Question"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: "Type your reply"),
          maxLines: 4,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text("Send Reply"),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      // Update Supabase table
      await supabase.from('questions').update({
        'answer': result,
        'answered_at': DateTime.now().toIso8601String(),
        'instructor_id': widget.instructorId,
        'status': 'answered',
      }).eq('id', question['id']);
    }
  }

String formatDate(dynamic dt) {
  if (dt == null) return '';
  final raw = dt.toString();
  // If the string is too short or empty, just return it as is!
  if (raw.trim().isEmpty || raw.length < 10) return raw;
  try {
    final date = DateTime.parse(raw);
    return "${date.year}-${date.month.toString().padLeft(2,'0')}-${date.day.toString().padLeft(2,'0')} "
           "${date.hour.toString().padLeft(2,'0')}:${date.minute.toString().padLeft(2,'0')}";
  } catch (_) {
    // If parsing fails, still do NOT try any index or substring!
    return raw;
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Instructor Discussion"),
        backgroundColor: Colors.black87,
        foregroundColor: Colors.white,
      ),
      backgroundColor: Colors.black,
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _questionsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          final questions = snapshot.data ?? [];
          if (questions.isEmpty) {
            return const Center(child: Text("No questions asked yet."));
          }
     
          return ListView.builder(
            itemCount: questions.length,
            itemBuilder: (context, index) {
              final question = questions[index];
              final studentId = question['student_id']?.toString() ?? '';
              final answer = question['answer'] ?? '';
              final askedAt = formatDate(question['asked_at']);
             print("DEBUG asked_at raw value: ${question['asked_at']}");

              return FutureBuilder<String>(
                future: studentId.isNotEmpty
                    ? _getStudentName(studentId)
                    : Future.value("Unknown Student"),
                builder: (context, nameSnap) {
                  final studentName = nameSnap.data ?? "Unknown Student";

                  return Card(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    color: Colors.grey[850],
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    child: ListTile(
                      title: Text(studentName,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(question['question'] ?? '',
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 14)),
                          const SizedBox(height: 4),
                          Text("Asked at: $askedAt",
                              style: const TextStyle(
                                  color: Colors.orangeAccent, fontSize: 12)),
                          if (answer.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                "Reply: $answer",
                                style: const TextStyle(
                                    color: Colors.greenAccent,
                                    fontStyle: FontStyle.italic),
                              ),
                            ),
                        ],
                      ),
                      trailing: ElevatedButton(
                        onPressed: () => _replyToQuestion(question),
                        child: Text(answer.isEmpty ? "Reply" : "Edit Reply"),
                      ),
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
