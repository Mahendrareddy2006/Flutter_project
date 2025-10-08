import 'package:flutter/material.dart';
import 'package:learning_app/instructor/project_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class GroupMembersPage extends StatelessWidget {
  final String groupId;
  final String groupName;

  const GroupMembersPage({super.key, required this.groupId, required this.groupName});

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;

    return Scaffold(
      appBar: AppBar(
        title: Text('Members of $groupName'),
        backgroundColor: Colors.deepOrange,
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: supabase
            .from('group_members')
            .stream(primaryKey: ['id'])
            .eq('group_id', groupId)
            .order('name', ascending: true),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error loading members: ${snapshot.error}"));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No members found in this group."));
          }

          final members = snapshot.data!;
          return ListView.builder(
            itemCount: members.length,
            itemBuilder: (context, index) {
              final member = members[index];
              final memberName = member['name'] ?? "Unnamed Member";
              final memberStudentId = member['student_id'] ?? "";
              return ListTile(
                leading: const Icon(Icons.person, color: Colors.deepOrange),
                title: Text(memberName, style:  TextStyle(fontSize: 16,color: Colors.black)),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProjectsScreen(
                        studentId: memberStudentId,
                        groupname: groupName,  // Pass student_id dynamically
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
