import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AddModuleContentPage extends StatefulWidget {
  const AddModuleContentPage({super.key});

  @override
  State<AddModuleContentPage> createState() => _AddModuleContentPageState();
}

class _AddModuleContentPageState extends State<AddModuleContentPage> {
  String? selectedModule;

  final _title = TextEditingController();
  final _videoUrl = TextEditingController();
  final _order = TextEditingController();

  bool _saving = false;

  Future<void> _saveContent() async {
    if (selectedModule == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Select a Module first")));
      return;
    }

    if (_title.text.trim().isEmpty ||
        _videoUrl.text.trim().isEmpty ||
        _order.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Enter All Fields")));
      return;
    }

    setState(() => _saving = true);

    try {
      await FirebaseFirestore.instance.collection("moduleContent").add({
        "moduleId": selectedModule,
        "title": _title.text.trim(),
        "videoUrl": _videoUrl.text.trim(),
        "type": "video",
        "order": int.tryParse(_order.text.trim()) ?? 1,
        "createdAt": FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Content Added")));

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          AppBar(title: Text("Add Module Content"), backgroundColor: Colors.indigo),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            // MODULE DROPDOWN
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("modules")
                  .orderBy("order")
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return Center(child: CircularProgressIndicator());
                }

                final modules = snapshot.data!.docs;

                return DropdownButtonFormField(
                  initialValue: selectedModule,
                  decoration: InputDecoration(
                    labelText: "Select Module",
                    border: OutlineInputBorder(),
                  ),
                  items: modules
                      .map(
                        (m) => DropdownMenuItem(
                          value: m.id,
                          child: Text(m["title"]),
                        ),
                      )
                      .toList(),
                  onChanged: (val) => setState(() => selectedModule = val),
                );
              },
            ),
            SizedBox(height: 16),

            _input("Video Title", _title),
            _input("Video URL (YouTube)", _videoUrl),
            _input("Order Number", _order, number: true),

            SizedBox(height: 20),

            ElevatedButton(
              onPressed: _saving ? null : _saveContent,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                padding: EdgeInsets.symmetric(vertical: 14),
              ),
              child: _saving
                  ? CircularProgressIndicator(color: Colors.white)
                  : Text("Save Content", style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _input(String label, TextEditingController controller,
      {bool number = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: number ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
      ),
    );
  }
}
