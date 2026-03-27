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
    final allFiles = directory.listSync();
    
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
                          final sizeMB = (file.lengthSync() / (1024 * 1024)).toStringAsFixed(2);
                          
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: _glassContainer(
                              padding: const EdgeInsets.all(8),
                              borderRadius: 20,
                              child: ListTile(
                                onTap: () => OpenFile.open(file.path),
                                leading: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.6),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    isPdf ? Icons.picture_as_pdf_rounded : Icons.table_chart_rounded,
                                    color: isPdf ? Colors.redAccent : Colors.teal.shade700,
                                    size: 26,
                                  ),
                                ),
                                title: Text(name, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.blueGrey.shade900), maxLines: 1, overflow: TextOverflow.ellipsis),
                                subtitle: Text("$dateStr • $sizeMB MB", style: GoogleFonts.inter(fontSize: 12, color: Colors.blueGrey.shade600, fontWeight: FontWeight.w500)),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: Icon(Icons.share_rounded, color: Colors.blueGrey.shade400, size: 22),
                                      onPressed: () => Share.shareXFiles([XFile(file.path)]),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 22),
                                      onPressed: () => _deleteDocument(file),
                                    ),
                                  ],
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
