import 'package:flutter/material.dart';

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
  final _titleCtrl = TextEditingController();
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
    _titleCtrl.dispose();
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
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        dueDate: _targetDate!,
        category: _category,
      ),
    );

    _titleCtrl.clear();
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Set Your Goals',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Form(
            key: _formKey,
            child: Column(
              children: [
                // 1. Goal Title
                TextFormField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Goal Title',
                    hintText: 'e.g., Daily Meditation',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),

                // 2. Goal Description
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

                // 3. Target Date
                TextFormField(
                  controller: _dateCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Target Date',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  readOnly: true,
                  onTap: _pickDate,
                  validator: (_) =>
                      _targetDate == null ? 'Select a date' : null,
                ),
                const SizedBox(height: 12),

                // Add Goal Button
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _addGoal,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[600],
                    ),
                    child: const Text('+ Add Goal'),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          const Text(
            'Your Goals',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          Expanded(
            child: _goals.isEmpty
                ? const Center(child: Text('No goals added.'))
                : ListView.separated(
                    itemCount: _goals.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, i) {
                      final goal = _goals[i];
                      final due = goal.dueDate;
                      final dueStr =
                          '${due.month}/${due.day}/${due.year}';

                      return ListTile(
                        tileColor: Colors.grey[100],
                        leading:
                            const Icon(Icons.flag, color: Colors.green),
                        isThreeLine: true,
                        title: Text(
                          goal.title,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Description: ${goal.description}'),
                            Text('Date: $dueStr'),
                            Text('Category: ${goal.category}'),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _Goal {
  final String title;
  final String description;
  final DateTime dueDate;
  final String category;

  _Goal({
    required this.title,
    required this.description,
    required this.dueDate,
    required this.category,
  });
}