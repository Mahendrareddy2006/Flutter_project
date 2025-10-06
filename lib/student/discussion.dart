import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class QAPage extends StatefulWidget {
  final String groupId; // Pass the current group ID

  const QAPage({super.key, required this.groupId});

  @override
  State<QAPage> createState() => _QAPageState();
}

class _QAPageState extends State<QAPage> {
  final TextEditingController _questionController = TextEditingController();
  final SupabaseClient supabase = Supabase.instance.client;

  // Get student ID from SharedPreferences (or Supabase auth)
  Future<String?> getStudentIdFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("studentID");
  }

  // Post question to Supabase
  Future<void> _postQuestion() async {
    final questionText = _questionController.text.trim();
    if (questionText.isEmpty) return;

    final user = supabase.auth.currentUser;
    if (user == null) {
      print("No user logged in!");
      return;
    }

    final studentID = await getStudentIdFromPrefs();
    if (studentID == null || studentID.isEmpty) {
      print('Student ID is missing');
      return;
    }

    // Insert question including group_id
    await supabase.from("questions").insert({
      "question": questionText,
      "student_id": studentID,
      "group_id": widget.groupId, // ✅ Add group_id
      "status": "pending",
    });

    _questionController.clear();
  }

  // Display readable status
  String _getStatusText(String status) {
    switch (status) {
      case "answered":
        return "✅ Answered";
      case "pending":
        return "⏳ Waiting for reply...";
      case "closed":
        return "❌ Closed";
      default:
        return "ℹ️ Unknown";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("My Discussions")),
      body: Column(
        children: [
          // Input Box for asking questions
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _questionController,
                    decoration: const InputDecoration(
                      hintText: "Ask your questions...",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: _postQuestion,
                ),
              ],
            ),
          ),

          // List of Questions
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: supabase
                  .from("questions")
                  .stream(primaryKey: ["id"])
                  .eq('group_id', widget.groupId) // ✅ Filter by group
                  .order("asked_at", ascending: false),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final questions = snapshot.data!;
                if (questions.isEmpty) {
                  return const Center(
                    child: Text(
                      "No questions asked yet.",
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: questions.length,
                  itemBuilder: (context, index) {
                    final q = questions[index];
                    final status = q["status"] ?? "pending";

                    return Card(
                      margin: const EdgeInsets.all(8),
                      child: ListTile(
                        title: Text(q["question"] ?? ""),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Status: ${_getStatusText(status)}"),
                            if (status == "answered" && q["answer"] != null)
                              Text("Reply: ${q["answer"]}"),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
