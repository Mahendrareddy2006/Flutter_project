import 'dart:core';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class ProjectsScreen extends StatefulWidget {
  final String studentId;
  final String groupname;

  const ProjectsScreen({
    super.key,
    required this.studentId,
    required this.groupname,
  });

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  final SupabaseClient supabase = Supabase.instance.client;

  String _getStatusText(String status) {
    switch (status) {
      case 'assigned':
        return "📝 Assigned";
      case 'in_progress':
        return "🚀 In Progress";
      case 'completed':
        return "✅ Completed";
      case 'overdue':
        return "⏰ Overdue";
      default:
        return "ℹ️ Unknown";
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'assigned':
        return Colors.blue;
      case 'in_progress':
        return Colors.orange;
      case 'completed':
        return Colors.green;
      case 'overdue':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _refresh() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;

    if (user == null) {
      return const Center(child: Text("No student logged in"));
    }

    final projectStream = supabase
        .from('projects')
        .stream(primaryKey: ['id'])
        .eq('student_id', widget.studentId)
        .order('deadline', ascending: true);

    return Scaffold(
      appBar: AppBar(title: const Text("Assigned Projects")),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: projectStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final projects = snapshot.data ?? [];
          if (projects.isEmpty) {
            return const Center(child: Text("No Flutter projects assigned yet"));
          }

          return ListView.builder(
            itemCount: projects.length,
            itemBuilder: (context, index) {
              final project = projects[index];
              final status = project['status'] as String? ?? 'pending';
              final deadline = project['deadline'] != null
                  ? DateTime.tryParse(project['deadline'])
                  : null;

              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProjectDetailPage(project: project),
                    ),
                  );
                },
                child: Card(
                  margin: const EdgeInsets.all(8),
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    title: Text(
                      project['project_name'] ?? "Unnamed Project",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (project['description'] != null)
                          Text(project['description']),
                        const SizedBox(height: 6),
                        if (deadline != null)
                          Text(
                            "Deadline: ${deadline.toLocal().toString().split(' ')[0]}",
                            style: const TextStyle(fontSize: 14),
                          ),
                        const SizedBox(height: 4),
                        Text(
                          "Status: ${_getStatusText(status)}",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: _getStatusColor(status),
                          ),
                        ),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AddEditProjectPage(
                              studentId: widget.studentId,
                              project: project,
                              onSaved: _refresh,
                            ),
                          ),
                        );
                      },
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
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddEditProjectPage(
                studentId: widget.studentId,
                onSaved: _refresh,
              ),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class AddEditProjectPage extends StatefulWidget {
  final String studentId;
  final Map<String, dynamic>? project;
  final VoidCallback onSaved;

  const AddEditProjectPage({
    super.key,
    required this.studentId,
    this.project,
    required this.onSaved,
  });

  @override
  State<AddEditProjectPage> createState() => _AddEditProjectPageState();
}

class _AddEditProjectPageState extends State<AddEditProjectPage> {
  final _questionController = TextEditingController();
  final _linkController = TextEditingController();
  final _descController = TextEditingController();
  DateTime? _selectedDateTime;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.project != null) {
      _questionController.text = widget.project!['project_name'] ?? '';
      _linkController.text = widget.project!['submission_link'] ?? '';
      _descController.text = widget.project!['description'] ?? '';
      if (widget.project!['deadline'] != null) {
        _selectedDateTime = DateTime.tryParse(widget.project!['deadline']);
      }
    }
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      initialDate: _selectedDateTime ?? DateTime.now(),
    );
    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: _selectedDateTime != null
          ? TimeOfDay.fromDateTime(_selectedDateTime!)
          : TimeOfDay.now(),
    );
    if (time == null) return;

    setState(() {
      _selectedDateTime =
          DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _saveProject() async {
    if (_questionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Question is required")),
      );
      return;
    }

    setState(() => _loading = true);

    final data = {
      'student_id': widget.studentId,
      'project_name': _questionController.text.trim(),
      'submission_link': _linkController.text.trim(),
      'description': _descController.text.trim(),
      'deadline': _selectedDateTime?.toIso8601String(),
      'status': widget.project == null ? 'pending' : widget.project!['status'],
    };

    try {
      if (widget.project == null) {
        await Supabase.instance.client.from('projects').insert(data);
      } else {
        await Supabase.instance.client
            .from('projects')
            .update(data)
            .eq('id', widget.project!['id']);
      }

      widget.onSaved();
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error saving project: $e")),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _questionController.dispose();
    _linkController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.project != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Project' : 'Add Project'),
        backgroundColor: Colors.deepOrange,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: _questionController,
                decoration: const InputDecoration(labelText: "Question"),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _linkController,
                decoration: const InputDecoration(labelText: "Submission Link"),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _descController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: "Description"),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(_selectedDateTime == null
                        ? "No deadline selected"
                        : "Deadline: ${_selectedDateTime.toString()}"),
                  ),
                  TextButton(
                    onPressed: _pickDateTime,
                    child: const Text("Pick Deadline"),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _loading ? null : _saveProject,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrange,
                ),
                child: _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(isEditing ? 'Save Changes' : 'Add Project'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProjectDetailPage extends StatelessWidget {
  final Map<String, dynamic> project;

  const ProjectDetailPage({super.key, required this.project});

  Future<void> _launchURL(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      debugPrint('Could not launch URL: $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    final projectName = project['project_name'] ?? "Unnamed Project";
    final targetGroup = project['target_group'] ?? "No target group";
    final deadline = project['deadline'] ?? "No deadline set";
    final submissionForm = project['submission_link'] ?? "";
    final readingMaterial = project['reading_material'] ?? "";
    final status = project['status'] ?? "pending";

    Color statusColor;
    switch (status) {
      case 'assigned':
        statusColor = Colors.blue;
        break;
      case 'in_progress':
        statusColor = Colors.orange;
        break;
      case 'completed':
        statusColor = Colors.green;
        break;
      case 'overdue':
        statusColor = Colors.red;
        break;
      default:
        statusColor = Colors.grey;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Project Detail"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              projectName,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              targetGroup,
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w500, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.access_time, color: Colors.deepOrange),
                const SizedBox(width: 8),
                Text(
                  "Deadline: $deadline",
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if ((project['project_link'] ?? "").isNotEmpty)
              InkWell(
                onTap: () => _launchURL(project['project_link']),
                child: Text(
                  "📌 Project Link: ${project['project_link']}",
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            const SizedBox(height: 12),
            if (submissionForm.isNotEmpty) ...[
              const Text(
                "📌 Submission Form:",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              InkWell(
                onTap: () => _launchURL(submissionForm),
                child: Text(
                  submissionForm,
                  style: const TextStyle(
                      color: Colors.blue, decoration: TextDecoration.underline),
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (readingMaterial.isNotEmpty) ...[
              const Text(
                "📚 Reading Material:",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              InkWell(
                onTap: () => _launchURL(readingMaterial),
                child: Text(
                  readingMaterial,
                  style: const TextStyle(
                      color: Colors.blue, decoration: TextDecoration.underline),
                ),
              ),
              const SizedBox(height: 20),
            ],
            Row(
              children: [
                const Icon(Icons.info, color: Colors.green),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    "✅ Make sure to submit before the deadline.\n⛔ Late submissions will not be accepted.",
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                "Status: ${status.toUpperCase()}",
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold, color: statusColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
