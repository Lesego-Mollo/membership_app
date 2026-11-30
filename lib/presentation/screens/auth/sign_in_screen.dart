import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/validators.dart';
import '../../providers/session_provider.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/show_message.dart';
import 'sign_up_screen.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final session = context.read<SessionProvider>();
    final success = await session.signIn(_emailController.text);

    // On success there is nothing to do here: the app's root sees that a
    // user is signed in and shows the home screen by itself.
    if (!success && mounted) {
      showMessage(context, session.errorMessage ?? 'Sign in failed.');
    }
  }

  void _openSignUp() {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const SignUpScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final isBusy = context.select<SessionProvider, bool>((s) => s.isBusy);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Sign in')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Welcome back', style: textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  const Text(
                    'Sign in with the email address you registered with.',
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    key: const Key('signInEmailField'),
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email address',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    autocorrect: false,
                    validator: Validators.email,
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    label: 'Sign in',
                    onPressed: _submit,
                    isLoading: isBusy,
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: isBusy ? null : _openSignUp,
                    child: const Text("Don't have an account? Sign up"),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}