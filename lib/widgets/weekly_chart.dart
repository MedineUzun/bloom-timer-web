import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/timer_provider.dart';

class WeeklyChart extends StatelessWidget {
  const WeeklyChart({super.key});

  @override
  Widget build(BuildContext context) {
    final timerProvider = Provider.of<TimerProvider>(context);
    final weeklyData = timerProvider.getWeeklyChartData();
    bool hasData = weeklyData.any((element) => element > 0);

    const Color rose = Color(0xFFE8A0BF);
    const Color lavender = Color(0xFFB8A9E0);
    const Color textSoft = Color(0xFFA88DC0);
    const Color textMid = Color(0xFF6B4D82);

    final size = MediaQuery.of(context).size;
    final double minDim = size.shortestSide > 600 ? 600 : size.shortestSide;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text('📌', style: TextStyle(fontSize: minDim * 0.04)),
                SizedBox(width: minDim * 0.02),
                Text(
                  'HAFTALIK ÖZET',
                  style: GoogleFonts.outfit(fontSize: minDim * 0.028, fontWeight: FontWeight.bold, letterSpacing: 2.5, color: Colors.black),
                ),
              ],
            ),
            Row(
              children: [
                _buildNavButton(Icons.chevron_left, () => timerProvider.shiftWeek(-1), minDim),
                SizedBox(width: minDim * 0.02),
                SizedBox(
                  width: minDim * 0.25, // Biraz genişlettik
                  child: Text(
                    timerProvider.getWeekLabel(),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.outfit(fontSize: minDim * 0.028, fontWeight: FontWeight.w600, color: textMid),
                  ),
                ),
                SizedBox(width: minDim * 0.02),
                _buildNavButton(
                    Icons.chevron_right,
                    timerProvider.weekOffset < 0 ? () => timerProvider.shiftWeek(1) : null,
                    minDim
                ),
              ],
            )
          ],
        ),
        SizedBox(height: minDim * 0.04),

        ClipRRect(
          borderRadius: BorderRadius.circular(minDim * 0.07),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              height: minDim * 0.65,
              padding: EdgeInsets.only(top: minDim * 0.12, bottom: minDim * 0.05, left: minDim * 0.025, right: minDim * 0.05),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.55),
                borderRadius: BorderRadius.circular(minDim * 0.07),
                border: Border.all(color: Colors.white.withOpacity(0.8)),
              ),
              child: hasData
                  ? BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: (weeklyData.reduce((curr, next) => curr > next ? curr : next) + 5).ceilToDouble(),

                  barTouchData: BarTouchData(
                    enabled: false,
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (group) => Colors.transparent,
                      tooltipPadding: EdgeInsets.zero,
                      tooltipMargin: minDim * 0.01,
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        int h = rod.toY ~/ 60; // Dakikayı saate çeviriyoruz
                        int m = (rod.toY % 60).round();

                        if (h == 0 && m == 0) return null;

                        String timeText = h > 0 ? '${h}s ${m}dk' : '${m}dk';
                        return BarTooltipItem(
                          timeText,
                          GoogleFonts.outfit(color: textMid, fontWeight: FontWeight.bold, fontSize: minDim * 0.025),
                        );
                      },
                    ),
                  ),

                  titlesData: FlTitlesData(
                    show: true,
                 bottomTitles: AxisTitles(
  sideTitles: SideTitles(
    showTitles: true,
    reservedSize: minDim * 0.1, // ÇÖZÜM BURASI: Yazıların kesilmemesi için alttan 0.1'lik bir boşluk rezerve ediyoruz.
    getTitlesWidget: (value, meta) {
      int dayIndex = value.toInt() + 1;
      return Padding(
        // Yazının grafiğe çok yapışmaması için ufak bir üst boşluk
        padding: EdgeInsets.only(top: minDim * 0.01), 
        child: Text(
          'GÜN $dayIndex',
          style: GoogleFonts.outfit(
            color: Colors.black, // Veya senin temanın renkleri
            fontWeight: FontWeight.w700, 
            fontSize: minDim * 0.022
          ),
        ),
      );
    },
  ),
),
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (value) => FlLine(color: const Color(0xFFD5C3E6).withOpacity(0.3), strokeWidth: 1),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: List.generate(7, (index) {
                    return BarChartGroupData(
                      x: index,
                      showingTooltipIndicators: weeklyData[index] > 0 ? [0] : [],
                      barRods: [
                        BarChartRodData(
                          toY: weeklyData[index],
                          width: minDim * 0.05,
                          borderRadius: BorderRadius.circular(minDim * 0.02),
                          gradient: const LinearGradient(
                            colors: [rose, lavender],
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                          ),
                        )
                      ],
                    );
                  }),
                ),
              )
                  : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('🌱', style: TextStyle(fontSize: minDim * 0.08)),
                  SizedBox(height: minDim * 0.02),
                  Text('Veri henüz yok', style: GoogleFonts.outfit(color: const Color(0xFFC9B8DB), fontSize: minDim * 0.035)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNavButton(IconData icon, VoidCallback? onTap, double minDim) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(minDim * 0.05),
      child: Container(
        width: minDim * 0.08, height: minDim * 0.08,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.6),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.8)),
        ),
        child: Icon(icon, size: minDim * 0.045, color: onTap == null ? Colors.grey : const Color(0xFFA88DC0)),
      ),
    );
  }
}