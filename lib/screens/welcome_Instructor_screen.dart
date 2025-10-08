import 'package:flutter/material.dart';
import 'package:learning_app/instructor/instructor_screen.dart';
// student screen import not used here; navigation goes to instructor home
import 'package:supabase_flutter/supabase_flutter.dart';


class WelcomeInstructorScreen extends StatefulWidget {
  WelcomeInstructorScreen({super.key});

  @override
  State<WelcomeInstructorScreen> createState() => _WelcomeInstructorScreenState();
}

class _WelcomeInstructorScreenState extends State<WelcomeInstructorScreen>
    with SingleTickerProviderStateMixin {
  final supabase = Supabase.instance.client;
  String? _name;
  double _opacity = 1.0;

  @override
  void initState() {
    super.initState();
    _fetchNameAndAnimate();
  }

  Future<void> _fetchNameAndAnimate() async {
    try {
      final user = supabase.auth.currentUser;
      String name = 'Instructor';

      if (user != null) {
        final response = await supabase
            .from('profiles')
            .select('name')
            .eq('id', user.id)
            .maybeSingle();

        if (response != null && response['name'] != null) {
          name = response['name'] as String;
        }
      }

      setState(() {
        _name = name;
      });

      // Wait 3 seconds before fading out
      await Future.delayed(const Duration(seconds: 3));

      // Fade animation
      setState(() => _opacity = 0.0);

      // Wait 1 second for fade animation
      await Future.delayed(const Duration(seconds: 1));

      // Navigate to Instructor Page
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => InstructorHomeScreen()),
        );
      }
    } catch (e) {
      debugPrint("Error fetching name: $e");
      // If error occurs, still move to next screen after small delay
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => InstructorHomeScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Center(
        child: AnimatedOpacity(
          opacity: _opacity,
          duration: const Duration(seconds: 1),
          child: Text(
            _name == null ? '' : 'Welcome, $_name!',
            style: const TextStyle(
              color: Colors.orangeAccent,
              fontSize: 30,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.3,
            ),
          ),
        ),
      ),
    );
  }
}
