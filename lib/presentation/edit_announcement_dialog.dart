import 'package:flutter/material.dart';
import '../data/firestore_service.dart';
import '../domain/announcement_with_id.dart';
import '../utils/validators.dart';

class EditAnnouncementDialog extends StatefulWidget {
  final Announcement announcement;
  const EditAnnouncementDialog({super.key, required this.announcement});

  @override
  EditAnnouncementDialogState createState() => EditAnnouncementDialogState();
}

class EditAnnouncementDialogState extends State<EditAnnouncementDialog> {
  final _formKey = GlobalKey<FormState>();
  final FirestoreService _fs = FirestoreService();

  late String title;
  late String content;
  bool loading = false;
  String? error;

  @override
  void initState() {
    super.initState();
    title = widget.announcement.title;
    content = widget.announcement.content;
  }

  Future<void> _update() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => loading = true);
    try {
      await _fs.updateAnnouncement(
        id: widget.announcement.id,
        title: title.trim(),
        content: content.trim(),
      );
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: Colors.grey.shade300),
    );
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SizedBox(
          width: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Edit Announcement',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      initialValue: title,
                      onChanged: (v) => title = v,
                      validator: Validators.validateNotEmpty,
                      decoration: InputDecoration(
                        hintText: 'Title',
                        border: border,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      initialValue: content,
                      onChanged: (v) => content = v,
                      validator: Validators.validateNotEmpty,
                      maxLines: 6,
                      decoration: InputDecoration(
                        hintText: 'Content',
                        border: border,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (error != null)
                      Text(error!, style: const TextStyle(color: Colors.red)),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Cancel'),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: loading ? null : _update,
                          child: loading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Update'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
