import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class HelpRequestPinWidget extends StatefulWidget {
  final String category;
  final String urgency;
  final VoidCallback? onTap;
  final bool isSelected;
  final bool isAnimating;

  const HelpRequestPinWidget({
    super.key,
    required this.category,
    required this.urgency,
    this.onTap,
    this.isSelected = false,
    this.isAnimating = false,
  });

  @override
  State<HelpRequestPinWidget> createState() => _HelpRequestPinWidgetState();
}

class _HelpRequestPinWidgetState extends State<HelpRequestPinWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _bounceAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _bounceAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.bounceOut,
    ));

    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.3,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    if (widget.isAnimating) {
      _animationController.forward();
    }
  }

  @override
  void didUpdateWidget(HelpRequestPinWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isAnimating && !oldWidget.isAnimating) {
      _animationController.forward();
    } else if (widget.isSelected && !oldWidget.isSelected) {
      _animationController.repeat(reverse: true);
    } else if (!widget.isSelected && oldWidget.isSelected) {
      _animationController.stop();
      _animationController.value = 1.0;
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  IconData _getCategoryIcon() {
    switch (widget.category.toLowerCase()) {
      case 'delivery':
        return Icons.local_shipping;
      case 'elderly_care':
        return Icons.elderly;
      case 'urgent':
        return Icons.emergency;
      case 'medical':
        return Icons.medical_services;
      case 'transportation':
        return Icons.directions_car;
      case 'pet_care':
        return Icons.pets;
      case 'grocery':
        return Icons.local_grocery_store;
      default:
        return Icons.help_outline;
    }
  }

  Color _getUrgencyColor() {
    switch (widget.urgency.toLowerCase()) {
      case 'urgent':
        return AppTheme.errorLight;
      case 'high':
        return AppTheme.accentLight;
      case 'medium':
        return AppTheme.warningLight;
      case 'low':
        return AppTheme.successLight;
      default:
        return AppTheme.primaryLight;
    }
  }

  @override
  Widget build(BuildContext context) {
    final urgencyColor = _getUrgencyColor();
    final categoryIcon = _getCategoryIcon();

    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          final scale = widget.isAnimating
              ? _bounceAnimation.value
              : widget.isSelected
                  ? _pulseAnimation.value
                  : 1.0;

          return Transform.scale(
            scale: scale,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Pin Head
                Container(
                  width: widget.isSelected ? 14.w : 12.w,
                  height: widget.isSelected ? 14.w : 12.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: urgencyColor,
                    border: Border.all(
                      color: Colors.white,
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: urgencyColor.withValues(alpha: 0.4),
                        blurRadius: 8,
                        spreadRadius: 2,
                        offset: const Offset(0, 2),
                      ),
                      if (widget.isSelected)
                        BoxShadow(
                          color: urgencyColor.withValues(alpha: 0.2),
                          blurRadius: 16,
                          spreadRadius: 4,
                        ),
                    ],
                  ),
                  child: Center(
                    child: CustomIconWidget(
                      iconName: _getIconName(categoryIcon),
                      color: Colors.white,
                      size: widget.isSelected ? 24 : 20,
                    ),
                  ),
                ),
                // Pin Pointer
                Container(
                  width: 0,
                  height: 0,
                  decoration: BoxDecoration(
                    border: Border(
                      left: BorderSide(
                        color: Colors.transparent,
                        width: 1.5.w,
                      ),
                      right: BorderSide(
                        color: Colors.transparent,
                        width: 1.5.w,
                      ),
                      top: BorderSide(
                        color: urgencyColor,
                        width: 2.h,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _getIconName(IconData iconData) {
    if (iconData == Icons.local_shipping) return 'local_shipping';
    if (iconData == Icons.elderly) return 'elderly';
    if (iconData == Icons.emergency) return 'emergency';
    if (iconData == Icons.medical_services) return 'medical_services';
    if (iconData == Icons.directions_car) return 'directions_car';
    if (iconData == Icons.pets) return 'pets';
    if (iconData == Icons.local_grocery_store) return 'local_grocery_store';
    return 'help_outline';
  }
}
