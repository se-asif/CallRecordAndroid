import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:call_recording/presentation/providers/monitoring_provider.dart';
import 'package:call_recording/presentation/widgets/stats_card.dart';
import 'package:call_recording/presentation/widgets/activity_list_item.dart';
import 'package:call_recording/presentation/widgets/custom_bottom_nav.dart';
import 'package:call_recording/core/utils/audio_player_helper.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final AudioPlayerHelper _playerHelper = AudioPlayerHelper();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MonitoringProvider>(context, listen: false).checkAccessibility();
    });
  }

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
        leading: IconButton(
          icon: Icon(Icons.menu, color: const Color(0xFF2E4B9F), size: 24.sp),
          onPressed: () {},
        ),
        title: Text(
          'Monitoring System',
          style: TextStyle(
            color: const Color(0xFF1A1C1E),
            fontWeight: FontWeight.bold,
            fontSize: 20.sp,
          ),
        ),
        actions: [
          _buildStatusIndicator(monitoring.isMonitoring),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!monitoring.isAccessibilityEnabled) _buildAccessibilityWarning(monitoring),
            SizedBox(height: 16.h),
            _buildActionButtons(monitoring),
            SizedBox(height: 32.h),
            Text(
              'Overview',
              style: TextStyle(
                fontSize: 22.sp,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1A1C1E),
              ),
            ),
            SizedBox(height: 20.h),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 16.w,
              crossAxisSpacing: 16.w,
              childAspectRatio: 1.25,
              children: [
                StatsCard(
                  icon: Icons.call,
                  label: 'Calls',
                  value: monitoring.callCount.toString(),
                  trend: monitoring.isMonitoring ? 'Monitoring' : 'Paused',
                  isTrendPositive: monitoring.isMonitoring,
                ),
                StatsCard(
                  icon: Icons.location_on,
                  label: 'Points',
                  value: monitoring.locationCount.toString(),
                  trend: '+${monitoring.locationCount}',
                  isTrendPositive: true,
                ),
                StatsCard(
                  icon: Icons.mic,
                  label: 'Clips',
                  value: monitoring.clipCount.toString(),
                  trend: 'Recorded',
                  isTrendPositive: true,
                ),
                StatsCard(
                  icon: Icons.security,
                  label: 'Status',
                  value: monitoring.isMonitoring ? 'Active' : 'Idle',
                  trend: monitoring.isAccessibilityEnabled ? 'Secure' : 'Warning',
                  isTrendPositive: monitoring.isAccessibilityEnabled,
                ),
              ],
            ),
            SizedBox(height: 32.h),
            _buildActivityHeader(context),
            SizedBox(height: 8.h),
            if (monitoring.recentLogs.isEmpty)
              Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 20.h),
                  child: Text(
                    'No recent activity found',
                    style: TextStyle(color: Colors.grey, fontSize: 14.sp),
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: monitoring.recentLogs.length > 5 ? 5 : monitoring.recentLogs.length,
                itemBuilder: (context, index) {
                  final log = monitoring.recentLogs[index];
                  final isIncoming = log.type.contains('INCOMING') || log.type == 'RINGING';
                  final isMissed = log.type == 'MISSED';
                  
                  final isPlaying = log.recordingPath != null && _playerHelper.currentlyPlayingPath == log.recordingPath && _playerHelper.isPlaying;
                  
                  return ActivityListItem(
                    icon: isMissed ? Icons.call_missed : (isIncoming ? Icons.call_received : Icons.call_made),
                    title: log.contactName ?? log.phoneNumber,
                    subtitle: 'Call Log • ${DateTime.fromMillisecondsSinceEpoch(log.timestamp).toString().split('.')[0]}',
                    time: log.recordingPath != null ? (isPlaying ? 'STOP' : 'PLAY') : 'LOG',
                    iconColor: isMissed ? Colors.red : (isIncoming ? Colors.green : Colors.blue),
                    onTap: log.recordingPath != null ? () async {
                      await _playerHelper.play(log.recordingPath!);
                      setState(() {});
                    } : null,
                  );
                },
              ),
            SizedBox(height: 40.h),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: 0,
        onTap: (index) {
          switch (index) {
            case 0:
              // Already on dashboard
              break;
            case 1:
              Navigator.pushReplacementNamed(context, '/call_logs');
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

  Widget _buildStatusIndicator(bool isMonitoring) {
    return Container(
      margin: EdgeInsets.only(right: 16.w, top: 12.h, bottom: 12.h),
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        color: isMonitoring ? Colors.green[50] : Colors.grey[100],
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        children: [
          Container(
            width: 8.w,
            height: 8.w,
            decoration: BoxDecoration(
              color: isMonitoring ? Colors.green : Colors.grey,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 8.w),
          Text(
            isMonitoring ? 'ACTIVE' : 'IDLE',
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.bold,
              color: isMonitoring ? Colors.green : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(MonitoringProvider monitoring) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: monitoring.isMonitoring ? null : () => monitoring.startMonitoring(),
            icon: Icon(Icons.play_arrow, size: 20.sp),
            label: Text('Start Monitor', style: TextStyle(fontSize: 14.sp)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E4B9F),
              foregroundColor: Colors.white,
              disabledBackgroundColor: const Color(0xFFDEE2E6),
              padding: EdgeInsets.symmetric(vertical: 14.h),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
              elevation: 0,
            ),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: !monitoring.isMonitoring ? null : () => monitoring.stopMonitoring(),
            icon: Icon(Icons.stop, size: 20.sp),
            label: Text('Stop Monitor', style: TextStyle(fontSize: 14.sp)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              disabledBackgroundColor: const Color(0xFFDEE2E6),
              padding: EdgeInsets.symmetric(vertical: 14.h),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
              elevation: 0,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActivityHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Recent Activity',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF1A1C1E),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.pushNamed(context, '/call_logs'),
          child: Text(
            'View All',
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Widget _buildAccessibilityWarning(MonitoringProvider monitoring) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.orange[50],
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.orange[200]!),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.orange[700], size: 24.sp),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  'Accessibility Service Required',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange[900],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            'To record calls on Android 10+, you must enable the "Enterprise Monitor" service in Android Accessibility Settings.',
            style: TextStyle(fontSize: 13.sp, color: Colors.orange[900]),
          ),
          SizedBox(height: 12.h),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => monitoring.openAccessibilitySettings(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange[700],
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
              ),
              child: const Text('Open Settings'),
            ),
          ),
        ],
      ),
    );
  }
}
