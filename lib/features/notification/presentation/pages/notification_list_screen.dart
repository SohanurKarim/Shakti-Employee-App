import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../../data/models/notification_model.dart';
import 'notification_detail_screen.dart';

class NotificationListScreen extends StatelessWidget {
  const NotificationListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<NotificationModel>('notifications');

    return ValueListenableBuilder(
      valueListenable: box.listenable(),
      builder: (context, Box<NotificationModel> notifications, _) {
        final all = notifications.values.toList().reversed.toList();
        final unreadCount = all.where((n) => !n.isRead).length;

        return Scaffold(
          appBar: AppBar(
            title: Text('Notifications ($unreadCount unread)',style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),),
            actions: [
              if (all.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.delete_forever, color: Colors.red,),
                  onPressed: () async {
                    await box.clear();
                  },
                  tooltip: 'Clear all notifications',
                ),
            ],
            backgroundColor: Colors.blue.shade600,
            elevation: 2,
            iconTheme: const IconThemeData(
                color: Colors.white
            ),
          ),
          body: all.isEmpty
              ? const Center(
            child: Text(
              'No notifications yet.',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          )
              : ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: all.length,
            itemBuilder: (context, index) {
              final notif = all[index];
              final isUnread = !notif.isRead;
              final formattedTime = DateFormat('hh:mm a').format(notif.createdAt);

              return Dismissible(
                key: ValueKey(notif.key),
                direction: DismissDirection.endToStart,
                background: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  alignment: Alignment.centerRight,
                  decoration: BoxDecoration(
                    color: Colors.redAccent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (_) async {
                  await notif.delete();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Notification deleted')),
                  );
                },
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isUnread ? Colors.blue.shade50 : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.shade200,
                        blurRadius: 5,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    title: Text(
                      notif.title ?? '',
                      style: TextStyle(
                        fontWeight: isUnread ? FontWeight.bold : FontWeight.normal,
                        fontSize: 16,
                        color: isUnread ? Colors.blue.shade900 : Colors.black87,
                      ),
                    ),
                    subtitle: Text(
                      notif.body ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isUnread ? Colors.black87 : Colors.grey.shade700,
                      ),
                    ),
                    trailing: Text(
                      formattedTime,
                      style: TextStyle(
                        fontSize: 12,
                        color: isUnread ? Colors.blueGrey : Colors.grey,
                      ),
                    ),
                    onTap: () async {
                      notif.isRead = true;
                      await notif.save();

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => NotificationDetailScreen(notification: notif),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
