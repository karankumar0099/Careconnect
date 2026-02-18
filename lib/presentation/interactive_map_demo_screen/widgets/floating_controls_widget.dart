import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class FloatingControlsWidget extends StatefulWidget {
  final VoidCallback onFilterPressed;
  final VoidCallback onLocationPressed;
  final VoidCallback onSearchPressed;
  final VoidCallback onLayersPressed;
  final bool isLocationActive;
  final bool hasActiveFilters;

  const FloatingControlsWidget({
    super.key,
    required this.onFilterPressed,
    required this.onLocationPressed,
    required this.onSearchPressed,
    required this.onLayersPressed,
    this.isLocationActive = false,
    this.hasActiveFilters = false,
  });

  @override
  State<FloatingControlsWidget> createState() => _FloatingControlsWidgetState();
}

class _FloatingControlsWidgetState extends State<FloatingControlsWidget>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    if (widget.isLocationActive) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(FloatingControlsWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isLocationActive && !oldWidget.isLocationActive) {
      _pulseController.repeat(reverse: true);
    } else if (!widget.isLocationActive && oldWidget.isLocationActive) {
      _pulseController.stop();
      _pulseController.value = 1.0;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Widget _buildControlButton({
    required String iconName,
    required VoidCallback onPressed,
    bool isActive = false,
    bool hasBadge = false,
    Color? backgroundColor,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      child: Stack(
        children: [
          FloatingActionButton(
            onPressed: onPressed,
            backgroundColor: backgroundColor ??
                (isActive
                    ? AppTheme.lightTheme.primaryColor
                    : AppTheme.lightTheme.colorScheme.surface),
            foregroundColor: isActive
                ? Colors.white
                : AppTheme.lightTheme.colorScheme.onSurface,
            elevation: 4,
            heroTag: iconName,
            child: CustomIconWidget(
              iconName: iconName,
              color: isActive
                  ? Colors.white
                  : AppTheme.lightTheme.colorScheme.onSurface,
              size: 24,
            ),
          ),
          if (hasBadge)
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                width: 3.w,
                height: 3.w,
                decoration: BoxDecoration(
                  color: AppTheme.accentLight,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white,
                    width: 2,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 4.w,
      bottom: 25.h,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Filter Control
          _buildControlButton(
            iconName: 'tune',
            onPressed: widget.onFilterPressed,
            hasBadge: widget.hasActiveFilters,
          ),

          // Layers Control
          _buildControlButton(
            iconName: 'layers',
            onPressed: widget.onLayersPressed,
          ),

          // Search Control
          _buildControlButton(
            iconName: 'search',
            onPressed: widget.onSearchPressed,
          ),

          // Location Control with pulse animation
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              return Transform.scale(
                scale: widget.isLocationActive ? _pulseAnimation.value : 1.0,
                child: _buildControlButton(
                  iconName: 'my_location',
                  onPressed: widget.onLocationPressed,
                  isActive: widget.isLocationActive,
                  backgroundColor: widget.isLocationActive
                      ? AppTheme.lightTheme.primaryColor
                      : null,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
