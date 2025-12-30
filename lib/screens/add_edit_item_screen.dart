import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddEditItemScreen extends StatefulWidget {
  final Map? item;
  const AddEditItemScreen({super.key, this.item});

  @override
  State<AddEditItemScreen> createState() => _AddEditItemScreenState();
}

class _AddEditItemScreenState extends State<AddEditItemScreen> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _imgController = TextEditingController();
  final _descController = TextEditingController();
  final _supabase = Supabase.instance.client;

  @override
  void initState() {
    if (widget.item != null) {
      _nameController.text = widget.item!['name'] ?? '';
      _priceController.text = widget.item!['price_per_day'].toString();
      _imgController.text = widget.item!['image_url'] ?? '';
      _descController.text = widget.item!['description'] ?? '';
    }
    super.initState();
  }

  Future<void> _save() async {
    final data = {
      'name': _nameController.text,
      'price_per_day': int.tryParse(_priceController.text) ?? 0,
      'image_url': _imgController.text,
      'description': _descController.text,
    };

    try {
      if (widget.item == null) {
        await _supabase.from('items').insert(data);
      } else {
        await _supabase.from('items').update(data).match({'id': widget.item!['id']});
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.item == null ? "Add Gear" : "Edit Gear")),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildField(_nameController, "Item Name"),
          const SizedBox(height: 16),
          _buildField(_priceController, "Price/Day", isNum: true),
          const SizedBox(height: 16),
          _buildField(_imgController, "Image URL"),
          const SizedBox(height: 16),
          _buildField(_descController, "Description", lines: 3),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 56),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: const Text("Save Changes"),
          ),
        ],
      ),
    );
  }

  Widget _buildField(TextEditingController ctrl, String hint, {bool isNum = false, int lines = 1}) {
    return TextField(
      controller: ctrl,
      keyboardType: isNum ? TextInputType.number : TextInputType.text,
      maxLines: lines,
      decoration: InputDecoration(
        labelText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}