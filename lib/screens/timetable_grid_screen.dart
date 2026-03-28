import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import '../utils/theme.dart';
import '../services/structure_service.dart';
import '../models/teacher_model.dart';
import '../models/subject_model.dart';
import '../services/faculty_service.dart';
import '../services/archive_service.dart';
import '../services/export_service.dart';

class TimetableGridScreen extends StatefulWidget {
  final Map<String, dynamic> config;
  final int? archiveId;
  final Map<String, Map<String, dynamic>>? initialGridData;
  const TimetableGridScreen({
    super.key,
    required this.config,
    this.archiveId,
    this.initialGridData,
  });

  @override
  State<TimetableGridScreen> createState() => _TimetableGridScreenState();
}

class _TimetableGridScreenState extends State<TimetableGridScreen> {
  final List<String> _days = [
    "DAYS",
    "Monday",
    "Tuesday",
    "Wednesday",
    "Thursday",
    "Friday",
    "Saturday",
  ];
  final _service = StructureService();
  final _facultyService = FacultyService();
  final _archiveService = ArchiveService();
  final _exportService = ExportService();

  late List<String> _slots;
  List<Teacher> _teachers = [];
  bool _isLoading = true;

  int? _currentArchiveId;
  Map<String, Map<String, dynamic>> _gridData = {};
  final List<Color> _palette = [
    Colors.blue.shade700,
    Colors.red.shade700,
    Colors.green.shade700,
    Colors.orange.shade800,
    Colors.purple.shade700,
    Colors.pink.shade700,
    Colors.indigo.shade700,
    Colors.cyan.shade800,
    Colors.brown.shade700,
    Colors.teal.shade700,
    Colors.deepOrange.shade700,
    Colors.amber.shade900,
    Colors.deepPurple.shade700,
    Colors.blueGrey.shade700,
    Colors.lime.shade900,
    const Color(0xFFC2185B), // Maroon-ish Pink
  ];

  Color _getTeacherColor(Teacher teacher) {
    // Use unique Database ID if available, otherwise fallback to name hash
    final int hash = teacher.id ?? teacher.name.hashCode;

    // Pick from the fixed palette
    return _palette[hash.abs() % _palette.length];
  }

  @override
  void initState() {
    super.initState();
    _currentArchiveId = widget.archiveId;
    if (widget.initialGridData != null) {
      _gridData = Map.from(widget.initialGridData!);
    }
    _loadFaculty();
  }

  Future<void> _loadFaculty() async {
    final teachers = await _facultyService.fetchAllFaculty();
    setState(() {
      _teachers = teachers;
      _isLoading = false;
    });
  }

