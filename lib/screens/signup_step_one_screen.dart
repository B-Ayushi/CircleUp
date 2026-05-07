import 'package:circleup/screens/home_screen.dart';
import 'package:circleup/state/signup_controller.dart';
import 'package:circleup/widgets/primary_cta_button.dart';
import 'package:circleup/widgets/section_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SignupStepOneScreen extends StatefulWidget {
  const SignupStepOneScreen({super.key});

  static const routeName = '/signup-step-1';

  @override
  State<SignupStepOneScreen> createState() => _SignupStepOneScreenState();
}

class _SignupStepOneScreenState extends State<SignupStepOneScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _ageController = TextEditingController(text: '21');
  String _gender = 'Woman';

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  void _continue() {
    if (!_formKey.currentState!.validate()) return;
    context.read<SignupController>().saveStepOne(
          nextName: _nameController.text.trim(),
          nextEmail: _emailController.text.trim(),
          nextPassword: _passwordController.text,
          nextAge: int.parse(_ageController.text),
          nextGender: _gender,
        );
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign up · Step 1 of 2')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SectionCard(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Tell us about yourself',
                      style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 18),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Full name'),
                    validator: (value) =>
                        value != null && value.trim().isNotEmpty
                            ? null
                            : 'Enter your name',
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email'),
                    validator: (value) => value != null && value.contains('@')
                        ? null
                        : 'Enter a valid email',
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Password'),
                    validator: (value) => value != null && value.length >= 6
                        ? null
                        : 'Minimum 6 characters',
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _ageController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Age'),
                    validator: (value) {
                      final age = int.tryParse(value ?? '');
                      return age != null && age >= 18
                          ? null
                          : 'Age must be 18+';
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _gender,
                    items: const [
                      'Woman',
                      'Man',
                      'Non-binary',
                      'Prefer not to say'
                    ]
                        .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                        .toList(),
                    onChanged: (value) =>
                        setState(() => _gender = value ?? 'Woman'),
                    decoration: const InputDecoration(labelText: 'Gender'),
                  ),
                  const Spacer(),
                  PrimaryCtaButton(label: 'Continue', onPressed: _continue),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
