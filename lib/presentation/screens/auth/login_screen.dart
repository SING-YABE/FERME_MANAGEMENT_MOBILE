import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../../core/theme/app_theme.dart';

/// Écran de connexion
///
/// Interface animée avec logo pulsant, icônes flottantes et anneau tournant.
/// Aucun package supplémentaire requis — Flutter pur.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  // ── Formulaire ─────────────────────────────────────────────────────────────
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  // ── Animations ─────────────────────────────────────────────────────────────

  /// Pulsation du logo (scale 0.93 ↔ 1.0)
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  /// Rotation de l'anneau lumineux autour du logo
  late AnimationController _ringCtrl;

  /// Float des icônes agricoles (cycle 0→1 en boucle)
  late AnimationController _floatCtrl;

  @override
  void initState() {
    super.initState();

    _pulseCtrl = AnimationController(
      duration: const Duration(milliseconds: 1800),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnim = Tween<double>(begin: 0.93, end: 1.0).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );

    _ringCtrl = AnimationController(
      duration: const Duration(seconds: 5),
      vsync: this,
    )..repeat();

    _floatCtrl = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _pulseCtrl.dispose();
    _ringCtrl.dispose();
    _floatCtrl.dispose();
    super.dispose();
  }

  /// Valide et soumet le formulaire
  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.login(
      _emailController.text.trim(),
      _passwordController.text,
    );

    if (success && mounted) {
      // La navigation sera gérée par le router
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              FarmColors.primaryGreen,
              FarmColors.lightGreen,
              FarmColors.wheatYellow.withOpacity(0.3),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 48),
                  _buildLoginCard(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// En-tête animé : logo pulsant, anneau tournant, icônes flottantes
  Widget _buildHeader() {
    return Column(
      children: [
        // Zone animée (logo + particules)
        SizedBox(
          height: 200,
          width: double.infinity,
          child: AnimatedBuilder(
            animation: Listenable.merge([_pulseCtrl, _ringCtrl, _floatCtrl]),
            builder: (_, __) {
              final t  = _floatCtrl.value;   // 0.0 → 1.0 en boucle (float)
              final rt = _ringCtrl.value;     // 0.0 → 1.0 en boucle (rotation)

              // Icônes flottantes : [IconData, size, offsetX, offsetY, phase, opacityBase]
              final floatItems = <_FloatItem>[
                _FloatItem(Icons.eco,        20, 48,  18,  0.0, 0.55),
                _FloatItem(Icons.water_drop, 15, -48, 24,  0.4, 0.40),
                _FloatItem(Icons.grass,      18, 52,  -24, 0.7, 0.50),
                _FloatItem(Icons.pets,       22, -56, -18, 0.2, 0.40),
              ];

              return Stack(
                alignment: Alignment.center,
                children: [
                  // ── Icônes agricoles flottantes ──────────────────────────
                  ...floatItems.map((d) {
                    final floatX = d.ox + 5  * math.cos((t + d.phase) * 2 * math.pi);
                    final floatY = d.oy + 10 * math.sin((t + d.phase) * 2 * math.pi);
                    final opacity = d.opBase *
                        (0.6 + 0.4 * math.sin((t + d.phase) * 2 * math.pi));

                    return Transform.translate(
                      offset: Offset(floatX, floatY),
                      child: Opacity(
                        opacity: opacity.clamp(0.1, 0.85),
                        child: Icon(d.icon, color: Colors.white, size: d.size.toDouble()),
                      ),
                    );
                  }),

                  // ── Logo central ─────────────────────────────────────────
                  ScaleTransition(
                    scale: _pulseAnim,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Anneau lumineux tournant
                        Transform.rotate(
                          angle: rt * 2 * math.pi,
                          child: Container(
                            width: 116,
                            height: 116,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: SweepGradient(
                                colors: [
                                  Colors.white.withOpacity(0.0),
                                  Colors.white.withOpacity(0.45),
                                  Colors.white.withOpacity(0.0),
                                  Colors.white.withOpacity(0.0),
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Cercle blanc intérieur (fond du logo)
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: FarmColors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.15),
                                blurRadius: 24,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.agriculture,
                            size: 58,
                            color: FarmColors.primaryGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),

        const SizedBox(height: 16),

        // Titre
        Text(
          'Gestion de Ferme',
          style: Theme.of(context).textTheme.displayMedium?.copyWith(
            color: FarmColors.white,
            fontWeight: FontWeight.bold,
            shadows: [
              Shadow(
                color: Colors.black.withOpacity(0.3),
                offset: const Offset(0, 2),
                blurRadius: 4,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Bienvenue sur votre tableau de bord',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: FarmColors.white.withOpacity(0.9),
          ),
        ),
      ],
    );
  }

  /// Carte de connexion
  Widget _buildLoginCard() {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Connexion',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: FarmColors.primaryGreen,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              _buildEmailField(),
              const SizedBox(height: 20),
              _buildPasswordField(),
              const SizedBox(height: 12),
              _buildErrorMessage(),
              const SizedBox(height: 24),
              _buildLoginButton(),
              const SizedBox(height: 16),
              _buildForgotPassword(),
            ],
          ),
        ),
      ),
    );
  }

  /// Champ email
  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: 'Email',
        hintText: 'votre.email@exemple.com',
        prefixIcon: const Icon(Icons.email_outlined, color: FarmColors.primaryGreen),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Veuillez entrer votre email';
        }
        if (!value.contains('@')) {
          return 'Email invalide';
        }
        return null;
      },
    );
  }

  /// Champ mot de passe
  Widget _buildPasswordField() {
    return TextFormField(
      controller: _passwordController,
      obscureText: _obscurePassword,
      textInputAction: TextInputAction.done,
      onFieldSubmitted: (_) => _handleLogin(),
      decoration: InputDecoration(
        labelText: 'Mot de passe',
        hintText: '••••••••',
        prefixIcon: const Icon(Icons.lock_outline, color: FarmColors.primaryGreen),
        suffixIcon: IconButton(
          icon: Icon(
            _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
            color: FarmColors.grey,
          ),
          onPressed: () {
            setState(() {
              _obscurePassword = !_obscurePassword;
            });
          },
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Veuillez entrer votre mot de passe';
        }
        if (value.length < 6) {
          return 'Le mot de passe doit contenir au moins 6 caractères';
        }
        return null;
      },
    );
  }

  /// Message d'erreur
  Widget _buildErrorMessage() {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        if (authProvider.errorMessage == null) {
          return const SizedBox.shrink();
        }

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: FarmColors.error.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: FarmColors.error.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              const Icon(Icons.error_outline, color: FarmColors.error, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  authProvider.errorMessage!,
                  style: const TextStyle(color: FarmColors.error),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Bouton de connexion
  Widget _buildLoginButton() {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        return ElevatedButton(
          onPressed: authProvider.isLoading ? null : _handleLogin,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: authProvider.isLoading
              ? const SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(FarmColors.white),
            ),
          )
              : const Text('Se connecter'),
        );
      },
    );
  }

  /// Lien mot de passe oublié
  Widget _buildForgotPassword() {
    return TextButton(
      onPressed: () {
        // TODO: Implémenter la récupération de mot de passe
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Fonctionnalité à venir'),
            duration: Duration(seconds: 2),
          ),
        );
      },
      child: const Text(
        'Mot de passe oublié ?',
        style: TextStyle(color: FarmColors.primaryGreen),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Modèle interne pour les icônes flottantes du login
// ─────────────────────────────────────────────────────────────────────────────

class _FloatItem {
  final IconData icon;
  final int size;
  final double ox;     // offset X de base
  final double oy;     // offset Y de base
  final double phase;  // décalage de phase (0.0 – 1.0) pour varier les mouvements
  final double opBase; // opacité de base

  const _FloatItem(this.icon, this.size, this.ox, this.oy, this.phase, this.opBase);
}