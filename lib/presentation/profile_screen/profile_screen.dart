import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import 'package:downloads_path_provider_28/downloads_path_provider_28.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:careconnect/presentation/profile_screen/edit_profile_screen.dart';
import 'package:path_provider/path_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Future<void> _downloadCertificate() async {
    // Check for web
    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Download not supported on web yet'),
            backgroundColor: Colors.orange),
      );
      return;
    }

    // Request storage permission
    final status = await Permission.storage.request();
    if (!status.isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Storage permission denied'),
            backgroundColor: Colors.red),
      );
      return;
    }
    try {
      // Load PDF from assets
      final ByteData bytes =
          await rootBundle.load('assets/certificate_template.pdf');
      final Uint8List pdfBytes = bytes.buffer.asUint8List();
      Directory? directory;
      String filePath = '';
      if (Platform.isAndroid) {
        directory = await DownloadsPathProvider.downloadsDirectory;
      } else {
        directory = await getDownloadsDirectory();
      }
      if (directory == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Could not get downloads directory'),
              backgroundColor: Colors.red),
        );
        return;
      }
      filePath = '${directory.path}/volunteer_certificate.pdf';
      await File(filePath).writeAsBytes(pdfBytes);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Certificate downloaded to: $filePath'),
            backgroundColor: Colors.teal),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Failed to download certificate: $e'),
            backgroundColor: Colors.red),
      );
    }
  }

  String name = 'John Doe';
  String city = 'New York';
  String email = 'john.doe@example.com';
  List<String> skills = ['Gardening', 'Tutoring', 'Cooking'];
  bool volunteerMode = true;

  void _editProfile() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EditProfileScreen()),
    );
    if (result != null && result is Map) {
      setState(() {
        name = result['name'] ?? name;
        email = result['email'] ?? email;
        city = result['city'] ?? city;
        skills = List<String>.from(result['skills'] ?? skills);
        volunteerMode = result['volunteerMode'] ?? volunteerMode;
      });
    }
  }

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
        actions: [
          TextButton(
            onPressed: _editProfile,
            child: const Text('Edit',
                style:
                    TextStyle(color: Colors.teal, fontWeight: FontWeight.bold)),
          ),
        ],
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
            const SizedBox(height: 12),
            Text(name,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5,
                  (i) => const Icon(Icons.star, color: Colors.amber, size: 20)),
            ),
            const SizedBox(height: 4),
            Text(city, style: const TextStyle(color: Colors.black54)),
            const SizedBox(height: 18),
            Align(
              alignment: Alignment.centerLeft,
              child: const Text('SKILLS',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: skills.map((s) => _chip(s, Colors.teal)).toList(),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _verifiedChip(),
                const SizedBox(width: 8),
                const Text('Volunteer Mode',
                    style: TextStyle(fontWeight: FontWeight.w500)),
                const Spacer(),
                Switch(value: volunteerMode, onChanged: (_) {}),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: const Text('48 People Helped',
                  style: TextStyle(fontWeight: FontWeight.w500)),
            ),
            const SizedBox(height: 18),
            Align(
              alignment: Alignment.centerLeft,
              child: const Text('PAST POSTS',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            ),
            const SizedBox(height: 8),
            _postTile('Help', 'I’m available to help with shopping.',
                '2 mi • 2d ago', Colors.red),
            _postTile('Skill', 'I can give English lessons.', '2.6 mi • 1w ago',
                Colors.purple),
            _postTile('Swap', 'Offering a spare bike to swap.', '5 mi • 3w ago',
                Colors.blue),
            const SizedBox(height: 18),
            Row(
              children: [
                const Icon(Icons.star, color: Colors.amber),
                const SizedBox(width: 6),
                const Text('328 Points',
                    style: TextStyle(fontWeight: FontWeight.w500)),
              ],
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: _downloadCertificate,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                minimumSize: const Size.fromHeight(48),
              ),
              child: const Text('Download Volunteer Certificate'),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _chip(String label, Color color) {
    return Chip(
      label: Text(label, style: TextStyle(color: Colors.white)),
      backgroundColor: color,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
    );
  }

  static Widget _verifiedChip() {
    return Chip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle, color: Colors.teal, size: 18),
          const SizedBox(width: 4),
          Text('VERIFIED',
              style:
                  TextStyle(color: Colors.teal, fontWeight: FontWeight.bold)),
        ],
      ),
      backgroundColor: Colors.teal.withOpacity(0.1),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
    );
  }

  static Widget _postTile(String type, String text, String info, Color color) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(type,
                style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 10),
          Expanded(
              child: Text(text,
                  style: const TextStyle(fontWeight: FontWeight.w500))),
          const SizedBox(width: 10),
          Text(info,
              style: const TextStyle(color: Colors.black45, fontSize: 12)),
        ],
      ),
    );
  }
}
