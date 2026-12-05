import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/capsule.dart';
import '../state/capsule_state.dart';
import '../state/user_state.dart';
import '../theme.dart';
import 'create_capsule_screen.dart';
import 'capsule_details_screen.dart';
import 'edit_profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CapsuleState>();
    final titles = ['Received Vaults', 'Sent Vaults', 'My Profile'];
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_currentIndex], style: GoogleFonts.playfairDisplay(color: Colors.white, fontWeight: FontWeight.bold)),
        elevation: 0,
        centerTitle: true,
      ),
      body: _buildBody(state),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        selectedItemColor: AppTheme.gold,
        unselectedItemColor: Colors.grey,
        backgroundColor: isDark ? const Color(0xFF1A2A3A) : Colors.white,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.inbox), label: 'Received'),
          BottomNavigationBarItem(icon: Icon(Icons.send), label: 'Sent'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
      floatingActionButton: _currentIndex == 1
          ? FloatingActionButton(
        backgroundColor: AppTheme.gold,
        foregroundColor: AppTheme.navy,
        onPressed: () {
          final capsuleState = context.read<CapsuleState>();
          final userState = context.read<UserState>();

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MultiProvider(
                providers: [
                  ChangeNotifierProvider<CapsuleState>.value(value: capsuleState),
                  ChangeNotifierProvider<UserState>.value(value: userState),
                ],
                child: const CreateCapsuleScreen(),
              ),
            ),
          );
        },
        child: const Icon(Icons.add),
      )
          : null,
    );
  }

  Widget _buildBody(CapsuleState state) {
    if (_currentIndex == 2) {
      return _buildProfileTab(state);
    }

    final isReceived = _currentIndex == 0;
    final isLoading = isReceived ? state.loadingReceived : state.loadingSent;
    final capsules = isReceived ? state.received : state.sent;

    if (isLoading) return const Center(child: CircularProgressIndicator(color: AppTheme.gold));

    if (capsules.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(isReceived ? Icons.mark_email_unread_outlined : Icons.send_outlined, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(isReceived ? 'No vaults received yet.' : 'No vaults sent yet.', style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: capsules.length,
      itemBuilder: (context, index) {
        return CapsuleCard(capsule: capsules[index], isReceived: isReceived);
      },
    );
  }

  Widget _buildProfileTab(CapsuleState capsuleState) {
    final userState = context.watch<UserState>();
    final user = userState.user;
    final nextCapsule = capsuleState.nextUnlockingCapsule;
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          CircleAvatar(
            radius: 60,
            backgroundColor: AppTheme.navy,
            backgroundImage: (user?.avatarUrl != null) ? NetworkImage(user!.avatarUrl!) : null,
            child: (user?.avatarUrl == null) ? const Icon(Icons.person, size: 60, color: AppTheme.gold) : null,
          ),
          const SizedBox(height: 16),
          Text(
            user?.name ?? 'Loading...',
            style: GoogleFonts.playfairDisplay(fontSize: 28, fontWeight: FontWeight.bold, color: onSurface),
          ),
          Text(
            FirebaseAuth.instance.currentUser?.email ?? '',
            style: GoogleFonts.inter(color: Colors.grey.shade600),
          ),
          const SizedBox(height: 32),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatCard('Sent', '${capsuleState.totalSent}'),
              _buildStatCard('Received', '${capsuleState.totalReceived}'),
            ],
          ),
          const SizedBox(height: 32),

          if (nextCapsule != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.navy,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.gold, width: 2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.lock_clock, color: AppTheme.gold),
                      const SizedBox(width: 8),
                      Text('Next Unlocking', style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(nextCapsule.title, style: GoogleFonts.playfairDisplay(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('Opens in ${nextCapsule.timeUntilUnlock.inDays} days', style: GoogleFonts.inter(color: Colors.grey.shade400, fontSize: 13)),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],

          ListTile(
            leading: Icon(Icons.edit, color: onSurface),
            title: Text('Edit Profile', style: GoogleFonts.inter(color: onSurface, fontWeight: FontWeight.w600)),
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: () {
              final userState = context.read<UserState>();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChangeNotifierProvider<UserState>.value(
                    value: userState,
                    child: const EditProfileScreen(),
                  ),
                ),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: Text('Log Out', style: GoogleFonts.inter(color: Colors.red, fontWeight: FontWeight.w600)),
            onTap: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.2 : 0.04), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          Text(value, style: GoogleFonts.playfairDisplay(fontSize: 28, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
          Text(label, style: GoogleFonts.inter(fontSize: 13, color: Colors.grey.shade600)),
        ],
      ),
    );
  }
}

class CapsuleCard extends StatelessWidget {
  const CapsuleCard({super.key, required this.capsule, required this.isReceived});

  final Capsule capsule;
  final bool isReceived;

  @override
  Widget build(BuildContext context) {
    final isLocked = capsule.isLocked;
    final dateStr = DateFormat('MMM d, yyyy').format(capsule.unlockDate);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isLocked ? Colors.transparent : AppTheme.gold, width: 2),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.2 : 0.04), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            final capsuleState = context.read<CapsuleState>();
            final userState = context.read<UserState>();

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MultiProvider(
                  providers: [
                    ChangeNotifierProvider<CapsuleState>.value(value: capsuleState),
                    ChangeNotifierProvider<UserState>.value(value: userState),
                  ],
                  child: CapsuleDetailsScreen(capsule: capsule),
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: isLocked ? AppTheme.cream : AppTheme.navy, shape: BoxShape.circle),
                  child: Icon(isLocked ? Icons.lock_outline : Icons.lock_open, color: isLocked ? AppTheme.navy : AppTheme.gold, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(capsule.title, style: GoogleFonts.playfairDisplay(fontSize: 18, fontWeight: FontWeight.bold, color: onSurface), maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 6),
                      Text(isLocked ? 'Sealed until $dateStr' : 'Opened on $dateStr', style: GoogleFonts.inter(fontSize: 13, color: isLocked ? Colors.red.shade700 : Colors.green.shade700, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.grey),
              ],
            ),
          ),
        ),
      ),
    );
  }
}