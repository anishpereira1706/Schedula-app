import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/theme.dart';
import 'timetable_grid_screen.dart';

class StructureConfigScreen extends StatefulWidget {
  const StructureConfigScreen({super.key});

  @override
  State<StructureConfigScreen> createState() => _StructureConfigScreenState();
}

class _StructureConfigScreenState extends State<StructureConfigScreen> {
  bool _isCustom = false;
  
  final _collegeCtrl = TextEditingController(text: "A SHAMA RAO NURSING SCHOOL");
  final _titleCtrl = TextEditingController(text: "TIME TABLE FOR 1ST GNM");
  final _dateCtrl = TextEditingController(text: "15/12/2025 TO 18/12/2025");
  
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  int _periodCount = 6;
  int _lunchAfter = 4;

  String _defaultCollege = "A SHAMA RAO NURSING SCHOOL";
  String _defaultTitle = "TIME TABLE FOR 1ST GNM";

  @override
  void initState() {
    super.initState();
    _loadDefaults();
  }

  Future<void> _loadDefaults() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _defaultCollege = prefs.getString('college_name') ?? "A SHAMA RAO NURSING SCHOOL";
      _defaultTitle = prefs.getString('default_title') ?? "TIME TABLE FOR 1ST GNM";
      if (!_isCustom) {
        _setStandardValues();
      }
    });
  }

  void _setStandardValues() {
    setState(() {
      _collegeCtrl.text = _defaultCollege;
      _titleCtrl.text = _defaultTitle;
      _dateCtrl.text = "15/12/2025 TO 18/12/2025";
      _startTime = const TimeOfDay(hour: 9, minute: 0);
      _periodCount = 6;
      _lunchAfter = 4;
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
        title: const Text("Schedule Setup", style: TextStyle(fontWeight: FontWeight.w900, color: Colors.black)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildToggle(),
                    const SizedBox(height: 24),
                    _sectionLabel("INSTITUTION DETAILS"),
                    _inputField(_collegeCtrl, "College Name", Icons.account_balance, _isCustom, null),
                    _inputField(_titleCtrl, "Schedule Title", Icons.subtitles, true, null),
                    _inputField(_dateCtrl, "Date Range", Icons.date_range, true, _pickDateRange),
                    const SizedBox(height: 16),
                    _sectionLabel("TIMING STRUCTURE"),
                    _buildSettingTile("Start Time", _startTime.format(context), Icons.access_time, () async {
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
                    _buildSettingTile("Periods", "$_periodCount Slots", Icons.view_week, () => _showPicker("Number of Periods", 10, (v) => setState(() => _periodCount = v))),
                    _buildSettingTile("Lunch After", "Slot $_lunchAfter", Icons.restaurant, () => _showPicker("Lunch Break After Slot", _periodCount, (v) => setState(() => _lunchAfter = v))),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: SchedulaTheme.primaryTeal,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    elevation: 5,
                  ),
                  onPressed: _generateTimetable,
                  child: const Text("Generate Timetable", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToggle() {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))]),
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
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: active ? SchedulaTheme.primaryTeal : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(fontWeight: FontWeight.bold, color: active ? Colors.white : SchedulaTheme.textGrey),
            ),
          ),
        ),
      ),
    );
  }

  Widget _inputField(TextEditingController ctrl, String label, IconData icon, bool enabled, VoidCallback? onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: ctrl,
        enabled: enabled,
        readOnly: onTap != null,
        onTap: onTap,
        style: const TextStyle(fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, size: 20, color: enabled ? SchedulaTheme.primaryTeal : Colors.grey),
          labelText: label,
          labelStyle: TextStyle(color: enabled ? Colors.black54 : Colors.grey),
          filled: true,
          fillColor: enabled ? Colors.white : Colors.grey[200],
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  Widget _buildSettingTile(String title, String val, IconData icon, VoidCallback onTap) {
    return Opacity(
      opacity: _isCustom ? 1.0 : 0.6,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
        child: ListTile(
          onTap: _isCustom ? onTap : null,
          leading: Icon(icon, color: _isCustom ? SchedulaTheme.primaryTeal : Colors.grey),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          trailing: Text(val, style: TextStyle(color: _isCustom ? SchedulaTheme.primaryTeal : Colors.grey, fontWeight: FontWeight.w900)),
        ),
      ),
    );
  }

  void _showPicker(String title, int maxItems, Function(int) onSelect) {
    showModalBottomSheet(
      context: context, 
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Container(
        height: 300,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: maxItems,
                itemBuilder: (context, i) {
                  return ListTile(
                    title: Center(child: Text("${i + 1}", style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16))),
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
    padding: const EdgeInsets.symmetric(vertical: 16),
    child: Text(text, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: SchedulaTheme.textGrey, letterSpacing: 1.5)),
  );
}