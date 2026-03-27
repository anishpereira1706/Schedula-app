import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/theme.dart';
import '../services/archive_service.dart';

class AppSettingsScreen extends StatelessWidget {
  const AppSettingsScreen({super.key});

  Future<void> _factoryReset(BuildContext context) async {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text("Wipe All Data?", style: GoogleFonts.poppins(color: Colors.redAccent, fontWeight: FontWeight.bold)),
        content: Text("WARNING: This will permanently delete ALL faculty, subjects, and saved timetables in the app. This cannot be undone.", style: GoogleFonts.inter(color: Colors.blueGrey.shade700)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text("Cancel", style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.blueGrey.shade500))),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              
              // Wipe shared preferences
              final prefs = await SharedPreferences.getInstance();
              await prefs.clear();

              // Clear databases
              final archiveServ = ArchiveService();
              final allArchives = await archiveServ.fetchArchives();
              for(var a in allArchives) {
                await archiveServ.deleteArchive(a.id!);
              }

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("All data wiped successfully.", style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white)),
                  backgroundColor: Colors.redAccent,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                )
              );
            },
            child: Text("Yes, Wipe Data", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.redAccent)),
          ),
        ],
      )
    );
  }

  Widget _glassContainer({required Widget child, EdgeInsetsGeometry? padding, double borderRadius = 24}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.4),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: Colors.white.withOpacity(0.6), width: 1.5),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 24, offset: const Offset(0, 8))],
          ),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text("App Settings", style: GoogleFonts.poppins(fontWeight: FontWeight.w800, fontSize: 22, color: Colors.blueGrey.shade900)),
        backgroundColor: Colors.white.withOpacity(0.3),
        elevation: 0,
        flexibleSpace: ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(color: Colors.transparent),
          ),
        ),
        iconTheme: IconThemeData(color: Colors.blueGrey.shade900),
      ),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFE8F5E9), Color(0xFFE0F7FA), Color(0xFFEDE7F6)],
              ),
            ),
          ),
          Positioned(
            top: 50,
            left: -100,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [SchedulaTheme.primaryTeal.withOpacity(0.3), Colors.transparent],
                ),
              ),
            ),
          ).animate(onPlay: (controller) => controller.repeat(reverse: true)).moveY(end: 40, duration: 4.seconds, curve: Curves.easeInOut),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                children: [
                   _glassContainer(
                     padding: const EdgeInsets.all(8),
                     borderRadius: 20,
                     child: ListTile(
                       onTap: () => _factoryReset(context),
                       leading: Container(
                         padding: const EdgeInsets.all(10),
                         decoration: BoxDecoration(color: Colors.white.withOpacity(0.6), shape: BoxShape.circle),
                         child: const Icon(Icons.delete_forever_rounded, color: Colors.redAccent),
                       ),
                       title: Text("Factory Reset Data", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.blueGrey.shade900)),
                       subtitle: Text("Wipes all databases and profiles", style: GoogleFonts.inter(color: Colors.blueGrey.shade600, fontSize: 13)),
                       trailing: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.blueGrey.shade400),
                     ),
                   ).animate().fadeIn(delay: 100.ms).moveY(begin: 10),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
