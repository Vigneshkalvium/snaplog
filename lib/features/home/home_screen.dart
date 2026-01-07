import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import 'home_viewmodel.dart';
import '../../core/utils/date_helper.dart';
import '../calendar/calendar_screen.dart';
import '../monthly_summary/monthly_summary_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  late final HomeViewModel _viewModel;
  late AnimationController _successAnimationController;
  late Animation<double> _successScaleAnimation;
  bool _showSuccessAnimation = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _viewModel = HomeViewModel();
    _viewModel.addListener(_onViewModelChanged);

    // Initialize success animation
    _successAnimationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _successScaleAnimation = CurvedAnimation(
      parent: _successAnimationController,
      curve: Curves.elasticOut,
    );

    _initializeApp();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _successAnimationController.dispose();
    _viewModel.removeListener(_onViewModelChanged);
    _viewModel.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      _checkForNewDay();
    }
  }

  Future<void> _initializeApp() async {
    await _checkForNewDay();
    await _viewModel.initialize();
  }

  Future<void> _checkForNewDay() async {
    final isNewDay = await DateHelper.isNewDay();
    if (isNewDay) {
      await _viewModel.resetForNewDay();
      await DateHelper.saveToday();
    }
  }

  void _onViewModelChanged() {
    setState(() {
      // Show success animation only when submission just happened
      if (_viewModel.justSubmitted && !_showSuccessAnimation) {
        _showSuccessAnimation = true;
        _successAnimationController.forward();
        HapticFeedback.heavyImpact();

        // Hide animation after delay
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            setState(() {
              _showSuccessAnimation = false;
            });
            _successAnimationController.reset();
          }
        });
      }

      // Show error if any
      if (_viewModel.errorMessage != null) {
        HapticFeedback.mediumImpact();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_viewModel.errorMessage!),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
        _viewModel.clearError();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                _buildAppBar(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 24),
                        _buildWeeklyIndicator(),
                        const SizedBox(height: 32),
                        _buildDateDisplay(),
                        const SizedBox(height: 16),
                        _buildStatusBadge(),
                        const SizedBox(height: 24),
                        _buildPhotoArea(),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
                _buildSubmitButton(),
              ],
            ),
          ),
          if (_showSuccessAnimation) _buildSuccessOverlay(),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    final screenWidth = MediaQuery.of(context).size.width;
    final iconSize = screenWidth < 360 ? 40.0 : 48.0;
    final titleSize = screenWidth < 360 ? 20.0 : 24.0;
    final padding = screenWidth < 360 ? 12.0 : 20.0;

    return Padding(
      padding: EdgeInsets.all(padding),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Logo section
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: iconSize,
                  height: iconSize,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      'assets/icon/app_icon.png',
                      width: iconSize,
                      height: iconSize,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: const Color(0xFFE8EAFF),
                          child: Icon(
                            Icons.assignment_outlined,
                            color: const Color(0xFF4355F6),
                            size: iconSize * 0.5,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                SizedBox(width: screenWidth < 360 ? 8 : 12),
                Text(
                  'SnapLog',
                  style: TextStyle(
                    fontSize: titleSize,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
          // Calendar and Profile section
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Monthly report icon
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MonthlySummaryScreen(),
                    ),
                  );
                },
                child: Container(
                  width: iconSize,
                  height: iconSize,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.assessment_outlined,
                    color: const Color(0xFF4CAF50),
                    size: iconSize * 0.45,
                  ),
                ),
              ),
              SizedBox(width: screenWidth < 360 ? 8 : 12),
              // Calendar icon
              GestureDetector(
                onTap: () async {
                  HapticFeedback.lightImpact();
                  final selectedDate = await Navigator.push<DateTime>(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CalendarScreen(),
                    ),
                  );
                  if (selectedDate != null) {
                    await _viewModel.selectDate(selectedDate);
                  }
                },
                child: Container(
                  width: iconSize,
                  height: iconSize,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.calendar_today_outlined,
                    color: const Color(0xFF4355F6),
                    size: iconSize * 0.45,
                  ),
                ),
              ),
              SizedBox(width: screenWidth < 360 ? 8 : 12),
              // Profile avatar
              Stack(
                children: [
                  Container(
                    width: iconSize,
                    height: iconSize,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFD7CC),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.person,
                      color: const Color(0xFFFF6B4A),
                      size: iconSize * 0.58,
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: const Color(0xFF4CAF50),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyIndicator() {
    final now = DateTime.now();
    final weekday = now.weekday; // 1 = Monday, 7 = Sunday
    final monday = now.subtract(Duration(days: weekday - 1));
    final screenWidth = MediaQuery.of(context).size.width;
    final circleSize = (screenWidth - 80) / 7; // Responsive circle size
    final fontSize = circleSize * 0.35;
    final dayLabelSize = circleSize * 0.27;

    final days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final weeklyStatus = _viewModel.weeklyStatus;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(7, (index) {
          final date = monday.add(Duration(days: index));
          final isToday =
              date.day == now.day &&
              date.month == now.month &&
              date.year == now.year;
          final worklog = weeklyStatus.length > index
              ? weeklyStatus[index]
              : null;
          final isSubmitted = worklog?.isSubmitted ?? false;

          return Flexible(
            child: Column(
              children: [
                Text(
                  days[index],
                  style: TextStyle(
                    fontSize: dayLabelSize.clamp(10, 14),
                    fontWeight: FontWeight.w500,
                    color: isToday
                        ? const Color(0xFF4355F6)
                        : const Color(0xFF9E9E9E),
                  ),
                ),
                SizedBox(height: circleSize * 0.15),
                Container(
                  width: circleSize.clamp(36, 48),
                  height: circleSize.clamp(36, 48),
                  decoration: BoxDecoration(
                    color: isToday
                        ? const Color(0xFF4355F6)
                        : isSubmitted
                        ? const Color(0xFFE8F5E9)
                        : const Color(0xFFE0E0E0),
                    shape: BoxShape.circle,
                    boxShadow: isToday
                        ? [
                            BoxShadow(
                              color: const Color(
                                0xFF4355F6,
                              ).withValues(alpha: 0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      date.day.toString(),
                      style: TextStyle(
                        fontSize: fontSize.clamp(14, 18),
                        fontWeight: FontWeight.bold,
                        color: isToday
                            ? Colors.white
                            : isSubmitted
                            ? const Color(0xFF4CAF50)
                            : const Color(0xFF9E9E9E),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildDateDisplay() {
    final selectedDate = _viewModel.selectedDate;
    final dateFormat = DateFormat('EEEE, MMM d');
    final isPast = _viewModel.isPast;
    final isFuture = _viewModel.isFuture;
    final isToday = _viewModel.isToday;
    final screenWidth = MediaQuery.of(context).size.width;
    final dateTextSize = screenWidth < 360 ? 24.0 : 32.0;
    final iconSize = screenWidth < 360 ? 28.0 : 32.0;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Previous day button
        IconButton(
          onPressed: isPast || isToday
              ? () {
                  HapticFeedback.lightImpact();
                  _viewModel.goToPreviousDay();
                }
              : null,
          icon: Icon(
            Icons.chevron_left,
            color: (isPast || isToday)
                ? const Color(0xFF4355F6)
                : const Color(0xFFE0E0E0),
            size: iconSize,
          ),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
        SizedBox(width: screenWidth < 360 ? 4 : 8),
        // Date text
        Flexible(
          child: Column(
            children: [
              Text(
                dateFormat.format(selectedDate),
                style: TextStyle(
                  fontSize: dateTextSize,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
                textAlign: TextAlign.center,
              ),
              if (!isToday)
                Text(
                  isPast ? 'Past Submission' : 'Future Date',
                  style: TextStyle(
                    fontSize: screenWidth < 360 ? 12 : 14,
                    fontWeight: FontWeight.w500,
                    color: isPast
                        ? const Color(0xFF4CAF50)
                        : const Color(0xFF9E9E9E),
                  ),
                  textAlign: TextAlign.center,
                ),
            ],
          ),
        ),
        SizedBox(width: screenWidth < 360 ? 4 : 8),
        // Next day button
        IconButton(
          onPressed: !isFuture
              ? () {
                  HapticFeedback.lightImpact();
                  _viewModel.goToNextDay();
                }
              : null,
          icon: Icon(
            Icons.chevron_right,
            color: !isFuture
                ? const Color(0xFF4355F6)
                : const Color(0xFFE0E0E0),
            size: iconSize,
          ),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
      ],
    );
  }

  Widget _buildStatusBadge() {
    final isSubmitted = _viewModel.isSubmitted;
    final isPast = _viewModel.isPast;
    final isFuture = _viewModel.isFuture;

    Color bgColor;
    Color iconColor;
    Color textColor;
    IconData icon;
    String text;

    if (isFuture) {
      bgColor = const Color(0xFFF5F5F7);
      iconColor = const Color(0xFF9E9E9E);
      textColor = const Color(0xFF9E9E9E);
      icon = Icons.lock_outline;
      text = 'Future date locked';
    } else if (isSubmitted) {
      bgColor = const Color(0xFFE8F5E9);
      iconColor = const Color(0xFF4CAF50);
      textColor = const Color(0xFF4CAF50);
      icon = Icons.check_circle;
      text = isPast ? 'Submitted' : 'Submitted';
    } else if (isPast) {
      bgColor = const Color(0xFFFFF4E6);
      iconColor = const Color(0xFFFF9800);
      textColor = const Color(0xFFFF9800);
      icon = Icons.cancel_outlined;
      text = 'Not submitted';
    } else {
      bgColor = const Color(0xFFFFF4E6);
      iconColor = const Color(0xFFFF9800);
      textColor = const Color(0xFFFF9800);
      icon = Icons.access_time;
      text = 'Pending submission';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoArea() {
    final photoPath = _viewModel.photoPath;
    final isSubmitted = _viewModel.isSubmitted;
    final isFuture = _viewModel.isFuture;

    return GestureDetector(
      onTap: (isSubmitted || isFuture)
          ? null
          : () {
              HapticFeedback.lightImpact();
              _viewModel.handlePhotoCapture();
            },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        width: double.infinity,
        height: 520,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSubmitted
                ? const Color(0xFF4CAF50)
                : isFuture
                ? const Color(0xFFE0E0E0)
                : const Color(0xFFE0E0E0),
            width: 2,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: photoPath != null
            ? Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Image.file(
                      File(photoPath),
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildPhotoPlaceholder();
                      },
                    ),
                  ),
                  if (isSubmitted)
                    Positioned(
                      top: 16,
                      right: 16,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4CAF50),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ),
                  if (isFuture)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.lock_outline,
                            color: Colors.white,
                            size: 64,
                          ),
                        ),
                      ),
                    ),
                ],
              )
            : _buildPhotoPlaceholder(),
      ),
    );
  }

  Widget _buildPhotoPlaceholder() {
    final isSubmitted = _viewModel.isSubmitted;
    final isFuture = _viewModel.isFuture;
    final isPast = _viewModel.isPast;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F7),
            shape: BoxShape.circle,
          ),
          child: Icon(
            isFuture
                ? Icons.lock_outline
                : isSubmitted
                ? Icons.check_circle
                : isPast
                ? Icons.photo_library_outlined
                : Icons.add_a_photo_outlined,
            size: 48,
            color: isFuture
                ? const Color(0xFF9E9E9E)
                : isSubmitted
                ? const Color(0xFF4CAF50)
                : const Color(0xFF9E9E9E),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          isFuture
              ? "Future date locked"
              : isSubmitted
              ? "Worklog submitted!"
              : isPast
              ? "No submission found"
              : "Capture today's worklog",
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Text(
            isFuture
                ? 'You cannot upload or submit worklogs for future dates.'
                : isSubmitted
                ? 'Great job! Your worklog has been submitted successfully.'
                : isPast
                ? 'No photo was submitted for this date.'
                : 'Tap anywhere in this area to open your camera and snap a photo.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              color: Color(0xFF6B7280),
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    final isEnabled =
        _viewModel.hasPhoto && !_viewModel.isSubmitted && !_viewModel.isFuture;
    final isLoading = _viewModel.isLoading;
    final isFuture = _viewModel.isFuture;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
          onPressed: (isEnabled && !isLoading)
              ? () {
                  HapticFeedback.mediumImpact();
                  _viewModel.handleSubmit();
                }
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: isEnabled
                ? const Color(0xFF4355F6)
                : const Color(0xFFE0E0E0),
            foregroundColor: Colors.white,
            disabledBackgroundColor: const Color(0xFFE0E0E0),
            disabledForegroundColor: const Color(0xFF9E9E9E),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isFuture ? Icons.lock_outline : Icons.send_rounded,
                      size: 20,
                      color: isEnabled ? Colors.white : const Color(0xFF9E9E9E),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isFuture ? 'Locked' : 'Submit Worklog',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildSuccessOverlay() {
    return AnimatedBuilder(
      animation: _successScaleAnimation,
      builder: (context, child) {
        return Container(
          color: Colors.black.withValues(
            alpha: 0.5 * _successScaleAnimation.value,
          ),
          child: Center(
            child: Transform.scale(
              scale: _successScaleAnimation.value,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 40),
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 24,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF4CAF50), Color(0xFF66BB6A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF4CAF50).withValues(alpha: 0.3),
                      blurRadius: 24,
                      spreadRadius: 0,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.check_circle_rounded,
                        color: Colors.white,
                        size: 40,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Successfully Submitted!',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Your worklog has been recorded',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.9),
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
