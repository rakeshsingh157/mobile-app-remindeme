import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late AnimationController _bubbleController;
  late Animation<Offset> _slideAnimation;
  
  bool _notificationsEnabled = true;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;
  String _selectedTheme = 'System';

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _bubbleController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));
    
    _slideController.forward();
  }

  @override
  void dispose() {
    _slideController.dispose();
    _bubbleController.dispose();
    super.dispose();
  }

  Widget _buildFloatingBubble(double size, double left, double top, Color color) {
    return AnimatedBuilder(
      animation: _bubbleController,
      builder: (context, child) {
        return Positioned(
          left: left + (20 * (_bubbleController.value * 2 - 1)),
          top: top + (30 * (_bubbleController.value * 2 - 1)),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.1),
              border: Border.all(
                color: color.withOpacity(0.2),
                width: 1,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSettingCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Widget trailing,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.white.withOpacity(0.2),
              Colors.white.withOpacity(0.05),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withOpacity(0.3),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(0.3),
                    Colors.white.withOpacity(0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 16),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          color: Colors.white.withOpacity(0.9),
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF667eea),
              Color(0xFF764ba2),
              Color(0xFFf093fb),
            ],
          ),
        ),
        child: Stack(
          children: [
            // Floating Bubbles
            _buildFloatingBubble(60, 50, 100, Colors.white),
            _buildFloatingBubble(40, 300, 200, Colors.pink),
            _buildFloatingBubble(80, 200, 500, Colors.blue),
            _buildFloatingBubble(35, 320, 600, Colors.white),
            _buildFloatingBubble(55, 100, 700, Colors.purple),
            _buildFloatingBubble(45, 280, 150, Colors.cyan),
            
            SafeArea(  
              child: SlideTransition(
                position: _slideAnimation,
                child: Column(
                  children: [
                    // Header
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              HapticFeedback.lightImpact();
                              Navigator.of(context).pop();
                            },
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: const Icon(
                                Icons.arrow_back_ios,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Text(
                              'Settings',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Settings List
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSectionHeader('Notifications'),
                            
                            _buildSettingCard(
                              title: 'Push Notifications',
                              subtitle: 'Receive reminder notifications',
                              icon: Icons.notifications_outlined,
                              trailing: Switch(
                                value: _notificationsEnabled,
                                onChanged: (value) {
                                  HapticFeedback.lightImpact();
                                  setState(() {
                                    _notificationsEnabled = value;
                                  });
                                },
                                activeColor: Colors.white,
                                activeTrackColor: Colors.white.withOpacity(0.3),
                                inactiveThumbColor: Colors.white.withOpacity(0.7),
                                inactiveTrackColor: Colors.white.withOpacity(0.2),
                              ),
                            ),

                            _buildSettingCard(
                              title: 'Sound',
                              subtitle: 'Play sound for notifications',
                              icon: Icons.volume_up_outlined,
                              trailing: Switch(
                                value: _soundEnabled,
                                onChanged: (value) {
                                  HapticFeedback.lightImpact();
                                  setState(() {
                                    _soundEnabled = value;
                                  });
                                },
                                activeColor: Colors.white,
                                activeTrackColor: Colors.white.withOpacity(0.3),
                                inactiveThumbColor: Colors.white.withOpacity(0.7),
                                inactiveTrackColor: Colors.white.withOpacity(0.2),
                              ),
                            ),

                            _buildSettingCard(
                              title: 'Vibration',
                              subtitle: 'Vibrate for notifications',
                              icon: Icons.vibration_outlined,
                              trailing: Switch(
                                value: _vibrationEnabled,
                                onChanged: (value) {
                                  HapticFeedback.lightImpact();
                                  setState(() {
                                    _vibrationEnabled = value;
                                  });
                                },
                                activeColor: Colors.white,
                                activeTrackColor: Colors.white.withOpacity(0.3),
                                inactiveThumbColor: Colors.white.withOpacity(0.7),
                                inactiveTrackColor: Colors.white.withOpacity(0.2),
                              ),
                            ),

                            _buildSectionHeader('Appearance'),

                            _buildSettingCard(
                              title: 'Theme',
                              subtitle: 'Choose app theme',
                              icon: Icons.palette_outlined,
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  _selectedTheme,
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              onTap: () {
                                HapticFeedback.lightImpact();
                                // TODO: Show theme selection dialog
                              },
                            ),

                            _buildSectionHeader('General'),

                            _buildSettingCard(
                              title: 'Default Reminder Time',
                              subtitle: 'Set default time for new reminders',
                              icon: Icons.access_time_outlined,
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '9:00 AM',
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              onTap: () {
                                HapticFeedback.lightImpact();
                                // TODO: Show time picker
                              },
                            ),

                            _buildSettingCard(
                              title: 'Backup & Sync',
                              subtitle: 'Sync reminders across devices',
                              icon: Icons.cloud_sync_outlined,
                              trailing: const Icon(
                                Icons.chevron_right,
                                color: Colors.white,
                                size: 20,
                              ),
                              onTap: () {
                                HapticFeedback.lightImpact();
                                // TODO: Navigate to backup screen
                              },
                            ),

                            _buildSectionHeader('About'),

                            _buildSettingCard(
                              title: 'Version',
                              subtitle: 'App version 1.0.0',
                              icon: Icons.info_outline,
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.green.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'Latest',
                                  style: GoogleFonts.poppins(
                                    color: Colors.green,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),

                            _buildSettingCard(
                              title: 'Privacy Policy',
                              subtitle: 'Read our privacy policy',
                              icon: Icons.privacy_tip_outlined,
                              trailing: const Icon(
                                Icons.open_in_new,
                                color: Colors.white,
                                size: 16,
                              ),
                              onTap: () {
                                HapticFeedback.lightImpact();
                                // TODO: Open privacy policy
                              },
                            ),

                            _buildSettingCard(
                              title: 'Rate App',
                              subtitle: 'Rate us on the app store',
                              icon: Icons.star_outline,
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ...List.generate(5, (index) => Icon(
                                    Icons.star,
                                    color: Colors.amber,
                                    size: 16,
                                  )),
                                ],
                              ),
                              onTap: () {
                                HapticFeedback.lightImpact();
                                // TODO: Open app store
                              },
                            ),

                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}