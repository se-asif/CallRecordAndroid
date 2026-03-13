import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: onTap,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF2E4B9F),
        unselectedItemColor: const Color(0xFF9EA5AD),
        selectedLabelStyle: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold),
        unselectedLabelStyle: TextStyle(fontSize: 12.sp),
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        items: [
          _buildNavItem(Icons.grid_view_outlined, Icons.grid_view, 'Dashboard'),
          _buildNavItem(Icons.history_outlined, Icons.history, 'Logs'),
          _buildNavItem(Icons.location_on_outlined, Icons.location_on, 'Location'),
          _buildNavItem(Icons.settings_outlined, Icons.settings, 'Settings'),
        ],
      ),
    );
  }

  BottomNavigationBarItem _buildNavItem(IconData outline, IconData filled, String label) {
    return BottomNavigationBarItem(
      icon: Icon(outline, size: 24.sp),
      activeIcon: Icon(filled, size: 24.sp),
      label: label,
    );
  }
}
