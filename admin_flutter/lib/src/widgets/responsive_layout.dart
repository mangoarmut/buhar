import 'package:flutter/material.dart';

/// Centralized breakpoint definitions for responsive design
class Breakpoints {
  /// Mobile: < 600px
  static const double mobile = 600;
  
  /// Tablet: 600px - 900px
  static const double tablet = 900;
  
  /// Desktop: 900px - 1200px
  static const double desktop = 1200;
  
  /// Large Desktop: > 1200px
  static const double largeDesktop = 1440;

  /// Check if current width is mobile
  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < mobile;

  /// Check if current width is tablet
  static bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= mobile && width < tablet;
  }

  /// Check if current width is desktop
  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= tablet;

  /// Get current device type
  static DeviceType getDeviceType(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < mobile) return DeviceType.mobile;
    if (width < tablet) return DeviceType.tablet;
    return DeviceType.desktop;
  }
}

enum DeviceType { mobile, tablet, desktop }

/// Responsive Row that becomes Column on small screens
/// Desktop: Row with evenly distributed children
/// Mobile: Column with full-width children
class ResponsiveRow extends StatelessWidget {
  final List<Widget> children;
  final double spacing;
  final double breakpoint;
  final CrossAxisAlignment crossAxisAlignment;
  final MainAxisAlignment mainAxisAlignment;

  const ResponsiveRow({
    super.key,
    required this.children,
    this.spacing = 16,
    this.breakpoint = Breakpoints.tablet,
    this.crossAxisAlignment = CrossAxisAlignment.start,
    this.mainAxisAlignment = MainAxisAlignment.start,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < breakpoint) {
          // Mobile/Tablet: Column
          return Column(
            crossAxisAlignment: crossAxisAlignment,
            children: _buildColumnChildren(),
          );
        }
        // Desktop: Row
        return Row(
          crossAxisAlignment: crossAxisAlignment,
          mainAxisAlignment: mainAxisAlignment,
          children: _buildRowChildren(),
        );
      },
    );
  }

  List<Widget> _buildRowChildren() {
    final result = <Widget>[];
    for (int i = 0; i < children.length; i++) {
      result.add(Expanded(child: children[i]));
      if (i < children.length - 1) {
        result.add(SizedBox(width: spacing));
      }
    }
    return result;
  }

  List<Widget> _buildColumnChildren() {
    final result = <Widget>[];
    for (int i = 0; i < children.length; i++) {
      result.add(children[i]);
      if (i < children.length - 1) {
        result.add(SizedBox(height: spacing));
      }
    }
    return result;
  }
}

/// Responsive Grid that adapts column count based on screen width
/// Desktop: 4 columns, Tablet: 2 columns, Mobile: 1 column
class ResponsiveGrid extends StatelessWidget {
  final List<Widget> children;
  final int desktopColumns;
  final int tabletColumns;
  final int mobileColumns;
  final double spacing;
  final double childAspectRatio;

  const ResponsiveGrid({
    super.key,
    required this.children,
    this.desktopColumns = 4,
    this.tabletColumns = 2,
    this.mobileColumns = 1,
    this.spacing = 16,
    this.childAspectRatio = 1.5,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        int columns;
        if (constraints.maxWidth < Breakpoints.mobile) {
          columns = mobileColumns;
        } else if (constraints.maxWidth < Breakpoints.tablet) {
          columns = tabletColumns;
        } else {
          columns = desktopColumns;
        }

        return GridView.count(
          crossAxisCount: columns,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: spacing,
          crossAxisSpacing: spacing,
          childAspectRatio: childAspectRatio,
          children: children,
        );
      },
    );
  }
}

/// Responsive builder for custom layouts
class ResponsiveBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, DeviceType deviceType, BoxConstraints constraints) builder;

  const ResponsiveBuilder({super.key, required this.builder});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        DeviceType deviceType;
        if (constraints.maxWidth < Breakpoints.mobile) {
          deviceType = DeviceType.mobile;
        } else if (constraints.maxWidth < Breakpoints.tablet) {
          deviceType = DeviceType.tablet;
        } else {
          deviceType = DeviceType.desktop;
        }
        return builder(context, deviceType, constraints);
      },
    );
  }
}

/// Responsive stat cards row
/// Desktop: 4 cards in row
/// Tablet: 2x2 grid
/// Mobile: vertical stack
class ResponsiveStatRow extends StatelessWidget {
  final List<Widget> children;
  final double spacing;

  const ResponsiveStatRow({
    super.key,
    required this.children,
    this.spacing = 16,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < Breakpoints.mobile) {
          // Mobile: Stack vertically
          return Column(
            children: children.map((c) => Padding(
              padding: EdgeInsets.only(bottom: spacing),
              child: c,
            )).toList(),
          );
        } else if (constraints.maxWidth < Breakpoints.tablet) {
          // Tablet: 2x2 grid
          return Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: children.map((c) => SizedBox(
              width: (constraints.maxWidth - spacing) / 2,
              child: c,
            )).toList(),
          );
        } else {
          // Desktop: Row
          return Row(
            children: _buildRowChildren(),
          );
        }
      },
    );
  }

  List<Widget> _buildRowChildren() {
    final result = <Widget>[];
    for (int i = 0; i < children.length; i++) {
      result.add(Expanded(child: children[i]));
      if (i < children.length - 1) {
        result.add(SizedBox(width: spacing));
      }
    }
    return result;
  }
}

/// Responsive two-column layout
/// Desktop: Side by side with flex ratios
/// Mobile: Stacked vertically
class ResponsiveTwoColumn extends StatelessWidget {
  final Widget first;
  final Widget second;
  final int firstFlex;
  final int secondFlex;
  final double spacing;
  final double breakpoint;

  const ResponsiveTwoColumn({
    super.key,
    required this.first,
    required this.second,
    this.firstFlex = 1,
    this.secondFlex = 1,
    this.spacing = 24,
    this.breakpoint = Breakpoints.tablet,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < breakpoint) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              first,
              SizedBox(height: spacing),
              second,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: firstFlex, child: first),
            SizedBox(width: spacing),
            Expanded(flex: secondFlex, child: second),
          ],
        );
      },
    );
  }
}

/// Responsive three-column layout
/// Desktop: Three side by side
/// Tablet: 2 + 1
/// Mobile: Stacked
class ResponsiveThreeColumn extends StatelessWidget {
  final Widget first;
  final Widget second;
  final Widget third;
  final double spacing;

  const ResponsiveThreeColumn({
    super.key,
    required this.first,
    required this.second,
    required this.third,
    this.spacing = 24,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < Breakpoints.mobile) {
          // Mobile: All stacked
          return Column(
            children: [
              first,
              SizedBox(height: spacing),
              second,
              SizedBox(height: spacing),
              third,
            ],
          );
        } else if (constraints.maxWidth < Breakpoints.desktop) {
          // Tablet: 2 + 1
          return Column(
            children: [
              Row(
                children: [
                  Expanded(child: first),
                  SizedBox(width: spacing),
                  Expanded(child: second),
                ],
              ),
              SizedBox(height: spacing),
              third,
            ],
          );
        } else {
          // Desktop: Side by side
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: first),
              SizedBox(width: spacing),
              Expanded(child: second),
              SizedBox(width: spacing),
              Expanded(child: third),
            ],
          );
        }
      },
    );
  }
}
