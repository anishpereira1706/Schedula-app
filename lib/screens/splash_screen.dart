// lib/screens/splash_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart'; // Import this
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 3800), () async {
      final prefs = await SharedPreferences.getInstance();
      final userName = prefs.getString('user_name');
      
      if (mounted) {
        if (userName != null && userName.isNotEmpty) {
          Navigator.pushReplacementNamed(context, '/home');
        } else {
          Navigator.pushReplacementNamed(context, '/onboarding');
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SchedulaTheme.background,
      body: SafeArea(
        top: true,
        bottom: true,
        left: true,
        right: true,
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Icon
                  Container(
                    height: 90,
                    width: 90,
                    decoration: BoxDecoration(
                      color: SchedulaTheme.primaryTeal.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Icon(
                      Icons.event_note_rounded,
                      size: 45,
                      color: SchedulaTheme.primaryTeal,
                    ),
                  )
                  .animate()
                  .fade(duration: 500.ms)
                  .scale(curve: Curves.easeOutBack, duration: 500.ms),
                  
                  const SizedBox(height: 24),
                  
                  // Text Branding
                  RichText(
                    text: TextSpan(
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        fontSize: 42,
                        letterSpacing: -1,
                      ),
                      children: [
                        const TextSpan(
                          text: "S",
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            color: SchedulaTheme.primaryTeal,
                          ),
                        ),
                        TextSpan(
                          text: "chedula",
                          style: TextStyle(
                            fontWeight: FontWeight.w200,
                            color: SchedulaTheme.textDark,
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.1, end: 0),

                  const SizedBox(height: 60),

                  // Option C: Loader
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        SchedulaTheme.primaryTeal.withOpacity(0.4),
                      ),
                    ),
                  ).animate().fadeIn(delay: 1200.ms),
                ],
              ),
            ),
            
            // NEW FOOTER: GitHub + Full Name
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.all(40.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const FaIcon(
                      FontAwesomeIcons.github,
                      size: 20,
                      color: SchedulaTheme.textGrey,
                    ).animate().fadeIn(delay: 1500.ms).scale(duration: 300.ms),
                    
                    const SizedBox(height: 12),
                    
                    Text(
                      "DEVELOPED BY ANISH PEREIRA",
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: SchedulaTheme.textGrey.withOpacity(0.6),
                        letterSpacing: 2.5,
                      ),
                    ).animate().fadeIn(delay: 1800.ms),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}