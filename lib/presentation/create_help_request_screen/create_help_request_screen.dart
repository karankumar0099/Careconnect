import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../core/services/mongo_service.dart';
import '../../theme/app_theme.dart';
import './widgets/category_chip_widget.dart';
import './widgets/location_section_widget.dart';
import './widgets/photo_attachment_widget.dart';
import './widgets/urgency_slider_widget.dart';
import './widgets/voice_recorder_widget.dart';

class CreateHelpRequestScreen extends StatefulWidget {
  const CreateHelpRequestScreen({super.key});

  @override
  State<CreateHelpRequestScreen> createState() =>
      _CreateHelpRequestScreenState();
}

class _CreateHelpRequestScreenState extends State<CreateHelpRequestScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _titleFocusNode = FocusNode();
  final FocusNode _descriptionFocusNode = FocusNode();

  String _selectedCategory = '';
  final List<String> _attachedPhotos = [];
  String? _voiceMessagePath;
  bool _useCurrentLocation = true;
  final String _currentAddress = '123 Main Street, Springfield, IL 62701';
  double _urgencyLevel = 0.5;
  bool _isPosting = false;
  bool _isDraftSaved = false;

  final List<Map<String, dynamic>> _categories = [
    {
      'name': 'Delivery',
      'icon': 'local_shipping',
      'color': AppTheme.lightTheme.colorScheme.primary,
    },
    {
      'name': 'Transportation',
      'icon': 'directions_car',
      'color': AppTheme.lightTheme.colorScheme.secondary,
    },
    {
      'name': 'Elderly Care',
      'icon': 'elderly',
      'color': AppTheme.successColor,
    },
    {
      'name': 'Urgent',
      'icon': 'emergency',
      'color': AppTheme.lightTheme.colorScheme.error,
    },
    {
      'name': 'Other',
      'icon': 'help_outline',
      'color': AppTheme.warningColor,
    },
  ];

  @override
  void initState() {
    super.initState();
    _titleController.addListener(_onTextChanged);
    _descriptionController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _scrollController.dispose();
    _titleFocusNode.dispose();
    _descriptionFocusNode.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    if (!_isDraftSaved &&
        (_titleController.text.isNotEmpty ||
            _descriptionController.text.isNotEmpty)) {
      _saveDraft();
    }
  }

  void _saveDraft() {
    setState(() {
      _isDraftSaved = true;
    });
    // Auto-save draft logic would go here
  }

  bool get _canPost {
    return _titleController.text.trim().isNotEmpty &&
        _descriptionController.text.trim().isNotEmpty &&
        _selectedCategory.isNotEmpty &&
        !_isPosting;
  }

  void _onCategorySelected(String category) {
    setState(() {
      _selectedCategory = category;
    });
    HapticFeedback.selectionClick();
  }

  void _onPhotoAdded(String photoPath) {
    setState(() {
      _attachedPhotos.add(photoPath);
    });
  }

  void _onPhotoRemoved(String photoPath) {
    setState(() {
      _attachedPhotos.remove(photoPath);
    });
  }

  void _onVoiceRecorded(String? voicePath) {
    setState(() {
      _voiceMessagePath = voicePath;
    });
  }

  void _onLocationToggled(bool useCurrentLocation) {
    setState(() {
      _useCurrentLocation = useCurrentLocation;
    });
  }

  void _onUrgencyChanged(double value) {
    setState(() {
      _urgencyLevel = value;
    });
    HapticFeedback.selectionClick();
  }

  Future<void> _postRequest() async {
    if (!_canPost) return;

    setState(() {
      _isPosting = true;
    });

    try {
      final requestData = {
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'category': _selectedCategory,
        'urgencyLevel': _urgencyLevel,
        'isUrgent': _urgencyLevel > 0.7,
        'location': _currentAddress,
        'useCurrentLocation': _useCurrentLocation,
        'photos': _attachedPhotos,
        'voiceMessage': _voiceMessagePath,
        'userName': AuthService.instance.currentUser?['name'] ?? 'User',
        'userEmail': AuthService.instance.currentUser?['email'] ?? '',
      };

      await MongoService.instance.createHelpRequest(requestData);

      // Success haptic feedback
      HapticFeedback.heavyImpact();

      if (mounted) {
        // Show success toast
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Help request posted successfully!'),
            backgroundColor: AppTheme.successColor,
            duration: const Duration(seconds: 2),
          ),
        );

        // Navigate back to dashboard
        Navigator.pushReplacementNamed(context, '/dashboard-screen');
      }
    } catch (e) {
      // Error handling
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Failed to post request. Please try again.'),
            backgroundColor: AppTheme.lightTheme.colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isPosting = false;
        });
      }
    }
  }

  void _onCancel() {
    if (_titleController.text.isNotEmpty ||
        _descriptionController.text.isNotEmpty) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Discard Changes?'),
          content: Text(
              'You have unsaved changes. Are you sure you want to discard them?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Keep Editing'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: Text('Discard'),
            ),
          ],
        ),
      );
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.lightTheme.appBarTheme.backgroundColor,
        elevation: AppTheme.lightTheme.appBarTheme.elevation,
        leading: TextButton(
          onPressed: _onCancel,
          child: Text(
            'Cancel',
            style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
              color: AppTheme.lightTheme.colorScheme.primary,
            ),
          ),
        ),
        title: Text(
          'Create Help Request',
          style: AppTheme.lightTheme.appBarTheme.titleTextStyle,
        ),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: _canPost ? _postRequest : null,
            child: _isPosting
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppTheme.lightTheme.colorScheme.primary,
                      ),
                    ),
                  )
                : Text(
                    'Post',
                    style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                      color: _canPost
                          ? AppTheme.lightTheme.colorScheme.primary
                          : AppTheme.lightTheme.colorScheme.onSurface
                              .withValues(alpha: 0.38),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
          SizedBox(width: 4.w),
        ],
      ),
      body: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title Field
              _buildTitleField(),
              SizedBox(height: 3.h),

              // Description Field
              _buildDescriptionField(),
              SizedBox(height: 3.h),

              // Category Selection
              _buildCategorySection(),
              SizedBox(height: 3.h),

              // Photo Attachment
              PhotoAttachmentWidget(
                attachedPhotos: _attachedPhotos,
                onPhotoAdded: _onPhotoAdded,
                onPhotoRemoved: _onPhotoRemoved,
              ),
              SizedBox(height: 3.h),

              // Voice Recorder
              VoiceRecorderWidget(
                voiceMessagePath: _voiceMessagePath,
                onVoiceRecorded: _onVoiceRecorded,
              ),
              SizedBox(height: 3.h),

              // Location Section
              LocationSectionWidget(
                useCurrentLocation: _useCurrentLocation,
                currentAddress: _currentAddress,
                onLocationToggled: _onLocationToggled,
              ),
              SizedBox(height: 3.h),

              // Urgency Slider
              UrgencySliderWidget(
                urgencyLevel: _urgencyLevel,
                onUrgencyChanged: _onUrgencyChanged,
              ),
              SizedBox(height: 4.h),

              // Post Button
              _buildPostButton(),
              SizedBox(height: 2.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTitleField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Title',
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 1.h),
        TextFormField(
          controller: _titleController,
          focusNode: _titleFocusNode,
          maxLength: 100,
          maxLines: 1,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            hintText: 'What do you need help with?',
            counterText: '${_titleController.text.length}/100',
          ),
          onFieldSubmitted: (_) {
            FocusScope.of(context).requestFocus(_descriptionFocusNode);
          },
        ),
      ],
    );
  }

  Widget _buildDescriptionField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Description',
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 1.h),
        TextFormField(
          controller: _descriptionController,
          focusNode: _descriptionFocusNode,
          maxLength: 500,
          maxLines: 4,
          textInputAction: TextInputAction.newline,
          decoration: InputDecoration(
            hintText: 'Provide more details about what you need help with...',
            counterText: '${_descriptionController.text.length}/500',
            alignLabelWithHint: true,
          ),
        ),
      ],
    );
  }

  Widget _buildCategorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Category',
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 1.h),
        SizedBox(
          height: 6.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            separatorBuilder: (context, index) => SizedBox(width: 2.w),
            itemBuilder: (context, index) {
              final category = _categories[index];
              return CategoryChipWidget(
                name: category['name'],
                icon: category['icon'],
                color: category['color'],
                isSelected: _selectedCategory == category['name'],
                onTap: () => _onCategorySelected(category['name']),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPostButton() {
    return SizedBox(
      width: double.infinity,
      height: 6.h,
      child: ElevatedButton(
        onPressed: _canPost ? _postRequest : null,
        style: AppTheme.lightTheme.elevatedButtonTheme.style?.copyWith(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return AppTheme.lightTheme.colorScheme.onSurface
                  .withValues(alpha: 0.12);
            }
            return AppTheme.lightTheme.colorScheme.primary;
          }),
        ),
        child: _isPosting
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppTheme.lightTheme.colorScheme.onPrimary,
                      ),
                    ),
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    'Posting...',
                    style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onPrimary,
                    ),
                  ),
                ],
              )
            : Text(
                'Post Request',
                style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                  color: _canPost
                      ? AppTheme.lightTheme.colorScheme.onPrimary
                      : AppTheme.lightTheme.colorScheme.onSurface
                          .withValues(alpha: 0.38),
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }
}
