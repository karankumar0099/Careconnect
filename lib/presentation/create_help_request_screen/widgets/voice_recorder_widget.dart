import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class VoiceRecorderWidget extends StatefulWidget {
  final String? voiceMessagePath;
  final Function(String?) onVoiceRecorded;

  const VoiceRecorderWidget({
    super.key,
    required this.voiceMessagePath,
    required this.onVoiceRecorded,
  });

  @override
  State<VoiceRecorderWidget> createState() => _VoiceRecorderWidgetState();
}

class _VoiceRecorderWidgetState extends State<VoiceRecorderWidget>
    with TickerProviderStateMixin {
  bool _isRecording = false;
  bool _isPlaying = false;
  Duration _recordingDuration = Duration.zero;
  late AnimationController _waveformController;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _waveformController = AnimationController(
      duration: Duration(milliseconds: 1000),
      vsync: this,
    );
    _pulseController = AnimationController(
      duration: Duration(milliseconds: 1000),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _waveformController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _startRecording() {
    setState(() {
      _isRecording = true;
      _recordingDuration = Duration.zero;
    });
    _waveformController.repeat();
    _pulseController.repeat();

    // Simulate recording timer
    _simulateRecording();
  }

  void _stopRecording() {
    setState(() {
      _isRecording = false;
    });
    _waveformController.stop();
    _pulseController.stop();

    // Simulate saving voice message
    widget.onVoiceRecorded('mock_voice_message_path.m4a');
  }

  void _simulateRecording() {
    if (_isRecording) {
      Future.delayed(Duration(seconds: 1), () {
        if (_isRecording) {
          setState(() {
            _recordingDuration =
                Duration(seconds: _recordingDuration.inSeconds + 1);
          });
          _simulateRecording();
        }
      });
    }
  }

  void _playPauseVoice() {
    setState(() {
      _isPlaying = !_isPlaying;
    });

    if (_isPlaying) {
      _waveformController.repeat();
      // Simulate playback duration
      Future.delayed(Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _isPlaying = false;
          });
          _waveformController.stop();
        }
      });
    } else {
      _waveformController.stop();
    }
  }

  void _deleteVoiceMessage() {
    widget.onVoiceRecorded(null);
    setState(() {
      _isPlaying = false;
    });
    _waveformController.stop();
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes);
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Voice Message',
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 1.h),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(4.w),
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.colorScheme.surface,
            border: Border.all(
              color: AppTheme.lightTheme.colorScheme.outline
                  .withValues(alpha: 0.3),
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: widget.voiceMessagePath != null
              ? _buildVoicePlayer()
              : _buildVoiceRecorder(),
        ),
      ],
    );
  }

  Widget _buildVoiceRecorder() {
    return Column(
      children: [
        if (_isRecording) ...[
          _buildWaveform(),
          SizedBox(height: 2.h),
          Text(
            _formatDuration(_recordingDuration),
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.error,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 2.h),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isRecording) ...[
              ElevatedButton.icon(
                onPressed: _stopRecording,
                icon: CustomIconWidget(
                  iconName: 'stop',
                  color: AppTheme.lightTheme.colorScheme.onError,
                  size: 20,
                ),
                label: Text('Stop Recording'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.lightTheme.colorScheme.error,
                  foregroundColor: AppTheme.lightTheme.colorScheme.onError,
                ),
              ),
            ] else ...[
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  return Transform.scale(
                    scale: 1.0 + (_pulseController.value * 0.1),
                    child: ElevatedButton.icon(
                      onPressed: _startRecording,
                      icon: CustomIconWidget(
                        iconName: 'mic',
                        color: AppTheme.lightTheme.colorScheme.onPrimary,
                        size: 20,
                      ),
                      label: Text('Record Voice Message'),
                      style: AppTheme.lightTheme.elevatedButtonTheme.style,
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildVoicePlayer() {
    return Row(
      children: [
        GestureDetector(
          onTap: _playPauseVoice,
          child: Container(
            width: 12.w,
            height: 12.w,
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.primary,
              shape: BoxShape.circle,
            ),
            child: CustomIconWidget(
              iconName: _isPlaying ? 'pause' : 'play_arrow',
              color: AppTheme.lightTheme.colorScheme.onPrimary,
              size: 24,
            ),
          ),
        ),
        SizedBox(width: 3.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWaveform(),
              SizedBox(height: 0.5.h),
              Text(
                'Voice message recorded',
                style: AppTheme.lightTheme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
        SizedBox(width: 2.w),
        GestureDetector(
          onTap: _deleteVoiceMessage,
          child: Container(
            width: 10.w,
            height: 10.w,
            decoration: BoxDecoration(
              color:
                  AppTheme.lightTheme.colorScheme.error.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: CustomIconWidget(
              iconName: 'delete',
              color: AppTheme.lightTheme.colorScheme.error,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWaveform() {
    return AnimatedBuilder(
      animation: _waveformController,
      builder: (context, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(20, (index) {
            final height = (1 + (index % 3)) *
                (1 + _waveformController.value * (index % 2 == 0 ? 1 : -1));
            return Container(
              width: 0.8.w,
              height: height * 3.h,
              margin: EdgeInsets.symmetric(horizontal: 0.2.w),
              decoration: BoxDecoration(
                color: _isRecording || _isPlaying
                    ? AppTheme.lightTheme.colorScheme.primary
                    : AppTheme.lightTheme.colorScheme.outline,
                borderRadius: BorderRadius.circular(2),
              ),
            );
          }),
        );
      },
    );
  }
}
