import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class PhotoAttachmentWidget extends StatelessWidget {
  final List<String> attachedPhotos;
  final Function(String) onPhotoAdded;
  final Function(String) onPhotoRemoved;

  const PhotoAttachmentWidget({
    super.key,
    required this.attachedPhotos,
    required this.onPhotoAdded,
    required this.onPhotoRemoved,
  });

  // Mock photo URLs for demonstration
  final List<String> _mockPhotos = const [
    'https://images.pexels.com/photos/1181533/pexels-photo-1181533.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1',
    'https://images.pexels.com/photos/1181534/pexels-photo-1181534.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1',
    'https://images.pexels.com/photos/1181535/pexels-photo-1181535.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1',
  ];

  void _addPhoto() {
    // Simulate image picker
    if (attachedPhotos.length < 5) {
      final photoIndex = attachedPhotos.length % _mockPhotos.length;
      onPhotoAdded(_mockPhotos[photoIndex]);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Photos',
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(width: 2.w),
            Text(
              '(${attachedPhotos.length}/5)',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurface
                    .withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
        SizedBox(height: 1.h),
        SizedBox(
          height: 12.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: attachedPhotos.length + 1,
            separatorBuilder: (context, index) => SizedBox(width: 2.w),
            itemBuilder: (context, index) {
              if (index == attachedPhotos.length) {
                return _buildAddPhotoButton();
              }
              return _buildPhotoThumbnail(attachedPhotos[index], index);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAddPhotoButton() {
    return GestureDetector(
      onTap: attachedPhotos.length < 5 ? _addPhoto : null,
      child: Container(
        width: 20.w,
        height: 12.h,
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          border: Border.all(
            color: AppTheme.lightTheme.colorScheme.outline,
            style: BorderStyle.solid,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'add_a_photo',
              color: attachedPhotos.length < 5
                  ? AppTheme.lightTheme.colorScheme.primary
                  : AppTheme.lightTheme.colorScheme.onSurface
                      .withValues(alpha: 0.38),
              size: 24,
            ),
            SizedBox(height: 0.5.h),
            Text(
              'Add Photo',
              style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                color: attachedPhotos.length < 5
                    ? AppTheme.lightTheme.colorScheme.primary
                    : AppTheme.lightTheme.colorScheme.onSurface
                        .withValues(alpha: 0.38),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoThumbnail(String photoUrl, int index) {
    return Stack(
      children: [
        Container(
          width: 20.w,
          height: 12.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppTheme.lightTheme.colorScheme.outline
                  .withValues(alpha: 0.3),
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: CustomImageWidget(
              imageUrl: photoUrl,
              width: 20.w,
              height: 12.h,
              fit: BoxFit.cover,
            ),
          ),
        ),
        Positioned(
          top: 0.5.h,
          right: 1.w,
          child: GestureDetector(
            onTap: () => onPhotoRemoved(photoUrl),
            child: Container(
              width: 6.w,
              height: 6.w,
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.error,
                shape: BoxShape.circle,
              ),
              child: CustomIconWidget(
                iconName: 'close',
                color: AppTheme.lightTheme.colorScheme.onError,
                size: 14,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
