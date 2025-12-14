import 'package:flutter/material.dart';
import '../data/firestore_service.dart';
import '../data/auth_service.dart';
import '../domain/announcement_with_id.dart';
import 'add_announcement_dialog.dart';
import 'edit_announcement_dialog.dart';
import 'package:intl/intl.dart';

class AnnouncementsScreen extends StatefulWidget {
  const AnnouncementsScreen({super.key});

  @override
  AnnouncementsScreenState createState() => AnnouncementsScreenState();
}

class AnnouncementsScreenState extends State<AnnouncementsScreen> {
  final FirestoreService _fs = FirestoreService();
  bool isAdmin = false;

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
        title: const Text(
          'Upcoming Events',
          style: TextStyle(color: Colors.black),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          if (isAdmin)
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: ElevatedButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Add Announcement'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2B6EE6),
                ),
                onPressed: () => showDialog(
                  context: context,
                  builder: (_) => const AddAnnouncementDialog(),
                ),
              ),
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(18.0),
        child: StreamBuilder<List<Announcement>>(
          stream: _fs.streamAnnouncements(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final items = snapshot.data ?? [];

            if (items.isEmpty) {
              return const Center(child: Text("No events yet."));
            }

            return GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 18,
              mainAxisSpacing: 18,
              childAspectRatio: 3 / 2.3,
              children: items.map((a) {
                final dateStr = DateFormat.yMd().format(a.createdAt);

                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 2,
                  clipBehavior: Clip.hardEdge,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // FULL-WIDTH HEADER
                      Container(
                        width: double.infinity,
                        height: 75,
                        padding: const EdgeInsets.all(16),
                        decoration: const BoxDecoration(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(16),
                          ),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFF6C63FF), Color(0xFFAA60FF)],
                          ),
                        ),
                        child: Text(
                          a.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      Expanded(
                        child: Container(
                          color: Colors.white,
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.calendar_today_outlined,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    dateStr,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                a.content,
                                style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 13,
                                ),
                              ),

                              const Spacer(),

                              // 🔥 REGISTER BUTTON FOR STUDENTS ONLY
                              if (!isAdmin)
                                SizedBox(
                                  width: double.infinity,
                                  child: OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(
                                        color: Color(0xFF2B6EE6),
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    onPressed: () {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            "Registered Successfully!",
                                          ),
                                        ),
                                      );
                                    },
                                    child: const Text(
                                      "Register Now",
                                      style: TextStyle(
                                        color: Color(0xFF2B6EE6),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),

                              // 🔥 ADMIN EDIT/DELETE BUTTONS
                              if (isAdmin)
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    TextButton(
                                      onPressed: () => showDialog(
                                        context: context,
                                        builder: (_) => EditAnnouncementDialog(
                                          announcement: a,
                                        ),
                                      ),
                                      child: const Text('Edit'),
                                    ),
                                    const SizedBox(width: 6),
                                    TextButton(
                                      onPressed: () async {
                                        await _fs.deleteAnnouncement(a.id);
                                      },
                                      child: const Text(
                                        'Delete',
                                        style: TextStyle(color: Colors.red),
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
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
