// Builds the sign library screen and connects its UI actions.

import 'package:flutter/material.dart';

import 'sign_library_colors.dart';
import '../../models/sign.dart';
import '../../services/paksign_api.dart';
import '../../widgets/brand_header.dart';

class SignLibraryScreen extends StatefulWidget {
  const SignLibraryScreen({
    super.key,
    required this.query,
    this.practice = false,
    required this.onSearchChanged,
    required this.onOpenSign,
  });

  final String query;
  final bool practice;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<Sign> onOpenSign;

  @override
  State<SignLibraryScreen> createState() => _SignLibraryScreenState();
}

class _SignLibraryScreenState extends State<SignLibraryScreen> {
  late Future<List<Sign>> vocabulary = pakSignApi.vocabulary();

  @override
  Widget build(BuildContext context) {
    final search = widget.query.trim().toLowerCase();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const BrandHeader(),
        const SizedBox(height: 26),
        Text(widget.practice ? 'Choose a sign to practice' : 'Sign Library',
          style: const TextStyle(fontSize: 31, fontWeight: FontWeight.w800)),
        const Text('Browse and learn common signs in PSL.'),
        const SizedBox(height: 20),
        TextFormField(
          key: const ValueKey('library-search'),
          initialValue: widget.query,
          onChanged: widget.onSearchChanged,
          decoration: const InputDecoration(
            labelText: 'Search signs',
            prefixIcon: Icon(Icons.search),
            filled: true,
            fillColor: SignLibraryColors.searchFill,
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 18),
        FutureBuilder<List<Sign>>(
          future: vocabulary,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return TextButton(
                onPressed: () => setState(() => vocabulary = pakSignApi.vocabulary()),
                child: const Text('Could not reach Supabase. Retry'),
              );
            }
            final signs = snapshot.data;
            if (signs == null) return const Center(child: CircularProgressIndicator());
            return _results(signs.where((sign) =>
              sign.english.toLowerCase().contains(search) || sign.urdu.contains(search)));
          },
        ),
      ],
    );
  }

  Widget _results(Iterable<Sign> results) {
    if (results.isEmpty) return const Text('No matching signs');
    return Column(
      children: [
        for (final sign in results)
          Card(
            color: SignLibraryColors.rowFill,
            child: ListTile(
              leading: Icon(sign.icon, color: SignLibraryColors.rowIcon),
              title: Text(sign.english),
              subtitle: Text(sign.urdu),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => widget.onOpenSign(sign),
            ),
          ),
      ],
    );
  }
}
