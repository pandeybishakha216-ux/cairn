import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/validators.dart';
import '../../services/auth_service.dart';

// CAIRN colours
const _forest = Color(0xFF1F3D2B);
const _moss = Color(0xFF3E6B48);
const _sand = Color(0xFFF4EFE6);
const _stone = Color(0xFFE2DACB);
const _sunset = Color(0xFFD9692E);
const _ink = Color(0xFF26302A);

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, this.authService});

  final AuthService? authService;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  late final AuthService _auth = widget.authService ?? AuthService();

  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  String _experience = 'beginner';
  bool _obscurePassword = true;
  bool _loading = false;
  String? _error;

  static const _levels = [
    ('beginner', 'Beginner', Icons.directions_walk),
    ('intermediate', 'Intermediate', Icons.hiking),
    ('expert', 'Expert', Icons.landscape),
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await _auth.register(
        displayName: _nameCtrl.text,
        username: _usernameCtrl.text,
        email: _emailCtrl.text,
        password: _passwordCtrl.text,
        experienceLevel: _experience,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Welcome to CAIRN! We sent a verification link to ${_emailCtrl.text.trim()}.',
          ),
        ),
      );
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = authErrorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  InputDecoration _decoration(
    String label,
    IconData icon, {
    String? helper,
    Widget? suffix,
  }) {
    OutlineInputBorder border(Color color, [double width = 1.2]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color, width: width),
        );
    return InputDecoration(
      labelText: label,
      helperText: helper,
      prefixIcon: Icon(icon, color: _moss),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white,
      labelStyle: TextStyle(color: _ink.withValues(alpha: 0.6)),
      floatingLabelStyle: const TextStyle(color: _moss),
      enabledBorder: border(_stone),
      focusedBorder: border(_moss, 2),
      errorBorder: border(_sunset),
      focusedErrorBorder: border(_sunset, 2),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _sand,
        body: SingleChildScrollView(
          child: Column(
            children: [
              _Header(onBack: () => Navigator.of(context).maybePop()),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: AutofillGroup(
                        child: Form(
                          key: _formKey,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Create your account',
                                style: text.headlineSmall?.copyWith(
                                  color: _forest,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Explore trails, earn badges and reach new summits.',
                                style: text.bodyMedium?.copyWith(
                                  color: _ink.withValues(alpha: 0.7),
                                ),
                              ),
                              const SizedBox(height: 24),
                              TextFormField(
                                controller: _nameCtrl,
                                decoration: _decoration(
                                  'Full name',
                                  Icons.person_outline,
                                ),
                                textCapitalization: TextCapitalization.words,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [AutofillHints.name],
                                validator: Validators.name,
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _usernameCtrl,
                                decoration: _decoration(
                                  'Trail name (username)',
                                  Icons.alternate_email,
                                  helper: '3–20 letters, numbers or _',
                                ),
                                autocorrect: false,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [
                                  AutofillHints.newUsername,
                                ],
                                validator: Validators.username,
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _emailCtrl,
                                decoration: _decoration(
                                  'Email',
                                  Icons.email_outlined,
                                ),
                                keyboardType: TextInputType.emailAddress,
                                autocorrect: false,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [AutofillHints.email],
                                validator: Validators.email,
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _passwordCtrl,
                                obscureText: _obscurePassword,
                                decoration: _decoration(
                                  'Password',
                                  Icons.lock_outline,
                                  suffix: IconButton(
                                    tooltip: _obscurePassword
                                        ? 'Show password'
                                        : 'Hide password',
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      color: _moss,
                                    ),
                                    onPressed: () => setState(
                                      () =>
                                          _obscurePassword = !_obscurePassword,
                                    ),
                                  ),
                                ),
                                textInputAction: TextInputAction.next,
                                autofillHints: const [
                                  AutofillHints.newPassword,
                                ],
                                validator: Validators.password,
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _confirmCtrl,
                                obscureText: _obscurePassword,
                                decoration: _decoration(
                                  'Confirm password',
                                  Icons.lock_outline,
                                ),
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) =>
                                    _loading ? null : _submit(),
                                validator: (v) => Validators.confirmPassword(
                                  v,
                                  _passwordCtrl.text,
                                ),
                              ),
                              const SizedBox(height: 24),
                              Text(
                                'Your hiking experience',
                                style: text.titleSmall?.copyWith(
                                  color: _forest,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  for (final (value, label, icon) in _levels)
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                        ),
                                        child: _LevelCard(
                                          label: label,
                                          icon: icon,
                                          selected: _experience == value,
                                          onTap: () => setState(
                                            () => _experience = value,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              if (_error != null) ...[
                                const SizedBox(height: 20),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: _sunset.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.error_outline,
                                        color: _sunset,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          _error!,
                                          style: const TextStyle(color: _ink),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              const SizedBox(height: 28),
                              FilledButton(
                                onPressed: _loading ? null : _submit,
                                style: FilledButton.styleFrom(
                                  backgroundColor: _forest,
                                  foregroundColor: Colors.white,
                                  disabledBackgroundColor: _forest.withValues(
                                    alpha: 0.6,
                                  ),
                                  minimumSize: const Size.fromHeight(54),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: _loading
                                    ? const SizedBox(
                                        height: 22,
                                        width: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'Start your journey',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          SizedBox(width: 8),
                                          Icon(Icons.arrow_forward, size: 20),
                                        ],
                                      ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Already have an account?',
                                    style: TextStyle(
                                      color: _ink.withValues(alpha: 0.7),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: _loading
                                        ? null
                                        : () =>
                                              Navigator.of(context).maybePop(),
                                    style: TextButton.styleFrom(
                                      foregroundColor: _sunset,
                                    ),
                                    child: const Text(
                                      'Log in',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Mountain-range header with the CAIRN logo.
class _Header extends StatelessWidget {
  const _Header({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return SizedBox(
      height: 300,
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _MountainPainter())),
          Positioned(
            top: top + 4,
            left: 4,
            child: IconButton(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              tooltip: 'Back',
            ),
          ),
          Positioned(
            top: top + 28,
            left: 0,
            right: 0,
            child: const Column(
              children: [
                SizedBox(
                  width: 34,
                  height: 40,
                  child: CustomPaint(painter: _CairnLogoPainter()),
                ),
                SizedBox(height: 10),
                Text(
                  'CAIRN',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 8,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Every summit starts with a single step',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MountainPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    // Dawn sky
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2C5545), Color(0xFF6E9A7A), Color(0xFFF2B880)],
          stops: [0, 0.55, 1],
        ).createShader(rect),
    );

    // Sun
    canvas.drawCircle(
      Offset(w * 0.78, h * 0.6),
      24,
      Paint()..color = const Color(0xFFFFE3B3),
    );

    // Three mountain ranges, far to near
    _range(canvas, size, const Color(0xFF9DB8A0), [
      0.70,
      0.55,
      0.64,
      0.52,
      0.62,
      0.56,
      0.72,
    ]);
    _range(canvas, size, _moss, [0.82, 0.66, 0.76, 0.62, 0.74, 0.68, 0.80]);
    _range(canvas, size, _forest, [0.93, 0.82, 0.88, 0.80, 0.90, 0.84, 0.92]);

    // Ground that blends into the page
    final ground = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.97)
      ..quadraticBezierTo(w * 0.5, h * 0.92, w, h * 0.97)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(ground, Paint()..color = _sand);
  }

  void _range(Canvas canvas, Size size, Color color, List<double> peaks) {
    final path = Path()..moveTo(0, size.height);
    for (var i = 0; i < peaks.length; i++) {
      path.lineTo(size.width * i / (peaks.length - 1), size.height * peaks[i]);
    }
    path
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// A little stack of stones — the CAIRN logo.
class _CairnLogoPainter extends CustomPainter {
  const _CairnLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white;
    const stones = [(1.0, 0.28), (0.78, 0.25), (0.58, 0.23), (0.38, 0.21)];
    var y = size.height;
    for (final (widthFactor, heightFactor) in stones) {
      final stoneHeight = size.height * heightFactor;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(size.width / 2, y - stoneHeight / 2),
          width: size.width * widthFactor,
          height: stoneHeight,
        ),
        paint,
      );
      y -= stoneHeight * 0.92;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? _moss : Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: selected ? _moss : _stone, width: 1.5),
          ),
          child: Column(
            children: [
              Icon(icon, color: selected ? Colors.white : _moss),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : _ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
