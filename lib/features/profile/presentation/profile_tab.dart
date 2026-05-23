import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:matam/core/services/firebase_service.dart';
import 'package:matam/core/providers/theme_provider.dart';
import 'package:matam/features/auth/presentation/login_screen.dart';
import 'package:matam/features/subscription/presentation/subscription_screen.dart';
import 'package:matam/features/profile/presentation/help_support_screen.dart';
import 'package:matam/features/profile/presentation/edit_profile_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        final isDark = themeProvider.themeMode == ThemeMode.dark;
        
        // Academic Modernist Colors
        final bgLight = const Color(0xFFFAF8F5);
        final bgDark = const Color(0xFF121212);
        final cardBgLight = const Color(0xFFFFFFFF);
        final cardBgDark = const Color(0xFF1E1A17);
        final primaryColor = const Color(0xFF964408);
        final creamColor = const Color(0xFFF7ECE8);
        final borderLight = const Color(0xFFEDE8DF);
        final borderDark = const Color(0xFF2C2521);
        
        final cardBg = isDark ? cardBgDark : cardBgLight;
        final borderColor = isDark ? borderDark : borderLight;
        final textColor = isDark ? Colors.white : const Color(0xFF201A18);
        final subtitleColor = isDark ? const Color(0xFFAAA39E) : const Color(0xFF887368);
        final iconBgColor = isDark ? const Color(0xFF2C2521) : creamColor;

        final user = FirebaseAuth.instance.currentUser;
        if (user == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection('profiles')
              .doc(user.uid)
              .snapshots(),
          builder: (context, snapshot) {
            Map<String, dynamic>? profileData;
            if (snapshot.hasData && snapshot.data!.exists) {
              profileData = snapshot.data!.data() as Map<String, dynamic>;
            }

            String userName = profileData?['name'] ??
                profileData?['fullName'] ??
                user.displayName ??
                '';
            if (userName.isEmpty && user.email != null) {
              userName = user.email!.split('@')[0];
            }
            if (userName.isEmpty) userName = 'Student';

            final String? userGender = profileData?['gender'];

            final subscription =
                profileData?['subscription'] as Map<String, dynamic>?;
            final expiryTimestamp = subscription?['expiry_date'] as Timestamp?;
            final subStatus = subscription?['status'];
            
            bool isPro = false;
            String expiryText = 'Upgrade for full access';

            if (subStatus == 'active' && expiryTimestamp != null) {
              final expiryDate = expiryTimestamp.toDate();
              if (DateTime.now().isBefore(expiryDate)) {
                isPro = true;
                expiryText = 'Valid until ${DateFormat('dd MMM yyyy').format(expiryDate)}';
              } else {
                expiryText = 'Subscription expired';
              }
            }
            
            final planName = subscription?['plan'] ?? 'Free Plan';

            return Container(
              color: isDark ? bgDark : bgLight,
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  // Avatar & Name
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
                      child: Row(
                        children: [
                          Container(
                            width: 76,
                            height: 76,
                            decoration: BoxDecoration(
                              color: userGender == 'Male' || userGender == 'Female' ? Colors.white : creamColor,
                              borderRadius: BorderRadius.circular(32),
                              image: userGender == 'Male' || userGender == 'Female' ? DecorationImage(
                                image: AssetImage(userGender == 'Male' ? 'assets/images/male_avatar.png' : 'assets/images/female_avatar.png'),
                                fit: BoxFit.cover,
                              ) : null,
                              boxShadow: [
                                BoxShadow(
                                  color: primaryColor.withOpacity(0.3),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: userGender == 'Male' || userGender == 'Female' ? null : Center(
                              child: Text(
                                userName[0].toUpperCase(),
                                style: GoogleFonts.sourceSerif4(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w800,
                                  color: primaryColor,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  userName,
                                  style: GoogleFonts.sourceSerif4(
                                    fontSize: 26,
                                    fontWeight: FontWeight.w800,
                                    color: textColor,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  user.email ?? 'No email',
                                  style: GoogleFonts.manrope(
                                    fontSize: 14, 
                                    color: subtitleColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Subscription Banner
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: isPro
                                ? [const Color(0xFF201A18), const Color(0xFF3B312C)]
                                : [const Color(0xFF964408), const Color(0xFFB85912)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(32),
                          boxShadow: [
                            BoxShadow(
                              color: isPro 
                                  ? Colors.black.withOpacity(0.2)
                                  : primaryColor.withOpacity(0.25),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                  isPro
                                      ? Icons.workspace_premium_rounded
                                      : Icons.star_rounded,
                                  color: Colors.white,
                                  size: 28),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isPro ? planName : 'Go Premium',
                                    style: GoogleFonts.sourceSerif4(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    expiryText,
                                    style: GoogleFonts.manrope(
                                        fontSize: 13, 
                                        color: Colors.white.withOpacity(0.8),
                                        fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const SubscriptionScreen()),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 18, vertical: 10),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(32),
                                ),
                                child: Text(
                                  isPro ? 'Manage' : 'Upgrade',
                                  style: GoogleFonts.manrope(
                                      color: isPro
                                          ? const Color(0xFF201A18)
                                          : const Color(0xFF964408),
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Progress Stats
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
                      child: Text(
                        'Your Progress',
                        style: GoogleFonts.sourceSerif4(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: textColor),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Row(
                        children: [
                          Expanded(
                            child: _statCard(
                              value: profileData?['completed_courses']?.toString() ?? '0',
                              label: 'Courses\nCompleted',
                              color: primaryColor,
                              cardBg: cardBg,
                              borderColor: borderColor,
                              textColor: textColor,
                              iconBgColor: iconBgColor,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _statCard(
                              value: '${profileData?['overall_score'] ?? 0}%',
                              label: 'Overall\nScore',
                              color: const Color(0xFF201A18),
                              cardBg: cardBg,
                              borderColor: borderColor,
                              textColor: textColor,
                              iconBgColor: iconBgColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Settings
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
                      child: Text(
                        'Settings',
                        style: GoogleFonts.sourceSerif4(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: textColor),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Container(
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(32),
                          border: Border.all(color: borderColor, width: 1.5),
                          boxShadow: [
                            if (!isDark)
                              BoxShadow(
                                color: Colors.black.withOpacity(0.02),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                          ],
                        ),
                        child: Column(
                          children: [
                            _settingTile(
                              icon: Icons.person_outline_rounded,
                              title: 'Edit Profile',
                              color: primaryColor,
                              textColor: textColor,
                              iconBgColor: iconBgColor,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const EditProfileScreen()),
                              ),
                            ),
                            const SizedBox(height: 8),
                            ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                              leading: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: iconBgColor,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(Icons.dark_mode_outlined,
                                    color: primaryColor, size: 24),
                              ),
                              title: Text('Dark Mode',
                                  style: GoogleFonts.manrope(
                                      fontWeight: FontWeight.w600,
                                      color: textColor,
                                      fontSize: 16)),
                              trailing: Switch(
                                value: isDark,
                                onChanged: (val) => themeProvider.toggleTheme(),
                                activeColor: Colors.white,
                                activeTrackColor: primaryColor,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _settingTile(
                              icon: Icons.notifications_none_rounded,
                              title: 'Notifications',
                              color: primaryColor,
                              textColor: textColor,
                              iconBgColor: iconBgColor,
                            ),
                            const SizedBox(height: 8),
                            _settingTile(
                              icon: Icons.help_outline_rounded,
                              title: 'Help & Support',
                              color: primaryColor,
                              textColor: textColor,
                              iconBgColor: iconBgColor,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const HelpSupportScreen()),
                              ),
                            ),
                            const SizedBox(height: 8),
                            ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                              onTap: () async {
                                await FirebaseService.signOut();
                                if (context.mounted) {
                                  Navigator.pushAndRemoveUntil(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) => const LoginScreen()),
                                    (_) => false,
                                  );
                                }
                              },
                              leading: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.red.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.logout_rounded,
                                    color: Colors.red, size: 24),
                              ),
                              title: Text('Sign Out',
                                  style: GoogleFonts.manrope(
                                      fontWeight: FontWeight.w700,
                                      color: Colors.red,
                                      fontSize: 16)),
                              trailing: const Icon(
                                  Icons.chevron_right_rounded,
                                  size: 20,
                                  color: Colors.red),
                            ),
                            const SizedBox(height: 4),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 120)),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _statCard({
    required String value,
    required String label,
    required Color color,
    required Color cardBg,
    required Color borderColor,
    required Color textColor,
    required Color iconBgColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: borderColor, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              value,
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 32, fontWeight: FontWeight.w800, color: color),
            ),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.trending_up_rounded, color: color, size: 20),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          label,
          style: GoogleFonts.manrope(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: textColor.withOpacity(0.7),
              height: 1.4),
        ),
      ]),
    );
  }

  Widget _settingTile({
    required IconData icon,
    required String title,
    required Color color,
    required Color textColor,
    required Color iconBgColor,
    VoidCallback? onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      onTap: onTap ?? () {},
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: iconBgColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: color, size: 24),
      ),
      title: Text(
        title,
        style: GoogleFonts.manrope(
            fontWeight: FontWeight.w600, color: textColor, fontSize: 16),
      ),
      trailing: Icon(Icons.chevron_right_rounded,
          size: 24, color: textColor.withOpacity(0.3)),
    );
  }
}

