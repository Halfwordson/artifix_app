import 'package:flutter/material.dart';
import 'package:artifix_app/models/expert_application.dart';
import 'package:artifix_app/services/expert_application_service.dart';

class ExpertApplyScreen extends StatefulWidget {
  const ExpertApplyScreen({super.key});

  @override
  State<ExpertApplyScreen> createState() => _ExpertApplyScreenState();
}

class _ExpertApplyScreenState extends State<ExpertApplyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _skills = TextEditingController();
  final _price = TextEditingController();
  final _message = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _skills.dispose();
    _price.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    try {
      final app = ExpertApplication(
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        skills: _skills.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
        pricePerMinute: int.tryParse(_price.text.trim()) ?? 0,
        message: _message.text.trim().isEmpty ? null : _message.text.trim(),
      );
      await ExpertApplicationService.submit(app);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tack! Vi kontaktar dig snart.')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Kunde inte skicka: $e')),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bli expert hos Artifix')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Namn'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Ange namn' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phone,
                decoration: const InputDecoration(labelText: 'Telefon'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Ange telefon' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _skills,
                decoration: const InputDecoration(labelText: 'Kompetenser (komma-separerat)'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Ange kompetenser' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _price,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Pris/minut (kr)'),
                validator: (v) => (int.tryParse(v ?? '') ?? 0) <= 0 ? 'Ange pris' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _message,
                decoration: const InputDecoration(labelText: 'Meddelande (valfritt)'),
                maxLines: 4,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _submitting ? null : _submit,
                child: Text(_submitting ? 'Skickar…' : 'Skicka ansökan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


