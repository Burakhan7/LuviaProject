import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../services/auth_service.dart';
import '../theme.dart';
import '../utils/auth_errors.dart';
import '../utils/luvia_icons.dart';
import '../widgets/common.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _auth = AuthService();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  // Misafir buraya hesap açmaya gelir, kayıtla başla
  late bool _isLogin = !_auth.isGuest;
  bool _loading = false;
  bool _showPassword = false;

  AppLocalizations get _t => AppLocalizations.of(context)!;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;
    if (email.isEmpty || pass.isEmpty) {
      showMessage(context, _t.emailPasswordRequired);
      return;
    }

    setState(() => _loading = true);
    final error = _isLogin
        ? await _auth.signIn(email, pass)
        : await _auth.signUp(email, pass); // misafir hesabını yükseltir
    if (!mounted) return;
    setState(() => _loading = false);

    if (error != null) {
      showMessage(context, _t.authError(error));
    } else {
      Navigator.of(context).pop();
    }
  }

  Future<void> _forgotPassword() async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty) {
      showMessage(context, _t.enterEmailFirst);
      return;
    }
    setState(() => _loading = true);
    final error = await _auth.resetPassword(email);
    if (!mounted) return;
    setState(() => _loading = false);
    showMessage(context, error == null ? _t.resetSent : _t.authError(error));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(LuviaIcons.close),
          tooltip: _t.close,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: SafeArea(
        child: AutofillGroup(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Image.asset(
                  'assets/logo_mark.png',
                  height: 64,
                  semanticLabel: 'Luvia',
                ),
              ),
              const SizedBox(height: 24),
              Text(
                _isLogin ? _t.welcomeBack : _t.createAccount,
                style: context.lv.title,
              ),
              if (!_isLogin && _auth.isGuest) ...[
                const SizedBox(height: 6),
                Text(
                  _t.secureAccountDesc,
                  style: context.lv.secondary.copyWith(fontSize: 15),
                ),
              ],
              const SizedBox(height: 28),
              TextField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                autocorrect: false,
                decoration: InputDecoration(labelText: _t.email),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _passCtrl,
                obscureText: !_showPassword,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _loading ? null : _submit(),
                autofillHints: [
                  _isLogin ? AutofillHints.password : AutofillHints.newPassword,
                ],
                decoration: InputDecoration(
                  labelText: _t.password,
                  suffixIcon: IconButton(
                    onPressed: () =>
                        setState(() => _showPassword = !_showPassword),
                    tooltip: _showPassword ? _t.hidePassword : _t.showPassword,
                    icon: Icon(
                      _showPassword ? LuviaIcons.eyeOff : LuviaIcons.eye,
                    ),
                  ),
                ),
              ),
              if (_isLogin)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _loading ? null : _forgotPassword,
                    child: Text(_t.forgotPassword),
                  ),
                )
              else
                const SizedBox(height: 20),
              BusyButton(
                label: _isLogin ? _t.login : _t.register,
                busy: _loading,
                onPressed: _submit,
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _loading
                    ? null
                    : () => setState(() => _isLogin = !_isLogin),
                child: Text(
                  _isLogin ? _t.noAccountRegister : _t.haveAccountLogin,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
