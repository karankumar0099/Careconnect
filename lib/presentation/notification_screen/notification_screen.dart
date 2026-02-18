import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class NotificationScreen extends StatelessWidget {
  final List<Map<String, String>> notifications = const [
    {
      'title': 'New Help Request',
      'body': 'Sarah Johnson needs prescription pickup from CVS.'
    },
    {
      'title': 'Message Received',
      'body': 'Robert Chen sent you a message about your offer.'
    },
  ];

  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bool hasNotifications = notifications.isNotEmpty;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: AppTheme.lightTheme.appBarTheme.backgroundColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pushReplacementNamed(context, '/dashboard-screen'),
        ),
      ),
      body: hasNotifications
          ? ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: notifications.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final notification = notifications[index];
                return Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.notifications, color: Colors.blue),
                    title: Text(notification['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(notification['body'] ?? ''),
                  ),
                );
              },
            )
          : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.notifications_off, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('No new notifications', style: TextStyle(fontSize: 18)),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.pushReplacementNamed(context, '/dashboard-screen'),
                    icon: const Icon(Icons.home),
                    label: const Text('Go to Home'),
                  ),
                ],
              ),
            ),
    );
  }
}
