import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/incident.dart';
import '../services/incidents_service.dart';

class ReportWriteScreen extends StatefulWidget {
  const ReportWriteScreen({super.key});

  @override
  State<ReportWriteScreen> createState() => _ReportWriteScreenState();
}

class _ReportWriteScreenState extends State<ReportWriteScreen> {
  final _controller = TextEditingController();
  IncidentCategory _category = IncidentCategory.hazard;
  XFile? _picked;
  bool _submitting = false;
  final _latController = TextEditingController();
  final _lonController = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    _latController.dispose();
    _lonController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? file = await picker.pickImage(source: ImageSource.camera);
    if (file != null) setState(() => _picked = file);
  }

  Future<void> _submit() async {
    final String text = _controller.text.trim();
    if (text.isEmpty || text.length > 140) return;
    final double? lat = double.tryParse(_latController.text.trim());
    final double? lon = double.tryParse(_lonController.text.trim());
    setState(() => _submitting = true);
    try {
      await context.read<IncidentsService>().createIncident(
            category: _category,
            text: text,
            coarseLat: lat,
            coarseLon: lon,
            media: _picked,
          );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('रिपोर्ट असफल: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('रिपोर्ट')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            DropdownButtonFormField<IncidentCategory>(
              value: _category,
              decoration: const InputDecoration(
                labelText: 'कोटी',
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _category = v ?? IncidentCategory.hazard),
              items: const [
                DropdownMenuItem(value: IncidentCategory.injury, child: Text('घाइते')),
                DropdownMenuItem(value: IncidentCategory.hazard, child: Text('जोखिम')),
                DropdownMenuItem(value: IncidentCategory.blocked, child: Text('अवरोध')),
                DropdownMenuItem(value: IncidentCategory.safe, child: Text('सुरक्षित')),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              maxLength: 140,
              decoration: const InputDecoration(
                labelText: 'छोटो नोट',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _latController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'अक्षांश (वैकल्पिक)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _lonController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'देशान्तर (वैकल्पिक)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('तस्बिर'),
                ),
                const SizedBox(width: 12),
                if (_picked != null) Text('छानिएको'),
              ],
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submitting ? null : _submit,
                child: _submitting ? const CircularProgressIndicator() : const Text('पठाउनुहोस्'),
              ),
            )
          ],
        ),
      ),
    );
  }
}


