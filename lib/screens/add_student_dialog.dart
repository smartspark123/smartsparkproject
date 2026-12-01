import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/auth_service.dart';

/// Teacher-facing dialog that creates a student account.
///
/// The teacher may supply an LRN, a Gmail address, or both — at least one is
/// required. The student can then log in with whichever identifier was set.
class AddStudentDialog extends StatefulWidget {
  const AddStudentDialog({super.key});

  @override
  State<AddStudentDialog> createState() => _AddStudentDialogState();
}

class _AddStudentDialogState extends State<AddStudentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _lrnController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();

  bool _isSaving = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _lrnController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateIdentifierPair(String? _) {
    final lrn = _lrnController.text.trim();
    final email = _emailController.text.trim();
    if (lrn.isEmpty && email.isEmpty) {
      return 'Provide an LRN or Gmail address (at least one).';
    }
    if (lrn.isNotEmpty && !RegExp(r'^\d{12}$').hasMatch(lrn)) {
      return 'LRN must be exactly 12 digits.';
    }
    if (email.isNotEmpty &&
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Enter a valid Gmail address.';
    }
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
      _error = null;
    });

    final lrn = _lrnController.text.trim();
    final email = _emailController.text.trim();

    final error = await _authService.createStudent(
      fullName: _nameController.text.trim(),
      lrn: lrn.isEmpty ? null : lrn,
      email: email.isEmpty ? null : email,
      password: _passwordController.text,
    );

    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _isSaving = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFF4A257E)),
    );
    final focusedBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFB5179E), width: 2),
    );

    return AlertDialog(
      backgroundColor: const Color(0xFF21113D),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFFB5179E), width: 2),
      ),
      title: const Text(
        'Add Student',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Student can log in with the LRN and/or Gmail you set.',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nameController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'FULL NAME',
                    hintText: "e.g. Juan Dela Cruz",
                    hintStyle: const TextStyle(color: Colors.white38),
                    labelStyle: const TextStyle(color: Colors.white70),
                    prefixIcon: const Icon(Icons.person_outline,
                        color: Color(0xFFD800A6)),
                    filled: true,
                    fillColor: const Color(0xFF2E1650),
                    enabledBorder: inputBorder,
                    focusedBorder: focusedBorder,
                  ),
                  validator: (value) => (value == null || value.trim().length < 2)
                      ? "Enter the student's full name"
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _lrnController,
                  style: const TextStyle(color: Colors.white),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(12),
                  ],
                  decoration: InputDecoration(
                    labelText: 'LRN (12 digits) — optional if Gmail is set',
                    hintText: 'e.g. 123456789012',
                    hintStyle: const TextStyle(color: Colors.white38),
                    labelStyle: const TextStyle(color: Colors.white70),
                    prefixIcon: const Icon(Icons.badge_outlined,
                        color: Color(0xFFD800A6)),
                    filled: true,
                    fillColor: const Color(0xFF2E1650),
                    enabledBorder: inputBorder,
                    focusedBorder: focusedBorder,
                  ),
                  validator: _validateIdentifierPair,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emailController,
                  style: const TextStyle(color: Colors.white),
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'GMAIL — optional if LRN is set',
                    hintText: 'e.g. juan@gmail.com',
                    hintStyle: const TextStyle(color: Colors.white38),
                    labelStyle: const TextStyle(color: Colors.white70),
                    prefixIcon: const Icon(Icons.email_outlined,
                        color: Color(0xFFD800A6)),
                    filled: true,
                    fillColor: const Color(0xFF2E1650),
                    enabledBorder: inputBorder,
                    focusedBorder: focusedBorder,
                  ),
                  validator: _validateIdentifierPair,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _passwordController,
                  style: const TextStyle(color: Colors.white),
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'PASSWORD',
                    labelStyle: const TextStyle(color: Colors.white70),
                    prefixIcon: const Icon(Icons.lock_outline,
                        color: Color(0xFFD800A6)),
                    filled: true,
                    fillColor: const Color(0xFF2E1650),
                    enabledBorder: inputBorder,
                    focusedBorder: focusedBorder,
                  ),
                  validator: (value) => (value == null || value.length < 6)
                      ? 'Minimum 6 characters'
                      : null,
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: const TextStyle(color: Colors.redAccent, fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(false),
          child: const Text('CANCEL',
              style: TextStyle(color: Colors.white70)),
        ),
        ElevatedButton(
          onPressed: _isSaving ? null : _save,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFB5179E),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: _isSaving
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('CREATE',
                  style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}
