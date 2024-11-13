import 'package:flutter/material.dart';

import '../../core/widgets/scroll_page.dart';
import '../../data/campus.dart';
import 'profile.dart';
import 'signup_validation.dart';

/// Delivery-partner sign-up. A demo: nothing is sent and no account is made.
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  static const demoNote =
      'Sign-up is a demo. Nothing you type is sent anywhere and no account '
      'is created. Your details (never your password) are kept in this '
      'browser only. Please don\'t use a real password.';

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _roll = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  /// After the first press of the button, fields re-check as you type.
  bool _submitted = false;
  bool _showPassword = false;
  String? _hostel;

  /// Editing saved details: same form, no password fields (the password
  /// is never stored, so there's nothing to change).
  bool _editing = false;

  @override
  void dispose() {
    for (final c in [_name, _email, _roll, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    setState(() => _submitted = true);
    if (!_formKey.currentState!.validate()) return;
    // The password is dropped right away and never saved.
    _password.clear();
    _confirm.clear();
    ProfileScope.of(context).save(
      SavedProfile(
        name: _name.text.trim(),
        email: _email.text.trim(),
        rollNumber: _roll.text.trim().toUpperCase(),
        hostel: _hostel!,
      ),
    );
    setState(() {
      _editing = false;
      _submitted = false;
    });
  }

  void _startEditing(SavedProfile saved) {
    _name.text = saved.name;
    _email.text = saved.email;
    _roll.text = saved.rollNumber;
    setState(() {
      _hostel = saved.hostel;
      _editing = true;
      _submitted = false;
    });
  }

  void _cancelEditing() => setState(() {
    _editing = false;
    _submitted = false;
  });

  /// Removes the saved details and shows an empty form.
  void _forget() {
    ProfileScope.of(context).forget();
    for (final c in [_name, _email, _roll, _password, _confirm]) {
      c.clear();
    }
    setState(() {
      _submitted = false;
      _hostel = null;
      _editing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final saved = ProfileScope.of(context).profile;

    return ScrollPage(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 48),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    _editing
                        ? 'Edit your details'
                        : 'Join as a delivery partner',
                    style: textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(SignupScreen.demoNote, style: textTheme.bodyMedium),
                const SizedBox(height: 24),
                if (saved != null && !_editing)
                  _Done(
                    profile: saved,
                    onEdit: () => _startEditing(saved),
                    onForget: _forget,
                  )
                else
                  _form(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _form() {
    const gap = SizedBox(height: 16);
    return Form(
      key: _formKey,
      autovalidateMode: _submitted
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              key: const ValueKey('signup-name'),
              controller: _name,
              validator: SignupRules.name,
              maxLength: SignupRules.nameMax,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.name],
              decoration: const InputDecoration(
                labelText: 'Full name',
                counterText: '',
              ),
            ),
            gap,
            TextFormField(
              key: const ValueKey('signup-email'),
              controller: _email,
              validator: SignupRules.email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              decoration: const InputDecoration(
                labelText: 'Email',
                helperText: 'Use your college email.',
              ),
            ),
            gap,
            TextFormField(
              key: const ValueKey('signup-roll'),
              controller: _roll,
              validator: SignupRules.rollNumber,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.characters,
              autofillHints: const [AutofillHints.username],
              decoration: const InputDecoration(
                labelText: 'Roll number',
                hintText: 'For example: 23BCE7123',
                helperText: 'Your roll number will be your user ID.',
              ),
            ),
            gap,
            DropdownButtonFormField<String>(
              key: const ValueKey('signup-hostel'),
              initialValue: _hostel,
              validator: SignupRules.hostel,
              onChanged: (h) => setState(() => _hostel = h),
              decoration: const InputDecoration(labelText: 'Hostel block'),
              items: [
                _groupHeader("Men's hostels"),
                for (final h in Hostels.men) _hostelItem(h, "men's hostel"),
                _groupHeader("Women's hostels"),
                for (final h in Hostels.women) _hostelItem(h, "women's hostel"),
              ],
            ),
            if (!_editing) ...[
              gap,
              TextFormField(
                key: const ValueKey('signup-password'),
                controller: _password,
                validator: SignupRules.password,
                obscureText: !_showPassword,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                decoration: InputDecoration(
                  labelText: 'Password',
                  helperText:
                      'At least ${SignupRules.passwordMin} characters. '
                      'A few words together work well.',
                  suffixIcon: IconButton(
                    tooltip: _showPassword ? 'Hide password' : 'Show password',
                    onPressed: () =>
                        setState(() => _showPassword = !_showPassword),
                    icon: Icon(
                      _showPassword ? Icons.visibility_off : Icons.visibility,
                    ),
                  ),
                ),
              ),
              gap,
              TextFormField(
                key: const ValueKey('signup-confirm'),
                controller: _confirm,
                validator: (v) =>
                    SignupRules.confirmPassword(v, _password.text),
                obscureText: !_showPassword,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                onFieldSubmitted: (_) => _submit(),
                decoration: const InputDecoration(
                  labelText: 'Confirm password',
                ),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              key: const ValueKey('signup-submit'),
              onPressed: _submit,
              child: Text(_editing ? 'Save changes' : 'Sign up (demo)'),
            ),
            if (_editing) ...[
              const SizedBox(height: 12),
              OutlinedButton(
                key: const ValueKey('signup-cancel-edit'),
                onPressed: _cancelEditing,
                child: const Text('Cancel'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Done extends StatelessWidget {
  const _Done({
    required this.profile,
    required this.onEdit,
    required this.onForget,
  });

  final SavedProfile profile;
  final VoidCallback onEdit;
  final VoidCallback onForget;

  static const savedNote =
      'No account was created and nothing was sent. Your name, email, roll '
      'number and hostel are saved in this browser only, so they are here '
      'next time. Your password was not kept.';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Column(
        key: const ValueKey('signup-done'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Thanks, ${profile.firstName}. Demo sign-up complete.',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(savedNote, style: textTheme.bodyLarge),
          const SizedBox(height: 16),
          Semantics(
            header: true,
            child: Text(
              'Your saved details',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 4),
          for (final (label, value) in [
            ('Name', profile.name),
            ('Email', profile.email),
            ('Roll number', profile.rollNumber),
            ('Hostel block', profile.hostel),
          ])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '$label: ',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(text: value),
                  ],
                ),
                style: textTheme.bodyLarge,
              ),
            ),
          const SizedBox(height: 24),
          FilledButton(
            key: const ValueKey('signup-edit'),
            onPressed: onEdit,
            child: const Text('Edit my details'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            key: const ValueKey('signup-forget'),
            onPressed: onForget,
            child: const Text('Remove my details from this browser'),
          ),
        ],
      ),
    );
  }
}

/// A label inside the hostel list that can't be picked. Hidden from screen
/// readers, which would announce it as a choice; each option carries its
/// group in its own label instead.
DropdownMenuItem<String> _groupHeader(String label) => DropdownMenuItem<String>(
  enabled: false,
  child: ExcludeSemantics(child: _GroupLabel(label)),
);

/// "LH 3" on screen; "LH 3, women's hostel" to screen readers.
DropdownMenuItem<String> _hostelItem(String hostel, String group) =>
    DropdownMenuItem<String>(
      value: hostel,
      child: Semantics(
        label: '$hostel, $group',
        excludeSemantics: true,
        child: Text(hostel),
      ),
    );

class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge
            ?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }
}
