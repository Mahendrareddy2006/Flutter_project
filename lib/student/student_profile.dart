import 'package:flutter/material.dart';
import 'package:learning_app/auth/login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:learning_app/student/discussion.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<String?> getFromSharedPrefs(String key) async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString(key);
}

// Example navigation targets (replace with real screens)
class EventsPage extends StatelessWidget {
  const EventsPage({super.key});
  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: const Text("Events")), body: const Center(child: Text("Events Page")));
}

class SuccessCoachPage extends StatelessWidget {
  const SuccessCoachPage({super.key});
  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: const Text("My Success Coach")), body: const Center(child: Text("Success Coach")));
}

class SavedSnippetsPage extends StatelessWidget {
  const SavedSnippetsPage({super.key});
  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: const Text("Saved Snippets")), body: const Center(child: Text("Saved Snippets")));
}

class BookmarksPage extends StatelessWidget {
  const BookmarksPage({super.key});
  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: const Text("Bookmarks")), body: const Center(child: Text("Bookmarks")));
}

// Main profile page
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String name = "mahe";
  String email = "Loading...";
  String avatarUrl = "https://randomuser.me/api/portraits/men/31.jpg";

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      name = prefs.getString("username") ?? "No Name Found";
      email = prefs.getString("email") ?? "No Email Found";
      avatarUrl = prefs.getString("userAvatarUrl") ?? avatarUrl;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      backgroundColor: const Color(0xFFF6F7FB),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 24),
            Center(
              child: CircleAvatar(
                radius: 48,
                backgroundImage: NetworkImage(avatarUrl),
              ),
            ),
            const SizedBox(height: 14),
            Text(name, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(email, style: TextStyle(fontSize: 15, color: Colors.grey[600])),
            const SizedBox(height: 9),
            TextButton(
              child: const Text("View Profile", style: TextStyle(color: Colors.purple, fontWeight: FontWeight.bold)),
              onPressed: () {
                // Add your View Profile logic or navigation here
              },
            ),
            const SizedBox(height: 24),
            _ProfileMenuItem(
              icon: Icons.event,
              label: "Events",
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EventsPage())),
            ),
            _ProfileMenuItem(
              icon: Icons.school,
              label: "My Success Coach",
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SuccessCoachPage())),
            ),
            _ProfileMenuItem(
              icon: Icons.code,
              label: "Saved Snippets",
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SavedSnippetsPage())),
            ),
            _ProfileMenuItem(
              icon: Icons.forum,
              label: "My Discussions",
              onTap:  () async {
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
            _ProfileMenuItem(
              icon: Icons.bookmark_border,
              label: "Bookmarks",
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BookmarksPage())),
            ),
             SizedBox(height: 24),
             Padding(
               padding: const EdgeInsets.only(left: 20),
               child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                 children: [
                   ElevatedButton.icon(
                      icon: const Icon(Icons.logout, color: Colors.red),
                      label: const Text("Log Out", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        side: BorderSide(color: Colors.red.shade100),
                      ),
                      onPressed: () {
                        Navigator.pushAndRemoveUntil(
  context,
  MaterialPageRoute(builder: (context) => const LoginScreen()),
  (route) => false, // This removes all previous routes
);

                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Logged out!")));
                      },
                    ),
                 ],
               ),
             ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Widget? trailing;

  const _ProfileMenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
    super.key,
  });

  @override
  Widget build(BuildContext context) => ListTile(
        leading: Icon(icon, color: Colors.black87),
        title: Text(label, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16)),
        trailing: trailing,
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        tileColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20),
        minLeadingWidth: 0,
        dense: true,
      );
}