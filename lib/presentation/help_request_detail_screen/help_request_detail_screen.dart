import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/action_buttons_widget.dart';
import './widgets/location_section_widget.dart';
import './widgets/photo_gallery_widget.dart';
import './widgets/request_content_widget.dart';
import './widgets/requester_profile_widget.dart';
import './widgets/voice_message_widget.dart';

class HelpRequestDetailScreen extends StatefulWidget {
  const HelpRequestDetailScreen({super.key});

  @override
  State<HelpRequestDetailScreen> createState() =>
      _HelpRequestDetailScreenState();
}

class _HelpRequestDetailScreenState extends State<HelpRequestDetailScreen> {
  bool isLoading = false;
  bool isOfferingHelp = false;

  // Mock data for help request
  final Map<String, dynamic> helpRequestData = {
    "id": "req_001",
    "title": "Need help with grocery shopping for elderly neighbor",
    "description":
        "My elderly neighbor Mrs. Johnson needs someone to help with her weekly grocery shopping. She has mobility issues and can't drive anymore. The shopping list is ready and she can provide payment. Looking for someone trustworthy who can help this Saturday morning.",
    "category": "Elderly Care",
    "urgency": "Medium",
    "status": "Open",
    "timestamp": DateTime.now().subtract(Duration(hours: 3)),
    "requester": {
      "id": "user_123",
      "name": "Sarah Mitchell",
      "profileImage":
          "https://images.pexels.com/photos/774909/pexels-photo-774909.jpeg?auto=compress&cs=tinysrgb&w=400",
      "rating": 4.8,
      "joinDate": DateTime(2023, 5, 15),
      "helpCount": 23,
      "location": "Downtown Community"
    },
    "location": {
      "address": "1234 Oak Street, Downtown, Springfield",
      "latitude": 39.7817,
      "longitude": -89.6501,
      "distance": "0.8 miles",
      "estimatedTime": "3 min drive"
    },
    "photos": [
      "https://images.pexels.com/photos/264636/pexels-photo-264636.jpeg?auto=compress&cs=tinysrgb&w=400",
      "https://images.pexels.com/photos/1005638/pexels-photo-1005638.jpeg?auto=compress&cs=tinysrgb&w=400"
    ],
    "hasVoiceMessage": true,
    "voiceMessageDuration": "00:45",
    "responses": 3,
    "views": 24
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                physics: BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RequesterProfileWidget(
                      requesterData:
                          helpRequestData["requester"] as Map<String, dynamic>,
                    ),
                    SizedBox(height: 2.h),
                    RequestContentWidget(
                      title: helpRequestData["title"] as String,
                      description: helpRequestData["description"] as String,
                      category: helpRequestData["category"] as String,
                      urgency: helpRequestData["urgency"] as String,
                      timestamp: helpRequestData["timestamp"] as DateTime,
                      status: helpRequestData["status"] as String,
                      responses: helpRequestData["responses"] as int,
                      views: helpRequestData["views"] as int,
                    ),
                    if ((helpRequestData["photos"] as List).isNotEmpty) ...[
                      SizedBox(height: 2.h),
                      PhotoGalleryWidget(
                        photos:
                            (helpRequestData["photos"] as List).cast<String>(),
                      ),
                    ],
                    if (helpRequestData["hasVoiceMessage"] == true) ...[
                      SizedBox(height: 2.h),
                      VoiceMessageWidget(
                        duration:
                            helpRequestData["voiceMessageDuration"] as String,
                      ),
                    ],
                    SizedBox(height: 2.h),
                    LocationSectionWidget(
                      locationData:
                          helpRequestData["location"] as Map<String, dynamic>,
                    ),
                    SizedBox(height: 2.h),
                    ActionButtonsWidget(
                      onOfferHelp: _handleOfferHelp,
                      onSendMessage: _handleSendMessage,
                      isLoading: isOfferingHelp,
                    ),
                    SizedBox(height: 4.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: AppTheme.lightTheme.colorScheme.shadow,
            offset: Offset(0, 2),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: EdgeInsets.all(2.w),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.lightTheme.colorScheme.outline
                      .withValues(alpha: 0.3),
                ),
              ),
              child: CustomIconWidget(
                iconName: 'arrow_back',
                color: AppTheme.lightTheme.colorScheme.onSurface,
                size: 20,
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: Text(
                'Help Request',
                style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          Row(
            children: [
              GestureDetector(
                onTap: _handleShare,
                child: Container(
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.lightTheme.colorScheme.outline
                          .withValues(alpha: 0.3),
                    ),
                  ),
                  child: CustomIconWidget(
                    iconName: 'share',
                    color: AppTheme.lightTheme.colorScheme.onSurface,
                    size: 20,
                  ),
                ),
              ),
              SizedBox(width: 2.w),
              GestureDetector(
                onTap: _handleReport,
                child: Container(
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.lightTheme.colorScheme.outline
                          .withValues(alpha: 0.3),
                    ),
                  ),
                  child: CustomIconWidget(
                    iconName: 'flag',
                    color: AppTheme.lightTheme.colorScheme.error,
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

  void _handleOfferHelp() async {
    setState(() {
      isOfferingHelp = true;
    });

    // Show confirmation modal
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => _buildOfferHelpModal(),
    );

    if (confirmed == true) {
      // Simulate API call
      await Future.delayed(Duration(seconds: 2));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Help offer sent successfully!'),
            backgroundColor: AppTheme.successColor,
            behavior: SnackBarBehavior.floating,
          ),
        );

        // Navigate to messages screen
        Navigator.pushNamed(context, '/messages-screen');
      }
    }

