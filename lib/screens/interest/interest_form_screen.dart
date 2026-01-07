// lib/screens/interest/interest_form_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // för FirebaseException
import 'package:artifix_app/models/interest.dart';
import 'package:artifix_app/services/interest_service.dart';
import 'package:artifix_app/services/user_role_service.dart';
import 'package:artifix_app/models/user_role.dart';

class InterestFormScreen extends StatefulWidget {
  const InterestFormScreen({super.key});

  @override
  State<InterestFormScreen> createState() => _InterestFormScreenState();
}

class _InterestFormScreenState extends State<InterestFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    // Lokal “roll” för ev. UI/telemetri (har inget med Firestore Rules att göra)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      UserRoleService.setRole(UserRole.guest);
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  String? _validateName(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return 'Ange namn';
    if (s.length < 2) return 'Namnet är för kort';
    return null;
  }

  String? _validateEmail(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return null; // valfritt
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s);
    return ok ? null : 'Ogiltig e-post';
  }

  String? _validatePhone(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return null; // valfritt
    final digits = s.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 7) return 'Ogiltigt nummer';
    return null;
  }

  String? _validateDesc(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return 'Beskriv vad du behöver hjälp med';
    if (s.length < 10) return 'Berätta lite mer (minst 10 tecken)';
    return null;
  }

  Future<void> _submit() async {
    final form = _formKey.currentState;
    if (form == null) return;
    if (!form.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() => _submitting = true);

    final email = _emailCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();

    final interest = Interest(
      id: '', // sätts av Firestore
      name: _nameCtrl.text.trim(),
      email: email.isEmpty ? null : email,   // nullable i modellen
      phone: phone.isEmpty ? null : phone,   // nullable i modellen
      description: _descCtrl.text.trim(),
      isHandled: false,
      createdAt: null, // sätts i service med FieldValue.serverTimestamp()
    );

    try {
      await InterestService.submitInterest(interest);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tack! Din intresseanmälan är skickad.')),
      );
      Navigator.of(context).maybePop();
    } on FirebaseException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Kunde inte skicka (${e.code}): ${e.message ?? e}')),
      );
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
      appBar: AppBar(title: const Text('Lämna intresse')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _submitting ? null : _submit,
        icon: _submitting
            ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(Icons.send),
        label: Text(_submitting ? 'Skickar…' : 'Skicka'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Namn *',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                textInputAction: TextInputAction.next,
                validator: _validateName,
                enabled: !_submitting,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emailCtrl,
                decoration: const InputDecoration(
                  labelText: 'E-post (valfritt)',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: _validateEmail,
                enabled: !_submitting,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneCtrl,
                decoration: const InputDecoration(
                  labelText: 'Telefon (valfritt)',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                validator: _validatePhone,
                enabled: !_submitting,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descCtrl,
                decoration: const InputDecoration(
                  labelText: 'Vad behöver du hjälp med? *',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.edit_outlined),
                ),
                minLines: 4,
                maxLines: 6,
                textInputAction: TextInputAction.done,
                validator: _validateDesc,
                enabled: !_submitting,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _submitting ? null : _submit,
                  icon: _submitting
                      ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.send),
                  label: Text(_submitting ? 'Skickar…' : 'Skicka'),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Fält markerade med * är obligatoriska.',
                style: TextStyle(fontSize: 12, color: Colors.black54),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
