import 'package:circleup/models/user_profile.dart';
import 'package:circleup/screens/home_screen.dart';
import 'package:circleup/services/auth_service.dart';
import 'package:circleup/services/profile_service.dart';
import 'package:circleup/state/signup_controller.dart';
import 'package:circleup/theme.dart';
import 'package:circleup/widgets/app_ui.dart';
import 'package:circleup/widgets/custom_text_field.dart';
import 'package:circleup/widgets/primary_cta_button.dart';
import 'package:circleup/widgets/section_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  static const routeName = '/signup';

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _ageController = TextEditingController(text: '21');
  String _gender = 'Woman';
  bool _loading = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    // Save form data to SignupController
    final signup = context.read<SignupController>();
    signup.saveSignup(
      nextName: _usernameController.text.trim(),
      nextEmail: _emailController.text.trim(),
      nextPassword: _passwordController.text,
      nextAge: int.parse(_ageController.text),
      nextGender: _gender,
    );

    // Capture services before async gap
    final auth = context.read<AuthService>();
    final profileService = context.read<ProfileService>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    setState(() => _loading = true);
    try {
      // Create Firebase auth account
      final credential = await auth.signup(
        email: signup.email,
        password: signup.password,
      );
      final user = credential.user;
      if (user == null) throw Exception('User account was not created.');

      // Create user profile in Firestore
      final profile = UserProfile(
        id: user.uid,
        name: signup.name,
        age: signup.age,
        gender: signup.gender,
        email: signup.email,
        bio: 'Always up for meaningful plans and easy conversation.',
      );
      await profileService.createOrUpdateProfile(profile);
      signup.clear();

      if (!mounted) return;
      navigator.pushNamedAndRemoveUntil(HomeScreen.routeName, (_) => false);
    } catch (error) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Signup failed: $error')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: AppGradientBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionCard(
                  padding: const EdgeInsets.all(18),
                  color: const Color(0xFFFFFBFF),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const AccentPill(
                              label: 'Fresh circle',
                              icon: Icons.auto_awesome_rounded,
                              color: AppColors.coral,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Build your social profile',
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'A few details help us find people who match your energy.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      const SizedBox(
                        width: 108,
                        child: CircleUpIllustration(height: 118, compact: true),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                SectionCard(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Join CircleUp',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Create an account to find your perfect companion.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 18),
                        CustomTextField(
                          controller: _usernameController,
                          label: 'Username',
                          icon: Icons.person_outline,
                          validator: (value) =>
                              value != null && value.trim().isNotEmpty
                                  ? null
                                  : 'Enter a username',
                        ),
                        const SizedBox(height: 12),
                        CustomTextField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          label: 'Email',
                          icon: Icons.email_outlined,
                          validator: (value) =>
                              value != null && value.contains('@')
                                  ? null
                                  : 'Enter a valid email',
                        ),
                        const SizedBox(height: 12),
                        CustomTextField(
                          controller: _passwordController,
                          label: 'Password',
                          icon: Icons.lock_outline,
                          obscure: true,
                          validator: (value) =>
                              value != null && value.length >= 6
                                  ? null
                                  : 'Minimum 6 characters',
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Gender',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            'Woman',
                            'Man',
                            'Non-binary',
                            'Prefer not to say',
                          ].map((g) {
                            final selected = _gender == g;
                            return ChoiceChip(
                              label: Text(g),
                              selected: selected,
                              selectedColor: AppColors.violet,
                              showCheckmark: false,
                              labelStyle: TextStyle(
                                color: selected ? Colors.white : AppColors.ink,
                                fontWeight: FontWeight.w800,
                              ),
                              onSelected: (_) => setState(() => _gender = g),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 14),
                        CustomTextField(
                          controller: _ageController,
                          keyboardType: TextInputType.number,
                          label: 'Age',
                          icon: Icons.cake_outlined,
                          validator: (value) {
                            final age = int.tryParse(value ?? '');
                            return age != null && age >= 18
                                ? null
                                : 'Age must be 18+';
                          },
                        ),
                        const SizedBox(height: 18),
                        PrimaryCtaButton(
                          label: 'Create account',
                          onPressed: _submit,
                          isLoading: _loading,
                        ),
                        const SizedBox(height: 10),
                        Center(
                          child: TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Back to login'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
