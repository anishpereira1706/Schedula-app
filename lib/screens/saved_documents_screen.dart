import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:open_file/open_file.dart';
import '../utils/theme.dart';

class SavedDocumentsScreen extends StatefulWidget {
  const SavedDocumentsScreen({super.key});

  @override
  State<SavedDocumentsScreen> createState() => _SavedDocumentsScreenState();
}

class _SavedDocumentsScreenState extends State<SavedDocumentsScreen> {
  List<File> _documents = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDocuments();
  }

  Future<void> _loadDocuments() async {
    setState(() => _isLoading = true);
    final directory = await getApplicationDocumentsDirectory();
    final List<FileSystemEntity> allFiles = directory.listSync().toList();
    
    if (Platform.isAndroid) {
      final downloadDir = Directory('/storage/emulated/0/Download/Schedula');
      if (downloadDir.existsSync()) {
        allFiles.addAll(downloadDir.listSync());
      }
    }

    final validFiles = allFiles.whereType<File>().where((file) {
      final ext = file.path.split('.').last.toLowerCase();
      return ext == 'pdf' || ext == 'xlsx';
    }).toList();

    // Sort by modified desc
    validFiles.sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));

    setState(() {
      _documents = validFiles;
      _isLoading = false;
    });
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return "$bytes B";
    if (bytes < 1048576) return "${(bytes / 1024).toStringAsFixed(1)} KB";
    return "${(bytes / 1048576).toStringAsFixed(2)} MB";
  }

  Future<void> _deleteDocument(File file) async {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text("Delete File", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Text("Delete this exported document? It cannot be recovered.", style: GoogleFonts.inter(color: Colors.blueGrey.shade700)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text("Cancel", style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.blueGrey.shade500))),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await file.delete();
              _loadDocuments();
            },
            child: Text("Delete", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.redAccent)),
          ),
        ],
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
        title: Text("Saved Documents", style: GoogleFonts.poppins(fontWeight: FontWeight.w800, fontSize: 22, color: Colors.blueGrey.shade900)),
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
                colors: [Color(0xFFF0FDF4), Color(0xFFF8FAFC), Color(0xFFE0F2FE)],
              ),
            ),
          ),
          Positioned(
            top: -50,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Colors.blueAccent.withOpacity(0.15), Colors.transparent],
                ),
              ),
            ),
          ).animate(onPlay: (controller) => controller.repeat(reverse: true)).moveX(end: -50, duration: 6.seconds, curve: Curves.easeInOutSine),
          Positioned(
            top: 150,
            left: -150,
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [SchedulaTheme.primaryTeal.withOpacity(0.2), Colors.transparent],
                ),
              ),
            ),
          ).animate(onPlay: (controller) => controller.repeat(reverse: true)).moveY(end: 50, duration: 5.seconds, curve: Curves.easeInOut),

          SafeArea(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _documents.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                        physics: const BouncingScrollPhysics(),
                        itemCount: _documents.length,
                        itemBuilder: (context, i) {
                          final file = _documents[i];
                          final isPdf = file.path.endsWith('.pdf');
                          final name = file.path.split(Platform.pathSeparator).last;
                          final dateStr = DateFormat('MMM d, yyyy h:mm a').format(file.lastModifiedSync());
                          final sizeStr = _formatSize(file.lengthSync());
                          
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.blueGrey.shade200.withOpacity(0.3),
                                    blurRadius: 24,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(20),
                                  onTap: () => OpenFile.open(file.path),
                                  child: Padding(
                                    padding: const EdgeInsets.all(20),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Row(
                                              children: [
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                                  decoration: BoxDecoration(
                                                    color: isPdf ? Colors.red.withOpacity(0.1) : Colors.teal.withOpacity(0.1),
                                                    borderRadius: BorderRadius.circular(8),
                                                    border: Border.all(color: isPdf ? Colors.red.withOpacity(0.2) : Colors.teal.withOpacity(0.2)),
                                                  ),
                                                  child: Row(
                                                    mainAxisSize: MainAxisSize.min,
                                                    children: [
                                                      Icon(isPdf ? Icons.picture_as_pdf_rounded : Icons.table_chart_rounded, size: 12, color: isPdf ? Colors.redAccent : SchedulaTheme.primaryTeal),
                                                      const SizedBox(width: 4),
                                                      Text(isPdf ? "PDF" : "EXCEL", style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 10, color: isPdf ? Colors.redAccent : SchedulaTheme.primaryTeal)),
                                                    ],
                                                  ),
                                                ),
                                                if (i == 0) ...[
                                                  const SizedBox(width: 8),
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                                    decoration: BoxDecoration(
                                                      color: Colors.green.shade50,
                                                      border: Border.all(color: Colors.green.shade200),
                                                      borderRadius: BorderRadius.circular(8),
                                                    ),
                                                    child: Text(
                                                      "NEW",
                                                      style: GoogleFonts.poppins(
                                                        fontWeight: FontWeight.bold,
                                                        fontSize: 10, 
                                                        color: Colors.green.shade700, 
                                                        letterSpacing: 1
                                                      ),
                                                    ),
                                                  ).animate().scale(delay: 400.ms, curve: Curves.easeOutBack),
                                                ],
                                              ],
                                            ),
                                            Text(
                                              sizeStr,
                                              style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 12, color: Colors.blueGrey.shade400),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 16),
                                        Text(
                                          name,
                                          style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 13, color: Colors.blueGrey.shade800, height: 1.4),
                                        ),
                                        const SizedBox(height: 16),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: [
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text("Exported On", style: GoogleFonts.inter(fontSize: 10, color: Colors.blueGrey.shade400)),
                                                const SizedBox(height: 2),
                                                Text(dateStr, style: GoogleFonts.inter(fontSize: 12, color: Colors.blueGrey.shade700, fontWeight: FontWeight.w600)),
                                              ],
                                            ),
                                            Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Container(
                                                  decoration: BoxDecoration(
                                                    color: Colors.blueGrey.shade50,
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: IconButton(
                                                    icon: Icon(Icons.share_rounded, color: Colors.blueGrey.shade700, size: 18),
                                                    constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                                                    padding: EdgeInsets.zero,
                                                    splashRadius: 20,
                                                    onPressed: () => Share.shareXFiles([XFile(file.path)]),
                                                  ),
                                                ),
                                                const SizedBox(width: 10),
                                                Container(
                                                  decoration: BoxDecoration(
                                                    color: Colors.red.shade50,
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: IconButton(
                                                    icon: Icon(Icons.delete_outline_rounded, color: Colors.red.shade400, size: 18),
                                                    constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                                                    padding: EdgeInsets.zero,
                                                    splashRadius: 20,
                                                    onPressed: () => _deleteDocument(file),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ).animate().fadeIn(delay: (100 + (50 * i)).ms).moveY(begin: 10);
                        },
                      ),
          ),
        ],
      ),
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
            Icon(Icons.file_copy_outlined, color: Colors.blueGrey.shade300, size: 60),
            const SizedBox(height: 16),
            Text(
              "No Exported Documents",
              style: GoogleFonts.poppins(color: Colors.blueGrey.shade600, fontSize: 18, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              "Generate some PDFs or Excels to see them here.",
              style: GoogleFonts.inter(color: Colors.blueGrey.shade400, fontSize: 13),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ).animate().fadeIn(delay: 200.ms),
    );
  }
}
