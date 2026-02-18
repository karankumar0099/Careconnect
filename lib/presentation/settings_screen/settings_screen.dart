import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import 'widgets/settings_item_widget.dart';
import 'widgets/settings_section_widget.dart';
import 'widgets/settings_toggle_widget.dart';


class SettingsScreen extends StatefulWidget {
  final ThemeMode? themeMode;
  final void Function(ThemeMode)? onThemeChanged;
  const SettingsScreen({super.key, this.themeMode, this.onThemeChanged});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Mock user data
  final Map<String, dynamic> currentUser = {
    "name": "Sarah Johnson",
    "email": "sarah.johnson@email.com",
    "avatar":
        "https://images.pexels.com/photos/774909/pexels-photo-774909.jpeg?auto=compress&cs=tinysrgb&w=400",
    "joinDate": "March 2023",
    "skillsShared": 12,
    "communityRating": 4.8
  };

  // Settings state variables
  bool _messagesNotifications = true;
  bool _postInteractionsNotifications = true;
  bool _communityUpdatesNotifications = false;
  bool _nearbyActivitiesNotifications = true;
  bool _profileVisibility = true;
  bool _locationSharing = false;
  bool _onlineStatus = true;
  bool _biometricAuth = false;
  bool _twoFactorAuth = false;
  bool _reducedMotion = false;
  bool _betaFeatures = false;

