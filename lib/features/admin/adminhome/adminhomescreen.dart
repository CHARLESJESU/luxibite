import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';

import '../../../core/constants/app_colors.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({Key? key}) : super(key: key);

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  int _selectedPeriod = 0;
  final _periods = ['Today', 'This Week', 'This Month', 'Custom'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 4.5.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 2.h),
              _buildHeader()
                  .animate()
                  .fadeIn(duration: 400.ms)
                  .slideY(begin: -0.3, end: 0, duration: 400.ms),
              SizedBox(height: 2.8.h),
              _buildPeriodFilter().animate().fadeIn(
                delay: 100.ms,
                duration: 350.ms,
              ),
              SizedBox(height: 2.5.h),
              _buildRevenueCard()
                  .animate()
                  .fadeIn(delay: 180.ms, duration: 380.ms)
                  .slideY(begin: 0.15, end: 0, duration: 380.ms),
              SizedBox(height: 1.8.h),
              _buildExpensesCard()
                  .animate()
                  .fadeIn(delay: 260.ms, duration: 380.ms)
                  .slideY(begin: 0.15, end: 0, duration: 380.ms),
              SizedBox(height: 3.h),
              _buildSectionLabel(
                'TOP PERFORMER',
              ).animate().fadeIn(delay: 320.ms, duration: 300.ms),
              SizedBox(height: 1.5.h),
              _buildTopPerformerCard()
                  .animate()
                  .fadeIn(delay: 380.ms, duration: 380.ms)
                  .slideX(begin: -0.08, end: 0, duration: 380.ms),
              SizedBox(height: 3.h),
              _buildSectionLabel(
                'SEASONAL SUGGESTION',
              ).animate().fadeIn(delay: 440.ms, duration: 300.ms),
              SizedBox(height: 1.5.h),
              _buildSeasonalSuggestionCard()
                  .animate()
                  .fadeIn(delay: 500.ms, duration: 420.ms)
                  .slideY(begin: 0.12, end: 0, duration: 420.ms),
              SizedBox(height: 3.h),
            ],
          ),
        ),
      ),
    );
  }

  // ── Header ──────────────────────────────────────────────────
  Widget _buildHeader() {
    return Row(
      children: [
        CircleAvatar(
          radius: 2.8.h,
          backgroundColor: AppColors.surface,
          child: Icon(
            Icons.person_rounded,
            color: AppColors.muted,
            size: 2.6.h,
          ),
        ),
        SizedBox(width: 3.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome back,',
                style: GoogleFonts.poppins(
                  color: AppColors.muted,
                  fontSize: 9.5.sp,
                  fontWeight: FontWeight.w400,
                ),
              ),
              Text(
                'Admin Insights',
                style: GoogleFonts.poppins(
                  color: AppColors.white,
                  fontSize: 15.5.sp,
                  fontWeight: FontWeight.bold,
                  height: 1.15,
                ),
              ),
            ],
          ),
        ),
        _NotificationBell(),
      ],
    );
  }

  // ── Period filter tabs ───────────────────────────────────────
  Widget _buildPeriodFilter() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(_periods.length, (i) {
          final sel = _selectedPeriod == i;
          return GestureDetector(
            onTap: () => setState(() => _selectedPeriod = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeInOut,
              margin: EdgeInsets.only(right: 2.5.w),
              padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.05.h),
              decoration: BoxDecoration(
                color: sel ? AppColors.primary : Colors.transparent,
                border: Border.all(
                  color: sel ? AppColors.primary : AppColors.surface,
                  width: 1.6,
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Text(
                _periods[i],
                style: GoogleFonts.poppins(
                  color: sel ? AppColors.white : AppColors.muted,
                  fontSize: 9.5.sp,
                  fontWeight: sel ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // ── Stat cards ───────────────────────────────────────────────
  Widget _buildRevenueCard() {
    return _StatCard(
      label: 'TOTAL REVENUE',
      value: '\$45,230.00',
      badge: '+12.5%',
      isPositive: true,
      showChart: true,
    );
  }

  Widget _buildExpensesCard() {
    return _StatCard(
      label: 'TOTAL EXPENSES',
      value: '\$12,100.00',
      badge: '-4.2%',
      isPositive: false,
      showChart: false,
    );
  }

  // ── Section label ────────────────────────────────────────────
  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: GoogleFonts.poppins(
        color: AppColors.muted,
        fontSize: 9.sp,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.4,
      ),
    );
  }

  // ── Top Performer card ───────────────────────────────────────
  Widget _buildTopPerformerCard() {
    return Container(
      padding: EdgeInsets.all(3.5.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          // Food image placeholder
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 14.w,
              height: 14.w,
              decoration: BoxDecoration(
                color: const Color(0xFF2A1505),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.fastfood_rounded,
                color: AppColors.primary,
                size: 7.w,
              ),
            ),
          ),
          SizedBox(width: 3.5.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Truffle Burger',
                  style: GoogleFonts.poppins(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 11.5.sp,
                  ),
                ),
                SizedBox(height: 0.3.h),
                Text(
                  '1,248 units sold',
                  style: GoogleFonts.poppins(
                    color: AppColors.muted,
                    fontSize: 9.sp,
                  ),
                ),
                SizedBox(height: 0.4.h),
                Row(
                  children: [
                    Icon(
                      Icons.trending_up_rounded,
                      color: const Color(0xFF4CAF50),
                      size: 1.8.h,
                    ),
                    SizedBox(width: 1.w),
                    Text(
                      '+24% this month',
                      style: GoogleFonts.poppins(
                        color: const Color(0xFF4CAF50),
                        fontSize: 9.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.all(2.2.w),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.arrow_forward_ios_rounded,
              color: AppColors.primary,
              size: 3.5.w,
            ),
          ),
        ],
      ),
    );
  }

  // ── Seasonal Suggestion card ─────────────────────────────────
  Widget _buildSeasonalSuggestionCard() {
    return Container(
      height: 26.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.45),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background gradient simulating food image
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Color(0xFF1A2210),
                    Color(0xFF243018),
                    Color(0xFF2E3D1C),
                  ],
                ),
              ),
            ),
            // Food icon right side
            Positioned(
              right: -2.w,
              top: 0,
              bottom: 0,
              child: Opacity(
                opacity: 0.55,
                child: Icon(
                  Icons.local_dining_rounded,
                  color: Colors.green.shade300,
                  size: 30.w,
                ),
              ),
            ),
            // Left-to-right dark overlay
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    AppColors.surface.withOpacity(0.97),
                    AppColors.surface.withOpacity(0.82),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.55, 1.0],
                ),
              ),
            ),
            // Content
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.5.w, vertical: 2.8.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Tags row
                  Row(
                    children: [
                      _Tag(
                        label: 'UPCOMING FESTIVAL',
                        color: AppColors.primary,
                      ),
                      SizedBox(width: 2.w),
                      _Tag(label: 'Summer Solstice', color: AppColors.muted),
                    ],
                  ),
                  // Title + body
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Watermelon Feta Salad',
                        style: GoogleFonts.poppins(
                          color: AppColors.white,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                          height: 1.2,
                        ),
                      ),
                      SizedBox(height: 0.7.h),
                      Text(
                        'Predicted best-seller for the warm season.\nBoost inventory for watermelon and fresh mint.',
                        style: GoogleFonts.poppins(
                          color: AppColors.muted,
                          fontSize: 8.5.sp,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                  // CTA button
                  SizedBox(
                    width: 42.w,
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 1.1.h),
                      ),
                      child: Text(
                        'Apply to Menu',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700,
                          fontSize: 9.5.sp,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Notification bell with pulse animation
// ─────────────────────────────────────────────────────────────
class _NotificationBell extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
          padding: EdgeInsets.all(1.4.h),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.18),
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.primary.withOpacity(0.35),
              width: 1.2,
            ),
          ),
          child: Icon(
            Icons.notifications_rounded,
            color: AppColors.primary,
            size: 2.5.h,
          ),
        )
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .scaleXY(
          begin: 1.0,
          end: 1.08,
          duration: 1200.ms,
          curve: Curves.easeInOut,
        );
  }
}

