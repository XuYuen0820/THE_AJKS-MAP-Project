import 'dart:math' as math;

import 'package:flutter/material.dart';

class ExamSeatItemData {
  final int seatNumber;
  final String label;
  final Color fillColor;
  final Color borderColor;
  final Color textColor;
  final bool isDisabled;

  const ExamSeatItemData({
    required this.seatNumber,
    required this.label,
    required this.fillColor,
    this.borderColor = const Color(0xFF111827),
    this.textColor = const Color(0xFF111827),
    this.isDisabled = false,
  });
}

class ExamSeatGrid extends StatefulWidget {
  final int rows;
  final int columns;
  final int startSeat;
  final String hallType;
  final List<int> aisleAfterRows;
  final List<int> aisleAfterColumns;
  final Map<int, ExamSeatItemData> seatDataMap;
  final Set<int>? visibleSeats;
  final ValueChanged<int> onSeatTap;
  final ValueChanged<int>? onSeatLongPress;
  final bool isFullScreen;

  const ExamSeatGrid({
    super.key,
    required this.rows,
    required this.columns,
    this.startSeat = 1,
    this.hallType = 'BT',
    this.aisleAfterRows = const [],
    this.aisleAfterColumns = const [1, 4],
    required this.seatDataMap,
    this.visibleSeats,
    required this.onSeatTap,
    this.onSeatLongPress,
    this.isFullScreen = false,
  });

  @override
  State<ExamSeatGrid> createState() => _ExamSeatGridState();
}

class _ExamSeatGridState extends State<ExamSeatGrid> {
  final TransformationController _transformationController =
      TransformationController();
  bool _isTransformed = false;

  @override
  void initState() {
    super.initState();
    _transformationController.addListener(_onTransformChanged);
  }

  @override
  void dispose() {
    _transformationController.removeListener(_onTransformChanged);
    _transformationController.dispose();
    super.dispose();
  }

  void _onTransformChanged() {
    final bool moved = !_transformationController.value.isIdentity();
    if (moved != _isTransformed) {
      setState(() {
        _isTransformed = moved;
      });
    }
  }

  void _resetZoom() {
    _transformationController.value = Matrix4.identity();
  }

