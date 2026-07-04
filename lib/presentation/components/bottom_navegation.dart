import 'dart:ui';
import 'package:art_gallery/core/constants/app_colors.dart';
import 'package:art_gallery/presentation/screens/home_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
enum _SelectedTab { home }

class BottomNavScreen extends StatefulWidget {
  const BottomNavScreen({super.key});

  @override
  State<BottomNavScreen> createState() => _BottomNavScreenState();
}

class _BottomNavScreenState extends State<BottomNavScreen> {
  var _selectedTab = _SelectedTab.home;

  void _handleIndexChanged(int i) {
    setState(() {
      _selectedTab = _SelectedTab.values[i];
    });
  }

  Widget _buildBody() {
    switch (_selectedTab) {
      case _SelectedTab.home:
        return  HomePage();
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      extendBody: true,
      body: _buildBody(),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.detail.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.detail.withValues(alpha: 0.2), width: 1),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildNavItem(0, CupertinoIcons.house_fill, CupertinoIcons.house, null),
                    _buildNavItem(1, CupertinoIcons.heart_fill, CupertinoIcons.heart, null)
                   ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData selectedIcon, IconData unselectedIcon, String? badgeLabel) {
    final isSelected = _SelectedTab.values.indexOf(_selectedTab) == index;
    final colorScheme = Theme.of(context).colorScheme;

    Color activeColor = colorScheme.inversePrimary;
    //if (index == 1 && isSelected) activeColor = Colors.blueAccent;

    return GestureDetector(
      onTap: () => _handleIndexChanged(index),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        height: 50,
        width: 50,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              isSelected ? selectedIcon : unselectedIcon,
              color: isSelected ? activeColor : Colors.white,
              size: 24,
            ),
            if (badgeLabel != null)
              Positioned(
                top: 6,
                right: 4,
                child: Badge(
                  backgroundColor: Colors.red,
                  label: Text(
                    badgeLabel,
                    style: const TextStyle(fontSize: 9, color: Colors.white),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}