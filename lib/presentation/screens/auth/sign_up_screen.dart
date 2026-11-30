import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/validators.dart';
import '../../providers/membership_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/show_message.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  String? _selectedMembershipId;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final session = context.read<SessionProvider>();
    final success = await session.signUp(
      name: _nameController.text,
      email: _emailController.text,
      membershipId: _selectedMembershipId!,
    );
    if (!mounted) return;

    if (success) {
      // Close this screen. The root underneath now shows the home screen.
      Navigator.of(context).pop();
    } else {
      showMessage(context, session.errorMessage ?? 'Sign up failed.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final memberships = context.watch<MembershipProvider>().memberships;
    final isBusy = context.select<SessionProvider, bool>((s) => s.isBusy);

    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  key: const Key('signUpNameField'),
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Full name',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  validator: Validators.name,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('signUpEmailField'),
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email address',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autocorrect: false,
                  validator: Validators.email,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  key: const Key('signUpMembershipField'),
                  initialValue: _selectedMembershipId,
                  decoration: const InputDecoration(
                    labelText: 'Membership',
                    prefixIcon: Icon(Icons.card_membership_outlined),
                  ),
                  items: [
                    for (final membership in memberships)
                      DropdownMenuItem(
                        value: membership.id,
                        child: Text(membership.name),
                      ),
                  ],
                  onChanged: (value) =>
                      setState(() => _selectedMembershipId = value),
                  validator: (value) =>
                      value == null ? 'Please choose a membership.' : null,
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  label: 'Create account',
                  onPressed: _submit,
                  isLoading: isBusy,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
