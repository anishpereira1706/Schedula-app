import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/theme.dart';
import 'timetable_grid_screen.dart';
import 'institution_profile_screen.dart';

class StructureConfigScreen extends StatefulWidget {
  const StructureConfigScreen({super.key});

  @override
  State<StructureConfigScreen> createState() => _StructureConfigScreenState();
}

class _StructureConfigScreenState extends State<StructureConfigScreen> {
  bool _isCustom = false;
  
  final _collegeCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  int _periodCount = 6;
  int _lunchAfter = 4;

  String _defaultCollege = "";
  String _defaultTitle = "";

  @override
  void initState() {
    super.initState();
    _loadDefaults();
  }

  Future<void> _loadDefaults() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _defaultCollege = prefs.getString('college_name') ?? "";
      _defaultTitle = prefs.getString('default_title') ?? "";
      
      // Load timing defaults
      if (!_isCustom) {
        _startTime = TimeOfDay(
          hour: prefs.getInt('start_hour') ?? 9,
          minute: prefs.getInt('start_minute') ?? 0,
        );
        _periodCount = prefs.getInt('period_count') ?? 6;
        _lunchAfter = prefs.getInt('lunch_after') ?? 4;
        _collegeCtrl.text = _defaultCollege;
        _titleCtrl.text = _defaultTitle;
      }
    });
  }

  Future<void> _setStandardValues() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _collegeCtrl.text = _defaultCollege;
      _titleCtrl.text = _defaultTitle;
      _dateCtrl.text = "15/12/2025 TO 18/12/2025";
      _startTime = TimeOfDay(
        hour: prefs.getInt('start_hour') ?? 9,
        minute: prefs.getInt('start_minute') ?? 0,
      );
      _periodCount = prefs.getInt('period_count') ?? 6;
      _lunchAfter = prefs.getInt('lunch_after') ?? 4;
    });
  }

  void _clearValues() {
    setState(() {
      _collegeCtrl.clear();
      _titleCtrl.clear();
      _dateCtrl.clear();
      _startTime = const TimeOfDay(hour: 8, minute: 0);
      _periodCount = 8;
      _lunchAfter = 4;
    });
  }

  Future<void> _pickDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      initialDateRange: DateTimeRange(
        start: DateTime.now(),
        end: DateTime.now().add(const Duration(days: 7)),
      ),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: SchedulaTheme.primaryTeal,
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      final DateFormat formatter = DateFormat('dd/MMM/yyyy');
      setState(() {
        _dateCtrl.text = "${formatter.format(picked.start)} TO ${formatter.format(picked.end)}".toUpperCase();
      });
    }
  }

  void _generateTimetable() {
    if (_collegeCtrl.text.isEmpty || _titleCtrl.text.isEmpty || _dateCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all the details!'), backgroundColor: Colors.red),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TimetableGridScreen(config: {
          'collegeName': _collegeCtrl.text.toUpperCase(),
          'title': _titleCtrl.text.toUpperCase(),
          'dateRange': _dateCtrl.text.toUpperCase(),
          'startTime': _startTime,
          'periodCount': _periodCount,
          'lunchAfter': _lunchAfter,
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SchedulaTheme.background,
      appBar: AppBar(
        title: Text("Schedule Setup", style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 18, color: Colors.blueGrey.shade900)),
        backgroundColor: Colors.transparent,
        elevation: 0,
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
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSetupWarning(),
                        _buildToggle(),
                        const SizedBox(height: 24),
                        _sectionLabel("INSTITUTION DETAILS"),
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(color: Colors.blueGrey.shade100.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 8)),
                            ],
                          ),
                          child: Column(
                            children: [
                              _inputField(_collegeCtrl, "College Name", Icons.account_balance_outlined, _isCustom, null),
                              const SizedBox(height: 12),
                              _inputField(_titleCtrl, "Schedule Title", Icons.subtitles_outlined, _isCustom, null),
                              const SizedBox(height: 12),
                              _inputField(_dateCtrl, "Date Range", Icons.date_range_outlined, true, _pickDateRange),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        _sectionLabel("TIMING STRUCTURE"),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(color: Colors.blueGrey.shade100.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 8)),
                            ],
                          ),
                          child: Column(
                            children: [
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
                            ],
                          ),
                        ),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: SchedulaTheme.primaryTeal,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                      onPressed: _generateTimetable,
                      child: Text("Generate Timetable", style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSetupWarning() {
    if (_isCustom || (_defaultCollege.isNotEmpty && _defaultTitle.isNotEmpty)) return const SizedBox.shrink();
    
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.amber.shade200),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.amber.shade800, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Incomplete Setup", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.amber.shade900)),
                    Text("You haven't set your global default institutional details yet.", style: GoogleFonts.inter(fontSize: 11, color: Colors.amber.shade800)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const InstitutionProfileScreen())).then((_) => _loadDefaults()),
              style: TextButton.styleFrom(
                backgroundColor: Colors.amber.shade100,
                foregroundColor: Colors.amber.shade900,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
              child: Text("Go to Setup", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggle() {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 4))]
      ),
      child: Row(children: [
        _toggleBtn("Standard", !_isCustom),
        _toggleBtn("Custom", _isCustom),
      ]),
    );
  }

  Widget _toggleBtn(String label, bool active) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (label == "Custom" && !_isCustom) {
            setState(() {
              _isCustom = true;
              _clearValues();
            });
          } else if (label == "Standard" && _isCustom) {
            setState(() {
              _isCustom = false;
              _setStandardValues();
            });
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? SchedulaTheme.primaryTeal : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 13, color: active ? Colors.white : Colors.blueGrey.shade400),
            ),
          ),
        ),
      ),
    );
  }

  Widget _inputField(TextEditingController ctrl, String label, IconData icon, bool enabled, VoidCallback? onTap) {
    return TextField(
      controller: ctrl,
      enabled: enabled,
      readOnly: onTap != null,
      onTap: onTap,
      style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13, color: enabled ? Colors.blueGrey.shade900 : Colors.blueGrey.shade400),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, size: 18, color: enabled ? SchedulaTheme.primaryTeal : Colors.blueGrey.shade200),
        labelText: label,
        labelStyle: GoogleFonts.inter(fontSize: 12, color: enabled ? Colors.blueGrey.shade500 : Colors.blueGrey.shade300, fontWeight: FontWeight.w500),
        filled: true,
        fillColor: enabled ? Colors.blueGrey.shade50.withOpacity(0.5) : Colors.grey[50],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
      ),
    );
  }

  Widget _buildSettingTile(String title, String val, IconData icon, VoidCallback onTap) {
    return Opacity(
      opacity: _isCustom ? 1.0 : 0.6,
      child: ListTile(
        onTap: _isCustom ? onTap : null,
        dense: true,
        leading: Icon(icon, color: _isCustom ? SchedulaTheme.primaryTeal : Colors.blueGrey.shade200, size: 20),
        title: Text(title, style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.blueGrey.shade800)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(val, style: GoogleFonts.inter(color: _isCustom ? SchedulaTheme.primaryTeal : Colors.blueGrey.shade300, fontWeight: FontWeight.w800, fontSize: 13)),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, color: Colors.blueGrey.shade200, size: 16),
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
            Text(title, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blueGrey.shade900)),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: maxItems,
                physics: const BouncingScrollPhysics(),
                itemBuilder: (context, i) {
                  return ListTile(
                    title: Center(child: Text("${i + 1}", style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 15, color: Colors.blueGrey.shade800))),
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

  Widget _sectionLabel(String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Text(text, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.blueGrey.shade400, letterSpacing: 1.2)),
  );
}