import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../models/user_model.dart';
import '../state/user_state.dart';
import '../theme.dart';

class SearchUserScreen extends StatefulWidget {
  const SearchUserScreen({super.key});

  @override
  State<SearchUserScreen> createState() => _SearchUserScreenState();
}

class _SearchUserScreenState extends State<SearchUserScreen> {
  final _searchController = TextEditingController();
  List<UserModel> _results = [];
  bool _searching = false;
  bool _hasSearched = false;

  Future<void> _performSearch(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _results = [];
        _hasSearched = false;
      });
      return;
    }

    setState(() => _searching = true);

    try {
      final userState = context.read<UserState>();
      final results = await userState.searchUsers(query.trim());

      if (mounted) {
        setState(() {
          _results = results;
          _hasSearched = true;
          _searching = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _searching = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return Scaffold(
      appBar: AppBar(
        title: Text('Find a Friend', style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: TextField(
              controller: _searchController,
              onChanged: _performSearch,
              style: GoogleFonts.inter(color: onSurface),
              decoration: InputDecoration(
                hintText: 'Search by Display Name...',
                prefixIcon: const Icon(Icons.search, color: AppTheme.gold),
                filled: true,
                fillColor: Theme.of(context).cardColor,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ),

          if (_searching)
            const Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(color: AppTheme.gold),
            ),

          if (!_searching && _hasSearched && _results.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'No users found with that name.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.red.shade400),
              ),
            ),

          Expanded(
            child: ListView.builder(
              itemCount: _results.length,
              itemBuilder: (context, index) {
                final user = _results[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.navy,
                    backgroundImage: user.avatarUrl != null ? NetworkImage(user.avatarUrl!) : null,
                    child: user.avatarUrl == null ? const Icon(Icons.person, color: AppTheme.gold) : null,
                  ),
                  title: Text(user.name, style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: onSurface)),
                  trailing: const Icon(Icons.chevron_right, color: AppTheme.gold),
                  onTap: () => Navigator.pop(context, user),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}