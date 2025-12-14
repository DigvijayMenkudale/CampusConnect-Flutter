import 'package:flutter/material.dart';
import '../data/firestore_service.dart';
import '../data/auth_service.dart';
import '../domain/notice_model.dart';
import 'add_notice_dialog.dart';
import 'package:intl/intl.dart';

class NoticesScreen extends StatefulWidget {
  const NoticesScreen({super.key});

  @override
  NoticesScreenState createState() => NoticesScreenState();
}

class NoticesScreenState extends State<NoticesScreen> {
  final FirestoreService _fs = FirestoreService();
  bool isAdmin = false; // 🔥 ADMIN FLAG

  @override
  void initState() {
    super.initState();
    AuthService().isAdmin().then((v) {
      setState(() => isAdmin = v);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notices', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          if (isAdmin) // 🔥 ONLY ADMIN CAN ADD NOTICE
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: ElevatedButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Add Notice'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2B6EE6),
                ),
                onPressed: () => showDialog(
                  context: context,
                  builder: (_) => const AddNoticeDialog(),
                ),
              ),
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(18.0),
        child: StreamBuilder<List<NoticeModel>>(
          stream: _fs.streamNotices(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final items = snapshot.data ?? [];

            return ListView(
              children: items.map((n) {
                final dateStr = DateFormat.yMd().format(n.createdAt);

                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(14.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                n.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                dateStr,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(n.description),
                        const SizedBox(height: 10),
                        Text(
                          'Posted by ${n.postedBy}',
                          style: const TextStyle(color: Colors.blue),
                        ),

                        if (isAdmin) // 🔥 ADMIN CAN DELETE
                          Align(
                            alignment: Alignment.bottomRight,
                            child: TextButton(
                              onPressed: () async {
                                await _fs.deleteNotice(n.id);
                              },
                              child: const Text(
                                "Delete",
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ),
    );
  }
}
