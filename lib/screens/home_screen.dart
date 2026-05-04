import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../data/announcements_repository.dart';
import '../data/patient_profile_store.dart';
import '../firebase/firebase_bootstrap.dart';
import '../theme/app_colors.dart';
import '../widgets/brand_logo.dart';
import 'announcements_screen.dart';
import 'book_appointment_screen.dart';
import 'live_queue_screen.dart';
import 'login_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';
import 'qr_scanner_screen.dart';
import 'visit_history_screen.dart';

/// Patient dashboard (prototype ).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _navIndex = 0;

  @override
  void initState() {
    super.initState();
    LiveAnnouncements.instance.ensureListening();
  }

  Future<void> _logoutToLogin() async {
    await FirebaseAuth.instance.signOut();
    await PatientProfileStore.instance.clearSession();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mintBackground,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: switch (_navIndex) {
          0 => const _HomeDashboardBody(key: ValueKey('home')),
          1 => VisitHistoryScreen(
              key: const ValueKey('history'),
              onBackToHome: () => setState(() => _navIndex = 0),
            ),
          2 => ProfileScreen(
              key: const ValueKey('profile'),
              onBackToHome: () => setState(() => _navIndex = 0),
              onLogout: () {
                _logoutToLogin();
              },
            ),
          3 => NotificationsScreen(
              key: const ValueKey('notifications'),
              onBackToHome: () => setState(() => _navIndex = 0),
            ),
          _ => _PlaceholderTab(
              key: ValueKey('tab_$_navIndex'),
              title: _tabTitle(_navIndex),
            ),
        },
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: NavigationBar(
          height: 68,
          backgroundColor: AppColors.vibrantGreen,
          indicatorColor: Colors.white.withValues(alpha: 0.35),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          selectedIndex: _navIndex,
          onDestinationSelected: (i) => setState(() => _navIndex = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined, color: AppColors.navBarIcon),
              selectedIcon: Icon(Icons.home_rounded, color: AppColors.navBarIcon),
              label: 'HOME',
            ),
            NavigationDestination(
              icon: Icon(Icons.history_outlined, color: AppColors.navBarIcon),
              selectedIcon:
                  Icon(Icons.history_rounded, color: AppColors.navBarIcon),
              label: 'HISTORY',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded,
                  color: AppColors.navBarIcon),
              selectedIcon:
                  Icon(Icons.person_rounded, color: AppColors.navBarIcon),
              label: 'PROFILE',
            ),
            NavigationDestination(
              icon: Icon(Icons.notifications_outlined,
                  color: AppColors.navBarIcon),
              selectedIcon:
                  Icon(Icons.notifications_rounded, color: AppColors.navBarIcon),
              label: 'NOTIFICATION',
            ),
          ],
        ),
      ),
    );
  }

  String _tabTitle(int i) {
    return switch (i) {
      1 => 'History',
      2 => 'Profile',
      3 => 'Notifications',
      _ => 'Home',
    };
  }
}

class _HomeDashboardBody extends StatelessWidget {
  const _HomeDashboardBody({super.key});

  static const _radius = 20.0;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const CompactBrandMark(side: 48),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Health Center',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Welcome to',
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Manage your medical visit effortlessly.',
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 22),
            _ScanQrCard(radius: _radius),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _QuickActionCard(
                    icon: Icons.calendar_month_rounded,
                    title: 'Book Appointment',
                    subtitle: 'Schedule your next visit in advance.',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const BookAppointmentScreen(),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _QuickActionCard(
                    icon: Icons.hourglass_top_rounded,
                    title: 'Queue Status',
                    subtitle: 'Track live waiting times and position.',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const LiveQueueScreen(),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _AnnouncementsEntryCard(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const AnnouncementsScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 28),
          ],
        ),
      ),
    );
  }
}

class _AnnouncementsEntryCard extends StatelessWidget {
  const _AnnouncementsEntryCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: AppColors.cardWhite,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.grey.shade300, width: 1),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.priorityTint,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.campaign_rounded,
                  color: AppColors.primaryGreenDark,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Announcements',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    AnimatedBuilder(
                      animation: LiveAnnouncements.instance,
                      builder: (context, _) {
                        final feed = LiveAnnouncements.instance;
                        if (!FirebaseBootstrap.isReady) {
                          return Text(
                            'Connect Firebase to see live updates from the clinic.',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.textMuted,
                              height: 1.35,
                            ),
                          );
                        }
                        if (feed.listenError != null) {
                          return Text(
                            'Could not load preview.',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.textMuted,
                              height: 1.35,
                            ),
                          );
                        }
                        if (!feed.receivedFirstSnapshot) {
                          return Text(
                            'Loading…',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.textMuted,
                              height: 1.35,
                            ),
                          );
                        }
                        final list = feed.items;
                        if (list.isEmpty) {
                          return Text(
                            'No active announcements right now. Tap to open the list.',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.textMuted,
                              height: 1.35,
                            ),
                          );
                        }
                        final first = list.first;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (first.isFeatured) ...[
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    margin: const EdgeInsets.only(right: 6, top: 1),
                                    decoration: BoxDecoration(
                                      color: AppColors.vibrantGreen
                                          .withValues(alpha: 0.35),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      'FEATURED',
                                      style: textTheme.labelSmall?.copyWith(
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.navBarIcon,
                                        letterSpacing: 0.2,
                                        fontSize: 9,
                                      ),
                                    ),
                                  ),
                                ],
                                Expanded(
                                  child: Text(
                                    first.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: AppColors.textDark,
                                      fontWeight: FontWeight.w700,
                                      height: 1.35,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              first.dateRangeLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.labelSmall?.copyWith(
                                color: AppColors.textMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScanQrCard extends StatelessWidget {
  const _ScanQrCard({required this.radius});

  final double radius;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.qrCardFrame,
        borderRadius: BorderRadius.circular(radius + 2),
      ),
      padding: const EdgeInsets.all(3),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 148,
              color: AppColors.qrCardDark,
              alignment: Alignment.center,
              child: Icon(
                Icons.qr_code_2_rounded,
                size: 96,
                color: Colors.white.withValues(alpha: 0.92),
              ),
            ),
            Container(
              color: AppColors.qrCardDark,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.qr_code_scanner_rounded,
                        color: Colors.white.withValues(alpha: 0.95),
                        size: 26,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Scan QR Code',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Material(
                        color: AppColors.cardWhite,
                        borderRadius: BorderRadius.circular(20),
                        child: InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const QrScannerScreen(),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(20),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            child: Text(
                              'START NOW',
                              style: textTheme.labelLarge?.copyWith(
                                color: AppColors.primaryGreenDark,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'scan the code at the reception to join the queue immediately',
                    style: textTheme.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.88),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: AppColors.cardWhite,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap ??
            () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Prototype: $title'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.grey.shade400, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: AppColors.primaryGreenDark, size: 32),
              const SizedBox(height: 10),
              Text(
                title,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.textMuted,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlaceholderTab extends StatelessWidget {
  const _PlaceholderTab({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.construction_rounded,
                size: 56,
                color: AppColors.textMuted,
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Prototype — connect screens later.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textMuted,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