  Future<void> _saveTimetable() async {
    try {
      await _archiveService.saveArchive(
        widget.config,
        _gridData,
        existingId: _currentArchiveId,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Timetable saved successfully!',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            backgroundColor: SchedulaTheme.primaryTeal,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to save timetable'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _slots = _service.generateTimeSlots(
      startTime: widget.config['startTime'].format(context),
      totalPeriods: widget.config['periodCount'],
      lunchAfter: widget.config['lunchAfter'],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.save_rounded,
              color: SchedulaTheme.primaryTeal,
            ),
            onPressed: _saveTimetable,
            tooltip: "Save Timetable",
          ),
          IconButton(
            icon: const Icon(Icons.file_download_outlined),
            onPressed: _showExportOptions,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildPaperHeader(),

                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.vertical,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: _buildGridRowOfColumns(),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildPaperHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade100, width: 2),
        ),
      ),
      child: Column(
        children: [
          Text(
            widget.config['collegeName'],
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: Colors.blueGrey.shade900,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: SchedulaTheme.primaryTeal.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              "${widget.config['title']} • ${widget.config['dateRange']}",
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
                fontSize: 11,
                color: SchedulaTheme.primaryTeal,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGridRowOfColumns() {
    int lunchAfter = widget.config['lunchAfter'];

    List<Widget> columns = [
      Column(
        children: [
          _buildHeaderCell("DAYS", 80),
          ..._days.skip(1).map((day) => _buildDayHeaderCell(day)),
        ],
      ),
    ];

    for (int i = 0; i < _slots.length; i++) {
      if (i == lunchAfter) {
        columns.add(_buildLunchColumn());
      }
      columns.add(_buildPeriodColumn(i));
    }

    if (lunchAfter == _slots.length) {
      columns.add(_buildLunchColumn());
    }

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: columns);
  }

  Widget _buildHeaderCell(String text, double width) {
    return Container(
      width: width,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Center(
        child: Text(
          text,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 11,
            color: Colors.blueGrey.shade800,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildDayHeaderCell(String text) {
    return Container(
      width: 80,
      height: 70,
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Center(
        child: Text(
          text,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 12,
            color: Colors.blueGrey.shade800,
          ),
        ),
      ),
    );
  }

  Widget _buildPeriodColumn(int periodIndex) {
    return Column(
      children: [
        _buildHeaderCell(_slots[periodIndex], 110),
        ...List.generate(_days.length - 1, (dayIndex) {
          final cellKey = "${dayIndex + 1}_$periodIndex";
          final assigned = _gridData[cellKey];
          final teacherColor = assigned != null
              ? _getTeacherColor(assigned['teacher'] as Teacher)
              : Colors.grey.shade200;

          return GestureDetector(
            onTap: () => _openAssignmentPicker(cellKey),
            child: Container(
              width: 110,
              height: 70,
              decoration: BoxDecoration(
                color: assigned != null
                    ? teacherColor.withOpacity(0.2)
                    : Colors.white,
                border: Border(
                  top: BorderSide(color: Colors.grey.shade200),
                  bottom: BorderSide(color: Colors.grey.shade200),
                  right: BorderSide(color: Colors.grey.shade200),
                  left: BorderSide(
                    color: teacherColor,
                    width: assigned != null ? 5 : 1,
                  ),
                ),
              ),
              child: assigned == null
                  ? Center(
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: teacherColor.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.add,
                          color: teacherColor.withOpacity(0.5),
                          size: 20,
                        ),
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10.0,
                        vertical: 8.0,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            (assigned['subject'] as Subject).name,
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                              color: Colors.blueGrey.shade900,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const Spacer(),
                          Row(
                            children: [
                              Icon(Icons.person, size: 12, color: teacherColor),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  (assigned['teacher'] as Teacher).name,
                                  style: GoogleFonts.inter(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.blueGrey.shade600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildLunchColumn() {
    return Column(
      children: [
        Container(
          width: 40,
          height: 40 + 70.0 * (_days.length - 1),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Center(
            child: RotatedBox(
              quarterTurns: 3,
              child: Text(
                "LUNCH BREAK",
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  letterSpacing: 8,
                  color: Colors.blueGrey.shade300,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showExportOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  "Export Timetable",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
                title: const Text("Export as PDF"),
                onTap: () {
                  Navigator.pop(context);
                  _exportPdf();
                },
              ),
              ListTile(
                leading: const Icon(Icons.table_chart, color: Colors.green),
                title: const Text("Export as Excel"),
                onTap: () {
                  Navigator.pop(context);
                  _exportExcel();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _exportPdf() async {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Generating PDF...')));

    final file = await _exportService.exportAsPdf(
      config: widget.config,
      days: _days,
      slots: _slots,
      gridData: _gridData,
      lunchAfter: widget.config['lunchAfter'],
    );

    if (file != null && mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      final controller = ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Saved to Downloads/Schedula!'),
          duration: const Duration(seconds: 5),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          action: SnackBarAction(
            label: 'SHARE',
            textColor: SchedulaTheme.primaryTeal,
            onPressed: () {
              Share.shareXFiles([
                XFile(file.path),
              ], text: 'Here is the timetable pdf');
            },
          ),
        ),
      );

      Future.delayed(const Duration(seconds: 5), () {
        try {
          controller.close();
        } catch (_) {}
      });
    }
  }

  void _exportExcel() async {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Generating Excel...')));
    final file = await _exportService.exportAsExcel(
      title: widget.config['title'].toString().replaceAll(" ", "_"),
      days: _days,
      slots: _slots,
      gridData: _gridData,
      lunchAfter: widget.config['lunchAfter'],
    );

    if (file != null && mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      final controller = ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Saved to Downloads/Schedula!'),
          duration: const Duration(seconds: 5),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          action: SnackBarAction(
            label: 'SHARE',
            textColor: SchedulaTheme.primaryTeal,
            onPressed: () {
              Share.shareXFiles([
                XFile(file.path),
              ], text: 'Here is the timetable excel');
            },
          ),
        ),
      );

      Future.delayed(const Duration(seconds: 5), () {
        try {
          controller.close();
        } catch (_) {}
      });
    }
  }

  void _openAssignmentPicker(String cellKey) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(color: Colors.black12, blurRadius: 20, spreadRadius: 2),
          ],
        ),
        child: Column(
          children: [
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Assign Subject",
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.blueGrey.shade900,
                    ),
                  ),
                  if (_gridData.containsKey(cellKey))
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.redAccent,
                        backgroundColor: Colors.red.shade50,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.delete_outline, size: 18),
                      label: Text(
                        "Clear",
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                      ),
                      onPressed: () {
                        setState(() => _gridData.remove(cellKey));
                        Navigator.pop(context);
                      },
                    ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: _teachers.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.person_off_rounded,
                            size: 60,
                            color: Colors.grey.shade300,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            "No faculty found.\nAdd faculty first!",
                            textAlign: TextAlign.center,
                            style: GoogleFonts.inter(
                              color: Colors.grey.shade600,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(24),
                      itemCount: _teachers.length,
                      separatorBuilder: (c, i) => const SizedBox(height: 16),
                      itemBuilder: (context, i) {
                        final teacher = _teachers[i];
                        if (teacher.subjects.isEmpty)
                          return const SizedBox.shrink();
                        return Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade200),
                            borderRadius: BorderRadius.circular(16),
                            color: Colors.white,
                          ),
                          child: Theme(
                            data: Theme.of(
                              context,
                            ).copyWith(dividerColor: Colors.transparent),
                            child: ExpansionTile(
                              tilePadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              title: Text(
                                teacher.name,
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                  color: Colors.blueGrey.shade800,
                                ),
                              ),
                              leading: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: SchedulaTheme.primaryTeal.withOpacity(
                                    0.1,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.person,
                                  color: SchedulaTheme.primaryTeal,
                                ),
                              ),
                              childrenPadding: const EdgeInsets.only(
                                left: 16,
                                right: 16,
                                bottom: 20,
                              ),
                              expandedCrossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    "Select Subject:",
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: teacher.subjects.map((subject) {
                                    return ActionChip(
                                      elevation: 0,
                                      pressElevation: 2,
                                      backgroundColor: Colors.white,
                                      side: BorderSide(
                                        color: Colors.grey.shade300,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      labelPadding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      label: Text(
                                        subject.name,
                                        style: GoogleFonts.inter(
                                          fontWeight: FontWeight.w600,
                                          color: Colors.blueGrey.shade700,
                                        ),
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _gridData[cellKey] = {
                                            'teacher': teacher,
                                            'subject': subject,
                                          };
                                        });
                                        Navigator.pop(context);
                                      },
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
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
