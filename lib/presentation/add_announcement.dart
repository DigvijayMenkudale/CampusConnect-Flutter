import 'package:flutter/material.dart';
import '../data/firestore_service.dart';
import '../data/auth_service.dart';
import '../utils/validators.dart';

class AddAnnouncement extends StatefulWidget {
  const AddAnnouncement({super.key});

  @override
  State<AddAnnouncement> createState() => _AddAnnouncementState();
}

class _AddAnnouncementState extends State<AddAnnouncement> {
  final _formKey = GlobalKey<FormState>();
  final FirestoreService _fs = FirestoreService();
  final AuthService _auth = AuthService();

  String title = '';
  String content = '';
  bool loading = false;
  String? error;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => loading = true);

    try {
      final user = _auth.currentUser;
      final postedBy = user?.email ?? 'Admin';

      await _fs.addAnnouncement(
        title: title.trim(),
        content: content.trim(),
        postedBy: postedBy,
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
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: Colors.grey.shade400),
    );

    return Scaffold(
      appBar: AppBar(title: const Text("Add Announcement")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                decoration: InputDecoration(hintText: "Title", border: border),
                validator: Validators.validateNotEmpty,
                onChanged: (v) => title = v,
              ),
              const SizedBox(height: 14),
              TextFormField(
                decoration: InputDecoration(
                  hintText: "Content",
                  border: border,
                ),
                maxLines: 5,
                validator: Validators.validateNotEmpty,
                onChanged: (v) => content = v,
              ),
              const SizedBox(height: 14),
              if (error != null)
                Text(error!, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: loading ? null : _submit,
                child: loading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text("Post Announcement"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
