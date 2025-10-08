import 'package:flutter/material.dart';
import 'package:learning_app/instructor/group_members.dart';
import 'package:learning_app/student/student_project.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MyProjectScreen extends StatefulWidget {
  const MyProjectScreen({super.key});

  @override
  State<MyProjectScreen> createState() => _MyProjectScreenState();
}

class _MyProjectScreenState extends State<MyProjectScreen> {
  late final SupabaseClient supabase;
  String? _name;
  @override
  void initState() {
    super.initState();
    supabase = Supabase.instance.client;
    _fetchNameAndAnimate();
  }

 Future<void> _fetchNameAndAnimate() async {
    try {
      final user = supabase.auth.currentUser;

      if (user != null) {
        final response = await supabase
            .from('profiles')
            .select('name')
            .eq('id', user.id)
            .maybeSingle();

        if (response != null && response['name'] != null) {
          setState(() {
            _name = response['name'] as String;
          });
        }
      }
    }
    catch(e){

    }
 }
      

  Future<void> _joinGroupDialog() async {
    final codeController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Enter Group Code"),
        content: TextField(
          controller: codeController,
          decoration: const InputDecoration(hintText: "Enter code here"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              final enteredCode = codeController.text.trim();

              if (enteredCode.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Code cannot be empty")),
                );
                return;
              }

              final user = supabase.auth.currentUser;
              if (user == null) return;

              try {
                // 🔹 Check if code exists in 'groups'
                final group = await supabase
                    .from('groups')
                    .select('id, name')
                    .eq('code', enteredCode)
                    .maybeSingle();

                if (group == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Invalid code")),
                  );
                  return;
                }

                final groupId = group['id'];
                final groupName = group['name'] ?? 'Unknown Group';

                // 🔹 Check if already a member
                final existingMember = await supabase
                    .from('group_members')
                    .select('id')
                    .eq('student_id', user.id)
                    .eq('group_id', groupId)
                    .maybeSingle();

                if (existingMember != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text(
                            "You are already a member of $groupName")),
                  );
                  Navigator.pop(context);
                  return;
                }

                // 🔹 Join the group
                await supabase.from('group_members').insert({
                  'student_id': user.id,
                  'group_id': groupId,
                  'joined_at': DateTime.now().toIso8601String(),
                  'name': _name,
                });

                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content:
                          Text("Successfully joined $groupName!")),
                );
                setState(() {}); // Refresh UI
              } catch (e) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Error: $e")),
                );
              }
            },
            child: const Text("Join"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;
    final studentId = user?.id ?? '';

    return Scaffold(
      backgroundColor: Colors.blueGrey,
      appBar: AppBar(
        title: const Text(
          "Groups",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        automaticallyImplyLeading: false,
        backgroundColor: const Color.fromARGB(124, 28, 25, 25),
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        // ✅ Fetch only groups that the current student has joined
        stream: supabase
            .from('group_members')
            .stream(primaryKey: ['id'])
            .eq('student_id', studentId)
            .asyncMap((members) async {
          if (members.isEmpty) return [];

          final groupIds =
              members.map((m) => m['group_id'] as String).toList();

          final groups = await supabase
              .from('groups')
              .select('id, name')
              .inFilter('id', groupIds);

          return groups;
        }),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting ||
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final groups = snapshot.data!;
          if (groups.isEmpty) {
            return const Center(
              child: Text(
                "You haven't joined any groups yet.",
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          return ListView.builder(
            itemCount: groups.length,
            itemBuilder: (context, index) {
              final name = groups[index]['name'] ?? 'Unnamed Group';
              return Card(
                color: Colors.transparent,
                margin:
                    const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: ListTile(
                  leading:
                      const Icon(Icons.group, color: Colors.greenAccent),
                  title: Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MyProjects(studentId: studentId),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepOrange,
        child: const Icon(Icons.add, size: 30),
        onPressed: _joinGroupDialog,
      ),
    );
  }
}
