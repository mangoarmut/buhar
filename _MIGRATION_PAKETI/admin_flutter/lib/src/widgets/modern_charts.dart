import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/app_colors.dart';

/// Modern reusable chart widget with gradients, animations, and touch tooltips
class ModernLineChart extends StatefulWidget {
  final List<double> data;
  final List<String> labels;
  final String title;
  final String subtitle;
  final Color primaryColor;
  final Color secondaryColor;
  final String valuePrefix;
  final String valueSuffix;
  final double height;
  final bool showDots;
  final bool showGrid;
  final bool showArea;
  final bool curved;

  const ModernLineChart({
    super.key,
    required this.data,
    required this.labels,
    this.title = '',
    this.subtitle = '',
    this.primaryColor = AppColors.primary,
    this.secondaryColor = const Color(0xFF6366F1),
    this.valuePrefix = '₺',
    this.valueSuffix = '',
    this.height = 220,
    this.showDots = true,
    this.showGrid = true,
    this.showArea = true,
    this.curved = true,
  });

  @override
  State<ModernLineChart> createState() => _ModernLineChartState();
}

class _ModernLineChartState extends State<ModernLineChart> with SingleTickerProviderStateMixin {
  int? _touchedIndex;
  late AnimationController _animController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _animation = CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic);
    _animController.forward();
  }

  @override
  void didUpdateWidget(covariant ModernLineChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data != widget.data) {
      _animController.reset();
      _animController.forward();
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  double get _maxValue => widget.data.isEmpty ? 100 : widget.data.reduce((a, b) => a > b ? a : b);
  double get _minValue => widget.data.isEmpty ? 0 : widget.data.reduce((a, b) => a < b ? a : b);
  double get _avgValue => widget.data.isEmpty ? 0 : widget.data.reduce((a, b) => a + b) / widget.data.length;
  double get _totalValue => widget.data.isEmpty ? 0 : widget.data.reduce((a, b) => a + b);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with stats
            if (widget.title.isNotEmpty || widget.subtitle.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (widget.title.isNotEmpty)
                          Text(widget.title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                        if (widget.subtitle.isNotEmpty)
                          Text(widget.subtitle, style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor)),
                      ],
                    ),
                    // Mini stats
                    Row(
                      children: [
                        _MiniStat(label: 'Toplam', value: '${widget.valuePrefix}${_formatNumber(_totalValue)}${widget.valueSuffix}', color: widget.primaryColor),
                        const SizedBox(width: 12),
                        _MiniStat(label: 'Ortalama', value: '${widget.valuePrefix}${_formatNumber(_avgValue)}${widget.valueSuffix}', color: Colors.teal),
                      ],
                    ),
                  ],
                ),
              ),

            // Chart
            SizedBox(
              height: widget.height,
              child: Stack(
                children: [
                  LineChart(
                    LineChartData(
                      gridData: FlGridData(
                        show: widget.showGrid,
                        drawVerticalLine: false,
                        horizontalInterval: _maxValue > 0 ? _maxValue / 4 : 1,
                        getDrawingHorizontalLine: (value) => FlLine(
                          color: theme.dividerColor.withOpacity(0.5),
                          strokeWidth: 1,
                          dashArray: [5, 5],
                        ),
                      ),
                      titlesData: FlTitlesData(
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 28,
                            interval: 1,
                            getTitlesWidget: (value, meta) {
                              final index = value.toInt();
                              if (index >= 0 && index < widget.labels.length) {
                                final isHighlighted = _touchedIndex == index;
                                return Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                    widget.labels[index],
                                    style: TextStyle(
                                      fontSize: isHighlighted ? 11 : 10,
                                      fontWeight: isHighlighted ? FontWeight.bold : FontWeight.normal,
                                      color: isHighlighted ? widget.primaryColor : theme.hintColor,
                                    ),
                                  ),
                                );
                              }
                              return const SizedBox.shrink();
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 45,
                            interval: _maxValue > 0 ? _maxValue / 4 : 25,
                            getTitlesWidget: (value, meta) {
                              if (value == 0 || value == meta.max) return const SizedBox.shrink();
                              return Text(
                                '${widget.valuePrefix}${_formatNumber(value)}',
                                style: TextStyle(fontSize: 9, color: theme.hintColor),
                              );
                            },
                          ),
                        ),
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      ),
                      borderData: FlBorderData(show: false),
                      minX: 0,
                      maxX: (widget.data.length - 1).toDouble(),
                      minY: 0,
                      maxY: _maxValue > 0 ? _maxValue * 1.15 : 100,
                      lineTouchData: LineTouchData(
                        enabled: true,
                        touchTooltipData: LineTouchTooltipData(
                          getTooltipColor: (spot) => isDark ? Colors.grey.shade800 : Colors.white,
                          tooltipRoundedRadius: 12,
                          tooltipPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          tooltipMargin: 16,
                          getTooltipItems: (spots) => spots.map((spot) {
                            return LineTooltipItem(
                              '${widget.valuePrefix}${spot.y.toStringAsFixed(0)}${widget.valueSuffix}\n',
                              TextStyle(color: widget.primaryColor, fontWeight: FontWeight.bold, fontSize: 14),
                              children: [
                                TextSpan(
                                  text: widget.labels[spot.x.toInt()],
                                  style: TextStyle(color: theme.hintColor, fontSize: 11, fontWeight: FontWeight.normal),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                        touchCallback: (event, response) {
                          if (event is FlLongPressEnd || event is FlPanEndEvent || event is FlTapUpEvent) {
                            setState(() => _touchedIndex = null);
                          } else if (response?.lineBarSpots != null && response!.lineBarSpots!.isNotEmpty) {
                            setState(() => _touchedIndex = response.lineBarSpots!.first.x.toInt());
                          }
                        },
                        handleBuiltInTouches: true,
                      ),
                      lineBarsData: [
                        LineChartBarData(
                          spots: List.generate(
                            widget.data.length,
                            (i) => FlSpot(i.toDouble(), widget.data[i] * _animation.value),
                          ),
                          isCurved: widget.curved,
                          curveSmoothness: 0.35,
                          preventCurveOverShooting: true,
                          gradient: LinearGradient(
                            colors: [widget.primaryColor, widget.secondaryColor],
                          ),
                          barWidth: 3,
                          isStrokeCapRound: true,
                          dotData: FlDotData(
                            show: widget.showDots,
                            getDotPainter: (spot, percent, barData, index) {
                              final isHighlighted = _touchedIndex == index;
                              return FlDotCirclePainter(
                                radius: isHighlighted ? 6 : 4,
                                color: Colors.white,
                                strokeWidth: isHighlighted ? 3 : 2,
                                strokeColor: widget.primaryColor,
                              );
                            },
                          ),
                          belowBarData: widget.showArea
                              ? BarAreaData(
                                  show: true,
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      widget.primaryColor.withOpacity(0.25 * _animation.value),
                                      widget.primaryColor.withOpacity(0.05 * _animation.value),
                                      Colors.transparent,
                                    ],
                                    stops: const [0.0, 0.5, 1.0],
                                  ),
                                )
                              : BarAreaData(show: false),
                        ),
                      ],
                    ),
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  ),
                  // Hover value display
                  if (_touchedIndex != null && _touchedIndex! < widget.data.length)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: widget.primaryColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${widget.valuePrefix}${widget.data[_touchedIndex!].toStringAsFixed(0)}${widget.valueSuffix}',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  String _formatNumber(double value) {
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}M';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}K';
    }
    return value.toStringAsFixed(0);
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MiniStat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: TextStyle(fontSize: 9, color: Theme.of(context).hintColor)),
      ],
    );
  }
}

