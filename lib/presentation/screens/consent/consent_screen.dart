import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:call_recording/core/permissions/permission_manager.dart';

class ConsentScreen extends StatelessWidget {
  const ConsentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 40.h),
              Container(
                padding: EdgeInsets.all(12.r),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.info_outline, color: Colors.orange, size: 32.sp),
              ),
              SizedBox(height: 24.h),
              Text(
                'Enterprise Monitoring Consent',
                style: TextStyle(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1A1C1E),
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                'Please review our monitoring policy before continuing.',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: const Color(0xFF6C757D),
                ),
              ),
              SizedBox(height: 32.h),
              Expanded(
                child: Container(
                  padding: EdgeInsets.all(16.r),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: const Color(0xFFF1F3F5)),
                  ),
                  child: SingleChildScrollView(
                    child: Text(
                      'This application is designed for enterprise environment monitoring. By continuing, you agree to the following:\n\n'
                      '1. Call Monitoring: The app will detect call states and record call logs for audit purposes.\n\n'
                      '2. Location Tracking: Your real-time location will be tracked and synced with the enterprise server.\n\n'
                      '3. Audio Recording: In specific scenarios, ambient audio may be recorded to ensure safety and compliance.\n\n'
                      '4. Data Storage: Your data will be stored securely on this device and synced with the enterprise vault.\n\n'
                      '5. Privacy: Your data is protected and will only be used within the enterprise monitoring scope.',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: const Color(0xFF495057),
                        height: 1.6,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 32.h),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        side: const BorderSide(color: Color(0xFFDEE2E6)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                      ),
                      child: Text(
                        'Decline',
                        style: TextStyle(
                          color: const Color(0xFF6C757D),
                          fontWeight: FontWeight.bold,
                          fontSize: 16.sp,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: StatefullConsentButton(),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
            ],
          ),
        ),
      ),
    );
  }
}

class StatefullConsentButton extends StatefulWidget {
  const StatefullConsentButton({super.key});

  @override
  State<StatefullConsentButton> createState() => _StatefullConsentButtonState();
}

class _StatefullConsentButtonState extends State<StatefullConsentButton> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: _isLoading ? null : () async {
        setState(() => _isLoading = true);
        
        try {
          // Request all permissions before proceeding
          await PermissionManager.requestAll();
          
          // Check if essential permissions are granted
          bool isGranted = await PermissionManager.checkAllGranted();
          
          if (mounted) {
            if (isGranted) {
              Navigator.pushReplacementNamed(context, '/dashboard');
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Essential permissions are required for the monitoring system to function.'),
                  backgroundColor: Colors.red,
                  duration: Duration(seconds: 4),
                ),
              );
            }
          }
        } finally {
          if (mounted) setState(() => _isLoading = false);
        }
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF2E4B9F),
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(vertical: 16.h),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
        elevation: 0,
      ),
      child: _isLoading 
        ? SizedBox(
            height: 20.h,
            width: 20.h,
            child: const CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
          )
        : Text(
            'I Agree',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16.sp,
            ),
          ),
    );
  }
}
