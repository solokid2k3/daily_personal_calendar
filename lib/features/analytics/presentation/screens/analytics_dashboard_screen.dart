import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/glassmorphic_card.dart';
import '../providers/analytics_providers.dart';

/// Analytics dashboard with charts and performance metrics.
class AnalyticsDashboardScreen extends ConsumerWidget {
  const AnalyticsDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weeklyAsync = ref.watch(analyticsWeeklyProvider);
    final trendsAsync = ref.watch(analyticsTrendsProvider);

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Performance', style: AppTypography.displayMedium.copyWith(color: AppColors.textPrimary))
              .animate().fadeIn(duration: 400.ms).slideY(begin: -0.2),
          const SizedBox(height: 4),
          Text('Track your productivity and stay on top of your goals',
              style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary))
              .animate().fadeIn(delay: 100.ms),
          const SizedBox(height: 24),

          // Stats row
          weeklyAsync.when(
            loading: () => const SizedBox(height: 100, child: Center(child: CircularProgressIndicator(color: AppColors.primaryStart))),
            error: (_, __) => _errorCard('Cannot load weekly stats'),
            data: (data) {
              final summary = data['summary'] as Map<String, dynamic>? ?? {};
              final totalTasks = (summary['total_tasks'] as num?)?.toInt() ?? 0;
              final completed = (summary['completed_tasks'] as num?)?.toInt() ?? 0;
              final rate = (summary['completion_rate'] as num?)?.toDouble() ?? 0.0;
              final planMin = (summary['total_planned_min'] as num?)?.toInt() ?? 0;
              final actMin = (summary['total_actual_min'] as num?)?.toInt() ?? 0;

              return Row(
                children: [
                  _StatCard(
                    label: 'TASKS THIS WEEK',
                    value: '$totalTasks',
                    icon: Icons.task_alt_rounded,
                    color: AppColors.primaryStart,
                    index: 0,
                  ),
                  const SizedBox(width: 16),
                  _StatCard(
                    label: 'COMPLETED',
                    value: '$completed',
                    icon: Icons.check_circle_rounded,
                    color: AppColors.success,
                    index: 1,
                  ),
                  const SizedBox(width: 16),
                  _StatCard(
                    label: 'COMPLETION RATE',
                    value: '${(rate * 100).toStringAsFixed(0)}%',
                    icon: Icons.trending_up_rounded,
                    color: rate >= 0.7 ? AppColors.success : rate >= 0.4 ? AppColors.warning : AppColors.danger,
                    index: 2,
                  ),
                  const SizedBox(width: 16),
                  _StatCard(
                    label: 'TIME INVESTED',
                    value: '${actMin > 0 ? actMin : planMin}m',
                    icon: Icons.timer_rounded,
                    color: AppColors.accentStart,
                    index: 3,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),

          // Charts row
          Expanded(
            child: Row(
              children: [
                // Weekly bar chart
                Expanded(
                  flex: 3,
                  child: GlassmorphicCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Weekly Overview', style: AppTypography.headlineMedium.copyWith(color: AppColors.textPrimary)),
                        const SizedBox(height: 20),
                        Expanded(
                          child: weeklyAsync.when(
                            loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primaryStart)),
                            error: (_, __) => _errorCard('No data'),
                            data: (data) => _buildWeeklyChart(data),
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(duration: 400.ms, delay: 200.ms).slideY(begin: 0.05),
                ),
                const SizedBox(width: 16),
                // Trend line + completion donut
                Expanded(
                  flex: 2,
                  child: Column(
                    children: [
                      // Completion donut
                      Expanded(
                        child: GlassmorphicCard(
                          padding: const EdgeInsets.all(20),
                          child: weeklyAsync.when(
                            loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primaryStart)),
                            error: (_, __) => _errorCard('No data'),
                            data: (data) => _buildDonutChart(data),
                          ),
                        ).animate().fadeIn(duration: 400.ms, delay: 300.ms).slideY(begin: 0.05),
                      ),
                      const SizedBox(height: 16),
                      // Trend
                      Expanded(
                        child: GlassmorphicCard(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('30-Day Trend', style: AppTypography.headlineSmall.copyWith(color: AppColors.textPrimary)),
                              const SizedBox(height: 16),
                              Expanded(
                                child: trendsAsync.when(
                                  loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primaryStart)),
                                  error: (_, __) => Center(child: Text('No trend data', style: TextStyle(color: AppColors.textMuted))),
                                  data: (data) => _buildTrendLine(data),
                                ),
                              ),
                            ],
                          ),
                        ).animate().fadeIn(duration: 400.ms, delay: 400.ms).slideY(begin: 0.05),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyChart(Map<String, dynamic> data) {
    final days = (data['days'] as List?) ?? [];
    final dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return BarChart(
      BarChartData(
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => AppColors.surface,
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              return BarTooltipItem(
                '${rod.toY.toInt()} tasks',
                AppTypography.labelSmall.copyWith(color: AppColors.textPrimary),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= dayLabels.length) return const SizedBox();
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(dayLabels[idx], style: AppTypography.labelSmall.copyWith(color: AppColors.textMuted)),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) => FlLine(color: AppColors.surfaceBorder, strokeWidth: 0.5),
        ),
        barGroups: List.generate(7, (i) {
          final total = i < days.length ? ((days[i] as Map)['total_tasks'] as num?)?.toDouble() ?? 0 : 0.0;
          return BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: total,
                width: 22,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                gradient: const LinearGradient(
                  colors: [AppColors.primaryStart, AppColors.primaryEnd],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
                backDrawRodData: BackgroundBarChartRodData(
                  show: true,
                  toY: total > 0 ? total + 1 : 5,
                  color: AppColors.surfaceLight,
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildDonutChart(Map<String, dynamic> data) {
    final summary = data['summary'] as Map<String, dynamic>? ?? {};
    final total = (summary['total_tasks'] as num?)?.toInt() ?? 0;
    final completed = (summary['completed_tasks'] as num?)?.toInt() ?? 0;
    final remaining = total - completed;
    final rate = total > 0 ? completed / total : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Completion', style: AppTypography.headlineSmall.copyWith(color: AppColors.textPrimary)),
        const SizedBox(height: 4),
        Expanded(
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  sectionsSpace: 3,
                  centerSpaceRadius: 40,
                  sections: [
                    PieChartSectionData(
                      value: completed.toDouble(),
                      color: AppColors.success,
                      radius: 24,
                      showTitle: false,
                    ),
                    PieChartSectionData(
                      value: remaining > 0 ? remaining.toDouble() : (total == 0 ? 1 : 0),
                      color: AppColors.surfaceLight,
                      radius: 20,
                      showTitle: false,
                    ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${(rate * 100).toStringAsFixed(0)}%',
                      style: AppTypography.statValue.copyWith(color: AppColors.textPrimary, fontSize: 22)),
                  Text('done', style: AppTypography.labelSmall.copyWith(color: AppColors.textMuted)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTrendLine(Map<String, dynamic> data) {
    final trends = (data['trends'] as List?) ?? [];
    if (trends.isEmpty) {
      return Center(child: Text('No data yet', style: TextStyle(color: AppColors.textMuted)));
    }

    final spots = trends.asMap().entries.map((e) {
      final score = ((e.value as Map)['productivity_score'] as num?)?.toDouble() ?? 0;
      return FlSpot(e.key.toDouble(), score);
    }).toList();

    return LineChart(
      LineChartData(
        gridData: FlGridData(show: false),
        titlesData: FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => AppColors.surface,
            getTooltipItems: (spots) => spots.map((s) =>
              LineTooltipItem('${s.y.toStringAsFixed(0)}', AppTypography.labelSmall.copyWith(color: AppColors.primaryEnd)),
            ).toList(),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            gradient: AppColors.primaryGradient,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [
                  AppColors.primaryStart.withValues(alpha: 0.3),
                  AppColors.primaryEnd.withValues(alpha: 0.0),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _errorCard(String msg) => Center(child: Text(msg, style: TextStyle(color: AppColors.textMuted)));
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final int index;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GlassmorphicCard(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(value, style: AppTypography.statValue.copyWith(color: AppColors.textPrimary, fontSize: 24)),
                Text(label, style: AppTypography.statLabel.copyWith(color: AppColors.textMuted)),
              ],
            ),
          ],
        ),
      ).animate(delay: (100 * index).ms).fadeIn(duration: 400.ms).slideY(begin: 0.1),
    );
  }
}
