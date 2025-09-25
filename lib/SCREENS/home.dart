import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:tracks/SCREENS/book_appointment.dart';
import 'package:tracks/SCREENS/calmnow.dart';
import 'package:tracks/SCREENS/meditationscreen.dart';
import 'package:tracks/SCREENS/focusmode.dart';
import 'package:tracks/SCREENS/chat.dart';        // ← ChatScreen import

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  String? _userName;
  bool _isGuest = false;
  int _selectedMood = -1;
  int _currentIndex = 0;

  static const List<Map<String, String>> _moods = [
    {'emoji': '😊', 'label': 'Joy'},
    {'emoji': '😢', 'label': 'Sad'},
    {'emoji': '😠', 'label': 'Angry'},
    {'emoji': '😟', 'label': 'Worried'},
  ];

  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  Future<void> _loadUserName() async {
    final user = _auth.currentUser;
    if (user == null) {
      setState(() => _isGuest = true);
      return;
    }
    final doc = await _firestore.collection('users').doc(user.uid).get();
    if (doc.exists && doc.data()!.containsKey('name')) {
      setState(() => _userName = doc.data()!['name'] as String);
    }
  }

  @override
  Widget build(BuildContext context) {
    final green = Colors.green[600]!;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildHomeTab(context, green),
          const GoalsTab(),
          const MindoraChatPage(),    // ← show ChatScreen here
          const ProfileTab(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: green,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.flag_outlined),
            label: 'Goals',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            label: 'Chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildHomeTab(BuildContext context, Color green) {
    final greeting = _isGuest
        ? 'Hello! Let’s take care of your mind!'
        : (_userName != null
            ? 'Hello, $_userName!\nLet’s take care of your mind!'
            : 'Hello!\nLet’s take care of your mind!');

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              greeting,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CalmNowScreen()),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Calm Now'),
              ),
            ),

            const SizedBox(height: 32),
            Text('How are you feeling today?',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(_moods.length, (index) {
                final mood = _moods[index];
                final selected = index == _selectedMood;
                return GestureDetector(
                  onTap: () => setState(() => _selectedMood = index),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: selected ? green : Colors.grey[200],
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          mood['emoji']!,
                          style: const TextStyle(fontSize: 24),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(mood['label']!),
                    ],
                  ),
                );
              }),
            ),

            const SizedBox(height: 32),
            Text('Booking', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const BookAppointmentScreen()),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Book'),
              ),
            ),

            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Recommendation',
                    style: Theme.of(context).textTheme.titleMedium),
                TextButton(
                  onPressed: () {},
                  child: Text('See All', style: TextStyle(color: green)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _ActivityCard(
                    icon: Icons.self_improvement,
                    title: 'Meditation',
                    subtitle: '10–20 min',
                    color: green,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const MeditationScreen()),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _ActivityCard(
                    icon: Icons.accessibility_new,
                    title: 'Focus',
                    subtitle: '30 min',
                    color: green,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const FocusModeScreen()),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// GoalsTab: in-memory goals list

class GoalsTab extends StatefulWidget {
  const GoalsTab({Key? key}) : super(key: key);
  @override
  State<GoalsTab> createState() => _GoalsTabState();
}

class _GoalsTabState extends State<GoalsTab>
    with AutomaticKeepAliveClientMixin<GoalsTab> {
  @override
  bool get wantKeepAlive => true;

  final _formKey = GlobalKey<FormState>();
  final _descCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  DateTime? _targetDate;
  String _category = 'Mental Health';

  final List<String> _categories = [
    'Mental Health',
    'Physical Health',
    'Career',
    'Education',
    'Hobby',
    'Wellness',
  ];

  final List<_Goal> _goals = [];

  @override
  void dispose() {
    _descCtrl.dispose();
    _dateCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      _targetDate = picked;
      _dateCtrl.text = '${picked.month}/${picked.day}/${picked.year}';
      setState(() {});
    }
  }

  void _addGoal() {
    if (!_formKey.currentState!.validate() || _targetDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    _goals.insert(
      0,
      _Goal(
        description: _descCtrl.text.trim(),
        dueDate: _targetDate!,
        category: _category,
      ),
    );

    _descCtrl.clear();
    _dateCtrl.clear();
    _targetDate = null;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text('Set Your Goals',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Form(
          key: _formKey,
          child: Column(children: [
            TextFormField(
              controller: _descCtrl,
              decoration: const InputDecoration(
                labelText: 'Goal Description',
                hintText: 'e.g., Meditate 15 min daily',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _dateCtrl,
              readOnly: true,
              onTap: _pickDate,
              decoration: const InputDecoration(
                labelText: 'Target Date',
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.calendar_today),
              ),
              validator: (_) =>
                  _targetDate == null ? 'Select a date' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
              items: _categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _category = v);
              },
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _addGoal,
                style:
                    ElevatedButton.styleFrom(backgroundColor: Colors.green[600]),
                child: const Text('+ Add Goal'),
              ),
            ),  
          ]),
        ),  
        const SizedBox(height: 24),  
        const Text('Your Goals',  
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),  
        const SizedBox(height: 12),  
        Expanded(  
          child: _goals.isEmpty  
              ? const Center(child: Text('No goals added.'))  
              : ListView.separated(  
                  itemCount: _goals.length,  
                  separatorBuilder: (_, __) => const SizedBox(height: 8),  
                  itemBuilder: (context, i) {  
                    final g = _goals[i];  
                    final due = g.dueDate;  
                    final dueStr =  
                        '${due.month}/${due.day}/${due.year}';  
                    return ListTile(  
                      tileColor: Colors.grey[100],  
                      leading: const Icon(Icons.flag, color: Colors.green),  
                      isThreeLine: true,  
                      title: Text('Description: ${g.description}'),  
                      subtitle: Column(  
                        crossAxisAlignment: CrossAxisAlignment.start,  
                        children: [  
                          Text('Date: $dueStr'),  
                          Text('Category: ${g.category}'),  
                        ],  
                      ),  
                    );  
                  },  
                ),  
        ),  
      ]),  
    );  
  }  
}  
   
