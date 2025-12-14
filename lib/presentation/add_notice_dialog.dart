import 'package:flutter/material.dart';
import '../data/firestore_service.dart';
import '../data/auth_service.dart';
import '../utils/validators.dart';

class AddNoticeDialog extends StatefulWidget {
  const AddNoticeDialog({super.key});

  @override
  AddNoticeDialogState createState() => AddNoticeDialogState();
}

class AddNoticeDialogState extends State<AddNoticeDialog> {
  final _formKey = GlobalKey<FormState>();
  final FirestoreService _fs = FirestoreService();
  final AuthService _auth = AuthService();

  String title = '';
  String description = '';
  bool loading = false;
  String? error;

  Future<void> _post() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => loading = true);
    try {
      final user = _auth.currentUser;
      final postedBy = user?.email ?? 'Admin';
      await _fs.addNotice(
        title: title.trim(),
        description: description.trim(),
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
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: Colors.grey.shade300),
    );
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Post New Notice',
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
                      onChanged: (v) => title = v,
                      validator: Validators.validateNotEmpty,
                      decoration: InputDecoration(
                        hintText: 'Title',
                        border: border,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      onChanged: (v) => description = v,
                      validator: Validators.validateNotEmpty,
                      maxLines: 5,
                      decoration: InputDecoration(
                        hintText: 'Description',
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
                          onPressed: loading ? null : _post,
                          child: loading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Post'),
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
