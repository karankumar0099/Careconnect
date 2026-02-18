import 'package:flutter/material.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  void _saveProfile() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile saved!'), backgroundColor: Colors.teal),
    );
    Navigator.pop(context, {
      'name': _nameController.text,
      'email': _emailController.text,
      'city': _selectedCity,
      'skills': _selectedSkills.toList(),
      'volunteerMode': _volunteerMode,
    });
  }
  final TextEditingController _nameController = TextEditingController(text: 'John Doe');
  final TextEditingController _emailController = TextEditingController(text: 'john.doe@example.com');
  String _selectedCity = 'Dharamshala';
  final List<String> _cities = ['Dharamshala', 'New York', 'London', 'Berlin'];
  final List<String> _skills = ['Teaching', 'Repair', 'Cooking', 'Nursing', 'Design', 'Driving'];
  final Set<String> _selectedSkills = {'Teaching', 'Cooking', 'Driving'};
  bool _volunteerMode = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 8),
            CircleAvatar(
              radius: 44,
              backgroundColor: Colors.grey[300],
              backgroundImage: AssetImage('assets/images/user.jpg'),
            ),
            const SizedBox(height: 18),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Full Name', style: TextStyle(fontWeight: FontWeight.w500)),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Email', style: TextStyle(fontWeight: FontWeight.w500)),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _emailController,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('City', style: TextStyle(fontWeight: FontWeight.w500)),
            ),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              value: _selectedCity,
              items: _cities.map((city) => DropdownMenuItem(value: city, child: Text(city))).toList(),
              onChanged: (val) => setState(() => _selectedCity = val ?? _selectedCity),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Skills', style: TextStyle(fontWeight: FontWeight.w500)),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _skills.map((skill) => FilterChip(
                label: Text(skill),
                selected: _selectedSkills.contains(skill),
                selectedColor: Colors.teal[100],
                checkmarkColor: Colors.teal,
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      _selectedSkills.add(skill);
                    } else {
                      _selectedSkills.remove(skill);
                    }
                  });
                },
              )).toList(),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _verifiedChip(),
                const SizedBox(width: 8),
                const Text('Volunteer Mode', style: TextStyle(fontWeight: FontWeight.w500)),
                const Spacer(),
                Switch(value: _volunteerMode, onChanged: (val) => setState(() => _volunteerMode = val)),
              ],
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saveProfile,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                minimumSize: const Size.fromHeight(48),
              ),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _verifiedChip() {
    return Chip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle, color: Colors.teal, size: 18),
          const SizedBox(width: 4),
          Text('VERIFIED', style: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold)),
        ],
      ),
      backgroundColor: Colors.teal.withOpacity(0.1),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
    );
  }
}
