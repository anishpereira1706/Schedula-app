import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/theme.dart';
import '../screens/all_archives_screen.dart';
import '../screens/saved_documents_screen.dart';
import '../screens/institution_profile_screen.dart';

class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  String _userName = "Priya";

  @override
  void initState() {
    super.initState();
    _loadName();
  }

  Future<void> _loadName() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userName = prefs.getString('user_name') ?? "Priya";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: SchedulaTheme.background,
      child: SafeArea(
        child: Column(
          children: [
            // 1. DRAWER HEADER
            _buildHeader(context),

            // 2. DRAWER ITEMS
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 10),
                children: [
                  _drawerTile(
                    icon: Icons.folder_copy_rounded,
                    title: "All Timetables",
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (c) => const AllArchivesScreen()));
                    },
                  ),
                  _drawerTile(
                    icon: Icons.picture_as_pdf_rounded,
                    title: "Saved Documents",
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (c) => const SavedDocumentsScreen()));
                    },
                  ),
                  const Divider(indent: 20, endIndent: 20, height: 40),
                  _drawerTile(
                    icon: Icons.account_balance_rounded,
                    title: "Institution Profile",
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (c) => const InstitutionProfileScreen()));
                    },
                  ),
                ],
              ),
            ),

            // 3. PINNED FOOTER
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 60, bottom: 30, left: 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [SchedulaTheme.primaryTeal, Color(0xFF009688)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: const TextSpan(
              style: TextStyle(fontSize: 32, letterSpacing: -1),
              children: [
                TextSpan(
                  text: "S",
                  style: TextStyle(fontWeight: FontWeight.w900, color: Colors.white),
                ),
                TextSpan(
                  text: "chedula",
                  style: TextStyle(fontWeight: FontWeight.w200, color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "Smart Scheduling for $_userName",
            style: GoogleFonts.inter(color: Colors.white.withOpacity(0.8), fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _drawerTile({required IconData icon, required String title, required VoidCallback onTap}) {
    return ListTile(
      leading: Icon(icon, color: SchedulaTheme.primaryTeal, size: 22),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: SchedulaTheme.textDark),
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(24),
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.black.withOpacity(0.05))),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const FaIcon(FontAwesomeIcons.github, size: 18, color: SchedulaTheme.textGrey),
          const SizedBox(height: 10),
          Text(
            "DEVELOPED BY ANISH PEREIRA",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w800,
              color: SchedulaTheme.textGrey.withOpacity(0.7),
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}