// ─────────────────────────────────────────────────────────────
//  Reusable stat card (Revenue / Expenses)
// ─────────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String badge;
  final bool isPositive;
  final bool showChart;

  const _StatCard({
    required this.label,
    required this.value,
    required this.badge,
    required this.isPositive,
    required this.showChart,
  });

  @override
  Widget build(BuildContext context) {
    final badgeColor = isPositive
        ? const Color(0xFF1E3B1E)
        : const Color(0xFF3B1E1E);
    final badgeTextColor = isPositive
        ? const Color(0xFF4CAF50)
        : const Color(0xFFEF5350);

    return Container(
      padding: EdgeInsets.fromLTRB(4.5.w, 2.4.h, 4.5.w, showChart ? 0 : 2.4.h),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label + badge row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: GoogleFonts.poppins(
                  color: AppColors.muted,
                  fontSize: 8.5.sp,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.8,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 2.5.w,
                  vertical: 0.35.h,
                ),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isPositive
                          ? Icons.trending_up_rounded
                          : Icons.trending_down_rounded,
                      color: badgeTextColor,
                      size: 1.6.h,
                    ),
                    SizedBox(width: 0.8.w),
                    Text(
                      badge,
                      style: GoogleFonts.poppins(
                        color: badgeTextColor,
                        fontSize: 8.5.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 0.8.h),
          // Value
          Text(
            value,
            style: GoogleFonts.poppins(
              color: AppColors.white,
              fontSize: 22.sp,
              fontWeight: FontWeight.bold,
              height: 1.1,
            ),
          ),
          if (showChart) ...[
            SizedBox(height: 1.8.h),
            SizedBox(
              height: 9.h,
              child: CustomPaint(
                painter: _LineChartPainter(),
                size: Size.infinite,
              ),
            ),
          ] else
            SizedBox(height: 0.4.h),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Line chart CustomPainter
// ─────────────────────────────────────────────────────────────
class _LineChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Data points (normalised 0–1, left to right)
    const points = [0.55, 0.48, 0.60, 0.42, 0.52, 0.38, 0.45, 0.30, 0.20, 0.10];
    final step = size.width / (points.length - 1);

    final coords = List.generate(
      points.length,
      (i) => Offset(i * step, size.height * points[i]),
    );

    // Build smooth cubic path
    final linePath = Path();
    linePath.moveTo(coords.first.dx, coords.first.dy);
    for (int i = 0; i < coords.length - 1; i++) {
      final cp1 = Offset(coords[i].dx + step * 0.4, coords[i].dy);
      final cp2 = Offset(coords[i + 1].dx - step * 0.4, coords[i + 1].dy);
      linePath.cubicTo(
        cp1.dx,
        cp1.dy,
        cp2.dx,
        cp2.dy,
        coords[i + 1].dx,
        coords[i + 1].dy,
      );
    }

    // Gradient fill below the line
    final fillPath = Path.from(linePath)
      ..lineTo(coords.last.dx, size.height)
      ..lineTo(coords.first.dx, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.primary.withOpacity(0.32),
          AppColors.primary.withOpacity(0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(fillPath, fillPaint);

    // Line stroke
    final linePaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(linePath, linePaint);

    // End-point glow dot
    final dotGlow = Paint()
      ..color = AppColors.primary.withOpacity(0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(coords.last, 7, dotGlow);

    final dot = Paint()..color = AppColors.primary;
    canvas.drawCircle(coords.last, 3.5, dot);

    final dotInner = Paint()..color = AppColors.white;
    canvas.drawCircle(coords.last, 1.6, dotInner);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─────────────────────────────────────────────────────────────
//  Tag chip widget
// ─────────────────────────────────────────────────────────────
class _Tag extends StatelessWidget {
  final String label;
  final Color color;

  const _Tag({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 2.8.w, vertical: 0.45.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.45), width: 1),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          color: color == AppColors.primary
              ? AppColors.primary
              : AppColors.muted,
          fontSize: 7.5.sp,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
