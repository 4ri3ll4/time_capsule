import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';

import '../models/capsule.dart';
import '../models/entry.dart';
import '../repositories/entry_repository.dart';
import '../repositories/capsule_repository.dart';
import '../theme.dart';
import 'add_entry_screen.dart';

class CapsuleDetailsScreen extends StatefulWidget {
  const CapsuleDetailsScreen({super.key, required this.capsule});
  final Capsule capsule;

  @override
  State<CapsuleDetailsScreen> createState() => _CapsuleDetailsScreenState();
}

class _CapsuleDetailsScreenState extends State<CapsuleDetailsScreen> {
  Timer? _timer;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    if (widget.capsule.isLocked) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final entryRepo = EntryRepository(widget.capsule.id);
    final isLocked = widget.capsule.isLocked;
    final isCreator = widget.capsule.creatorId == FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.capsule.title, style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
        actions: [
          if (isCreator)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Delete Capsule?'),
                    content: const Text('This will permanently delete this vault.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                      FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
                    ],
                  ),
                );
                if (confirm == true && context.mounted) {
                  await CapsuleRepository(FirebaseAuth.instance.currentUser!.uid).deleteCapsule(widget.capsule.id);
                  if (context.mounted) Navigator.pop(context);
                }
              },
            ),
        ],
      ),
      body: isLocked ? _buildLockedView(context) : _buildUnlockedView(context, entryRepo),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.gold,
        foregroundColor: AppTheme.navy,
        icon: Icon(isLocked ? Icons.edit : Icons.reply),
        label: Text(isLocked ? 'Add a Memory' : 'Reply', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => AddEntryScreen(capsuleId: widget.capsule.id)));
        },
      ),
    );
  }

  Widget _buildLockedView(BuildContext context) {
    final duration = widget.capsule.timeUntilUnlock;
    final days = duration.inDays;
    final hours = duration.inHours % 24;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(color: AppTheme.navy, shape: BoxShape.circle, border: Border.all(color: AppTheme.gold, width: 4)),
              child: const Icon(Icons.lock_outline, size: 80, color: AppTheme.gold),
            ),
            const SizedBox(height: 32),
            Text('This vault is sealed', style: AppTheme.titleStyle?.copyWith(color: onSurface)),
            const SizedBox(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildTimeBox(days.toString().padLeft(2, '0'), 'DAYS'),
                _buildTimeBox(hours.toString().padLeft(2, '0'), 'HRS'),
                _buildTimeBox(minutes.toString().padLeft(2, '0'), 'MIN'),
                _buildTimeBox(seconds.toString().padLeft(2, '0'), 'SEC'),
              ],
            ),

            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppTheme.navy.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.visibility, color: AppTheme.gold, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    '${widget.capsule.entryCount} memories are waiting inside...',
                    style: GoogleFonts.inter(color: onSurface, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeBox(String value, String label) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      decoration: BoxDecoration(color: AppTheme.navy, borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Text(value, style: GoogleFonts.playfairDisplay(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.gold)),
          Text(label, style: GoogleFonts.inter(fontSize: 10, color: Colors.white)),
        ],
      ),
    );
  }

  Widget _buildUnlockedView(BuildContext context, EntryRepository repo) {
    final currentUser = FirebaseAuth.instance.currentUser;
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return StreamBuilder<List<Entry>>(
      stream: repo.watchAll(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.red)));
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: AppTheme.gold));

        final entries = snapshot.data!;
        if (entries.isEmpty) return Center(child: Text('No memories inside yet.', style: AppTheme.bodyStyle?.copyWith(color: onSurface)));

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: entries.length,
          itemBuilder: (context, index) {
            final entry = entries[index];
            final isLiked = entry.likes.contains(currentUser?.uid);

            return Container(
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 8))],
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: AppTheme.navy,
                          backgroundImage: entry.authorAvatarUrl != null ? NetworkImage(entry.authorAvatarUrl!) : null,
                          child: entry.authorAvatarUrl == null ? const Icon(Icons.person, color: AppTheme.gold, size: 20) : null,
                        ),
                        const SizedBox(width: 12),
                        Text(entry.authorName, style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: onSurface)),
                      ],
                    ),
                    const SizedBox(height: 16),

                    if (entry.photoUrl != null)
                      ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.network(entry.photoUrl!, width: double.infinity, height: 220, fit: BoxFit.cover)),
                    if (entry.photoUrl != null) const SizedBox(height: 16),

                    Text(entry.message, style: GoogleFonts.playfairDisplay(fontSize: 18, height: 1.6, color: onSurface)),

                    if (entry.audioUrl != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor, borderRadius: BorderRadius.circular(12)),
                        child: Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.play_circle_fill, color: AppTheme.gold, size: 32),
                              onPressed: () async {
                                await _audioPlayer.setUrl(entry.audioUrl!);
                                _audioPlayer.play();
                              },
                            ),
                            Text('Voice Note', style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: onSurface)),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 16),
                    const Divider(),

                    Row(
                      children: [
                        InkWell(
                          onTap: () => repo.toggleLike(entry.id, currentUser!.uid),
                          borderRadius: BorderRadius.circular(20),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              children: [
                                Icon(isLiked ? Icons.favorite : Icons.favorite_border, color: isLiked ? Colors.red : Colors.grey, size: 20),
                                const SizedBox(width: 4),
                                Text('${entry.likes.length}', style: GoogleFonts.inter(color: Colors.grey, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),

                        InkWell(
                          onTap: () async {
                            final controller = TextEditingController();
                            final comment = await showDialog<String>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Leave a comment'),
                                content: TextField(
                                  controller: controller,
                                  decoration: const InputDecoration(hintText: 'Thank them or say hi...'),
                                ),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                                  FilledButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('Send')),
                                ],
                              ),
                            );
                            if (comment != null && comment.isNotEmpty) {
                              await repo.addComment(entry.id, '${currentUser!.email?.split('@').first ?? "Friend"}: $comment');
                            }
                          },
                          borderRadius: BorderRadius.circular(20),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              children: [
                                const Icon(Icons.comment_outlined, color: Colors.grey, size: 20),
                                const SizedBox(width: 4),
                                Text('${entry.comments.length}', style: GoogleFonts.inter(color: Colors.grey, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    if (entry.comments.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      ...entry.comments.map((c) => Padding(
                        padding: const EdgeInsets.only(bottom: 4, left: 8),
                        child: Text(c, style: GoogleFonts.inter(fontSize: 13, color: Colors.grey)),
                      )),
                    ]
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}