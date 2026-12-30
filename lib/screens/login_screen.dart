import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/auth_controller.dart';
import '../core/pixel_theme.dart';
import '../widgets/pixel_button.dart';
import '../widgets/pixel_input.dart';
import '../widgets/pixel_window.dart';

/// Login / sign-up ("NEW GAME") / guest.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _register = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final auth = context.read<AuthController>();
    if (_register) {
      await auth.register(_name.text, _email.text, _pass.text);
    } else {
      await auth.signIn(_email.text, _pass.text);
    }
  }

  Future<void> _forgot() async {
    final auth = context.read<AuthController>();
    if (!_email.text.contains('@')) {
      _form.currentState!.validate();
      return;
    }
    await auth.resetPassword(_email.text);
  }

  void _setMode(bool register) {
    context.read<AuthController>().clearMessages();
    setState(() => _register = register);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.px;
    final auth = context.watch<AuthController>();

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 22, 28, 22),
          child: PixelWindow(
            title: _register ? 'NEW_GAME.EXE' : 'LOGIN.EXE',
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: PixelButton(
                          label: 'LOGIN',
                          expand: true,
                          fill: !_register ? c.mint : null,
                          onPressed: () => _setMode(false),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: PixelButton(
                          label: 'NEW GAME',
                          expand: true,
                          fill: _register ? c.mint : null,
                          onPressed: () => _setMode(true),
                        ),
                      ),
                    ],
                  ),
                  if (_register) ...[
                    const FieldLabel('Player name', required: true),
                    PixelTextField(
                      controller: _name,
                      hint: 'e.g. Player_XOXO',
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Pick a name' : null,
                    ),
                  ],
                  const FieldLabel('Email', required: true),
                  PixelTextField(
                    controller: _email,
                    hint: 'you@example.com',
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) =>
                        (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
                  ),
                  const FieldLabel('Password', required: true),
                  PixelTextField(
                    controller: _pass,
                    hint: '6+ characters',
                    obscure: true,
                    validator: (v) =>
                        (v == null || v.length < 6) ? 'At least 6 characters' : null,
                  ),
                  if (auth.error != null) ...[
                    const SizedBox(height: 12),
                    Text(auth.error!, style: PixelText.vt(c.pink, size: 21)),
                  ],
                  if (auth.info != null) ...[
                    const SizedBox(height: 12),
                    Text(auth.info!, style: PixelText.vt(c.blue, size: 21)),
                  ],
                  const SizedBox(height: 20),
                  PixelButton(
                    label: auth.busy ? 'LOADING...' : (_register ? 'CREATE SAVE' : 'ENTER'),
                    expand: true,
                    fill: c.pink,
                    pixelFont: true,
                    fontSize: 9,
                    vertical: 14,
                    onPressed: auth.busy ? null : _submit,
                  ),
                  if (!_register)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: auth.busy ? null : _forgot,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Center(
                            child: Text('Forgot password?',
                                style: PixelText.vt(c.blue, size: 20)
                                    .copyWith(decoration: TextDecoration.underline)),
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  PixelButton(
                    label: 'PLAY AS GUEST',
                    expand: true,
                    onPressed: auth.busy ? null : () => auth.guest(),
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