/// Modern donut/pie chart widget
class ModernDonutChart extends StatefulWidget {
  final Map<String, double> data;
  final List<Color> colors;
  final double size;
  final String centerLabel;
  final String centerValue;

  const ModernDonutChart({
    super.key,
    required this.data,
    this.colors = const [
      Color(0xFF6366F1), // Indigo
      Color(0xFF22C55E), // Green
      Color(0xFFF59E0B), // Amber
      Color(0xFFEF4444), // Red
      Color(0xFF8B5CF6), // Violet
      Color(0xFF06B6D4), // Cyan
    ],
    this.size = 160,
    this.centerLabel = '',
    this.centerValue = '',
  });

  @override
  State<ModernDonutChart> createState() => _ModernDonutChartState();
}

class _ModernDonutChartState extends State<ModernDonutChart> with SingleTickerProviderStateMixin {
  int _touchedIndex = -1;
  late AnimationController _animController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _animation = CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic);
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = widget.data.values.fold(0.0, (a, b) => a + b);
    final entries = widget.data.entries.toList();

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Row(
          children: [
            // Chart
            SizedBox(
              width: widget.size,
              height: widget.size,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: widget.size * 0.32,
                      pieTouchData: PieTouchData(
                        touchCallback: (event, response) {
                          if (event is FlLongPressEnd || event is FlPanEndEvent) {
                            setState(() => _touchedIndex = -1);
                          } else if (response?.touchedSection != null) {
                            setState(() => _touchedIndex = response!.touchedSection!.touchedSectionIndex);
                          }
                        },
                      ),
                      sections: List.generate(entries.length, (i) {
                        final isTouched = i == _touchedIndex;
                        final value = entries[i].value * _animation.value;
                        final percentage = total > 0 ? (entries[i].value / total * 100) : 0;
                        return PieChartSectionData(
                          value: value > 0 ? value : 0.01,
                          color: widget.colors[i % widget.colors.length],
                          radius: isTouched ? widget.size * 0.28 : widget.size * 0.22,
                          title: isTouched ? '${percentage.toStringAsFixed(0)}%' : '',
                          titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                          badgeWidget: null,
                        );
                      }),
                    ),
                  ),
                  // Center text
                  if (widget.centerValue.isNotEmpty)
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(widget.centerValue, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                        if (widget.centerLabel.isNotEmpty)
                          Text(widget.centerLabel, style: TextStyle(fontSize: 10, color: theme.hintColor)),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            // Legend
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: List.generate(entries.length, (i) {
                  final entry = entries[i];
                  final percentage = total > 0 ? (entry.value / total * 100) : 0;
                  final isTouched = i == _touchedIndex;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: widget.colors[i % widget.colors.length],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            entry.key,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: isTouched ? FontWeight.bold : FontWeight.normal,
                              color: isTouched ? theme.textTheme.bodyMedium?.color : theme.hintColor,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          '${percentage.toStringAsFixed(0)}%',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: widget.colors[i % widget.colors.length],
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// MODERN BAR CHART
// ═══════════════════════════════════════════════════════════════════════════

/// Modern bar chart with gradient colors and touch interaction
class ModernBarChart extends StatefulWidget {
  final List<double> data;
  final List<String> labels;
  final Color primaryColor;
  final Color secondaryColor;
  final String valuePrefix;
  final double height;
  final bool showValues;

  const ModernBarChart({
    super.key,
    required this.data,
    required this.labels,
    this.primaryColor = AppColors.primary,
    this.secondaryColor = const Color(0xFF6366F1),
    this.valuePrefix = '₺',
    this.height = 200,
    this.showValues = true,
  });

  @override
  State<ModernBarChart> createState() => _ModernBarChartState();
}

class _ModernBarChartState extends State<ModernBarChart> with SingleTickerProviderStateMixin {
  int _touchedIndex = -1;
  late AnimationController _animController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _animation = CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic);
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxValue = widget.data.isEmpty ? 100 : widget.data.reduce((a, b) => a > b ? a : b);

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return SizedBox(
          height: widget.height,
          child: BarChart(
            BarChartData(
              maxY: maxValue * 1.2,
              barTouchData: BarTouchData(
                enabled: true,
                touchTooltipData: BarTouchTooltipData(
                  getTooltipColor: (_) => theme.cardColor,
                  tooltipRoundedRadius: 8,
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    return BarTooltipItem(
                      '${widget.valuePrefix}${rod.toY.toStringAsFixed(0)}\n${widget.labels[groupIndex]}',
                      TextStyle(color: widget.primaryColor, fontWeight: FontWeight.bold),
                    );
                  },
                ),
                touchCallback: (event, response) {
                  if (event is FlLongPressEnd || event is FlPanEndEvent) {
                    setState(() => _touchedIndex = -1);
                  } else if (response?.spot != null) {
                    setState(() => _touchedIndex = response!.spot!.touchedBarGroupIndex);
                  }
                },
              ),
              titlesData: FlTitlesData(
                show: true,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index >= 0 && index < widget.labels.length) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            widget.labels[index],
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: _touchedIndex == index ? FontWeight.bold : FontWeight.normal,
                              color: _touchedIndex == index ? widget.primaryColor : theme.hintColor,
                            ),
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ),
                leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              barGroups: List.generate(widget.data.length, (i) {
                final isTouched = i == _touchedIndex;
                return BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: widget.data[i] * _animation.value,
                      width: isTouched ? 22 : 18,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          widget.primaryColor.withOpacity(0.7),
                          widget.secondaryColor,
                        ],
                      ),
                    ),
                  ],
                  showingTooltipIndicators: isTouched ? [0] : [],
                );
              }),
            ),
          ),
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// SPARKLINE CARD
// ═══════════════════════════════════════════════════════════════════════════

