import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class UrgencySliderWidget extends StatelessWidget {
  final double urgencyLevel;
  final Function(double) onUrgencyChanged;

  const UrgencySliderWidget({
    super.key,
    required this.urgencyLevel,
    required this.onUrgencyChanged,
  });

  Color _getUrgencyColor(double value) {
    if (value < 0.33) {
      return AppTheme.successColor;
    } else if (value < 0.66) {
      return AppTheme.warningColor;
    } else {
      return AppTheme.lightTheme.colorScheme.error;
    }
  }

  String _getUrgencyLabel(double value) {
    if (value < 0.33) {
      return 'Low';
    } else if (value < 0.66) {
      return 'Medium';
    } else {
      return 'High';
    }
  }

  String _getUrgencyDescription(double value) {
    if (value < 0.33) {
      return 'Can wait a few days';
    } else if (value < 0.66) {
      return 'Needed within 24 hours';
    } else {
      return 'Urgent - needed ASAP';
    }
  }

  @override
  Widget build(BuildContext context) {
    final urgencyColor = _getUrgencyColor(urgencyLevel);
    final urgencyLabel = _getUrgencyLabel(urgencyLevel);
    final urgencyDescription = _getUrgencyDescription(urgencyLevel);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Urgency Level',
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(width: 2.w),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
              decoration: BoxDecoration(
                color: urgencyColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: urgencyColor.withValues(alpha: 0.3),
                ),
              ),
              child: Text(
                urgencyLabel,
                style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                  color: urgencyColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 1.h),
        Container(
          padding: EdgeInsets.all(4.w),
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.colorScheme.surface,
            border: Border.all(
              color: AppTheme.lightTheme.colorScheme.outline
                  .withValues(alpha: 0.3),
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              // Urgency indicators
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildUrgencyIndicator(
                      'Low', AppTheme.successColor, urgencyLevel < 0.33),
                  _buildUrgencyIndicator('Medium', AppTheme.warningColor,
                      urgencyLevel >= 0.33 && urgencyLevel < 0.66),
                  _buildUrgencyIndicator(
                      'High',
                      AppTheme.lightTheme.colorScheme.error,
                      urgencyLevel >= 0.66),
                ],
              ),

              SizedBox(height: 2.h),

              // Slider
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: urgencyColor,
                  thumbColor: urgencyColor,
                  overlayColor: urgencyColor.withValues(alpha: 0.2),
                  inactiveTrackColor: urgencyColor.withValues(alpha: 0.3),
                  trackHeight: 6.0,
                  thumbShape: RoundSliderThumbShape(enabledThumbRadius: 12.0),
                  overlayShape: RoundSliderOverlayShape(overlayRadius: 20.0),
                ),
                child: Slider(
                  value: urgencyLevel,
                  onChanged: (value) {
                    HapticFeedback.selectionClick();
                    onUrgencyChanged(value);
                  },
                  min: 0.0,
                  max: 1.0,
                  divisions: 10,
                ),
              ),

              SizedBox(height: 1.h),

              // Description
              Row(
                children: [
                  CustomIconWidget(
                    iconName: 'info_outline',
                    color: urgencyColor,
                    size: 16,
                  ),
                  SizedBox(width: 2.w),
                  Expanded(
                    child: Text(
                      urgencyDescription,
                      style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.onSurface
                            .withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUrgencyIndicator(String label, Color color, bool isActive) {
    return Column(
      children: [
        Container(
          width: 12.w,
          height: 6.w,
          decoration: BoxDecoration(
            color: isActive ? color : color.withValues(alpha: 0.2),
            shape: BoxShape.circle,
            border: Border.all(
              color: color,
              width: isActive ? 2 : 1,
            ),
          ),
          child: isActive
              ? CustomIconWidget(
                  iconName: 'check',
                  color: AppTheme.lightTheme.colorScheme.surface,
                  size: 16,
                )
              : null,
        ),
        SizedBox(height: 0.5.h),
        Text(
          label,
          style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
            color: isActive
                ? color
                : AppTheme.lightTheme.colorScheme.onSurface
                    .withValues(alpha: 0.6),
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ],
    );
  }
}
