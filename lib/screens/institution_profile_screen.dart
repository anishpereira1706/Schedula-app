import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/theme.dart';

class InstitutionProfileScreen extends StatefulWidget {
  const InstitutionProfileScreen({super.key});

  @override
  State<InstitutionProfileScreen> createState() => _InstitutionProfileScreenState();
}

class _InstitutionProfileScreenState extends State<InstitutionProfileScreen> {
  final TextEditingController _collegeCtrl = TextEditingController();
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _userNameCtrl = TextEditingController();
  bool _isLoading = true;
  
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  int _periodCount = 6;
  int _lunchAfter = 4;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _collegeCtrl.text = prefs.getString('college_name') ?? "";
      _titleCtrl.text = prefs.getString('default_title') ?? "";
      _userNameCtrl.text = prefs.getString('user_name') ?? "";
      _startTime = TimeOfDay(
        hour: prefs.getInt('start_hour') ?? 9,
        minute: prefs.getInt('start_minute') ?? 0,
      );
      _periodCount = prefs.getInt('period_count') ?? 6;
      _lunchAfter = prefs.getInt('lunch_after') ?? 4;
      _isLoading = false;
    });
  }

  Future<void> _saveProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('college_name', _collegeCtrl.text);
    await prefs.setString('default_title', _titleCtrl.text);
    await prefs.setString('user_name', _userNameCtrl.text);
    await prefs.setInt('start_hour', _startTime.hour);
    await prefs.setInt('start_minute', _startTime.minute);
    await prefs.setInt('period_count', _periodCount);
    await prefs.setInt('lunch_after', _lunchAfter);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Profile settings saved!", style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white)),
          backgroundColor: Colors.blueGrey.shade900.withOpacity(0.9),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      );
      Navigator.pop(context, true); // returns true to trigger refresh
    }
  }



  Widget _field(TextEditingController ctrl, String hint, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: ctrl,
        style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: Colors.blueGrey.shade900, fontSize: 14),
        decoration: InputDecoration(
          labelText: hint,
          labelStyle: GoogleFonts.inter(color: Colors.blueGrey.shade400, fontWeight: FontWeight.w500, fontSize: 14),
          prefixIcon: Icon(icon, color: SchedulaTheme.primaryTeal, size: 20),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Colors.black12, width: 1)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.grey.shade100, width: 1.5)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: SchedulaTheme.primaryTeal, width: 2)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text("Default Settings", style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 18, color: Colors.blueGrey.shade900)),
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
                colors: [Color(0xFFF1F5F9), Color(0xFFFDFCFB), Color(0xFFF1F5F9)],
              ),
            ),
          ),
          Positioned(
            top: -100,
            right: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Colors.blue.withOpacity(0.12), Colors.transparent],
                ),
              ),
            ),
          ).animate(onPlay: (controller) => controller.repeat(reverse: true)).moveY(end: 30, duration: 6.seconds, curve: Curves.easeInOutSine),
          Positioned(
            bottom: 100,
            left: -100,
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [SchedulaTheme.primaryTeal.withOpacity(0.15), Colors.transparent],
                ),
              ),
            ),
          ).animate(onPlay: (controller) => controller.repeat(reverse: true)).moveX(end: 40, duration: 5.seconds, curve: Curves.easeInOut),

          SafeArea(
            child: _isLoading 
                ? const Center(child: CircularProgressIndicator()) 
                : SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                    physics: const BouncingScrollPhysics(),
                    child: Container(
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(32),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blueGrey.shade200.withOpacity(0.2),
                            blurRadius: 30,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: SchedulaTheme.primaryTeal.withOpacity(0.08),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.settings_suggest_rounded, size: 40, color: SchedulaTheme.primaryTeal),
                            ),
                          ),
                          const SizedBox(height: 28),
                          Text(
                            "GLOBAL DEFAULTS",
                            style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.blueGrey.shade400, letterSpacing: 1.5),
                          ),
                          const SizedBox(height: 20),
                          _field(_userNameCtrl, "Your Name", Icons.person_outline),
                          _field(_collegeCtrl, "Default College Name", Icons.account_balance_outlined),
                          _field(_titleCtrl, "Default Schedule Title", Icons.subtitles_outlined),

                          const SizedBox(height: 12),
                          Text(
                            "TIMING STRUCTURE",
                            style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.blueGrey.shade400, letterSpacing: 1.5),
                          ),
                          const SizedBox(height: 16),
                          _buildSettingTile("Start Time", _startTime.format(context), Icons.access_time_rounded, () async {
                            final p = await showTimePicker(
                              context: context,
                              initialTime: _startTime,
                              builder: (context, child) {
                                return Theme(
                                  data: ThemeData.light().copyWith(
                                    colorScheme: const ColorScheme.light(primary: SchedulaTheme.primaryTeal),
                                  ),
                                  child: child!,
                                );
                              },
                            );
                            if (p != null) setState(() => _startTime = p);
                          }),
                          _buildSettingTile("Periods", "$_periodCount Slots", Icons.view_week_rounded, () => _showPicker("Number of Periods", 10, (v) => setState(() => _periodCount = v))),
                          _buildSettingTile("Lunch After", "Slot $_lunchAfter", Icons.restaurant_rounded, () => _showPicker("Lunch Break After Slot", _periodCount, (v) => setState(() => _lunchAfter = v))),
                          
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: SchedulaTheme.primaryTeal,
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              onPressed: _saveProfile,
                              child: Text("Save Settings", style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: 200.ms).moveY(begin: 15),
                  ),
          ),
        ],
      ),
    );
  }
  Widget _buildSettingTile(String title, String val, IconData icon, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.blueGrey.shade50.withOpacity(0.5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        onTap: onTap,
        dense: true,
        leading: Icon(icon, color: SchedulaTheme.primaryTeal, size: 20),
        title: Text(title, style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.blueGrey.shade800)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(val, style: GoogleFonts.inter(color: SchedulaTheme.primaryTeal, fontWeight: FontWeight.w800, fontSize: 13)),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, color: Colors.blueGrey.shade300, size: 16),
          ],
        ),
      ),
    );
  }

  void _showPicker(String title, int maxItems, Function(int) onSelect) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Container(
        height: 350,
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              width: 40, height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10)),
            ),
            Text(title, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueGrey.shade900)),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: maxItems,
                physics: const BouncingScrollPhysics(),
                itemBuilder: (context, i) {
                  return ListTile(
                    title: Center(child: Text("${i + 1}", style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 16, color: Colors.blueGrey.shade800))),
                    onTap: () {
                      onSelect(i + 1);
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