  void _openFullScreen() {
    Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (context) => Scaffold(
          backgroundColor: const Color(0xFFF9FAFB),
          appBar: AppBar(
            backgroundColor: const Color(0xFF1E1B4B),
            foregroundColor: Colors.white,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              tooltip: 'Exit Full Screen',
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Text(
              '${widget.hallType.toUpperCase()} Seat Map',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: ExamSeatGrid(
                rows: widget.rows,
                columns: widget.columns,
                startSeat: widget.startSeat,
                hallType: widget.hallType,
                aisleAfterRows: widget.aisleAfterRows,
                aisleAfterColumns: widget.aisleAfterColumns,
                seatDataMap: widget.seatDataMap,
                visibleSeats: widget.visibleSeats,
                onSeatTap: widget.onSeatTap,
                onSeatLongPress: widget.onSeatLongPress,
                isFullScreen: true,
              ),
            ),
          ),
        ),
      ),
    );
  }

  int _seatNumberAt(int rowFromTop, int colFromLeft) {
    return widget.startSeat + (colFromLeft * widget.rows) + rowFromTop;
  }

  Widget _buildControlsOverlay() {
    return Positioned(
      right: 8,
      bottom: 8,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_isTransformed) ...[
            Material(
              color: const Color(0xFF4F46E5),
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: _resetZoom,
                borderRadius: BorderRadius.circular(12),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.refresh_rounded,
                        size: 12,
                        color: Colors.white,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Reset',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
          ],
          if (!widget.isFullScreen) ...[
            Material(
              color: Colors.black.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: _openFullScreen,
                borderRadius: BorderRadius.circular(12),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.fullscreen_rounded,
                        size: 13,
                        color: Colors.white,
                      ),
                      SizedBox(width: 3),
                      Text(
                        'Full Screen',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
          ],
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.pinch_rounded, size: 12, color: Colors.white),
                SizedBox(width: 4),
                Text(
                  'Pinch / Drag',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStageHeader(double width) {
    return Container(
      width: width,
      height: 30,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFF9CA3AF), width: 1.4),
        borderRadius: BorderRadius.circular(4),
      ),
      child: const Center(
        child: Text(
          'LECTURER STAGE / FRONT',
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.bold,
            color: Color(0xFF6B7280),
            letterSpacing: 1.0,
          ),
        ),
      ),
    );
  }

  Widget _buildDkSeatTile(int seatNum, int maxSeatNum) {
    if (seatNum > maxSeatNum) {
      return const SizedBox(width: 40, height: 28);
    }

    final bool isHidden =
        widget.visibleSeats != null && !widget.visibleSeats!.contains(seatNum);
    if (isHidden) {
      return const SizedBox(width: 40, height: 28);
    }

    final data = widget.seatDataMap[seatNum];
    final fillColor = data?.fillColor ?? const Color(0xFFE5E7EB);
    final borderColor = data?.borderColor ?? const Color(0xFF111827);
    final textColor = data?.textColor ?? const Color(0xFF111827);
    final label = seatNum.toString().padLeft(2, '0');

    return Material(
      color: fillColor,
      borderRadius: BorderRadius.circular(5),
      child: InkWell(
        onTap: data?.isDisabled == true ? null : () => widget.onSeatTap(seatNum),
        onLongPress: widget.onSeatLongPress == null
            ? null
            : () => widget.onSeatLongPress!(seatNum),
        borderRadius: BorderRadius.circular(5),
        child: Container(
          width: 40,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: borderColor, width: 1.2),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.bold,
              color: textColor,
              height: 1,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDkWing({
    required int wingStartSeat,
    required int wingCols,
    required int wingRows,
    required int maxSeatNum,
    required double angleRadians,
  }) {
    if (wingCols <= 0) return const SizedBox.shrink();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(wingRows, (rowIndex) {
        return Padding(
          padding: EdgeInsets.only(bottom: rowIndex == wingRows - 1 ? 0 : 8),
          child: Transform.rotate(
            angle: angleRadians,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(wingCols, (colIndex) {
                final seatNum =
                    wingStartSeat + (colIndex * wingRows) + rowIndex;
                return Padding(
                  padding: EdgeInsets.only(
                    right: colIndex == wingCols - 1 ? 0 : 6,
                  ),
                  child: _buildDkSeatTile(seatNum, maxSeatNum),
                );
              }),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildDkHallLayout() {
    final int dkRows = math.max(1, widget.rows);
    final int dkCols = math.max(1, widget.columns);
    final int totalSeats = dkRows * dkCols;
    final int maxSeatNum = widget.startSeat + totalSeats - 1;

    final int leftCols = (dkCols * 0.3).floor();
    final int rightCols = (dkCols * 0.3).floor();
    final int centerCols = dkCols - leftCols - rightCols;

    final int leftStart = widget.startSeat;
    final int centerStart = leftStart + (leftCols * dkRows);
    final int rightStart = centerStart + (centerCols * dkRows);

    const double wingTilt = 0.12;

    final Widget seating = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (leftCols > 0) ...[
          _buildDkWing(
            wingStartSeat: leftStart,
            wingCols: leftCols,
            wingRows: dkRows,
            maxSeatNum: maxSeatNum,
            angleRadians: wingTilt,
          ),
          const SizedBox(width: 28),
        ],
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: _buildDkWing(
            wingStartSeat: centerStart,
            wingCols: centerCols,
            wingRows: dkRows,
            maxSeatNum: maxSeatNum,
            angleRadians: 0,
          ),
        ),
        if (rightCols > 0) ...[
          const SizedBox(width: 28),
          _buildDkWing(
            wingStartSeat: rightStart,
            wingCols: rightCols,
            wingRows: dkRows,
            maxSeatNum: maxSeatNum,
            angleRadians: -wingTilt,
          ),
        ],
      ],
    );

    return SizedBox(
      width: double.infinity,
      height: widget.isFullScreen ? double.infinity : 460,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Container(
          color: const Color(0xFFF9FAFB),
          child: Stack(
            children: [
              InteractiveViewer(
                transformationController: _transformationController,
                minScale: 1.0,
                maxScale: 4.0,
                boundaryMargin: const EdgeInsets.all(24),
                child: SizedBox.expand(
                  child: FittedBox(
                    fit: BoxFit.contain,
                    alignment: Alignment.center,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 20,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [_buildStageHeader(280), seating],
                      ),
                    ),
                  ),
                ),
              ),
              _buildControlsOverlay(),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String normalizedHall = widget.hallType.toUpperCase();
    final bool isDk = normalizedHall == 'DK' || widget.columns >= 10;
    if (isDk) {
      return _buildDkHallLayout();
    }

    final List<int> effectiveColAisles = widget.aisleAfterColumns.isNotEmpty
        ? widget.aisleAfterColumns
        : (normalizedHall == 'MPK' ? const [1, 5] : const [1, 4]);

    final totalSeats = widget.rows * widget.columns;

    const double cellHeight = 28;
    const double spacing = 5;
    const double columnAisleWidth = 16;
    const double rowAisleExtra = 10;

    final int colAisleCount = effectiveColAisles
        .where((c) => c >= 0 && c < widget.columns - 1)
        .length;

    final double totalHorizontalGaps =
        ((widget.columns - 1) * spacing) +
        (colAisleCount * (columnAisleWidth - spacing));

    return LayoutBuilder(
      builder: (context, constraints) {
        final double maxWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : 360.0;

        final double cellWidth =
            ((maxWidth - totalHorizontalGaps) / widget.columns)
                .clamp(32.0, 54.0);

        final double gridWidth =
            (widget.columns * cellWidth) + totalHorizontalGaps;

        final Widget gridContent = SizedBox(
          width: gridWidth,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildStageHeader((gridWidth * 0.65).clamp(160.0, 260.0)),
              ...List.generate(widget.rows, (rowIndex) {
                final hasRowAisle =
                    widget.aisleAfterRows.contains(rowIndex) &&
                    rowIndex < widget.rows - 1;
                final double bottomPad = rowIndex == widget.rows - 1
                    ? 0
                    : (hasRowAisle ? spacing + rowAisleExtra : spacing);

                return Padding(
                  padding: EdgeInsets.only(bottom: bottomPad),
                  child: Row(
                    children: List.generate(widget.columns, (colIndex) {
                      final seatNum = _seatNumberAt(rowIndex, colIndex);
                      final hasColAisle =
                          effectiveColAisles.contains(colIndex) &&
                          colIndex < widget.columns - 1;
                      final double rightPad = colIndex == widget.columns - 1
                          ? 0
                          : (hasColAisle ? columnAisleWidth : spacing);

                      final bool isHidden =
                          widget.visibleSeats != null &&
                          !widget.visibleSeats!.contains(seatNum);

                      if (seatNum < widget.startSeat ||
                          seatNum >= widget.startSeat + totalSeats ||
                          isHidden) {
                        return Padding(
                          padding: EdgeInsets.only(right: rightPad),
                          child: SizedBox(width: cellWidth, height: cellHeight),
                        );
                      }

                      final data = widget.seatDataMap[seatNum];
                      final fillColor =
                          data?.fillColor ?? const Color(0xFFE5E7EB);
                      final borderColor =
                          data?.borderColor ?? const Color(0xFF111827);
                      final textColor =
                          data?.textColor ?? const Color(0xFF111827);
                      final label = seatNum.toString().padLeft(2, '0');

                      return Padding(
                        padding: EdgeInsets.only(right: rightPad),
                        child: Material(
                          color: fillColor,
                          borderRadius: BorderRadius.circular(5),
                          child: InkWell(
                            onTap: data?.isDisabled == true
                                ? null
                                : () => widget.onSeatTap(seatNum),
                            onLongPress: widget.onSeatLongPress == null
                                ? null
                                : () => widget.onSeatLongPress!(seatNum),
                            borderRadius: BorderRadius.circular(5),
                            child: Container(
                              width: cellWidth,
                              height: cellHeight,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(
                                  color: borderColor,
                                  width: 1.2,
                                ),
                              ),
                              child: Text(
                                label,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: textColor,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                );
              }),
            ],
          ),
        );

        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            children: [
              InteractiveViewer(
                transformationController: _transformationController,
                minScale: 1.0,
                maxScale: 4.0,
                boundaryMargin: const EdgeInsets.all(24),
                child: Center(
                  child: FittedBox(fit: BoxFit.scaleDown, child: gridContent),
                ),
              ),
              _buildControlsOverlay(),
            ],
          ),
        );
      },
    );
  }
}