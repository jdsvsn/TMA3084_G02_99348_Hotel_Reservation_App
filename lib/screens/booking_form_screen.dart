import 'package:flutter/material.dart';

import '../validators.dart';
import '../widgets/gradient_header.dart';
import 'room_list_screen.dart';

class BookingFormScreen extends StatefulWidget {
  const BookingFormScreen({super.key});

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _guestsController = TextEditingController();
  final _nightsController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _guestsController.dispose();
    _nightsController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RoomListScreen(
          guestName: _nameController.text.trim(),
          guests: int.parse(_guestsController.text.trim()),
          nights: int.parse(_nightsController.text.trim()),
        ),
      ),
    );
  }

  Widget _field({
    required Key key,
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required FormFieldValidator<String> validator,
    TextInputType keyboardType = TextInputType.text,
    TextInputAction action = TextInputAction.next,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        key: key,
        controller: controller,
        decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
        keyboardType: keyboardType,
        textInputAction: action,
        validator: validator,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            const GradientHeader(
              title: 'Borneo Stays',
              subtitle: 'Find the perfect room for your trip',
            ),
            Transform.translate(
              offset: const Offset(0, -32),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Card(
                  elevation: 6,
                  shadowColor: Colors.black26,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Book your stay',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 16),
                          _field(
                            key: const Key('nameField'),
                            controller: _nameController,
                            label: 'Full Name',
                            icon: Icons.person_outline,
                            validator: Validators.fullName,
                          ),
                          _field(
                            key: const Key('emailField'),
                            controller: _emailController,
                            label: 'Email',
                            icon: Icons.alternate_email,
                            validator: Validators.email,
                            keyboardType: TextInputType.emailAddress,
                          ),
                          _field(
                            key: const Key('guestsField'),
                            controller: _guestsController,
                            label: 'Number of Guests (1-6)',
                            icon: Icons.groups_outlined,
                            validator: Validators.guests,
                            keyboardType: TextInputType.number,
                          ),
                          _field(
                            key: const Key('nightsField'),
                            controller: _nightsController,
                            label: 'Number of Nights (1-30)',
                            icon: Icons.bedtime_outlined,
                            validator: Validators.nights,
                            keyboardType: TextInputType.number,
                            action: TextInputAction.done,
                          ),
                          const SizedBox(height: 6),
                          FilledButton.icon(
                            key: const Key('searchButton'),
                            onPressed: _submit,
                            icon: const Icon(Icons.search),
                            label: const Text('Search Rooms'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