    setState(() {
      isOfferingHelp = false;
    });
  }

  void _handleSendMessage() {
    Navigator.pushNamed(context, '/messages-screen');
  }

  void _handleShare() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sharing help request...'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _handleReport() {
    showDialog(
      context: context,
      builder: (context) => _buildReportModal(),
    );
  }

  Widget _buildOfferHelpModal() {
    return AlertDialog(
      backgroundColor: AppTheme.lightTheme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      title: Row(
        children: [
          CustomIconWidget(
            iconName: 'volunteer_activism',
            color: AppTheme.lightTheme.colorScheme.primary,
            size: 24,
          ),
          SizedBox(width: 3.w),
          Text(
            'Offer Help',
            style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'By offering help, you commit to:',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 2.h),
          _buildCommitmentItem('Contact the requester within 24 hours'),
          _buildCommitmentItem('Follow through with your offer'),
          _buildCommitmentItem('Communicate any changes promptly'),
          SizedBox(height: 2.h),
          Container(
            padding: EdgeInsets.all(3.w),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.primary
                  .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                CustomIconWidget(
                  iconName: 'info',
                  color: AppTheme.lightTheme.colorScheme.primary,
                  size: 20,
                ),
                SizedBox(width: 2.w),
                Expanded(
                  child: Text(
                    'Your contact information will be shared with the requester.',
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text('Confirm Offer'),
        ),
      ],
    );
  }

  Widget _buildCommitmentItem(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 1.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomIconWidget(
            iconName: 'check_circle',
            color: AppTheme.successColor,
            size: 16,
          ),
          SizedBox(width: 2.w),
          Expanded(
            child: Text(
              text,
              style: AppTheme.lightTheme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportModal() {
    return AlertDialog(
      backgroundColor: AppTheme.lightTheme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      title: Row(
        children: [
          CustomIconWidget(
            iconName: 'flag',
            color: AppTheme.lightTheme.colorScheme.error,
            size: 24,
          ),
          SizedBox(width: 3.w),
          Text(
            'Report Request',
            style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Why are you reporting this help request?',
            style: AppTheme.lightTheme.textTheme.bodyMedium,
          ),
          SizedBox(height: 2.h),
          _buildReportOption('Inappropriate content'),
          _buildReportOption('Spam or fake request'),
          _buildReportOption('Safety concerns'),
          _buildReportOption('Other'),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel'),
        ),
      ],
    );
  }

  Widget _buildReportOption(String option) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        option,
        style: AppTheme.lightTheme.textTheme.bodyMedium,
      ),
      onTap: () {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Report submitted. Thank you for keeping our community safe.'),
            backgroundColor: AppTheme.lightTheme.colorScheme.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
    );
  }
}
