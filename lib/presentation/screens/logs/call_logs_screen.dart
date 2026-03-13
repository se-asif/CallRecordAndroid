import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:call_recording/presentation/providers/monitoring_provider.dart';
import 'package:call_recording/presentation/widgets/activity_list_item.dart';
import 'package:call_recording/presentation/widgets/custom_bottom_nav.dart';
import 'package:call_recording/core/utils/audio_player_helper.dart';

import 'call_detail_screen.dart';

class CallLogsScreen extends StatefulWidget {
  const CallLogsScreen({super.key});

  @override
  State<CallLogsScreen> createState() => _CallLogsScreenState();
}

class _CallLogsScreenState extends State<CallLogsScreen> {
  final AudioPlayerHelper _playerHelper = AudioPlayerHelper();

  @override
  void dispose() {
    _playerHelper.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final monitoring = Provider.of<MonitoringProvider>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Call Logs',
          style: TextStyle(
            color: const Color(0xFF1A1C1E),
            fontWeight: FontWeight.bold,
            fontSize: 20.sp,
          ),
        ),
      ),
      body: monitoring.recentLogs.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              itemCount: monitoring.recentLogs.length,
              itemBuilder: (context, index) {
                final log = monitoring.recentLogs[index];
                final isIncoming = log.type.contains('INCOMING') || log.type == 'RINGING';
                final isMissed = log.type == 'MISSED';
                final hasRecording = log.recordingPath != null;
                final isPlaying = _playerHelper.currentlyPlayingPath == log.recordingPath && _playerHelper.isPlaying;

                return ActivityListItem(
                  icon: isMissed ? Icons.call_missed : (isIncoming ? Icons.call_received : Icons.call_made),
                  title: (log.contactName != null && log.contactName!.isNotEmpty) ? log.contactName! : log.phoneNumber,
                  subtitle: '${log.type} • ${log.phoneNumber} • ${DateFormat('MMM dd, hh:mm a').format(DateTime.fromMillisecondsSinceEpoch(log.timestamp))}',
                  time: hasRecording ? (isPlaying ? 'STOP' : 'PLAY') : 'LOG',
                  iconColor: isMissed ? Colors.red : (isIncoming ? Colors.green : Colors.blue),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CallDetailScreen(callLog: log),
                      ),
                    );
                  },
                  onTrailingTap: hasRecording ? () async {
                    if (isPlaying) {
                      await _playerHelper.stop();
                    } else {
                      await _playerHelper.play(log.recordingPath!);
                    }
                    setState(() {});
                  } : null,
                );
              },
            ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: 1,
        onTap: (index) {
          switch (index) {
            case 0:
              Navigator.pushReplacementNamed(context, '/dashboard');
              break;
            case 1:
              // Already here
              break;
            case 2:
              Navigator.pushReplacementNamed(context, '/location_history');
              break;
            case 3:
              Navigator.pushReplacementNamed(context, '/settings');
              break;
          }
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.call_end_outlined, size: 64.sp, color: Colors.grey[300]),
          SizedBox(height: 16.h),
          Text(
            'No call logs found',
            style: TextStyle(fontSize: 16.sp, color: Colors.grey, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
