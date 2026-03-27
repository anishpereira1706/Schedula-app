import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../utils/theme.dart';
import '../services/archive_service.dart';
import 'timetable_grid_screen.dart';

class AllArchivesScreen extends StatefulWidget {
  const AllArchivesScreen({super.key});

  @override
  State<AllArchivesScreen> createState() => _AllArchivesScreenState();
}

class _AllArchivesScreenState extends State<AllArchivesScreen> {
  final ArchiveService _archiveService = ArchiveService();
  
  List<ArchiveModel> _archives = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadArchives();
  }

  Future<void> _loadArchives() async {
    final archives = await _archiveService.fetchArchives();
    setState(() {
      _archives = archives;
      _isLoading = false;
    });
  }

  Widget _glassContainer({required Widget child, EdgeInsetsGeometry? padding, double borderRadius = 24, Color? color}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: color ?? Colors.white.withOpacity(0.25),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: Colors.white.withOpacity(0.5), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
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
        title: Text("All Timetables", style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 20, color: Colors.blueGrey.shade900)),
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
            top: -50,
            right: -100,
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
                : _archives.isEmpty 
                    ? _buildEmptyState() 
                    : _buildList(),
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
            Icon(Icons.folder_open_rounded, color: Colors.blueGrey.shade300, size: 60),
            const SizedBox(height: 16),
            Text(
              "No Archives Available",
              style: GoogleFonts.poppins(color: Colors.blueGrey.shade600, fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ).animate().fadeIn(delay: 200.ms),
    );
  }

  Widget _buildList() {
    return RefreshIndicator(
      onRefresh: _loadArchives,
      color: SchedulaTheme.primaryTeal,
      backgroundColor: Colors.white.withOpacity(0.9),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        itemCount: _archives.length,
        itemBuilder: (context, i) {
          final archive = _archives[i];
          final dateStr = DateFormat('MMM d, yyyy h:mm a').format(archive.createdAt);
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _glassContainer(
              padding: const EdgeInsets.all(4),
              borderRadius: 16,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.grid_view_rounded, size: 20, color: SchedulaTheme.primaryTeal),
                ),
                title: Text(archive.title, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.blueGrey.shade900)),
                subtitle: Text("Created $dateStr", style: GoogleFonts.inter(fontSize: 12, color: Colors.blueGrey.shade600, fontWeight: FontWeight.w500)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            title: Text("Delete Archive", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
                            content: Text("Are you sure you want to permanently delete '${archive.title}'?"),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(ctx), child: Text("Cancel", style: GoogleFonts.inter(color: Colors.grey.shade600))),
                              TextButton(
                                onPressed: () async {
                                  Navigator.pop(ctx);
                                  await _archiveService.deleteArchive(archive.id!);
                                  _loadArchives();
                                },
                                child: Text("Delete", style: GoogleFonts.poppins(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                              )
                            ],
                          ),
                        );
                      },
                    ),
                    Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.blueGrey.shade400),
                  ],
                ),
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TimetableGridScreen(
                        config: archive.config,
                        archiveId: archive.id,
                        initialGridData: archive.gridData,
                      )
                    )
                  );
                  _loadArchives();
                },
              ),
            ),
          ).animate().fadeIn(delay: (200 + (50 * i)).ms).moveY(begin: 10);
        },
      ),
    );
  }
}
