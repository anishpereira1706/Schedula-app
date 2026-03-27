import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/theme.dart';
import '../models/teacher_model.dart';
import '../services/faculty_service.dart';

class FacultyHubScreen extends StatefulWidget {
  const FacultyHubScreen({super.key});

  @override
  State<FacultyHubScreen> createState() => _FacultyHubScreenState();
}

class _FacultyHubScreenState extends State<FacultyHubScreen> {
  final FacultyService _facultyService = FacultyService();
  List<Teacher> _teachers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final data = await _facultyService.fetchAllFaculty();
    setState(() {
      _teachers = data;
      _isLoading = false;
    });
  }

  void _notify(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.blueGrey.shade900.withOpacity(0.9),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  Widget _glassContainer({required Widget child, EdgeInsetsGeometry? padding, double borderRadius = 24, Color? color}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: color ?? Colors.white.withOpacity(0.4),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: Colors.white.withOpacity(0.6), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 24,
                offset: const Offset(0, 8),
              )
            ],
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
        title: Text("Faculty Hub", style: GoogleFonts.poppins(fontWeight: FontWeight.w800, fontSize: 22, color: Colors.blueGrey.shade900)),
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
          // Background Mesh
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFE8F5E9), Color(0xFFE0F7FA), Color(0xFFEDE7F6)],
              ),
            ),
          ),
          // Blobs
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
          
          Positioned(
            bottom: 50,
            right: -100,
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Colors.deepPurpleAccent.withOpacity(0.2), Colors.transparent],
                ),
              ),
            ),
          ).animate(onPlay: (controller) => controller.repeat(reverse: true)).moveX(end: -30, duration: 5.seconds, curve: Curves.easeInOut),

          SafeArea(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _teachers.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(24, 20, 24, 100),
                        physics: const BouncingScrollPhysics(),
                        itemCount: _teachers.length,
                        itemBuilder: (context, i) => _buildTeacherCard(_teachers[i]),
                      ),
          ),
        ],
      ),
      floatingActionButton: _buildFAB(),
    );
  }

  Widget _buildTeacherCard(Teacher teacher) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: _glassContainer(
        padding: const EdgeInsets.all(20),
        borderRadius: 24,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.6),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.person_pin_rounded, color: SchedulaTheme.primaryTeal, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    teacher.name,
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 18, color: Colors.blueGrey.shade900),
                  ),
                ),
                _iconBtn(Icons.edit_outlined, Colors.blueGrey.shade600, () => _openEditor(teacher: teacher)),
                _iconBtn(Icons.delete_outline_rounded, Colors.redAccent, () => _confirmDelete(teacher.id!)),
              ],
            ),
            if (teacher.subjects.isNotEmpty) ...[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(height: 1, color: Colors.black12),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: teacher.subjects.map((s) => _buildChip(s.name)).toList(),
              ),
            ]
          ],
        ),
      ),
    ).animate().fadeIn().moveY(begin: 15, curve: Curves.easeOut);
  }

  Widget _iconBtn(IconData icon, Color color, VoidCallback onTap) {
    return IconButton(
      icon: Icon(icon, color: color, size: 22),
      onPressed: onTap,
      style: IconButton.styleFrom(
        backgroundColor: Colors.white.withOpacity(0.5),
        highlightColor: color.withOpacity(0.1),
      ),
    );
  }

  Widget _buildChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white, width: 1.5),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.blueGrey.shade800),
      ),
    );
  }

  Widget _buildFAB() {
    return FloatingActionButton.extended(
      onPressed: () => _openEditor(),
      backgroundColor: SchedulaTheme.primaryTeal,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      label: Text("Add Faculty", style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
      icon: const Icon(Icons.add_rounded, color: Colors.white),
    ).animate().scale(delay: 200.ms, curve: Curves.easeOutBack);
  }

  void _openEditor({Teacher? teacher}) {
    final nameCtrl = TextEditingController(text: teacher?.name ?? "");
    List<TextEditingController> subCtrls = teacher == null
        ? [TextEditingController()]
        : teacher.subjects.map((s) => TextEditingController(text: s.name)).toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: Container(
            decoration: const BoxDecoration(
              color: Color(0xFFF8FAFC),
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            ),
            padding: EdgeInsets.only(
              top: 32,
              left: 32,
              right: 32,
              bottom: MediaQuery.of(context).viewInsets.bottom + 32,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Center(
                    child: Container(
                      width: 40, height: 5,
                      margin: const EdgeInsets.only(bottom: 24),
                      decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  Text(
                    teacher == null ? "New Faculty" : "Update Faculty",
                    style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.blueGrey.shade900),
                  ),
                  const SizedBox(height: 24),
                  _field(nameCtrl, "Teacher's Name", Icons.person_outline),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Subjects", style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.blueGrey.shade800, fontSize: 15)),
                      TextButton.icon(
                        onPressed: () => setSheetState(() => subCtrls.add(TextEditingController())),
                        icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
                        label: Text("Add subject", style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                        style: TextButton.styleFrom(foregroundColor: SchedulaTheme.primaryTeal),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...List.generate(
                    subCtrls.length,
                    (i) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _field(
                        subCtrls[i],
                        "Subject Name",
                        Icons.library_books_outlined,
                        isSub: true,
                        onDel: () => setSheetState(() => subCtrls.removeAt(i)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: SchedulaTheme.primaryTeal,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: () async {
                        if (nameCtrl.text.isEmpty) return;
                        await _facultyService.processAndSave(
                          id: teacher?.id,
                          name: nameCtrl.text,
                          subjects: subCtrls.map((c) => c.text).where((txt) => txt.isNotEmpty).toList(),
                        );
                        Navigator.pop(context);
                        _loadData();
                        _notify("Saved successfully");
                      },
                      child: Text("Confirm & Save", style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController ctrl, String hint, IconData icon, {bool isSub = false, VoidCallback? onDel}) {
    return TextField(
      controller: ctrl,
      style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: Colors.blueGrey.shade900),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.inter(color: Colors.blueGrey.shade400, fontWeight: FontWeight.w500),
        prefixIcon: Icon(icon, color: Colors.blueGrey.shade400, size: 22),
        suffixIcon: isSub
            ? IconButton(icon: const Icon(Icons.remove_circle, color: Colors.redAccent), onPressed: onDel)
            : null,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Colors.black12, width: 1)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade200, width: 1.5)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: SchedulaTheme.primaryTeal, width: 2)),
      ),
    );
  }

  void _confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text("Delete Faculty", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Text("Are you sure you want to remove this teacher and all linked subjects? This action cannot be undone.", style: GoogleFonts.inter(color: Colors.blueGrey.shade700)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel", style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.blueGrey.shade500))),
          TextButton(
            onPressed: () async {
              await _facultyService.deleteFaculty(id);
              Navigator.pop(context);
              _loadData();
              _notify("Faculty removed");
            },
            child: Text("Yes, Delete", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.redAccent)),
          ),
        ],
      )
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: _glassContainer(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline_rounded, color: Colors.blueGrey.shade300, size: 60),
            const SizedBox(height: 16),
            Text(
              "No Faculty Added Yet",
              style: GoogleFonts.poppins(color: Colors.blueGrey.shade600, fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              "Tap 'Add Faculty' below to get started.",
              style: GoogleFonts.inter(color: Colors.blueGrey.shade400, fontSize: 13),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ).animate().fadeIn(delay: 200.ms),
    );
  }
}