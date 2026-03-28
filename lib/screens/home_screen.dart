import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/theme.dart';
import '../widgets/app_drawer.dart';
import '../screens/faculty_hub_screen.dart';
import '../screens/structure_config_screen.dart';
import '../screens/timetable_grid_screen.dart';
import '../services/archive_service.dart';
import '../screens/institution_profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ArchiveService _archiveService = ArchiveService();
  
  List<ArchiveModel> _archives = [];
  bool _isLoading = true;
  String _userName = "Priya";
  String _collegeName = "";
  String _defaultTitle = "";

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final archives = await _archiveService.fetchArchives();
    setState(() {
      _userName = prefs.getString('user_name') ?? "Priya";
      _collegeName = prefs.getString('college_name') ?? "";
      _defaultTitle = prefs.getString('default_title') ?? "";
      _archives = archives;
      _isLoading = false;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadData();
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
      key: _scaffoldKey,
      drawer: const AppDrawer(),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFE8F5E9),
                  Color(0xFFE0F7FA),
                  Color(0xFFEDE7F6),
                ],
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
          
          Positioned(
            bottom: -50,
            left: -100,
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
          ).animate(onPlay: (controller) => controller.repeat(reverse: true)).moveX(end: 30, duration: 5.seconds, curve: Curves.easeInOut),

          SafeArea(
            child: Column(
              children: [
                _buildTopBar(),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _loadData,
                    color: SchedulaTheme.primaryTeal,
                    backgroundColor: Colors.white.withOpacity(0.9),
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 20),
                          
                          GestureDetector(
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const StructureConfigScreen()),
                              );
                              _loadData();
                            },
                            child: _buildPremiumHero(),
                          ),
                          
                          _buildSetupBanner(),
                          
                          const SizedBox(height: 24),
                          _sectionHeader("Management"),
                          const SizedBox(height: 12),
                          _buildFacultyBar(context),

                          const SizedBox(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _sectionHeader("Recent Archives"),
                              Text("${_archives.length} Total", style: GoogleFonts.inter(fontSize: 12, color: Colors.blueGrey.shade400, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _isLoading 
                            ? const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()))
                            : _buildRecentList(),
                          const SizedBox(height: 20),
                        ],
                      ),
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

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => _scaffoldKey.currentState?.openDrawer(),
            child: _glassContainer(
              padding: const EdgeInsets.all(12),
              borderRadius: 16,
              child: const Icon(
                Icons.notes_rounded,
                color: SchedulaTheme.primaryTeal,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "Welcome back,",
                style: GoogleFonts.inter(color: Colors.blueGrey.shade600, fontSize: 13, fontWeight: FontWeight.w500),
              ),
              Text(
                _userName,
                style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blueGrey.shade900),
              ),
            ],
          ),
        ],
      ).animate().fadeIn(duration: 800.ms),
    );
  }

  Widget _buildPremiumHero() {
    return _glassContainer(
      color: Colors.white.withOpacity(0.4),
      borderRadius: 24,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Create Timetable",
                  style: GoogleFonts.poppins(
                    color: Colors.blueGrey.shade900,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Start a new weekly grid seamlessly.",
                  style: GoogleFonts.inter(color: Colors.blueGrey.shade700, fontSize: 13, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: SchedulaTheme.primaryTeal,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.arrow_forward_rounded, color: Colors.white),
          ),
        ],
      )
    ).animate().fadeIn(delay: 200.ms).moveY(begin: 15, curve: Curves.easeOutBack);
  }

  Widget _buildFacultyBar(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const FacultyHubScreen()),
        );
      },
      borderRadius: BorderRadius.circular(24),
      child: _glassContainer(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        borderRadius: 20,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.6),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.people_outline_rounded,
                color: SchedulaTheme.primaryTeal,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                "Faculty & Subjects",
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: Colors.blueGrey.shade800,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: Colors.blueGrey.shade400,
              size: 14,
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 400.ms).moveY(begin: 15);
  }

  Widget _buildRecentList() {
    if (_archives.isEmpty) {
      return _glassContainer(
        padding: const EdgeInsets.all(24),
        borderRadius: 20,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.folder_open_rounded,
                color: Colors.blueGrey.shade300,
                size: 50,
              ),
              const SizedBox(height: 16),
              Text(
                "Archive is Empty",
                style: GoogleFonts.poppins(
                  color: Colors.blueGrey.shade600,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ).animate().fadeIn(delay: 600.ms);
    }
    
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _archives.length > 3 ? 3 : _archives.length,
      itemBuilder: (context, i) {
        final archive = _archives[i];
        final dateStr = DateFormat('MMM d, yyyy').format(archive.createdAt);
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _glassContainer(
            padding: const EdgeInsets.all(2),
            borderRadius: 16,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.grid_view_rounded, size: 18, color: SchedulaTheme.primaryTeal),
              ),
              title: Text(archive.title, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.blueGrey.shade900)),
              subtitle: Text("Created $dateStr", style: GoogleFonts.inter(fontSize: 11, color: Colors.blueGrey.shade600, fontWeight: FontWeight.w500)),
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
                                _loadData();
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
                _loadData();
              },
            ),
          ),
        ).animate().fadeIn(delay: (600 + (100 * i)).ms).moveY(begin: 10);
      },
    );
  }

  Widget _buildSetupBanner() {
    if (_collegeName.isNotEmpty && _defaultTitle.isNotEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(top: 20),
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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.auto_fix_high_rounded, color: Colors.amber.shade800, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Setup Recommended",
                      style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.blueGrey.shade900),
                    ),
                    Text(
                      "Define your institutional defaults for faster scheduling.",
                      style: GoogleFonts.inter(fontSize: 12, color: Colors.blueGrey.shade600, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 45,
            child: ElevatedButton(
              onPressed: () async {
                await Navigator.push(context, MaterialPageRoute(builder: (c) => const InstitutionProfileScreen()));
                _loadData();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: SchedulaTheme.primaryTeal.withOpacity(0.1),
                foregroundColor: SchedulaTheme.primaryTeal,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text("Complete Setup", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13)),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2);
  }

  Widget _sectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w800,
        color: Colors.blueGrey.shade500,
        letterSpacing: 1.2,
      ),
    );
  }
}