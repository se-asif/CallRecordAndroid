import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:call_recording/data/models/call_log_model.dart';
import 'package:call_recording/core/utils/audio_player_helper.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';

class CallDetailScreen extends StatefulWidget {
  final CallLogModel callLog;

  const CallDetailScreen({super.key, required this.callLog});

  @override
  State<CallDetailScreen> createState() => _CallDetailScreenState();
}

class _CallDetailScreenState extends State<CallDetailScreen> {
  final AudioPlayerHelper _playerHelper = AudioPlayerHelper();

  @override
  void dispose() {
    _playerHelper.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final date = DateTime.fromMillisecondsSinceEpoch(widget.callLog.timestamp);
    final formattedDate = DateFormat('MMMM dd, yyyy').format(date);
    final formattedTime = DateFormat('hh:mm a').format(date);
    final isIncoming = widget.callLog.type.contains('INCOMING') || widget.callLog.type == 'RINGING';
    final isMissed = widget.callLog.type == 'MISSED';
    final hasRecording = widget.callLog.recordingPath != null;
    final isPlaying = _playerHelper.currentlyPlayingPath == widget.callLog.recordingPath && _playerHelper.isPlaying;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: const Color(0xFF1A1C1E), size: 20.sp),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Call Details',
          style: TextStyle(
            color: const Color(0xFF1A1C1E),
            fontWeight: FontWeight.bold,
            fontSize: 20.sp,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(isIncoming, isMissed),
            _buildInfoSection(formattedDate, formattedTime),
            if (widget.callLog.latitude != null) _buildLocationSection(),
            if (hasRecording) _buildRecordingSection(isPlaying),
            SizedBox(height: 30.h),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isIncoming, bool isMissed) {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: EdgeInsets.symmetric(vertical: 30.h),
      child: Column(
        children: [
          CircleAvatar(
            radius: 40.r,
            backgroundColor: const Color(0xFFE9ECEF),
            child: Icon(
              isMissed ? Icons.call_missed : (isIncoming ? Icons.call_received : Icons.call_made),
              size: 40.sp,
              color: isMissed ? Colors.red : (isIncoming ? Colors.green : Colors.blue),
            ),
          ),
          SizedBox(height: 16.h),
          Text(
            widget.callLog.contactName ?? 'Unknown Contact',
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1A1C1E),
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            widget.callLog.phoneNumber,
            style: TextStyle(
              fontSize: 16.sp,
              color: const Color(0xFF6C757D),
            ),
          ),
          SizedBox(height: 16.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: isMissed ? Colors.red[50] : (isIncoming ? Colors.green[50] : Colors.blue[50]),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              widget.callLog.type,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.bold,
                color: isMissed ? Colors.red : (isIncoming ? Colors.green : Colors.blue),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection(String date, String time) {
    return _buildSectionLayout(
      title: 'Call Information',
      child: Column(
        children: [
          _buildInfoRow(Icons.calendar_today_outlined, 'Date', date),
          _buildDivider(),
          _buildInfoRow(Icons.access_time, 'Time', time),
          _buildDivider(),
          _buildInfoRow(Icons.timer_outlined, 'Duration', '${widget.callLog.duration} seconds'),
        ],
      ),
    );
  }

  Widget _buildLocationSection() {
    return _buildSectionLayout(
      title: 'Location at Call Time',
      child: Column(
        children: [
          _buildInfoRow(Icons.location_on_outlined, 'Coordinates', 
            '${widget.callLog.latitude!.toStringAsFixed(6)}, ${widget.callLog.longitude!.toStringAsFixed(6)}'),
          SizedBox(height: 16.h),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () async {
                final url = 'https://www.google.com/maps/search/?api=1&query=${widget.callLog.latitude},${widget.callLog.longitude}';
                final uri = Uri.parse(url);
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
              icon: const Icon(Icons.map, color: Colors.white),
              label: const Text('VIEW ON GOOGLE MAPS', style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E4B9F),
                padding: EdgeInsets.symmetric(vertical: 12.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordingSection(bool isPlaying) {
    return _buildSectionLayout(
      title: 'Audio Recording',
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F3F5),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(Icons.mic, color: const Color(0xFF2E4B9F), size: 24.sp),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Call Audio Clip',
                  style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
                ),
                Text(
                  isPlaying ? 'Playing...' : 'Tap to listen',
                  style: TextStyle(fontSize: 12.sp, color: Colors.grey),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () async {
              if (isPlaying) {
                await _playerHelper.stop();
              } else {
                await _playerHelper.play(widget.callLog.recordingPath!);
              }
              setState(() {});
            },
            icon: Icon(
              isPlaying ? Icons.stop_circle : Icons.play_circle_filled,
              color: const Color(0xFF2E4B9F),
              size: 40.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLayout({required String title, required Widget child}) {
    return Container(
      margin: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 0),
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1A1C1E),
            ),
          ),
          SizedBox(height: 16.h),
          child,
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20.sp, color: const Color(0xFFADB5BD)),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 12.sp, color: const Color(0xFFADB5BD)),
              ),
              Text(
                value,
                style: TextStyle(fontSize: 14.sp, color: const Color(0xFF1A1C1E), fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: const Divider(height: 1, color: Color(0xFFF1F3F5)),
    );
  }
}
