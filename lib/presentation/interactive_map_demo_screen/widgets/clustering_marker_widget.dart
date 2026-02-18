import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class ClusteringMarkerWidget extends StatefulWidget {
  final int requestCount;
  final VoidCallback onTap;
  final bool isExpanded;

  const ClusteringMarkerWidget({
    super.key,
    required this.requestCount,
    required this.onTap,
    this.isExpanded = false,
  });

  @override
  State<ClusteringMarkerWidget> createState() => _ClusteringMarkerWidgetState();
}

class _ClusteringMarkerWidgetState extends State<ClusteringMarkerWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    ));

    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _animationController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Color _getClusterColor() {
    if (widget.requestCount <= 3) {
      return AppTheme.successLight;
    } else if (widget.requestCount <= 7) {
      return AppTheme.warningLight;
    } else {
      return AppTheme.errorLight;
    }
  }

  @override
  Widget build(BuildContext context) {
    final clusterColor = _getClusterColor();

    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return Transform.scale(
            scale: widget.isExpanded
                ? _pulseAnimation.value
                : _scaleAnimation.value,
            child: Container(
              width: widget.isExpanded ? 12.w : 10.w,
              height: widget.isExpanded ? 12.w : 10.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: clusterColor,
                border: Border.all(
                  color: Colors.white,
                  width: 3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: clusterColor.withValues(alpha: 0.4),
                    blurRadius: 8,
                    spreadRadius: 2,
                    offset: const Offset(0, 2),
                  ),
                  if (widget.isExpanded)
                    BoxShadow(
                      color: clusterColor.withValues(alpha: 0.2),
                      blurRadius: 16,
                      spreadRadius: 4,
                    ),
                ],
              ),
              child: Center(
                child: Text(
                  widget.requestCount.toString(),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: widget.isExpanded ? 14.sp : 12.sp,
                      ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
