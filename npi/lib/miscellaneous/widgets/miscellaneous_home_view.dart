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
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  const MiscellaneousHomeView({
    super.key,
    required this.services,
    this.highlightedIndex,
    required this.onServiceSelected,
    this.onPrevious,
    this.onNext,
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
              final compact = constraints.maxHeight < 680;
              final horizontalPadding = (constraints.maxWidth * 0.055)
                  .clamp(16.0, 24.0)
                  .toDouble();
              final pageTopPadding = compact ? 6.0 : 14.0;
              final serviceIconHeight = compact ? 47.0 : 69.0;

              return Padding(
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
                    SizedBox(height: serviceIconHeight),
                    Header(
                      title: '¿Qué necesitas hoy?',
                      subtitle:
                          'Accede rápidamente a todos nuestros servicios',
                      titleFontSize: compact ? 24 : 29,
                      subtitleFontSize: compact ? 13 : 15,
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
                              .min(gridConstraints.maxWidth, 460.0)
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
                          final gridWidth = tileWidth * columnCount + spacing;
                          final gridHeight =
                              tileHeight * rowCount + spacing * (rowCount - 1);

                          return Center(
                            child: SizedBox(
                              width: gridWidth,
                              height: gridHeight,
                              child: GridView.builder(
                                padding: EdgeInsets.zero,
                                physics: const NeverScrollableScrollPhysics(),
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
                          );
                        },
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
