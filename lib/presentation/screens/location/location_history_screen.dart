import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:call_recording/presentation/providers/monitoring_provider.dart';
import 'package:call_recording/presentation/widgets/custom_bottom_nav.dart';
import 'package:url_launcher/url_launcher.dart';

class LocationHistoryScreen extends StatelessWidget {
  const LocationHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final monitoring = Provider.of<MonitoringProvider>(context);
    final locations = monitoring.recentLocations;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: const Color(0xFF1A1C1E), size: 20.sp),
          onPressed: () => Navigator.pushReplacementNamed(context, '/dashboard'),
        ),
        title: Text(
          'Location History',
          style: TextStyle(
            color: const Color(0xFF1A1C1E),
            fontWeight: FontWeight.bold,
            fontSize: 20.sp,
          ),
        ),
      ),
      body: Column(
        children: [
          _buildDateSelector(),
          Expanded(
            child: locations.isEmpty
                ? Center(
                    child: Text(
                      'No location history available',
                      style: TextStyle(color: Colors.grey, fontSize: 14.sp),
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.all(20.w),
                    itemCount: locations.length,
                    itemBuilder: (context, index) {
                      final loc = locations[index];
                      return _buildTimelineItem(
                        time: DateTime.fromMillisecondsSinceEpoch(loc.timestamp)
                            .toString()
                            .split(' ')[1]
                            .substring(0, 5),
                        title: 'Coordinates Fixed',
                        details: 'Lat: ${loc.latitude.toStringAsFixed(4)}°\nLong: ${loc.longitude.toStringAsFixed(4)}°',
                        accuracy: 'GPS High Precision',
                        status: loc.syncStatus == 1 ? 'SYNCED' : 'PENDING',
                        isFirst: index == 0,
                        isLast: index == locations.length - 1,
                        latitude: loc.latitude,
                        longitude: loc.longitude,
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: const Color(0xFF2E4B9F),
        child: Icon(Icons.map, color: Colors.white, size: 24.sp),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: 2,
        onTap: (index) {
          switch (index) {
            case 0:
              Navigator.pushReplacementNamed(context, '/dashboard');
              break;
            case 1:
              Navigator.pushReplacementNamed(context, '/call_logs');
              break;
            case 2:
              // Already here
              break;
            case 3:
              Navigator.pushReplacementNamed(context, '/settings');
              break;
          }
        },
      ),
    );
  }

  Widget _buildDateSelector() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
      decoration: const BoxDecoration(
        color: Color(0xFFF8F9FA),
        border: Border(bottom: BorderSide(color: Color(0xFFF1F3F5))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.calendar_today, size: 18.sp, color: const Color(0xFF2E4B9F)),
              SizedBox(width: 8.w),
              Text(
                'Today, Oct 24, 2023',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1A1C1E),
                ),
              ),
            ],
          ),
          Text(
            'CHANGE',
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2E4B9F),
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem({
    required String time,
    required String title,
    required String details,
    required String accuracy,
    required String status,
    bool isFirst = false,
    bool isLast = false,
    required double latitude,
    required double longitude,
  }) {
    bool isSynced = status == 'SYNCED';

    return IntrinsicHeight(
      child: Row(
        children: [
          Column(
            children: [
              Container(
                width: 2.w,
                height: 20.h,
                color: isFirst ? Colors.transparent : const Color(0xFFF1F3F5),
              ),
              Container(
                width: 24.w,
                height: 24.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isFirst ? const Color(0xFF2E4B9F) : const Color(0xFFDEE2E6),
                    width: 2.w,
                  ),
                ),
                child: Center(
                  child: Container(
                    width: 10.w,
                    height: 10.w,
                    decoration: BoxDecoration(
                      color: isFirst ? const Color(0xFF2E4B9F) : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  width: 2.w,
                  color: isLast ? Colors.transparent : const Color(0xFFF1F3F5),
                ),
              ),
            ],
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Container(
              margin: EdgeInsets.only(bottom: 24.h),
              padding: EdgeInsets.all(16.r),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: const Color(0xFFF1F3F5)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        time,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: const Color(0xFF9EA5AD),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: isSynced ? Colors.green[50] : Colors.orange[50],
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isSynced ? Icons.check_circle : Icons.pending,
                              size: 10.sp,
                              color: isSynced ? Colors.green : Colors.orange,
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              status,
                              style: TextStyle(
                                fontSize: 10.sp,
                                fontWeight: FontWeight.bold,
                                color: isSynced ? Colors.green : Colors.orange,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2E4B9F),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    details,
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: const Color(0xFF495057),
                      height: 1.5,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Divider(color: const Color(0xFFF1F3F5)),
                  SizedBox(height: 8.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            status == 'PENDING' ? Icons.wifi : Icons.gps_fixed,
                            size: 14.sp,
                            color: const Color(0xFF9EA5AD),
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            accuracy,
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: const Color(0xFF9EA5AD),
                            ),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () async {
                          final url = 'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude';
                          final uri = Uri.parse(url);
                          if (await canLaunchUrl(uri)) {
                            await launchUrl(uri, mode: LaunchMode.externalApplication);
                          }
                        },
                        child: Text(
                          'VIEW MAP ↗',
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF2E4B9F),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
