import 'package:api_test/app_theme.dart';
import 'package:api_test/model/imat/customer.dart';
import 'package:api_test/model/imat/user.dart';
import 'package:api_test/model/imat_data_handler.dart';
import 'package:api_test/widgets/imat_slide_panel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Login / registration slide-over matching React `LoginScreen`.
/// Persists via [ImatDataHandler.setUser], [setCustomer], [setCreditCard].
class LoginView extends StatefulWidget {
  const LoginView({
    super.key,
    required this.onClose,
    required this.onLoggedIn,
    this.initialShowRegister = false,
  });

  final VoidCallback onClose;
  final VoidCallback onLoggedIn;
  final bool initialShowRegister;

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  late bool _showRegister;

  @override
  void initState() {
    super.initState();
    _showRegister = widget.initialShowRegister;
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0x261B4F7C),
      child: GestureDetector(
        onTap: widget.onClose,
        child: Align(
          alignment: Alignment.centerRight,
          child: GestureDetector(
            onTap: () {},
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width.clamp(
                  0,
                  ImatSlidePanel.kPanelMaxWidth,
                ),
              ),
              child: SizedBox(
                width: MediaQuery.sizeOf(context).width >
                        ImatSlidePanel.kPanelMaxWidth
                    ? ImatSlidePanel.kPanelMaxWidth
                    : MediaQuery.sizeOf(context).width,
                height: double.infinity,
                child: _showRegister
                    ? _RegisterPanel(
                        onClose: widget.onClose,
                        onBackToLogin: () => setState(() => _showRegister = false),
                        onComplete: widget.onLoggedIn,
                      )
                    : _LoginPanel(
                        onClose: widget.onClose,
                        onRegister: () => setState(() => _showRegister = true),
                        onLoggedIn: widget.onLoggedIn,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PanelShell extends StatelessWidget {
  const _PanelShell({
    required this.title,
    required this.icon,
    required this.onClose,
    required this.child,
  });

  final String title;
  final IconData icon;
  final VoidCallback onClose;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppTheme.bg,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            decoration: const BoxDecoration(
              color: AppTheme.card,
              border: Border(
                bottom: BorderSide(color: AppTheme.border, width: 2),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, size: 32, color: AppTheme.header),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 36,
                      fontFamily: 'Georgia',
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onClose,
                  style: IconButton.styleFrom(
                    backgroundColor: AppTheme.border,
                    foregroundColor: AppTheme.textPrimary,
                  ),
                  icon: const Icon(Icons.close, size: 28),
                ),
              ],
            ),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _LoginPanel extends StatefulWidget {
  const _LoginPanel({
    required this.onClose,
    required this.onRegister,
    required this.onLoggedIn,
  });

  final VoidCallback onClose;
  final VoidCallback onRegister;
  final VoidCallback onLoggedIn;

  @override
  State<_LoginPanel> createState() => _LoginPanelState();
}

class _LoginPanelState extends State<_LoginPanel> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _showPassword = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  bool get _canSubmit =>
      _emailController.text.trim().isNotEmpty &&
      _passwordController.text.isNotEmpty;

  void _submit() {
    if (!_canSubmit) return;
    final iMat = context.read<ImatDataHandler>();
    iMat.setUser(
      User(_emailController.text.trim(), _passwordController.text),
    );
    widget.onLoggedIn();
  }

  @override
  Widget build(BuildContext context) {
    return _PanelShell(
      title: 'Logga in',
      icon: Icons.login,
      onClose: widget.onClose,
      child: Scrollbar(
        controller: _scrollController,
        thumbVisibility: true,
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
            Container(
              width: 112,
              height: 112,
              decoration: const BoxDecoration(
                color: AppTheme.sidebar,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.person, size: 64, color: AppTheme.header),
            ),
            const SizedBox(height: 16),
            const Text(
              'Välkommen till iMat',
              style: TextStyle(fontSize: 24, color: AppTheme.textMuted),
            ),
            const SizedBox(height: 32),
            _LabeledField(
              label: 'E-post',
              child: _ImatTextField(
                controller: _emailController,
                hint: 'din.epost@exempel.se',
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.person_outline,
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(height: 24),
            _LabeledField(
              label: 'Lösenord',
              child: _ImatTextField(
                controller: _passwordController,
                hint: 'Ange ditt lösenord',
                obscureText: !_showPassword,
                prefixIcon: Icons.lock_outline,
                suffix: IconButton(
                  onPressed: () =>
                      setState(() => _showPassword = !_showPassword),
                  icon: Icon(
                    _showPassword ? Icons.visibility_off : Icons.visibility,
                    color: AppTheme.textMuted,
                  ),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: widget.onClose,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      side: const BorderSide(color: AppTheme.border, width: 4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'Avbryt',
                      style: TextStyle(fontSize: 24, color: AppTheme.textMuted),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: FilledButton(
                    onPressed: _canSubmit ? _submit : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.header,
                      disabledBackgroundColor: AppTheme.border,
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'Logga in',
                      style: TextStyle(fontSize: 24),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            const Divider(color: AppTheme.border, thickness: 2, height: 48),
            const Text(
              'Har du inget konto?',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, color: AppTheme.textMuted),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: widget.onRegister,
              icon: const Icon(Icons.person_add_outlined, size: 28),
              label: const Text(
                'Registrera dig',
                style: TextStyle(fontSize: 24),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.header,
                backgroundColor: AppTheme.sidebar,
                padding: const EdgeInsets.symmetric(vertical: 20),
                side: const BorderSide(color: AppTheme.header, width: 4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Ange e-post och lösenord som sparas i ditt konto',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, color: AppTheme.textFaint),
            ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RegisterPanel extends StatefulWidget {
  const _RegisterPanel({
    required this.onClose,
    required this.onBackToLogin,
    required this.onComplete,
  });

  final VoidCallback onClose;
  final VoidCallback onBackToLogin;
  final VoidCallback onComplete;

  @override
  State<_RegisterPanel> createState() => _RegisterPanelState();
}

class _RegisterPanelState extends State<_RegisterPanel> {
  int _step = 1;
  final ScrollController _scrollController = ScrollController();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _streetController = TextEditingController();
  final _zipController = TextEditingController();
  final _cityController = TextEditingController();
  final _doorController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cardNumberController = TextEditingController();
  final _cardExpiryController = TextEditingController();
  final _cardCvvController = TextEditingController();
  bool _showPassword = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _streetController.dispose();
    _zipController.dispose();
    _cityController.dispose();
    _doorController.dispose();
    _phoneController.dispose();
    _cardNumberController.dispose();
    _cardExpiryController.dispose();
    _cardCvvController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  bool get _step1Valid =>
      _nameController.text.trim().isNotEmpty &&
      _emailController.text.trim().isNotEmpty &&
      _passwordController.text.isNotEmpty &&
      _streetController.text.trim().isNotEmpty &&
      _zipController.text.trim().isNotEmpty &&
      _cityController.text.trim().isNotEmpty;

  void _submit({bool skipCard = false}) {
    final iMat = context.read<ImatDataHandler>();
    final parts = _nameController.text.trim().split(RegExp(r'\s+'));
    final firstName = parts.first;
    final lastName = parts.length > 1 ? parts.sublist(1).join(' ') : '';

    iMat.setUser(
      User(_emailController.text.trim(), _passwordController.text),
    );
    iMat.setCustomer(
      Customer(
        firstName,
        lastName,
        _phoneController.text.trim(),
        _phoneController.text.trim(),
        _emailController.text.trim(),
        _streetController.text.trim(),
        _zipController.text.trim(),
        _cityController.text.trim(),
      ),
    );

    if (!skipCard && _cardNumberController.text.replaceAll(' ', '').isNotEmpty) {
      final card = iMat.getCreditCard();
      card.holdersName = _nameController.text.trim();
      card.cardNumber = _cardNumberController.text.replaceAll(' ', '');
      card.cardType = 'Kort';
      final expiry = _parseExpiry(_cardExpiryController.text);
      card.validMonth = expiry.$1;
      card.validYear = expiry.$2;
      card.verificationCode = int.tryParse(_cardCvvController.text) ?? 0;
      iMat.setCreditCard(card);
    }

    widget.onComplete();
  }

  (int, int) _parseExpiry(String raw) {
    final parts = raw.split('/');
    if (parts.length == 2) {
      final month = int.tryParse(parts[0].trim()) ?? 1;
      var year = int.tryParse(parts[1].trim()) ?? 28;
      if (year < 100) year += 2000;
      return (month, year);
    }
    return (1, 2030);
  }

  @override
  Widget build(BuildContext context) {
    return _PanelShell(
      title: 'Registrera dig',
      icon: Icons.person_add_outlined,
      onClose: widget.onClose,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(32, 24, 32, 16),
            child: Column(
              children: [
                Row(
                  children: [
                    _StepDot(active: _step == 1, label: '1'),
                    Expanded(
                      child: Container(
                        height: 4,
                        color: _step == 2 ? AppTheme.header : AppTheme.border,
                      ),
                    ),
                    _StepDot(active: _step == 2, label: '2'),
                  ],
                ),
                const SizedBox(height: 8),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Kontouppgifter & adress',
                      style: TextStyle(fontSize: 18, color: AppTheme.textMuted),
                    ),
                    Text(
                      'Betaluppgifter',
                      style: TextStyle(fontSize: 18, color: AppTheme.textMuted),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppTheme.border),
          Expanded(
            child: Scrollbar(
              controller: _scrollController,
              thumbVisibility: true,
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.all(32),
                child: _step == 1 ? _buildStep1() : _buildStep2(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Steg 1 av 2 — Dina uppgifter',
          style: TextStyle(fontSize: 20, color: AppTheme.textMuted),
        ),
        const SizedBox(height: 24),
        _LabeledField(
          label: 'Namn *',
          child: _ImatTextField(
            controller: _nameController,
            hint: 'Ditt fullständiga namn',
            prefixIcon: Icons.person_outline,
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(height: 20),
        _LabeledField(
          label: 'E-post *',
          child: _ImatTextField(
            controller: _emailController,
            hint: 'din.epost@exempel.se',
            keyboardType: TextInputType.emailAddress,
            prefixIcon: Icons.person_outline,
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(height: 20),
        _LabeledField(
          label: 'Lösenord *',
          child: _ImatTextField(
            controller: _passwordController,
            hint: 'Välj ett lösenord',
            obscureText: !_showPassword,
            prefixIcon: Icons.lock_outline,
            suffix: IconButton(
              onPressed: () => setState(() => _showPassword = !_showPassword),
              icon: Icon(
                _showPassword ? Icons.visibility_off : Icons.visibility,
              ),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(height: 24),
        const Divider(color: AppTheme.border, thickness: 2),
        const SizedBox(height: 16),
        const Row(
          children: [
            Icon(Icons.location_on, color: AppTheme.green, size: 28),
            SizedBox(width: 12),
            Text(
              'Hemadress',
              style: TextStyle(fontSize: 24, color: AppTheme.textPrimary),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _LabeledField(
          label: 'Gatuadress *',
          child: _ImatTextField(
            controller: _streetController,
            hint: 'Storgatan 12',
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _LabeledField(
                label: 'Postnummer *',
                child: _ImatTextField(
                  controller: _zipController,
                  hint: '412 63',
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _LabeledField(
                label: 'Stad *',
                child: _ImatTextField(
                  controller: _cityController,
                  hint: 'Göteborg',
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _LabeledField(
                label: 'Portkod (frivillig)',
                child: _ImatTextField(
                  controller: _doorController,
                  hint: '1234',
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _LabeledField(
                label: 'Telefon (frivillig)',
                child: _ImatTextField(
                  controller: _phoneController,
                  hint: '070-123 45 67',
                  keyboardType: TextInputType.phone,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: widget.onBackToLogin,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  side: const BorderSide(color: AppTheme.border, width: 4),
                ),
                child: const Text('Tillbaka', style: TextStyle(fontSize: 24)),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: FilledButton(
                onPressed: _step1Valid ? () => setState(() => _step = 2) : null,
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.header,
                  disabledBackgroundColor: AppTheme.border,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Nästa', style: TextStyle(fontSize: 24)),
                    SizedBox(width: 8),
                    Icon(Icons.chevron_right),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStep2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Row(
          children: [
            Icon(Icons.credit_card, color: AppTheme.header, size: 32),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Betaluppgifter',
                    style: TextStyle(fontSize: 24, color: AppTheme.textPrimary),
                  ),
                  Text(
                    'Steg 2 av 2 — Frivilligt, kan läggas till senare',
                    style: TextStyle(fontSize: 18, color: AppTheme.textMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFFEDE8DF),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Text(
            'Du kan hoppa över detta steget och lägga till betaluppgifter senare i din profil.',
            style: TextStyle(fontSize: 20, color: AppTheme.textMuted),
          ),
        ),
        const SizedBox(height: 24),
        _LabeledField(
          label: 'Kortnummer (frivillig)',
          child: _ImatTextField(
            controller: _cardNumberController,
            hint: '1234 5678 9012 3456',
            keyboardType: TextInputType.number,
            prefixIcon: Icons.credit_card,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _LabeledField(
                label: 'Giltig t.o.m.',
                child: _ImatTextField(
                  controller: _cardExpiryController,
                  hint: 'MM/ÅÅ',
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _LabeledField(
                label: 'CVV / CVC',
                child: _ImatTextField(
                  controller: _cardCvvController,
                  hint: '123',
                  keyboardType: TextInputType.number,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => setState(() => _step = 1),
                icon: const Icon(Icons.chevron_left),
                label: const Text('Tillbaka', style: TextStyle(fontSize: 24)),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  side: const BorderSide(color: AppTheme.border, width: 4),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: FilledButton(
                onPressed: () => _submit(),
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.green,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                ),
                child: const Text(
                  'Skapa konto ✓',
                  style: TextStyle(fontSize: 24),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: () => _submit(skipCard: true),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            side: const BorderSide(color: AppTheme.border, width: 2),
          ),
          child: const Text(
            'Hoppa över betaluppgifter och skapa konto',
            style: TextStyle(fontSize: 20, color: AppTheme.textMuted),
          ),
        ),
      ],
    );
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({required this.active, required this.label});

  final bool active;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: active ? AppTheme.header : AppTheme.border,
        shape: BoxShape.circle,
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 24, color: AppTheme.textPrimary),
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}

class _ImatTextField extends StatelessWidget {
  const _ImatTextField({
    required this.controller,
    required this.hint,
    this.prefixIcon,
    this.suffix,
    this.obscureText = false,
    this.keyboardType,
    this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final IconData? prefixIcon;
  final Widget? suffix;
  final bool obscureText;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      onChanged: onChanged,
      style: const TextStyle(fontSize: 24, color: AppTheme.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppTheme.textMuted),
        filled: true,
        fillColor: AppTheme.card,
        contentPadding: EdgeInsets.symmetric(
          horizontal: prefixIcon != null ? 16 : 24,
          vertical: 20,
        ),
        prefixIcon: prefixIcon != null
            ? Icon(prefixIcon, color: AppTheme.textMuted, size: 28)
            : null,
        suffixIcon: suffix,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTheme.border, width: 4),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTheme.border, width: 4),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTheme.header, width: 4),
        ),
      ),
    );
  }
}