  late String _selectedTheme;
  @override
  void initState() {
    super.initState();
    // Set initial theme selection based on widget.themeMode
    if (widget.themeMode == ThemeMode.dark) {
      _selectedTheme = 'Dark';
    } else if (widget.themeMode == ThemeMode.light) {
      _selectedTheme = 'Light';
    } else {
      _selectedTheme = 'System';
    }
  }
  String _selectedLanguage = 'English';
  String _selectedUnits = 'Metric';
  double _fontSize = 16.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Settings and Privacy',
          style: AppTheme.lightTheme.textTheme.titleLarge,
        ),
        backgroundColor: AppTheme.lightTheme.appBarTheme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: CustomIconWidget(
            iconName: 'arrow_back',
            color: AppTheme.lightTheme.colorScheme.onSurface,
            size: 24,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Account Section
              SettingsSectionWidget(
                title: 'Account',
                children: [
                  _buildProfileHeader(),
                  SizedBox(height: 2.h),
                  
                  SettingsItemWidget(
                    title: 'Delete Account',
                    subtitle: 'Permanently delete your account',
                    leadingIcon: 'delete_forever',
                    textColor: AppTheme.errorLight,
                    onTap: () => _showDeleteAccountDialog(),
                  ),
                ],
              ),

              SizedBox(height: 3.h),

              // Notifications Section
              SettingsSectionWidget(
                title: 'Notifications',
                children: [
                  SettingsToggleWidget(
                    title: 'Messages',
                    subtitle: 'New chat messages and replies',
                    value: _messagesNotifications,
                    onChanged: (value) =>
                        setState(() => _messagesNotifications = value),
                  ),
                  SettingsToggleWidget(
                    title: 'Post Interactions',
                    subtitle: 'Likes, comments, and shares',
                    value: _postInteractionsNotifications,
                    onChanged: (value) =>
                        setState(() => _postInteractionsNotifications = value),
                  ),
                  SettingsToggleWidget(
                    title: 'Community Updates',
                    subtitle: 'New posts and announcements',
                    value: _communityUpdatesNotifications,
                    onChanged: (value) =>
                        setState(() => _communityUpdatesNotifications = value),
                  ),
                  SettingsToggleWidget(
                    title: 'Nearby Activities',
                    subtitle: 'Local events and skill sharing',
                    value: _nearbyActivitiesNotifications,
                    onChanged: (value) =>
                        setState(() => _nearbyActivitiesNotifications = value),
                  ),
                ],
              ),

              SizedBox(height: 3.h),

              // Privacy Section
              SettingsSectionWidget(
                title: 'Privacy',
                children: [
                  SettingsToggleWidget(
                    title: 'Profile Visibility',
                    subtitle: 'Make your profile visible to others',
                    value: _profileVisibility,
                    onChanged: (value) =>
                        setState(() => _profileVisibility = value),
                  ),
                  SettingsToggleWidget(
                    title: 'Location Sharing',
                    subtitle: 'Share precise location for nearby features',
                    value: _locationSharing,
                    onChanged: (value) =>
                        setState(() => _locationSharing = value),
                  ),
                  SettingsToggleWidget(
                    title: 'Online Status',
                    subtitle: 'Show when you\'re active',
                    value: _onlineStatus,
                    onChanged: (value) => setState(() => _onlineStatus = value),
                  ),
                ],
              ),

              SizedBox(height: 3.h),

              // App Preferences Section
              SettingsSectionWidget(
                title: 'App Preferences',
                children: [
                  SettingsItemWidget(
                    title: 'Theme',
                    subtitle: _selectedTheme,
                    leadingIcon: 'palette',
                    onTap: () => _showThemeDialog(),
                  ),
                  SettingsItemWidget(
                    title: 'Language',
                    subtitle: _selectedLanguage,
                    leadingIcon: 'language',
                    onTap: () => _showLanguageDialog(),
                  ),
                  SettingsItemWidget(
                    title: 'Units',
                    subtitle: _selectedUnits,
                    leadingIcon: 'straighten',
                    onTap: () => _showUnitsDialog(),
                  ),
                  _buildFontSizeSlider(),
                ],
              ),

              SizedBox(height: 3.h),

              // Security Section
              SettingsSectionWidget(
                title: 'Security',
                children: [
                  SettingsToggleWidget(
                    title: 'Biometric Authentication',
                    subtitle: 'Use fingerprint or face unlock',
                    value: _biometricAuth,
                    onChanged: (value) =>
                        setState(() => _biometricAuth = value),
                  ),
                  SettingsToggleWidget(
                    title: 'Two-Factor Authentication',
                    subtitle: 'Add extra security to your account',
                    value: _twoFactorAuth,
                    onChanged: (value) =>
                        setState(() => _twoFactorAuth = value),
                  ),
                  SettingsItemWidget(
                    title: 'Active Sessions',
                    subtitle: 'Manage logged-in devices',
                    leadingIcon: 'devices',
                    onTap: () => _showActiveSessionsDialog(),
                  ),
                ],
              ),

              SizedBox(height: 3.h),

              // Storage Section
              SettingsSectionWidget(
                title: 'Storage',
                children: [
                  SettingsItemWidget(
                    title: 'Clear Cache',
                    subtitle: '245 MB cached data',
                    leadingIcon: 'storage',
                    onTap: () => _showClearCacheDialog(),
                  ),
                  SettingsItemWidget(
                    title: 'Offline Content',
                    subtitle: 'Manage downloaded content',
                    leadingIcon: 'download',
                    onTap: () => _showOfflineContentDialog(),
                  ),
                ],
              ),

              SizedBox(height: 3.h),

              // Accessibility Section
              SettingsSectionWidget(
                title: 'Accessibility',
                children: [
                  SettingsToggleWidget(
                    title: 'Reduced Motion',
                    subtitle: 'Minimize animations and transitions',
                    value: _reducedMotion,
                    onChanged: (value) =>
                        setState(() => _reducedMotion = value),
                  ),
                  SettingsToggleWidget(
                    title: 'Beta Features',
                    subtitle: 'Enable experimental functionality',
                    value: _betaFeatures,
                    onChanged: (value) => setState(() => _betaFeatures = value),
                  ),
                ],
              ),

              SizedBox(height: 3.h),

              // Help & Support Section
              SettingsSectionWidget(
                title: 'Help & Support',
                children: [
                  SettingsItemWidget(
                    title: 'FAQ',
                    subtitle: 'Frequently asked questions',
                    leadingIcon: 'help',
                    onTap: () => _showFAQDialog(),
                  ),
                  SettingsItemWidget(
                    title: 'Contact Support',
                    subtitle: 'Get help from our team',
                    leadingIcon: 'support_agent',
                    onTap: () => _showContactSupportDialog(),
                  ),
                  SettingsItemWidget(
                    title: 'Community Guidelines',
                    subtitle: 'Learn about our community rules',
                    leadingIcon: 'gavel',
                    onTap: () => _showGuidelinesDialog(),
                  ),
                  SettingsItemWidget(
                    title: 'Export Data',
                    subtitle: 'Download your account data',
                    leadingIcon: 'download',
                    onTap: () => _showExportDataDialog(),
                  ),
                ],
              ),

              SizedBox(height: 3.h),

              // About Section
              SettingsSectionWidget(
                title: 'About',
                children: [
                  SettingsItemWidget(
                    title: 'App Version',
                    subtitle: '1.2.3 (Build 456)',
                    leadingIcon: 'info',
                    onTap: () {},
                  ),
                  SettingsItemWidget(
                    title: 'Terms of Service',
                    subtitle: 'Read our terms and conditions',
                    leadingIcon: 'description',
                    onTap: () => _showTermsDialog(),
                  ),
                  SettingsItemWidget(
                    title: 'Privacy Policy',
                    subtitle: 'How we handle your data',
                    leadingIcon: 'privacy_tip',
                    onTap: () => _showPrivacyDialog(),
                  ),
                  SettingsItemWidget(
                    title: 'Open Source Licenses',
                    subtitle: 'Third-party software licenses',
                    leadingIcon: 'code',
                    onTap: () => _showLicensesDialog(),
                  ),
                ],
              ),

              SizedBox(height: 4.h),

              // Logout Button
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: ElevatedButton(
                  onPressed: () => _showLogoutDialog(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.errorLight,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 2.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Logout',
                    style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              SizedBox(height: 4.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 15.w,
            height: 15.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppTheme.lightTheme.colorScheme.primary,
                width: 2,
              ),
            ),
            child: ClipOval(
              child: CustomImageWidget(
                imageUrl: currentUser["avatar"] as String,
                width: 15.w,
                height: 15.w,
                fit: BoxFit.cover,
              ),
            ),
          ),
          SizedBox(width: 4.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  currentUser["name"] as String,
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 0.5.h),
                Text(
                  currentUser["email"] as String,
                  style: AppTheme.lightTheme.textTheme.bodySmall,
                ),
                SizedBox(height: 0.5.h),
                Row(
                  children: [
                    CustomIconWidget(
                      iconName: 'star',
                      color: AppTheme.warningLight,
                      size: 16,
                    ),
                    SizedBox(width: 1.w),
                    Text(
                      '${currentUser["communityRating"]} • ${currentUser["skillsShared"]} skills shared',
                      style: AppTheme.lightTheme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFontSizeSlider() {
    return Container(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomIconWidget(
                iconName: 'text_fields',
                color: AppTheme.lightTheme.colorScheme.onSurface,
                size: 20,
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Font Size',
                      style: AppTheme.lightTheme.textTheme.titleSmall,
                    ),
                    Text(
                      'Adjust text size for better readability',
                      style: AppTheme.lightTheme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          SliderTheme(
            data: AppTheme.lightTheme.sliderTheme,
            child: Slider(
              value: _fontSize,
              min: 12.0,
              max: 20.0,
              divisions: 8,
              label: '${_fontSize.round()}sp',
              onChanged: (value) => setState(() => _fontSize = value),
            ),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Change Password'),
        content: Text(
            'This feature will redirect you to a secure password change form.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Navigate to password change screen
            },
            child: Text('Continue'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Account'),
        content: Text(
            'Are you sure you want to permanently delete your account? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showFinalDeleteConfirmation();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorLight,
            ),
            child: Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showFinalDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Final Confirmation'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Please enter your password to confirm account deletion:'),
            SizedBox(height: 2.h),
            TextField(
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Process account deletion
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorLight,
            ),
            child: Text('Delete Account'),
          ),
        ],
      ),
    );
  }

  void _showThemeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Select Theme'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ['Light', 'Dark', 'System']
              .map((theme) => RadioListTile<String>(
                    title: Text(theme),
                    value: theme,
                    groupValue: _selectedTheme,
                    onChanged: (value) {
                      setState(() => _selectedTheme = value!);
                      if (widget.onThemeChanged != null) {
                        if (value == 'Light') {
                          widget.onThemeChanged!(ThemeMode.light);
                        } else if (value == 'Dark') {
                          widget.onThemeChanged!(ThemeMode.dark);
                        } else {
                          widget.onThemeChanged!(ThemeMode.system);
                        }
                      }
                      Navigator.pop(context);
                    },
                  ))
              .toList(),
        ),
      ),
    );
  }

  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Select Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ['English', 'Spanish', 'French', 'German']
              .map((language) => RadioListTile<String>(
                    title: Text(language),
                    value: language,
                    groupValue: _selectedLanguage,
                    onChanged: (value) {
                      setState(() => _selectedLanguage = value!);
                      Navigator.pop(context);
                    },
                  ))
              .toList(),
        ),
      ),
    );
  }

  void _showUnitsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Select Units'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ['Metric', 'Imperial']
              .map((unit) => RadioListTile<String>(
                    title: Text(unit),
                    value: unit,
                    groupValue: _selectedUnits,
                    onChanged: (value) {
                      setState(() => _selectedUnits = value!);
                      Navigator.pop(context);
                    },
                  ))
              .toList(),
        ),
      ),
    );
  }

  void _showActiveSessionsDialog() {
    final List<Map<String, dynamic>> sessions = [
      {
        "device": "iPhone 14 Pro",
        "location": "New York, NY",
        "lastActive": "Active now",
        "current": true,
      },
      {
        "device": "MacBook Pro",
        "location": "New York, NY",
        "lastActive": "2 hours ago",
        "current": false,
      },
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Active Sessions'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: sessions.length,
            itemBuilder: (context, index) {
              final session = sessions[index];
              return ListTile(
                leading: CustomIconWidget(
                  iconName: session["device"].toString().contains('iPhone')
                      ? 'phone_iphone'
                      : 'laptop_mac',
                  color: AppTheme.lightTheme.colorScheme.primary,
                  size: 24,
                ),
                title: Text(session["device"] as String),
                subtitle:
                    Text('${session["location"]} • ${session["lastActive"]}'),
                trailing: session["current"] as bool
                    ? Chip(
                        label: Text('Current'),
                        backgroundColor:
                            AppTheme.successLight.withValues(alpha: 0.1),
                      )
                    : TextButton(
                        onPressed: () {},
                        child: Text('End'),
                      ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showClearCacheDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Clear Cache'),
        content: Text(
            'This will clear 245 MB of cached data. The app may take longer to load content initially.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Clear cache logic
            },
            child: Text('Clear'),
          ),
        ],
      ),
    );
  }

  void _showOfflineContentDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Offline Content'),
        content:
            Text('Manage your downloaded posts and media for offline viewing.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showFAQDialog() {
    final List<Map<String, String>> faqs = [
      {
        "question": "How do I share a skill?",
        "answer":
            "Go to the home screen and tap the '+' button to create a new post. Select 'Skill Sharing' and fill in the details."
      },
      {
        "question": "How do I find people nearby?",
        "answer":
            "Use the Map View to see community members and activities in your area. Make sure location sharing is enabled."
      },
      {
        "question": "How do I report inappropriate content?",
        "answer":
            "Tap and hold on any post or message, then select 'Report' from the menu. Our moderation team will review it."
      },
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Frequently Asked Questions'),
        content: SizedBox(
          width: double.maxFinite,
          height: 40.h,
          child: ListView.builder(
            itemCount: faqs.length,
            itemBuilder: (context, index) {
              final faq = faqs[index];
              return ExpansionTile(
                title: Text(faq["question"]!),
                children: [
                  Padding(
                    padding: EdgeInsets.all(4.w),
                    child: Text(faq["answer"]!),
                  ),
                ],
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showContactSupportDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Contact Support'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Need help? Choose how you\'d like to contact us:'),
            SizedBox(height: 2.h),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'email',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 24,
              ),
              title: Text('Email Support'),
              subtitle: Text('support@careconnect.com'),
              onTap: () {},
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'chat',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 24,
              ),
              title: Text('Live Chat'),
              subtitle: Text('Available 9 AM - 6 PM EST'),
              onTap: () {},
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showGuidelinesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Community Guidelines'),
        content: SizedBox(
          width: double.maxFinite,
          height: 40.h,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Our community guidelines help create a safe and welcoming environment for everyone:',
                  style: AppTheme.lightTheme.textTheme.bodyMedium,
                ),
                SizedBox(height: 2.h),
                Text('1. Be respectful and kind to all community members'),
                SizedBox(height: 1.h),
                Text('2. Share skills and knowledge genuinely'),
                SizedBox(height: 1.h),
                Text('3. Respect privacy and personal boundaries'),
                SizedBox(height: 1.h),
                Text('4. No spam, scams, or inappropriate content'),
                SizedBox(height: 1.h),
                Text('5. Report any violations to our moderation team'),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showExportDataDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Export Data'),
        content: Text(
            'We\'ll prepare a downloadable archive of your account data including posts, messages, and profile information. This may take a few minutes.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Start data export process
            },
            child: Text('Export'),
          ),
        ],
      ),
    );
  }

  void _showTermsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Terms of Service'),
        content: SizedBox(
          width: double.maxFinite,
          height: 40.h,
          child: SingleChildScrollView(
            child: Text(
              'Terms of Service content would be displayed here. This would include the full legal terms and conditions for using the CareConnect application.',
              style: AppTheme.lightTheme.textTheme.bodyMedium,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showPrivacyDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Privacy Policy'),
        content: SizedBox(
          width: double.maxFinite,
          height: 40.h,
          child: SingleChildScrollView(
            child: Text(
              'Privacy Policy content would be displayed here. This would include detailed information about how user data is collected, used, and protected.',
              style: AppTheme.lightTheme.textTheme.bodyMedium,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showLicensesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Open Source Licenses'),
        content: SizedBox(
          width: double.maxFinite,
          height: 40.h,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Flutter Framework - BSD 3-Clause License'),
                SizedBox(height: 1.h),
                Text('Google Fonts - Apache License 2.0'),
                SizedBox(height: 1.h),
                Text('Sizer - MIT License'),
                SizedBox(height: 1.h),
                Text('Cached Network Image - MIT License'),
                SizedBox(height: 1.h),
                Text('FL Chart - MIT License'),
                SizedBox(height: 2.h),
                Text(
                  'Full license texts and attribution details are available in the app documentation.',
                  style: AppTheme.lightTheme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Logout'),
        content: Text('Are you sure you want to logout from your account?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Perform logout and navigate to login screen
              Navigator.pushNamedAndRemoveUntil(
                  context, '/login-screen', (route) => false);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorLight,
            ),
            child: Text('Logout'),
          ),
        ],
      ),
    );
  }
}
