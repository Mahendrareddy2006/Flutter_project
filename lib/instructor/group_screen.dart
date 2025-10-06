import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:learning_app/instructor/group_members.dart';
// Make sure to import or define your CreateGroupScreen elsewhere

class InstructorGroupsScreen extends StatefulWidget {
  const InstructorGroupsScreen({super.key});

  @override
  State<InstructorGroupsScreen> createState() => _InstructorGroupsScreenState();
}

class _InstructorGroupsScreenState extends State<InstructorGroupsScreen> {
  late final SupabaseClient supabase;

  @override
  void initState() {
    super.initState();
    supabase = Supabase.instance.client;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blueGrey,
      appBar: AppBar(
        title:  Text("Groups",style: TextStyle(fontSize: 20,fontWeight: FontWeight.bold),),
        automaticallyImplyLeading: false,
        backgroundColor:  const Color.fromARGB(124, 28, 25, 25),
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: supabase
            .from('groups')
            .stream(primaryKey: ['id'])
            .order('name', ascending: true)
            .execute(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting ||
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final groups = snapshot.data!;
          if (groups.isEmpty) {
            return const Center(child: Text("No groups available."));
          }
         return ListView.builder(
  itemCount: groups.length,
  itemBuilder: (context, index) {
    final name = groups[index]['name'] ?? 'Unnamed Group';
    return Card(
      color: Colors.transparent,
      margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: ListTile(
        leading: const Icon(Icons.group, color: Colors.greenAccent),
        title: Text(name, style: TextStyle(fontWeight: FontWeight.w600,color: Colors.white)),
        onTap: () {
         Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => GroupMembersPage(
        groupId: groups[index]['id'], 
        groupName: groups[index]['name']),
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
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const CreateGroupScreen(),
              fullscreenDialog: true,
            ),
          );
        },
      ),
    );
  }
}

// ----- Group Creation Page -----
class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _groupNameController = TextEditingController();
  final TextEditingController _groupCodeController = TextEditingController();
  bool _loading = false;

  Future<void> _createGroup() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    final groupName = _groupNameController.text.trim();
    final groupCode = _groupCodeController.text.trim();

    try {
  final user = Supabase.instance.client.auth.currentUser;

  if (user == null) throw Exception("Not logged in");

  await Supabase.instance.client.from("groups").insert({
    "instructor_id":user.id,
    "name": groupName,
    "code": groupCode,});

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Group created successfully!")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error creating group: $e")),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Create Group"),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(22.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextFormField(
                controller: _groupNameController,
                decoration: InputDecoration(
                  labelText: "Group Name",
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                validator: (val) =>
                    (val == null || val.trim().isEmpty) ? "Enter group name" : null,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _groupCodeController,
                decoration: InputDecoration(
                  labelText: "Group Code",
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                validator: (val) =>
                    (val == null || val.trim().isEmpty) ? "Enter group code" : null,
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepOrange,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14))),
                  child: _loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "Create Group",
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18),
                        ),
                  onPressed: _loading ? null : _createGroup,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
