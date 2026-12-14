import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/service_option.dart';
import 'header.dart';
import 'live_clock_badge.dart';
import 'service_card.dart';

class MiscellaneousHomeView extends StatelessWidget {
  final List<ServiceOption> services;
  final int? highlightedIndex;
  final ValueChanged<ServiceOption> onServiceSelected;
  final VoidCallback? onTutorialTap;
  final VoidCallback? onLanguageTap;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback? onOpenTutorial;
  final GlobalKey? gridKey;
  final GlobalKey? tutorialButtonKey;
  final bool isTutorialHighlighted;

  const MiscellaneousHomeView({
    super.key,
    required this.services,
    this.highlightedIndex,
    required this.onServiceSelected,
    this.onTutorialTap,
    this.onLanguageTap,
    this.onPrevious,
    this.onNext,
    this.onOpenTutorial,
    this.gridKey,
    this.tutorialButtonKey,
    this.isTutorialHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'lib/miscellaneous/assets/home_background.jpg',
          fit: BoxFit.cover,
          alignment: Alignment.center,
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xE0000718), Color(0x73000A22), Color(0xCC000615)],
              stops: [0, 0.48, 1],
            ),
          ),
        ),
        SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isPortrait = constraints.maxHeight > constraints.maxWidth;
              final compact = constraints.maxHeight < 680;
              final horizontalPadding = isPortrait
                  ? (constraints.maxWidth * 0.032).clamp(10.0, 22.0).toDouble()
                  : (constraints.maxWidth * 0.055)
                        .clamp(16.0, 24.0)
                        .toDouble();
              final titleFontSize = isPortrait
                  ? (compact ? 42.0 : 52.0)
                  : (compact ? 24.0 : 29.0);
              final subtitleFontSize = isPortrait
                  ? (compact ? 16.0 : 18.0)
                  : (compact ? 13.0 : 15.0);

              if (isPortrait) {
                const spacing = 14.0;
                const columnCount = 2;
                const portraitAspectRatio = 0.90;
                final rowCount = services.isEmpty
                    ? 1
                    : (services.length / columnCount).ceil();
                final innerWidth = math.max(
                  0.0,
                  constraints.maxWidth - horizontalPadding * 2,
                );
                final tileWidthFromWidth = (innerWidth - spacing) / columnCount;
                final topReserve = compact ? 38.0 : 52.0;
                final bottomReserve = compact ? 24.0 : 36.0;
                final estimatedHeaderHeight =
                    titleFontSize * 1.12 + 10 + subtitleFontSize * 1.35 + 18;
                final maxGridHeightBudget = math.max(
                  140.0,
                  constraints.maxHeight -
                      topReserve -
                      bottomReserve -
                      estimatedHeaderHeight,
                );
                final tileHeightFromHeight = math.max(
                  0.0,
                  (maxGridHeightBudget - spacing * (rowCount - 1)) / rowCount,
                );
                final tileWidth = 0.90 *
                    math
                        .min(
                          tileWidthFromWidth,
                          tileHeightFromHeight * portraitAspectRatio,
                        )
                        .toDouble();
                final tileHeight = math
                    .min(
                      tileWidth / portraitAspectRatio,
                      tileHeightFromHeight,
                    )
                    .toDouble();
                final gridWidth = tileWidth * columnCount + spacing;
                final gridHeight =
                    tileHeight * rowCount + spacing * (rowCount - 1);

                return SizedBox(
                  width: constraints.maxWidth,
                  height: constraints.maxHeight,
                  child: Stack(
                    children: [
                      Positioned(
                        top: compact ? 6.0 : 10.0,
                        right: horizontalPadding,
                        child: const LiveClockBadge(),
                      ),
                      Positioned.fill(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            horizontalPadding,
                            topReserve,
                            horizontalPadding,
                            bottomReserve,
                          ),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Header(
                                  title: '¿Qué necesitas hoy?',
                                  subtitle:
                                      'Accede rápidamente a todos nuestros servicios',
                                  titleFontSize: titleFontSize,
                                  subtitleFontSize: subtitleFontSize,
                                ),
                                const SizedBox(height: 18),
                                SizedBox(
                                  key: gridKey,
                                  width: gridWidth,
                                  height: gridHeight,
                                  child: GridView.builder(
                                    padding: EdgeInsets.zero,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount: services.length,
                                    gridDelegate:
                                        SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: columnCount,
                                          crossAxisSpacing: spacing,
                                          mainAxisSpacing: spacing,
                                          mainAxisExtent: tileHeight,
                                        ),
                                    itemBuilder: (context, index) {
                                      final service = services[index];
                                      return ServiceCard(
                                        service: service,
                                        isHighlighted: highlightedIndex == index,
                                        onTap: () => onServiceSelected(service),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: compact ? 8.0 : 14.0,
                        left: horizontalPadding,
                        child: _SpainFlagLanguageButton(
                          isPortrait: true,
                          onTap: onLanguageTap ?? () {},
                        ),
                      ),
                      Positioned(
                        bottom: compact ? 8.0 : 14.0,
                        right: horizontalPadding,
                        child: _TutorialQuestionButton(
                          key: tutorialButtonKey,
                          isPortrait: true, // false nel ramo landscape
                          isHighlighted: isTutorialHighlighted,
                          onTap: onTutorialTap ?? onOpenTutorial ?? () {},
                        ),
                      ),
                    ],
                  ),
                );
              }

              final pageTopPadding = compact ? 6.0 : 14.0;
              final topSpacerHeight = compact ? 47.0 : 69.0;

              return SizedBox(
                width: constraints.maxWidth,
                height: constraints.maxHeight,
                child: Stack(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        pageTopPadding,
                        horizontalPadding,
                        compact ? 10 : 20,
                      ),
                      child: Column(
                        children: [
                          const Align(
                            alignment: Alignment.centerRight,
                            child: LiveClockBadge(),
                          ),
                          SizedBox(height: topSpacerHeight),
                          Header(
                            title: '¿Qué necesitas hoy?',
                            subtitle:
                                'Accede rápidamente a todos nuestros servicios',
                            titleFontSize: titleFontSize,
                            subtitleFontSize: subtitleFontSize,
                          ),
                          SizedBox(height: compact ? 8 : 16),
                          Expanded(
                            child: LayoutBuilder(
                              builder: (context, gridConstraints) {
                                const spacing = 14.0;
                                const columnCount = 2;
                                const aspectRatio = 1.12;
                                final rowCount = services.isEmpty
                                    ? 1
                                    : (services.length / columnCount).ceil();
                                final maxGridWidth = math
                                    .min(gridConstraints.maxWidth, 410.0)
                                    .toDouble();
                                final maxTileWidth =
                                    (maxGridWidth - spacing) / columnCount;
                                final availableTileHeight = math
                                    .max(
                                      0.0,
                                      (gridConstraints.maxHeight -
                                              spacing * (rowCount - 1)) /
                                          rowCount,
                                    )
                                    .toDouble();
                                final tileWidth = math
                                    .min(
                                      maxTileWidth,
                                      availableTileHeight * aspectRatio,
                                    )
                                    .toDouble();
                                final tileHeight = tileWidth / aspectRatio;
                                final gridWidth =
                                    tileWidth * columnCount + spacing;
                                final gridHeight =
                                    tileHeight * rowCount +
                                    spacing * (rowCount - 1);

                                return Center(
                                  child: SizedBox(
                                    key: gridKey,
                                    width: gridWidth,
                                    height: gridHeight,
                                    child: GridView.builder(
                                      padding: EdgeInsets.zero,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemCount: services.length,
                                      gridDelegate:
                                          SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount: columnCount,
                                            crossAxisSpacing: spacing,
                                            mainAxisSpacing: spacing,
                                            mainAxisExtent: tileHeight,
                                          ),
                                      itemBuilder: (context, index) {
                                        final service = services[index];
                                        return ServiceCard(
                                          service: service,
                                          isHighlighted:
                                              highlightedIndex == index,
                                          onTap: () =>
                                              onServiceSelected(service),
                                        );
                                      },
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      bottom: compact ? 8.0 : 14.0,
                      left: horizontalPadding,
                      child: _SpainFlagLanguageButton(
                        isPortrait: false,
                        onTap: onLanguageTap ?? () {},
                      ),
                    ),
                    Positioned(
                      bottom: compact ? 8.0 : 14.0,
                      right: horizontalPadding,
                      child: _TutorialQuestionButton(
                        key: tutorialButtonKey,
                        isPortrait: false, // false nel ramo landscape
                        isHighlighted: isTutorialHighlighted,
                        onTap: onTutorialTap ?? onOpenTutorial ?? () {},
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SpainFlagLanguageButton extends StatefulWidget {
  final bool isPortrait;
  final VoidCallback onTap;

  const _SpainFlagLanguageButton({
    required this.isPortrait,
    required this.onTap,
  });

  @override
  State<_SpainFlagLanguageButton> createState() =>
      _SpainFlagLanguageButtonState();
}

class _SpainFlagLanguageButtonState extends State<_SpainFlagLanguageButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final dim = widget.isPortrait ? 54.0 : 46.0;
    final flagWidth = widget.isPortrait ? 34.0 : 28.0;
    final flagHeight = widget.isPortrait ? 22.0 : 18.0;

    return Semantics(
      button: true,
      label: 'Cambiar idioma (Español)',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            splashColor: Colors.white.withValues(alpha: 0.16),
            highlightColor: Colors.white.withValues(alpha: 0.10),
            onTap: widget.onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              width: dim,
              height: dim,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _isHovered
                    ? Colors.white.withValues(alpha: 0.12)
                    : Colors.white.withValues(alpha: 0.04),
                border: Border.all(
                  color: Colors.white.withValues(
                    alpha: _isHovered ? 0.65 : 0.34,
                  ),
                  width: 1.4,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: SizedBox(
                  width: flagWidth,
                  height: flagHeight,
                  child: Column(
                    children: [
                      Expanded(
                        flex: 1,
                        child: Container(color: const Color(0xFFC60B1E)),
                      ),
                      Expanded(
                        flex: 2,
                        child: Container(
                          color: const Color(0xFFFFC400),
                          alignment: Alignment.centerLeft,
                          padding: EdgeInsets.only(left: flagWidth * 0.22),
                          child: Container(
                            width: flagWidth * 0.14,
                            height: flagHeight * 0.28,
                            decoration: BoxDecoration(
                              color: const Color(0xFFAD1519),
                              borderRadius: BorderRadius.circular(1.2),
                              border: Border.all(
                                color: const Color(0xFF8C0D11),
                                width: 0.6,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: Container(color: const Color(0xFFC60B1E)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TutorialQuestionButton extends StatefulWidget {
  final bool isPortrait;
  final VoidCallback onTap;
  final bool isHighlighted;

  const _TutorialQuestionButton({
    super.key,
    required this.isPortrait,
    required this.onTap,
    this.isHighlighted = false
  });

  @override
  State<_TutorialQuestionButton> createState() => _TutorialQuestionButtonState();
}

class _TutorialQuestionButtonState extends State<_TutorialQuestionButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final dim = widget.isPortrait ? 54.0 : 46.0;
    final active = _isHovered || widget.isHighlighted; // <-- qui

    return Semantics(
      button: true,
      label: 'Tutorial',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            splashColor: Colors.white.withValues(alpha: 0.16),
            highlightColor: Colors.white.withValues(alpha: 0.10),
            onTap: widget.onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              width: dim,
              height: dim,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active
                    ? Colors.white.withValues(alpha: 0.10)
                    : Colors.transparent,
                border: Border.all(
                  color: Colors.white.withValues(
                    alpha: active ? 0.55 : 0.30,
                  ),
                  width: 1.4,
                ),
              ),
              child: Icon(
                Icons.question_mark_rounded,
                size: widget.isPortrait ? 28 : 23,
                color: Colors.white.withValues(
                  alpha: active ? 0.92 : 0.68,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}