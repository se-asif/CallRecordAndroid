import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:call_recording/presentation/providers/auth_provider.dart';
import 'package:call_recording/presentation/providers/monitoring_provider.dart';
import 'package:call_recording/presentation/widgets/custom_bottom_nav.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final monitoring = Provider.of<MonitoringProvider>(context);
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Settings',
          style: TextStyle(
            color: const Color(0xFF1A1C1E),
            fontWeight: FontWeight.bold,
            fontSize: 20.sp,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('MONITORING SETTINGS'),
            _buildSettingTile(
              icon: Icons.analytics_outlined,
              title: 'Enable Monitoring',
              subtitle: 'Track call logs and location data',
              trailing: Switch(
                value: monitoring.isMonitoring,
                onChanged: (val) {
                  if (val) {
                    monitoring.startMonitoring();
                  } else {
                    monitoring.stopMonitoring();
                  }
                },
                activeColor: const Color(0xFF2E4B9F),
              ),
            ),
            _buildSettingTile(
              icon: Icons.sync,
              title: 'Auto Sync',
              subtitle: 'Upload data every 15 minutes',
              trailing: Switch(
                value: true,
                onChanged: (val) {},
                activeColor: const Color(0xFF2E4B9F),
              ),
            ),
            SizedBox(height: 16.h),
            _buildSectionHeader('SECURITY & PRIVACY'),
            _buildSettingTile(
              icon: Icons.lock_outline,
              title: 'Change Password',
              onTap: () {},
            ),
            _buildSettingTile(
              icon: Icons.logout,
              iconColor: Colors.red,
              title: 'Log Out',
              onTap: () {
                auth.logout();
                Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
              },
            ),
            SizedBox(height: 16.h),
            _buildSectionHeader('INFORMATION'),
            _buildSettingTile(
              icon: Icons.info_outline,
              title: 'App Version',
              trailing: Text(
                '2.4.12 (B8)',
                style: TextStyle(color: const Color(0xFF6C757D), fontSize: 14.sp),
              ),
            ),
            _buildSettingTile(
              icon: Icons.description_outlined,
              title: 'Privacy Policy',
              onTap: () {},
            ),
            SizedBox(height: 48.h),
            Center(
              child: Column(
                children: [
                  Container(
                    padding: EdgeInsets.all(12.r),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F3F5),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.security, color: const Color(0xFF2E4B9F), size: 30.sp),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    'Enterprise Edition',
                    style: TextStyle(color: const Color(0xFF6C757D), fontSize: 12.sp),
                  ),
                  Text(
                    '© 2024 SecureLog Monitoring Systems',
                    style: TextStyle(color: const Color(0xFF6C757D), fontSize: 12.sp),
                  ),
                ],
              ),
            ),
            SizedBox(height: 40.h),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: 3,
        onTap: (index) {
          switch (index) {
            case 0:
              Navigator.pushReplacementNamed(context, '/dashboard');
              break;
            case 1:
              Navigator.pushReplacementNamed(context, '/call_logs');
              break;
            case 2:
              Navigator.pushReplacementNamed(context, '/location_history');
              break;
            case 3:
              // Already on settings
              break;
          }
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 12.h),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12.sp,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF9EA5AD),
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    Color? iconColor,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: const Color(0xFFF1F3F5))),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8.r),
              decoration: BoxDecoration(
                color: (iconColor ?? const Color(0xFF2E4B9F)).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Icon(icon, color: iconColor ?? const Color(0xFF2E4B9F), size: 22.sp),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1A1C1E),
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: const Color(0xFF6C757D),
                      ),
                    ),
                ],
              ),
            ),
            trailing ?? Icon(Icons.chevron_right, color: const Color(0xFFDEE2E6), size: 20.sp),
          ],
        ),
      ),
    );
  }
}