/// Compact stat card with mini sparkline chart
class SparklineCard extends StatelessWidget {
  final String title;
  final String value;
  final String? subtitle;
  final List<double> data;
  final Color color;
  final double? changePercent;
  final IconData? icon;

  const SparklineCard({
    super.key,
    required this.title,
    required this.value,
    this.subtitle,
    required this.data,
    this.color = AppColors.primary,
    this.changePercent,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isPositive = (changePercent ?? 0) >= 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: color),
                const SizedBox(width: 8),
              ],
              Text(title, style: TextStyle(fontSize: 12, color: theme.hintColor)),
              const Spacer(),
              if (subtitle != null)
                Text(subtitle!, style: TextStyle(fontSize: 10, color: theme.hintColor)),
            ],
          ),
          const SizedBox(height: 8),
          
          // Value + Change
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              if (changePercent != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: (isPositive ? Colors.green : Colors.red).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isPositive ? Icons.trending_up : Icons.trending_down,
                        size: 12,
                        color: isPositive ? Colors.green : Colors.red,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '${changePercent!.abs().toStringAsFixed(1)}%',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isPositive ? Colors.green : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          
          // Sparkline
          SizedBox(
            height: 40,
            child: _Sparkline(data: data, color: color),
          ),
        ],
      ),
    );
  }
}

