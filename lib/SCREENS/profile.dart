import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({Key? key}) : super(key: key);

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  final _auth = FirebaseAuth.instance;
  late final User _user;

  // Your avatars
  final List<String> _avatarAssets = [
    'assets/ava1.jpg',
    'assets/ava2.jpg',
    'assets/ava3.jpg',
    'assets/ava4.jpg',
  ];
  late final String _selectedAvatar;

  @override
  void initState() {
    super.initState();
    _user = _auth.currentUser!;

    // Pick a random avatar (won't be used for anonymous)
    _selectedAvatar = _avatarAssets[Random().nextInt(_avatarAssets.length)];
  }

  @override
  Widget build(BuildContext context) {
    // If anonymous, show signup prompt
    if (_user.isAnonymous) {
      return SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.person_off, size: 80, color: Colors.grey[400]),
                const SizedBox(height: 24),
                const Text(
                  'You’re using the app as a guest.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Sign up to unlock your profile.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.black54),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/signup');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[600],
                  ),
                  child: const Text('Sign Up'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Otherwise show real profile
    final name = _user.displayName ?? 'Anonymous User';
    final email = _user.email ?? '';

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          CircleAvatar(
            radius: 50,
            backgroundImage: AssetImage(_selectedAvatar),
          ),
          const SizedBox(height: 16),
          Text(name,
              style: const TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(email, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 32),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Name'),
            subtitle: Text(name),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Email'),
            subtitle: Text(email),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                await _auth.signOut();
                Navigator.pushReplacementNamed(context, '/login');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[600],
              ),
              child: const Text('Sign Out'),
            ),
          ),
        ]),
      ),
    );
  }
}