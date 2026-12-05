import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';

import '../models/entry.dart';
import '../repositories/entry_repository.dart';
import '../state/user_state.dart';
import '../theme.dart';

class AddEntryScreen extends StatefulWidget {
  const AddEntryScreen({super.key, required this.capsuleId});
  final String capsuleId;

  @override
  State<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends State<AddEntryScreen> {
  final _messageController = TextEditingController();
  File? _photo;
  bool _saving = false;
  final AudioRecorder _recorder = AudioRecorder();
  bool _isRecording = false;
  String? _audioPath;

  Future<void> _pickPhoto(ImageSource source) async {
    final picked = await ImagePicker().pickImage(source: source, maxWidth: 1200, imageQuality: 70);
    if (picked == null) return;
    setState(() => _photo = File(picked.path));
  }

  Future<void> _toggleRecording() async {
    if (_isRecording) {
      final path = await _recorder.stop();
      setState(() {
        _isRecording = false;
        _audioPath = path;
      });
    } else {
      if (await _recorder.hasPermission()) {
        final dir = await getApplicationDocumentsDirectory();
        final path = '${dir.path}/voice_note.m4a';
        await _recorder.start(const RecordConfig(), path: path);
        setState(() => _isRecording = true);
      }
    }
  }

  Future<String> _uploadToCloudinary(String filePath) async {
    const cloudName = 'fgiidgwh';
    const uploadPreset = 'hnpttlyp';
    final url = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/auto/upload');
    final request = http.MultipartRequest('POST', url)
      ..fields['upload_preset'] = uploadPreset
      ..files.add(await http.MultipartFile.fromPath('file', filePath));

    final response = await request.send();
    final body = await response.stream.bytesToString();
    if (response.statusCode != 200) throw Exception('Upload failed');
    return jsonDecode(body)['secure_url'] as String;
  }

  Future<void> _save() async {
    if (_messageController.text.trim().isEmpty && _audioPath == null && _photo == null) return;
    setState(() => _saving = true);
    try {
      String? photoUrl;
      String? audioUrl;
      if (_photo != null) photoUrl = await _uploadToCloudinary(_photo!.path);
      if (_audioPath != null) audioUrl = await _uploadToCloudinary(_audioPath!);

      final user = FirebaseAuth.instance.currentUser!;
      final userName = context.read<UserState>().user?.name ?? 'Anonymous';
      final avatarUrl = context.read<UserState>().user?.avatarUrl;

      final entry = Entry(
        authorId: user.uid,
        authorName: userName,
        authorAvatarUrl: avatarUrl,
        message: _messageController.text.trim(),
        photoUrl: photoUrl,
        audioUrl: audioUrl,
      );

      await EntryRepository(widget.capsuleId).add(entry);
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
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return Scaffold(
      appBar: AppBar(
        title: Text('Write a Memory', style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: _messageController,
              maxLines: 6,
              style: GoogleFonts.playfairDisplay(fontSize: 18, color: onSurface),
              decoration: InputDecoration(
                hintText: 'Write your message to the future...',
                hintStyle: GoogleFonts.playfairDisplay(fontStyle: FontStyle.italic, color: Colors.grey.shade400),
                filled: true, fillColor: Theme.of(context).cardColor,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.all(20),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: _saving ? null : () => _pickPhoto(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt, color: AppTheme.gold, size: 30),
                ),
                const SizedBox(width: 16),
                IconButton(
                  onPressed: _saving ? null : () => _pickPhoto(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library, color: AppTheme.gold, size: 30),
                ),
                const SizedBox(width: 16),
                IconButton(
                  onPressed: _saving ? null : _toggleRecording,
                  icon: Icon(
                      _isRecording ? Icons.stop_circle : Icons.mic,
                      color: _isRecording ? Colors.red : AppTheme.gold,
                      size: 30
                  ),
                ),
              ],
            ),
            if (_photo != null)
              Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.file(_photo!, height: 150, width: double.infinity, fit: BoxFit.cover))
              ),
            if (_audioPath != null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text('Voice note recorded ✓', style: GoogleFonts.inter(color: Colors.green, fontWeight: FontWeight.bold)),
              ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.navy,
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(_saving ? 'Sealing...' : 'Lock in Memory', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}