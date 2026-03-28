import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/character_entity.dart';
import '../providers/character_provider.dart';

class EditCharacterScreen extends StatefulWidget {
  final CharacterEntity character;

  const EditCharacterScreen({super.key, required this.character});

  @override
  State<EditCharacterScreen> createState() => _EditCharacterScreenState();
}

class _EditCharacterScreenState extends State<EditCharacterScreen> {
  final formKey = GlobalKey<FormState>();

  late TextEditingController nameCtrl;
  late TextEditingController statusCtrl;
  late TextEditingController speciesCtrl;
  late TextEditingController typeCtrl;
  late TextEditingController genderCtrl;
  late TextEditingController originCtrl;
  late TextEditingController locationCtrl;

  @override
  void initState() {
    super.initState();
    nameCtrl = TextEditingController(text: widget.character.name);
    statusCtrl = TextEditingController(text: widget.character.status);
    speciesCtrl = TextEditingController(text: widget.character.species);
    typeCtrl = TextEditingController(text: widget.character.type);
    genderCtrl = TextEditingController(text: widget.character.gender);
    originCtrl = TextEditingController(text: widget.character.originName);
    locationCtrl = TextEditingController(text: widget.character.locationName);
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    statusCtrl.dispose();
    speciesCtrl.dispose();
    typeCtrl.dispose();
    genderCtrl.dispose();
    originCtrl.dispose();
    locationCtrl.dispose();
    super.dispose();
  }

  void saveEdits() {
    if (formKey.currentState!.validate()) {
      final edits = {
        'name': nameCtrl.text,
        'status': statusCtrl.text,
        'species': speciesCtrl.text,
        'type': typeCtrl.text,
        'gender': genderCtrl.text,
        'originName': originCtrl.text,
        'locationName': locationCtrl.text,
      };

      context.read<CharacterProvider>().saveEdit(widget.character.id, edits);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Character'),
        actions: [
          IconButton(icon: const Icon(Icons.check), onPressed: saveEdits),
        ],
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            textField('Name', nameCtrl),
            textField('Status', statusCtrl),
            textField('Species', speciesCtrl),
            textField('Type', typeCtrl),
            textField('Gender', genderCtrl),
            textField('Origin Name', originCtrl),
            textField('Location Name', locationCtrl),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: saveEdits, child: const Text('Save')),
          ],
        ),
      ),
    );
  }

  Widget textField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter $label';
          }
          return null;
        },
      ),
    );
  }
}