class _Sparkline extends StatelessWidget {
  final List<double> data;
  final Color color;

  const _Sparkline({required this.data, required this.color});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox.shrink();
    
    final maxY = data.reduce((a, b) => a > b ? a : b);
    
    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        minX: 0,
        maxX: (data.length - 1).toDouble(),
        minY: 0,
        maxY: maxY * 1.1,
        lineTouchData: const LineTouchData(enabled: false),
        lineBarsData: [
          LineChartBarData(
            spots: List.generate(data.length, (i) => FlSpot(i.toDouble(), data[i])),
            isCurved: true,
            color: color,
            barWidth: 2,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [color.withOpacity(0.3), color.withOpacity(0.05)],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// COMBO CHART (BAR + LINE)
// ═══════════════════════════════════════════════════════════════════════════

/// Combination chart with bars and line overlay
class ComboChart extends StatefulWidget {
  final List<double> barData;
  final List<double> lineData;
  final List<String> labels;
  final String barLabel;
  final String lineLabel;
  final Color barColor;
  final Color lineColor;
  final double height;

  const ComboChart({
    super.key,
    required this.barData,
    required this.lineData,
    required this.labels,
    this.barLabel = 'Satış',
    this.lineLabel = 'Hedef',
    this.barColor = AppColors.primary,
    this.lineColor = const Color(0xFF22C55E),
    this.height = 220,
  });

  @override
  State<ComboChart> createState() => _ComboChartState();
}

class _ComboChartState extends State<ComboChart> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _animation = CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic);
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final allValues = [...widget.barData, ...widget.lineData];
    final maxY = allValues.isEmpty ? 100 : allValues.reduce((a, b) => a > b ? a : b);

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Column(
          children: [
            // Legend
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _LegendItem(color: widget.barColor, label: widget.barLabel),
                const SizedBox(width: 16),
                _LegendItem(color: widget.lineColor, label: widget.lineLabel, isLine: true),
              ],
            ),
            const SizedBox(height: 16),
            
            // Chart
            SizedBox(
              height: widget.height,
              child: BarChart(
                BarChartData(
                  maxY: maxY * 1.2,
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (_) => theme.cardColor,
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final barVal = widget.barData[groupIndex];
                        final lineVal = widget.lineData[groupIndex];
                        return BarTooltipItem(
                          '${widget.labels[groupIndex]}\n${widget.barLabel}: ${barVal.toStringAsFixed(0)}\n${widget.lineLabel}: ${lineVal.toStringAsFixed(0)}',
                          TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 11),
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index >= 0 && index < widget.labels.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(widget.labels[index], style: TextStyle(fontSize: 10, color: theme.hintColor)),
                            );
                          }
                          return const SizedBox.shrink();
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
                    getDrawingHorizontalLine: (value) => FlLine(color: theme.dividerColor.withOpacity(0.3), strokeWidth: 1),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: List.generate(widget.barData.length, (i) {
                    return BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: widget.barData[i] * _animation.value,
                          width: 16,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                          color: widget.barColor,
                        ),
                      ],
                    );
                  }),
                  extraLinesData: ExtraLinesData(
                    extraLinesOnTop: true,
                    horizontalLines: [],
                  ),
                ),
              ),
            ),
            
            // Overlay line chart (using Stack in parent)
          ],
        );
      },
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final bool isLine;

  const _LegendItem({required this.color, required this.label, this.isLine = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: isLine ? 16 : 10,
          height: isLine ? 3 : 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(isLine ? 1 : 2),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 11, color: Theme.of(context).hintColor)),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// DONUT ROW (Multiple small donuts in a row)
