import 'package:flutter/material.dart';
import 'package:learning_app/instructor/instructor_screen.dart';
import 'package:learning_app/student/student_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;

  Future<void> _login() async {
    setState(() => _loading = true);

    try {
      final supabase = Supabase.instance.client;

      // 🔑 Login with Supabase Auth
      final response = await supabase.auth.signInWithPassword(
        email: _emailController.text.trim().toLowerCase(),
        password: _passwordController.text.trim(),
      );

      final user = response.user;
if (user != null) {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString("studentID", user.id);
  final storedId = prefs.getString("studentID");
  print("Stored studentID: $storedId");  // This should print your exact stored ID
}
 else {
  // Show error or prevent navigation
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text("Login failed: no user found")),
  );
  return;
}


      // 🔎 Read metadata directly from Auth
      final metadata = user.userMetadata;
      final role = metadata?['role'] as String?;

      if (role == "student") {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const StudentDashboard()),
        );
      } else if (role == "instructor") {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => InstructorPage()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Role not found in metadata")),
        );
      }
    } on AuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Unexpected error: $e")),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.deepOrange, Colors.black],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 36),
          child: Form(
              child: SingleChildScrollView(
                  child: ConstrainedBox(
                  constraints: BoxConstraints(
                         minHeight: MediaQuery.of(context).size.height, 
    ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: 40),
                    AppBar(
                      backgroundColor: Colors.transparent,
                      elevation: 0,
                      centerTitle: true,
                    ),
                    SizedBox(height: 24),
                    CircleAvatar(
                      radius: 60,
                      backgroundImage: NetworkImage(
                          "https://imgs.search.brave.com/Q_rCWpJzDs2eN040OGCp3vrFRpVgqe0KMv-6_LRYqfM/rs:fit:500:0:1:0/g:ce/aHR0cHM6Ly9pMC53/cC5jb20vcGljanVt/Ym8uY29tL3dwLWNv/bnRlbnQvdXBsb2Fk/cy9hcnRpc3RpYy1o/aWdoLWZhc2hpb24t/cG9ydHJhaXQtb2Yt/YS13b21hbi13aXRo/LXN1bmdsYXNzZXMt/ZnJlZS1pbWFnZS5q/cGVnP3c9NjAwJnF1/YWxpdHk9ODA"),
                      backgroundColor: Colors.white,
                    ),
                    SizedBox(height: 40),
                    Row(children: [Text("*Username", style: TextStyle(color: Color(0xFF66788A), fontWeight: FontWeight.w500, fontSize: 16))]),
                    SizedBox(height: 8),
                    TextFormField(
                      controller: _emailController,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        hintText: "Enter your name",
                        hintStyle: TextStyle(color: Colors.grey[500]),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 18),
                      ),
                      style: TextStyle(fontSize: 15),
                      validator: (value) {
                        if (value!.isEmpty || value == "") {
                          return ("Please Enter a Valid username");
                        }
                        return null;
                      },
                    ),

                    
                    SizedBox(height: 28),
                    Row(children: [Text("*Password", style: TextStyle(color: Color(0xFF66788A), fontWeight: FontWeight.w500, fontSize: 16))]),
                    SizedBox(height: 8),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        hintText: "Enter your Password",
                        hintStyle: TextStyle(color: Colors.grey[500]),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 18),
                      ),
                      style: TextStyle(fontSize: 15),
                      validator: (value) {
                        if (value!.isEmpty) {
                          return "Please Enter a Valid Password";
                        } else {
                          if (value.length < 6) {
                            return "Password must greater than 6 digits";
                          }
                          return null;
                        }
                      },
                    ),

                    SizedBox(height: 56),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(255, 27, 144, 150),
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(horizontal: 160, vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 5,
                      ),
                      onPressed:_loading ? null : _login,
                      child: Text("Login", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    ),
                    SizedBox(height: 150),
                    ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    foregroundColor: Colors.orangeAccent,
                    padding: const EdgeInsets.symmetric(horizontal: 120, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side:  BorderSide(color: Colors.orangeAccent),
                    ),
                    elevation: 0, // keep 0 for transparent background
                  ),
                  onPressed: () {setState(() {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => IntroScreen()));
                  });},
                  child: const Text(
                    "Create new account",
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ),
                  ],
                ),
              ),
            ),
          ),
        ),
      )
    );
  }
}
class IntroScreen extends StatelessWidget {
  const IntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context), // just pop back
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            const Text(
              "Join with Us",
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                "assets/5b0f30e0-ec6b-478a-b411-1ffc9f0cbde1.png",
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "Create an account to connect with Instructors, friends and "
              "groups of people who learn like you!",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(50),
                  ),
                ),
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const RegisterScreen()),
                  );
                },
                child: const Text(
                  "Create new account",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
