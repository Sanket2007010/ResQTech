import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ManageModulesPage extends StatefulWidget {
  const ManageModulesPage({super.key});

  @override
  State<ManageModulesPage> createState() => _ManageModulesPageState();
}

class _ManageModulesPageState extends State<ManageModulesPage> {
  final _modulesRef = FirebaseFirestore.instance.collection('modules');
  final _contentRef = FirebaseFirestore.instance.collection('moduleContent');

  // UI state
  bool _savingModule = false;
  bool _savingContent = false;

  // Controllers for module
  final TextEditingController _modTitle = TextEditingController();
  final TextEditingController _modIcon = TextEditingController();
  final TextEditingController _modDesc = TextEditingController();
  final TextEditingController _modOrder = TextEditingController();

  // Controllers for content
  final TextEditingController _contentTitle = TextEditingController();
  final TextEditingController _contentUrl = TextEditingController();
  final TextEditingController _contentOrder = TextEditingController();
  String? _selectedModuleForContent;

  @override
  void dispose() {
    _modTitle.dispose();
    _modIcon.dispose();
    _modDesc.dispose();
    _modOrder.dispose();
    _contentTitle.dispose();
    _contentUrl.dispose();
    _contentOrder.dispose();
    super.dispose();
  }

  // ----------------------- ADD MODULE -----------------------
  Future<void> _showAddModuleSheet() async {
    _modTitle.clear();
    _modIcon.clear();
    _modDesc.clear();
    _modOrder.clear();

    final formKey = GlobalKey<FormState>();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 16,
        ),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Add Module",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              SizedBox(height: 12),

              _input("Title", _modTitle, validator: true),
              SizedBox(height: 10),
              _input("Icon (emoji)", _modIcon),
              SizedBox(height: 10),
              _input("Description", _modDesc, maxLines: 3),
              SizedBox(height: 10),
              _input("Order (number)", _modOrder, number: true),

              SizedBox(height: 14),

              ElevatedButton(
                onPressed: _savingModule
                    ? null
                    : () async {
                        if (!formKey.currentState!.validate()) return;

                        setState(() => _savingModule = true);

                        try {
                          await _modulesRef
                              .doc(_modTitle.text.trim().toLowerCase())
                              .set({
                                "title": _modTitle.text.trim(),
                                "icon": _modIcon.text.trim(),
                                "description": _modDesc.text.trim(),
                                "order":
                                    int.tryParse(_modOrder.text.trim()) ?? 1,
                                "moduleId": _modTitle.text.trim().toLowerCase(),
                                "createdAt": FieldValue.serverTimestamp(),
                              });

                          Navigator.pop(context);
                        } catch (e) {
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(SnackBar(content: Text("Error: $e")));
                        }

                        setState(() => _savingModule = false);
                      },
                child: _savingModule
                    ? CircularProgressIndicator(color: Colors.white)
                    : Text("Save"),
              ),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ----------------------- ADD CONTENT -----------------------
  Future<void> _showAddContentSheet({String? moduleId}) async {
    _contentTitle.clear();
    _contentUrl.clear();
    _contentOrder.clear();
    _selectedModuleForContent = moduleId;

    final formKey = GlobalKey<FormState>();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 16,
        ),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Add Content",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              SizedBox(height: 12),

              // MODULE DROPDOWN
              StreamBuilder<QuerySnapshot>(
                stream: _modulesRef.snapshots(),
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return Center(child: Text("Waiting for Firebase..."));
                  }

                  if (snap.hasError) {
                    return Center(child: Text("ERR: ${snap.error}"));
                  }

                  if (!snap.hasData) {
                    return Center(child: Text("No Data Returned"));
                  }

                  if (snap.data!.docs.isEmpty) {
                    return Center(child: Text("Collection is EMPTY"));
                  }

                  final mods = snap.data!.docs;

                  return DropdownButtonFormField<String>(
                    initialValue: _selectedModuleForContent,
                    decoration: InputDecoration(
                      labelText: "Select Module",
                      border: OutlineInputBorder(),
                    ),
                    items: mods
                        .map(
                          (m) => DropdownMenuItem(
                            value: m.id,
                            child: Text(m["title"]),
                          ),
                        )
                        .toList(),
                    onChanged: (v) =>
                        setState(() => _selectedModuleForContent = v),
                    validator: (v) => v == null ? "Required" : null,
                  );
                },
              ),

              SizedBox(height: 10),
              _input("Video Title", _contentTitle, validator: true),
              SizedBox(height: 10),
              _input("Video URL", _contentUrl, validator: true),
              SizedBox(height: 10),
              _input("Order", _contentOrder, number: true),

              SizedBox(height: 12),

              ElevatedButton(
                onPressed: _savingContent
                    ? null
                    : () async {
                        if (!formKey.currentState!.validate()) return;

                        setState(() => _savingContent = true);

                        try {
                          await _contentRef.add({
                            "moduleId": _selectedModuleForContent,
                            "title": _contentTitle.text.trim(),
                            "videoUrl": _contentUrl.text.trim(),
                            "type": "video",
                            "order": int.tryParse(_contentOrder.text) ?? 1,
                            "createdAt": FieldValue.serverTimestamp(),
                          });

                          Navigator.pop(context);
                        } catch (e) {
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(SnackBar(content: Text("Error: $e")));
                        }

                        setState(() => _savingContent = false);
                      },
                child: _savingContent
                    ? CircularProgressIndicator(color: Colors.white)
                    : Text("Save Content"),
              ),

              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ----------------------- MODULE TILE -----------------------
  Widget _moduleTile(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return Card(
      margin: EdgeInsets.all(10),
      child: ExpansionTile(
        title: Text(data["title"]),
        subtitle: Text(data["description"]),
        leading: CircleAvatar(child: Text((data["icon"] ?? "📘"))),
        trailing: IconButton(
          icon: Icon(Icons.add_circle, color: Colors.indigo),
          onPressed: () => _showAddContentSheet(moduleId: doc.id),
        ),

        children: [
          StreamBuilder<QuerySnapshot>(
            stream: _contentRef
                .where("moduleId", isEqualTo: doc.id)
                .snapshots(),
            builder: (context, snap) {
              if (!snap.hasData) {
                return Center(
                  child: SizedBox(
                    height: 20,
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              final list = snap.data!.docs;

              if (list.isEmpty) {
                return Padding(
                  padding: EdgeInsets.all(12),
                  child: Text("No content added"),
                );
              }

              return Column(
                children: list.map((c) {
                  final d = c.data() as Map<String, dynamic>;
                  return ListTile(
                    title: Text(d["title"]),
                    subtitle: Text(
                      d["videoUrl"],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    leading: Icon(Icons.play_circle_fill, color: Colors.indigo),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  // ----------------------- WIDGET -----------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Manage Modules"),
        backgroundColor: Colors.indigo,
        actions: [
          IconButton(onPressed: _showAddModuleSheet, icon: Icon(Icons.add)),
        ],
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: _modulesRef.snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) return Center(child: CircularProgressIndicator());

          final modules = snap.data!.docs;

          if (modules.isEmpty) {
            return Center(child: Text("No modules added yet"));
          }

          return ListView(
            children: modules.map((m) => _moduleTile(m)).toList(),
          );
        },
      ),
    );
  }

  // ----------------------- INPUT FIELD -----------------------
  Widget _input(
    String label,
    TextEditingController c, {
    bool validator = false,
    bool number = false,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: c,
      maxLines: maxLines,
      keyboardType: number ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(),
      ),
      validator: validator
          ? (v) => v == null || v.trim().isEmpty ? "Required" : null
          : null,
    );
  }
}