// ═══════════════════════════════════════════════════════════════════════════

/// Row of small donut charts for category distribution
class DonutRow extends StatelessWidget {
  final List<DonutData> items;

  const DonutRow({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: items.map((item) => Expanded(
        child: _MiniDonut(data: item),
      )).toList(),
    );
  }
}

class DonutData {
  final String title;
  final Map<String, double> data;
  final List<Color> colors;

  const DonutData({
    required this.title,
    required this.data,
    this.colors = const [Color(0xFF6366F1), Color(0xFF22C55E), Color(0xFFF59E0B), Color(0xFFEF4444)],
  });
}

class _MiniDonut extends StatelessWidget {
  final DonutData data;

  const _MiniDonut({required this.data});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final entries = data.data.entries.toList();
    final total = data.data.values.fold(0.0, (a, b) => a + b);

    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        children: [
          Text(data.title, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: theme.hintColor)),
          const SizedBox(height: 8),
          SizedBox(
            width: 80,
            height: 80,
            child: PieChart(
              PieChartData(
                sectionsSpace: 1,
                centerSpaceRadius: 25,
                sections: List.generate(entries.length, (i) {
                  return PieChartSectionData(
                    value: entries[i].value,
                    color: data.colors[i % data.colors.length],
                    radius: 12,
                    title: '',
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 8),
          ...entries.take(2).map((e) {
            final pct = total > 0 ? (e.value / total * 100) : 0;
            final idx = entries.indexOf(e);
            return Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 6, height: 6, decoration: BoxDecoration(color: data.colors[idx % data.colors.length], borderRadius: BorderRadius.circular(1))),
                  const SizedBox(width: 4),
                  Text(e.key, style: TextStyle(fontSize: 9, color: theme.hintColor)),
                  const SizedBox(width: 4),
                  Text('${pct.toStringAsFixed(0)}%', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: data.colors[idx % data.colors.length])),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
