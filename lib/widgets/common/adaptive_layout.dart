import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/utils/responsive.dart';

/// Membatasi lebar anak dan menempatkannya di tengah (atas).
class MaxWidth extends StatelessWidget {
  const MaxWidth({
    super.key,
    required this.child,
    this.maxWidth = Breakpoints.contentMax,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

/// Daftar kartu yang scroll (lazy) dan otomatis menjadi 1..[maxColumns] kolom
/// sesuai lebar tersedia. Pada ponsel portrait tetap satu kolom seperti semula.
class AdaptiveCardList<T> extends StatelessWidget {
  const AdaptiveCardList({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.padding = const EdgeInsets.fromLTRB(20, 8, 20, 24),
    this.spacing = 12,
    this.minItemWidth = 420,
    this.maxColumns = 3,
    this.maxWidth = Breakpoints.contentMax,
  });

  final List<T> items;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final EdgeInsets padding;
  final double spacing;
  final double minItemWidth;
  final int maxColumns;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final width = math.min(constraints.maxWidth, maxWidth);
      final inner = width - padding.horizontal;
      final cols = ((inner + spacing) / (minItemWidth + spacing))
          .floor()
          .clamp(1, maxColumns)
          .toInt();
      final rows = (items.length / cols).ceil();

      return Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: width,
          child: ListView.builder(
            padding: padding,
            itemCount: rows,
            itemBuilder: (context, r) {
              final cells = <Widget>[];
              for (var i = 0; i < cols; i++) {
                final index = r * cols + i;
                if (i > 0) cells.add(SizedBox(width: spacing));
                cells.add(Expanded(
                  child: index < items.length
                      ? itemBuilder(context, items[index])
                      : const SizedBox.shrink(),
                ));
              }
              return Padding(
                padding:
                    EdgeInsets.only(bottom: r == rows - 1 ? 0 : spacing),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: cells,
                ),
              );
            },
          ),
        ),
      );
    });
  }
}

/// Susunan kartu (tidak lazy) untuk daftar pendek di dalam ListView:
/// otomatis 1..[maxColumns] kolom menurut lebar tersedia.
class AdaptiveWrap extends StatelessWidget {
  const AdaptiveWrap({
    super.key,
    required this.children,
    this.minItemWidth = 420,
    this.spacing = 12,
    this.maxColumns = 3,
  });

  final List<Widget> children;
  final double minItemWidth;
  final double spacing;
  final int maxColumns;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final cols = ((constraints.maxWidth + spacing) / (minItemWidth + spacing))
          .floor()
          .clamp(1, maxColumns)
          .toInt();
      final itemWidth = (constraints.maxWidth - spacing * (cols - 1)) / cols;
      return Wrap(
        spacing: spacing,
        runSpacing: spacing,
        children: [
          for (final c in children) SizedBox(width: itemWidth, child: c),
        ],
      );
    });
  }
}
