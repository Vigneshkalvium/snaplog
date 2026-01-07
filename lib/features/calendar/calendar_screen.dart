import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import '../../data/models/worklog.dart';
import '../../data/local/hive_service.dart';
import '../../core/utils/month_cycle_helper.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final HiveService _hiveService = HiveService();
  late DateTime _startDate;
  late DateTime _endDate;
  Map<String, WorkLog> _worklogsMap = {};

  @override
  void initState() {
    super.initState();
    // Use dynamic month cycle (25th to 25th)
    final cycle = MonthCycleHelper.getCurrentCycle();
    _startDate = cycle.start;
    _endDate = cycle.end;
    _loadWorklogs();
  }

  void _loadWorklogs() {
    final allWorklogs = _hiveService.getDateRangeWorklogs(_startDate, _endDate);
    setState(() {
      _worklogsMap = {for (var log in allWorklogs) log.dateKey: log};
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Calendar View',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildDateRangeHeader(),
          Expanded(child: _buildCalendarGrid()),
        ],
      ),
    );
  }

  Widget _buildDateRangeHeader() {
    final dateFormat = DateFormat('MMM d, yyyy');
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '${dateFormat.format(_startDate)} - ${dateFormat.format(_endDate)}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF6B7280),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarGrid() {
    final now = DateTime.now();
    final days = <DateTime>[];
    final screenWidth = MediaQuery.of(context).size.width;

    for (
      var date = _startDate;
      date.isBefore(_endDate) || date.isAtSameMomentAs(_endDate);
      date = date.add(const Duration(days: 1))
    ) {
      days.add(date);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = screenWidth < 360 ? 2 : 3;
        final spacing = screenWidth < 360 ? 8.0 : 12.0;

        return GridView.builder(
          padding: EdgeInsets.all(screenWidth < 360 ? 12 : 20),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
            childAspectRatio: 0.85,
          ),
          itemCount: days.length,
          itemBuilder: (context, index) {
            final date = days[index];
            final dateKey = _getDateKey(date);
            final worklog = _worklogsMap[dateKey];
            final isToday =
                date.year == now.year &&
                date.month == now.month &&
                date.day == now.day;
            final isPast = date.isBefore(now) && !isToday;
            final isFuture = date.isAfter(now);

            return _buildDayCard(date, worklog, isToday, isPast, isFuture);
          },
        );
      },
    );
  }

  Widget _buildDayCard(
    DateTime date,
    WorkLog? worklog,
    bool isToday,
    bool isPast,
    bool isFuture,
  ) {
    final dayFormat = DateFormat('EEE');
    final isSunday = date.weekday == DateTime.sunday;

    return GestureDetector(
      onTap: isFuture || isSunday
          ? null
          : () {
              _showDateDetailsDialog(date, worklog, isToday, isPast);
            },
      child: Container(
        decoration: BoxDecoration(
          color: isSunday ? const Color(0xFFE1BEE7) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSunday
                ? const Color(0xFF9C27B0)
                : isToday
                ? const Color(0xFF4355F6)
                : worklog?.isSubmitted == true
                ? const Color(0xFF4CAF50)
                : const Color(0xFFE0E0E0),
            width: isToday || isSunday ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isSunday)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF9C27B0),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Week Off',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              )
            else ...[
              Text(
                dayFormat.format(date),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: isFuture
                      ? const Color(0xFFBDBDBD)
                      : isToday
                      ? const Color(0xFF4355F6)
                      : const Color(0xFF6B7280),
                ),
              ),
            ],
            const SizedBox(height: 4),
            Text(
              date.day.toString(),
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: isSunday
                    ? const Color(0xFF9C27B0)
                    : isFuture
                    ? const Color(0xFFBDBDBD)
                    : isToday
                    ? const Color(0xFF4355F6)
                    : Colors.black,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat('MMM').format(date),
              style: TextStyle(
                fontSize: 12,
                color: isSunday
                    ? const Color(0xFF9C27B0)
                    : isFuture
                    ? const Color(0xFFBDBDBD)
                    : const Color(0xFF6B7280),
              ),
            ),
            const SizedBox(height: 8),
            if (isSunday)
              const Icon(
                Icons.weekend_outlined,
                color: Color(0xFF9C27B0),
                size: 20,
              )
            else if (worklog?.isSubmitted == true)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.check,
                  color: Color(0xFF4CAF50),
                  size: 16,
                ),
              )
            else if (isFuture)
              const Icon(Icons.lock_outline, color: Color(0xFFBDBDBD), size: 20)
            else if (isPast)
              const Icon(
                Icons.remove_circle_outline,
                color: Color(0xFFFF9800),
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  String _getDateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  void _showDateDetailsDialog(
    DateTime date,
    WorkLog? worklog,
    bool isToday,
    bool isPast,
  ) {
    final dateFormat = DateFormat('EEEE, MMM d, yyyy');
    final timeFormat = DateFormat('h:mm a');
    final isSubmitted = worklog?.isSubmitted ?? false;
    final hasPhoto = worklog?.photoPath != null;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400, maxHeight: 600),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header with close button
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isSubmitted
                        ? const Color(0xFFE8F5E9)
                        : isPast
                        ? const Color(0xFFFFF4E6)
                        : const Color(0xFFE8EAFF),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              dateFormat.format(date),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  isSubmitted
                                      ? Icons.check_circle
                                      : isPast
                                      ? Icons.cancel_outlined
                                      : Icons.event_available,
                                  color: isSubmitted
                                      ? const Color(0xFF4CAF50)
                                      : isPast
                                      ? const Color(0xFFFF9800)
                                      : const Color(0xFF4355F6),
                                  size: 18,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  isSubmitted
                                      ? 'Submitted'
                                      : isPast
                                      ? 'Not Submitted'
                                      : isToday
                                      ? 'Today'
                                      : 'Available',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: isSubmitted
                                        ? const Color(0xFF4CAF50)
                                        : isPast
                                        ? const Color(0xFFFF9800)
                                        : const Color(0xFF4355F6),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),

                // Content
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (hasPhoto && worklog!.photoPath != null) ...[
                          // Photo preview
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.file(
                              File(worklog.photoPath!),
                              width: double.infinity,
                              height: 250,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  width: double.infinity,
                                  height: 250,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF5F5F7),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: const Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.broken_image_outlined,
                                        size: 48,
                                        color: Color(0xFF9E9E9E),
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        'Image not available',
                                        style: TextStyle(
                                          color: Color(0xFF9E9E9E),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                          if (isSubmitted && worklog.submittedAt != null) ...[
                            const SizedBox(height: 20),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF5F5F7),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.access_time,
                                    color: Color(0xFF6B7280),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Submitted at',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF6B7280),
                                          ),
                                        ),
                                        Text(
                                          timeFormat.format(
                                            worklog.submittedAt!,
                                          ),
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ] else ...[
                          // No photo placeholder
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(40),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5F5F7),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  isPast
                                      ? Icons.photo_library_outlined
                                      : isToday
                                      ? Icons.add_a_photo_outlined
                                      : Icons.event,
                                  size: 64,
                                  color: const Color(0xFF9E9E9E),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  isPast
                                      ? 'No photo submitted'
                                      : isToday
                                      ? 'No photo yet'
                                      : 'No submission',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF6B7280),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  isPast
                                      ? 'This worklog was not submitted'
                                      : isToday
                                      ? 'Capture your worklog today'
                                      : 'Available for submission',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFF9E9E9E),
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                // Bottom close button
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: const Color(0xFF4355F6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Close',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