class _Goal {  
  final String description;  
  final DateTime dueDate;  
  final String category;  
   
  _Goal({  
    required this.description,  
    required this.dueDate,  
    required this.category,  
  });  
}  
   
// ─────────────────────────────────────────────────────────────────  
// ProfileTab  
   
class ProfileTab extends StatefulWidget {  
  const ProfileTab({Key? key}) : super(key: key);  
  @override  
  State<ProfileTab> createState() => _ProfileTabState();  
}  
   
class _ProfileTabState extends State<ProfileTab> {  
  final _auth = FirebaseAuth.instance;  
  late final User _user;  
   
  final List<String> _avatarAssets = [  
    'assets/avatars/avatar1.png',  
    'assets/avatars/avatar2.png',  
    'assets/avatars/avatar3.png',  
    'assets/avatars/avatar4.png',  
  ];  
   
  late final String _selectedAvatar;  
   
  @override  
  void initState() {  
    super.initState();  
    _user = _auth.currentUser!;  
    _selectedAvatar =  
        _avatarAssets[Random().nextInt(_avatarAssets.length)];  
  }  
   
  @override  
  Widget build(BuildContext context) {  
    final name = _user.displayName ?? 'Anonymous User';  
    final email = _user.email ?? '';  
   
    return SafeArea(  
      child: Padding(  
        padding: const EdgeInsets.all(24),  
        child: Column(children: [  
          CircleAvatar(  
              radius: 50, backgroundImage: AssetImage(_selectedAvatar)),  
          const SizedBox(height: 16),  
          Text(name,  
              style: const TextStyle(  
                  fontSize: 22, fontWeight: FontWeight.bold)),  
          const SizedBox(height: 4),  
          Text(email, style: const TextStyle(color: Colors.grey)),  
          const Spacer(),  
          SizedBox(  
            width: double.infinity,  
            child: ElevatedButton(  
              onPressed: () async {  
                await _auth.signOut();  
              },  
              style: ElevatedButton.styleFrom(  
                  backgroundColor: Colors.green[600]),  
              child: const Text('Sign Out'),  
            ),  
          ),  
        ]),  
      ),  
    );  
  }  
}  
   
// ─────────────────────────────────────────────────────────────────  
// Reusable activity card  
   
class _ActivityCard extends StatelessWidget {  
  final IconData icon;  
  final String title;  
  final String subtitle;  
  final Color color;  
  final VoidCallback onTap;  
   
  const _ActivityCard({  
    required this.icon,  
    required this.title,  
    required this.subtitle,  
    required this.color,  
    required this.onTap,  
  });  
   
  @override  
  Widget build(BuildContext context) {  
    return Material(  
      color: color.withOpacity(0.1),  
      borderRadius: BorderRadius.circular(12),  
      child: InkWell(  
        onTap: onTap,  
        borderRadius: BorderRadius.circular(12),  
        child: Padding(  
          padding: const EdgeInsets.symmetric(vertical: 24),  
          child: Column(  
            mainAxisAlignment: MainAxisAlignment.center,  
            children: [  
              Icon(icon, size: 36, color: color),  
              const SizedBox(height: 12),  
              Text(title,  
                  style: const TextStyle(fontWeight: FontWeight.w600)),  
              const SizedBox(height: 4),  
              Text(subtitle, style: TextStyle(color: Colors.grey[700])),  
            ],  
          ),  
        ),  
      ),  
    );  
  }  
}  