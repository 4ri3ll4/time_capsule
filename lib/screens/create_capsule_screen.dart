import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/capsule.dart';
import '../models/user_model.dart';
import '../state/capsule_state.dart';
import '../state/user_state.dart';
import '../theme.dart';
import 'search_user_screen.dart';

class CreateCapsuleScreen extends StatefulWidget {
  const CreateCapsuleScreen({super.key});

  @override
  State<CreateCapsuleScreen> createState() => _CreateCapsuleScreenState();
}

class _CreateCapsuleScreenState extends State<CreateCapsuleScreen> {
  final _titleController = TextEditingController();
  UserModel? _selectedFriend;
  DateTime _unlockDate = DateTime.now().add(const Duration(days: 365));
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    tz.initializeTimeZones();
  }

  Future<void> _pickDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _unlockDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(DateTime.now().year + 50),
      builder: (context, child) => Theme(
        data: ThemeData.light().copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppTheme.navy,
            onPrimary: Colors.white,
            onSurface: AppTheme.navy,
          ),
        ),
        child: child!,
      ),
    );
    if (pickedDate == null) return;

    if (!mounted) return;
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_unlockDate),
    );
    if (pickedTime == null) return;

    setState(() {
      _unlockDate = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );
    });
  }

  Future<void> _selectFriend() async {
    final userState = context.read<UserState>();
    final result = await Navigator.push<UserModel>(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider<UserState>.value(
          value: userState,
          child: const SearchUserScreen(),
        ),
      ),
    );
    if (result != null) {
      setState(() => _selectedFriend = result);
    }
  }

  Future<void> _scheduleNotification(int id, String title, DateTime date) async {
    final androidPlugin = AndroidInitializationSettings('@mipmap/ic_launcher');
    final initSettings = InitializationSettings(android: androidPlugin);
    final plugin = FlutterLocalNotificationsPlugin();
    await plugin.initialize(settings: initSettings);

    await plugin.zonedSchedule(
      id: id,
      title: 'A Time Capsule has unlocked!',
      body: '"$title" is ready to be opened.',
      scheduledDate: tz.TZDateTime.from(date, tz.local),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails('capsule_channel', 'Time Capsules', importance: Importance.max, priority: Priority.high),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Title is required')));
      return;
    }
    if (_selectedFriend == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a friend')));
      return;
    }

    setState(() => _saving = true);
    final state = context.read<CapsuleState>();

    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final newCapsule = Capsule(
        creatorId: uid,
        title: title,
        unlockDate: _unlockDate,
        receiverIds: [uid, _selectedFriend!.uid],
      );

      await state.createCapsule(newCapsule);
      final notificationId = DateTime.now().millisecondsSinceEpoch.remainder(100000);
      await _scheduleNotification(notificationId, title, _unlockDate);

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateString = '${_unlockDate.day}/${_unlockDate.month}/${_unlockDate.year} at ${_unlockDate.hour.toString().padLeft(2, '0')}:${_unlockDate.minute.toString().padLeft(2, '0')}';
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return Scaffold(
      appBar: AppBar(
        title: Text('Create a Vault', style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(child: Icon(Icons.edit_note, size: 64, color: AppTheme.gold)),
            const SizedBox(height: 24),

            Text('Vault Title', style: AppTheme.labelStyle?.copyWith(color: onSurface)),
            const SizedBox(height: 8),
            TextField(
              controller: _titleController,
              style: GoogleFonts.inter(color: onSurface),
              decoration: InputDecoration(
                hintText: 'e.g., Graduation 2026',
                prefixIcon: const Icon(Icons.title, color: AppTheme.gold, size: 20),
                filled: true, fillColor: Theme.of(context).cardColor,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 20),

            Text('Recipient', style: AppTheme.labelStyle?.copyWith(color: onSurface)),
            const SizedBox(height: 8),
            InkWell(
              onTap: _selectFriend,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  children: [
                    const Icon(Icons.person_search, color: AppTheme.gold),
                    const SizedBox(width: 16),
                    Text(
                      _selectedFriend?.name ?? 'Search for a friend...',
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        color: _selectedFriend != null ? onSurface : Colors.grey,
                      ),
                    ),
                    const Spacer(),
                    const Icon(Icons.search, color: Colors.grey, size: 18),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            Text('Time Lock', style: AppTheme.labelStyle?.copyWith(color: onSurface)),
            const SizedBox(height: 8),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today, color: AppTheme.gold),
                    const SizedBox(width: 16),
                    Text(dateString, style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: onSurface)),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 48),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.lock, color: AppTheme.gold),
              label: Text(_saving ? 'Sealing...' : 'Seal Capsule', style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 16)),
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.navy,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}