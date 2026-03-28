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
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.blueGrey.shade200.withOpacity(0.2),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: SchedulaTheme.primaryTeal.withOpacity(0.08),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.person_outline_rounded, color: SchedulaTheme.primaryTeal, size: 18),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    teacher.name,
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16, color: Colors.blueGrey.shade900),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(color: Colors.blueGrey.shade50, shape: BoxShape.circle),
                  child: IconButton(
                    icon: Icon(Icons.edit_outlined, color: Colors.blueGrey.shade600, size: 18),
                    onPressed: () => _openEditor(teacher: teacher),
                    constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                    padding: EdgeInsets.zero,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(color: Colors.red.shade50, shape: BoxShape.circle),
                  child: IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 18),
                    onPressed: () => _confirmDelete(teacher.id!),
                    constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                    padding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
            if (teacher.subjects.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                "ASSIGNED SUBJECTS",
                style: GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: 10, color: Colors.blueGrey.shade400, letterSpacing: 1),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: teacher.subjects.map((s) => _buildChip(s.name)).toList(),
              ),
            ]
          ],
        ),
      ),
    ).animate().fadeIn().moveY(begin: 10, curve: Curves.easeOut);
  }



  Widget _buildChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.blueGrey.shade100, width: 1),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.blueGrey.shade800),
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
                    style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.blueGrey.shade900),
                  ),
                  const SizedBox(height: 24),
                  _field(nameCtrl, "Teacher's Name", Icons.person_outline),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("SUBJECTS", style: GoogleFonts.inter(fontWeight: FontWeight.w800, color: Colors.blueGrey.shade400, fontSize: 11, letterSpacing: 1)),
                      TextButton.icon(
                        onPressed: () => setSheetState(() => subCtrls.add(TextEditingController())),
                        icon: const Icon(Icons.add_circle_outline_rounded, size: 16),
                        label: Text("Add subject", style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13)),
                        style: TextButton.styleFrom(foregroundColor: SchedulaTheme.primaryTeal, padding: EdgeInsets.zero),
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
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: SchedulaTheme.primaryTeal,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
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
                      child: Text("Confirm & Save", style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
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
      style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: Colors.blueGrey.shade900, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.inter(color: Colors.blueGrey.shade400, fontWeight: FontWeight.w500, fontSize: 14),
        prefixIcon: Icon(icon, color: Colors.blueGrey.shade400, size: 20),
        suffixIcon: isSub
            ? IconButton(icon: const Icon(Icons.remove_circle, color: Colors.redAccent, size: 20), onPressed: onDel)
            : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Colors.black12, width: 1)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.grey.shade100, width: 1.5)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: SchedulaTheme.primaryTeal, width: 2)),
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
      child: Container(
        margin: const EdgeInsets.all(40),
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 24, offset: const Offset(0, 10)),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.blueGrey.shade50, shape: BoxShape.circle),
              child: Icon(Icons.people_outline_rounded, color: Colors.blueGrey.shade300, size: 40),
            ),
            const SizedBox(height: 24),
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