import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class RequestContentWidget extends StatelessWidget {
  final String title;
  final String description;
  final String category;
  final String urgency;
  final DateTime timestamp;
  final String status;
  final int responses;
  final int views;

  const RequestContentWidget({
    super.key,
    required this.title,
    required this.description,
    required this.category,
    required this.urgency,
    required this.timestamp,
    required this.status,
    required this.responses,
    required this.views,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.lightTheme.colorScheme.shadow,
            offset: Offset(0, 2),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              _buildStatusIndicator(),
            ],
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              _buildCategoryBadge(),
              SizedBox(width: 2.w),
              _buildUrgencyIndicator(),
              Spacer(),
              Text(
                _formatTimestamp(timestamp),
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          SizedBox(height: 3.h),
          Text(
            description,
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              height: 1.6,
            ),
          ),
          SizedBox(height: 3.h),
          Row(
            children: [
              _buildStatItem('visibility', views.toString(), 'views'),
              SizedBox(width: 6.w),
              _buildStatItem(
                  'chat_bubble_outline', responses.toString(), 'responses'),
              Spacer(),
              GestureDetector(
                onTap: () {
                  // Handle save/bookmark
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Request saved to bookmarks'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                child: Container(
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppTheme.lightTheme.colorScheme.outline
                          .withValues(alpha: 0.3),
                    ),
                  ),
                  child: CustomIconWidget(
                    iconName: 'bookmark_border',
                    color: AppTheme.lightTheme.colorScheme.primary,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusIndicator() {
    Color statusColor;
    String statusText;

    switch (status.toLowerCase()) {
      case 'open':
        statusColor = AppTheme.successColor;
        statusText = 'Open';
        break;
      case 'in progress':
        statusColor = AppTheme.warningColor;
        statusText = 'In Progress';
        break;
      case 'completed':
        statusColor = AppTheme.lightTheme.colorScheme.onSurfaceVariant;
        statusText = 'Completed';
        break;
      default:
        statusColor = AppTheme.lightTheme.colorScheme.primary;
        statusText = status;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: statusColor.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: statusColor,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 2.w),
          Text(
            statusText,
            style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
              color: statusColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryBadge() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        category,
        style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
          color: AppTheme.lightTheme.colorScheme.primary,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildUrgencyIndicator() {
    Color urgencyColor;
    IconData urgencyIcon;

    switch (urgency.toLowerCase()) {
      case 'high':
        urgencyColor = AppTheme.lightTheme.colorScheme.error;
        urgencyIcon = Icons.priority_high;
        break;
      case 'medium':
        urgencyColor = AppTheme.warningColor;
        urgencyIcon = Icons.remove;
        break;
      case 'low':
        urgencyColor = AppTheme.successColor;
        urgencyIcon = Icons.keyboard_arrow_down;
        break;
      default:
        urgencyColor = AppTheme.lightTheme.colorScheme.onSurfaceVariant;
        urgencyIcon = Icons.help_outline;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: urgencyColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            urgencyIcon,
            color: urgencyColor,
            size: 14,
          ),
          SizedBox(width: 1.w),
          Text(
            urgency,
            style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
              color: urgencyColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String iconName, String value, String label) {
    return Row(
      children: [
        CustomIconWidget(
          iconName: iconName,
          color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          size: 16,
        ),
        SizedBox(width: 1.w),
        Text(
          value,
          style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(width: 1.w),
        Text(
          label,
          style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${timestamp.month}/${timestamp.day}/${timestamp.year}';
    }
  }
}
