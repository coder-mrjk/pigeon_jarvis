import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import '../../theme/pigeon_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../theme/pigeon_spacing.dart';
import '../../widgets/glass/glass_input_field.dart';
import '../../services/firebase_auth_service.dart';
import '../../services/user_service.dart';
import '../../models/user_model.dart';
import '../../state/auth_state.dart';
import 'package:flutter/services.dart';

/// PIGEON Onboarding Wizard — Multi-step profile setup (Theme-Aware)
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  bool _isLoading = false;
  int _currentStep = 0;
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _bioController = TextEditingController();
  int _selectedAvatarIndex = 0;

  static final _steps = [
    _StepInfo(
      title: "What's your name?",
      subtitle: 'This is how others will see you on PIGEON.',
      icon: Icons.person_rounded,
      colorIndex: 0,
    ),
    _StepInfo(
      title: 'Choose a username',
      subtitle: "Your unique @handle — this can't be changed later.",
      icon: Icons.alternate_email_rounded,
      colorIndex: 1,
    ),
    _StepInfo(
      title: 'Write a short bio',
      subtitle: 'Tell the world about yourself in 160 characters.',
      icon: Icons.edit_note_rounded,
      colorIndex: 2,
    ),
    _StepInfo(
      title: 'Pick your avatar',
      subtitle: 'Choose a color that represents you.',
      icon: Icons.face_rounded,
      colorIndex: 3,
    ),
  ];

  static const _avatarEmojis = ['🤖', '⚽', '🚀', '🎨', '🌟', '🎮', '🕊️', '💎', '🦊', '🎵', '🌈', '🔥'];

  Timer? _debounce;
  bool _isCheckingUsername = false;
  bool _isUsernameAvailable = true;

  Timer? _displayNameDebounce;
  bool _isCheckingDisplayName = false;
  bool _isDisplayNameAvailable = true;

  @override
  void initState() {
    super.initState();
    _usernameController.addListener(_onUsernameChanged);
    _nameController.addListener(_onDisplayNameChanged);
  }

  void _onDisplayNameChanged() {
    if (_displayNameDebounce?.isActive ?? false) _displayNameDebounce?.cancel();
    final displayName = _nameController.text.trim();
    
    if (displayName.isEmpty) {
      if (mounted) {
        setState(() {
          _isCheckingDisplayName = false;
          _isDisplayNameAvailable = true;
        });
      }
      return;
    }

    if (mounted) setState(() => _isCheckingDisplayName = true);
    
    _displayNameDebounce = Timer(const Duration(milliseconds: 500), () async {
      final isAvailable = await ref.read(userServiceProvider).isDisplayNameAvailable(displayName);
      if (mounted) {
        setState(() {
          _isDisplayNameAvailable = isAvailable;
          _isCheckingDisplayName = false;
        });
      }
    });
  }

  void _onUsernameChanged() {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    final username = _usernameController.text.trim();
    
    if (username.isEmpty) {
      if (mounted) {
        setState(() {
          _isCheckingUsername = false;
          _isUsernameAvailable = true;
        });
      }
      return;
    }

    if (mounted) setState(() => _isCheckingUsername = true);
    
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      final isAvailable = await ref.read(userServiceProvider).isUsernameAvailable(username);
      if (mounted) {
        setState(() {
          _isUsernameAvailable = isAvailable;
          _isCheckingUsername = false;
        });
      }
    });
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Color _getStepColor(BuildContext context, int colorIndex) {
    switch (colorIndex) {
      case 0: return PigeonColors.primaryBlue(context);
      case 1: return PigeonColors.accentPink(context);
      case 2: return PigeonColors.violet(context);
      case 3: return PigeonColors.green(context);
      default: return PigeonColors.primaryBlue(context);
    }
  }

  Future<void> _nextStep() async {
    if (_currentStep < _steps.length - 1) {
      if (_currentStep == 0) {
        if (_nameController.text.trim().isEmpty) return;
        if (!_isDisplayNameAvailable) {
          _showError('Display name is already taken');
          return;
        }
      }
      if (_currentStep == 1) {
        if (_usernameController.text.trim().isEmpty) {
          _showError('Please choose a username');
          return;
        }
        if (!_isUsernameAvailable) {
          _showError('Username is already taken');
          return;
        }
      }
      setState(() => _currentStep++);
    } else {
      final authService = ref.read(firebaseAuthProvider);
      final user = authService.currentUser;

      if (user == null) {
        if (mounted) context.go('/login');
        return;
      }

      setState(() => _isLoading = true);
      try {
        final userService = ref.read(userServiceProvider);

        final pigeonUser = PigeonUser(
          id: user.uid,
          displayName: _nameController.text.trim(),
          username: _usernameController.text.trim().toLowerCase(),
          email: user.email ?? '',
          bio: _bioController.text.trim(),
          avatarType: 'emoji',
          avatarValue: _avatarEmojis[_selectedAvatarIndex],
          joinedAt: DateTime.now(),
          lastSeen: DateTime.now(),
        );

        await userService.createUser(pigeonUser);
        ref.read(authProvider.notifier).refreshState();
        if (mounted) context.go('/home');
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${e.toString()}')),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = _steps[_currentStep];
    final progress = (_currentStep + 1) / _steps.length;
    final stepColor = _getStepColor(context, step.colorIndex);
    final dark = PigeonColors.isDark(context);

    return Scaffold(
      backgroundColor: PigeonColors.bgBase(context),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.4),
            radius: 1.3,
            colors: [
              stepColor.withValues(alpha: dark ? 0.06 : 0.10),
              PigeonColors.bgBase(context),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const Gap(16),

                // Progress bar
                _buildProgressBar(progress, stepColor),

                const Gap(12),

                // Step counter
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'Step ${_currentStep + 1} of ${_steps.length}',
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      color: PigeonColors.textTertiary(context),
                    ),
                  ),
                ),

                // Content area
                Expanded(
                  child: AnimatedSwitcher(
                    duration: PigeonSpacing.durationNormal,
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0.05, 0),
                            end: Offset.zero,
                          ).animate(CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOutCubic,
                          )),
                          child: child,
                        ),
                      );
                    },
                    child: Column(
                      key: ValueKey(_currentStep),
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Step icon
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: stepColor.withValues(alpha: 0.12),
                            border: Border.all(
                              color: stepColor.withValues(alpha: 0.3),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: stepColor.withValues(alpha: 0.2),
                                blurRadius: 30,
                              ),
                            ],
                          ),
                          child: Icon(
                            step.icon,
                            size: 34,
                            color: stepColor,
                          ),
                        ),

                        const Gap(24),

                        Text(
                          step.title,
                          style: GoogleFonts.outfit(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: PigeonColors.textPrimary(context),
                          ),
                        ),

                        const Gap(8),

                        Text(
                          step.subtitle,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.dmSans(
                            fontSize: 14,
                            color: PigeonColors.textSecondary(context),
                          ),
                        ),

                        const Gap(32),

                        // Step-specific input
                        _buildStepContent(context),
                      ],
                    ),
                  ),
                ),

                // Navigation buttons
                Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Row(
                    children: [
                      if (_currentStep > 0)
                        Expanded(
                          child: GestureDetector(
                            onTap: _prevStep,
                            child: ClipRRect(
                              borderRadius:
                                  BorderRadius.circular(PigeonSpacing.radiusMd),
                              child: BackdropFilter(
                                filter:
                                    ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                                child: Container(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 16),
                                  decoration: BoxDecoration(
                                    color: PigeonColors.glassFill(context),
                                    borderRadius: BorderRadius.circular(
                                        PigeonSpacing.radiusMd),
                                    border: Border.all(
                                        color: PigeonColors.glassBorder(context)),
                                  ),
                                  child: Center(
                                    child: Text(
                                      'Back',
                                      style: GoogleFonts.dmSans(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: PigeonColors.textSecondary(context),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      if (_currentStep > 0) const Gap(16),
                      Expanded(
                        flex: _currentStep > 0 ? 2 : 1,
                        child: GestureDetector(
                          onTap: _nextStep,
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  stepColor,
                                  stepColor.withValues(alpha: 0.8),
                                ],
                              ),
                              borderRadius:
                                  BorderRadius.circular(PigeonSpacing.radiusMd),
                              boxShadow: [
                                BoxShadow(
                                  color: stepColor.withValues(alpha: 0.35),
                                  blurRadius: 20,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                _isLoading
                                    ? 'Saving...'
                                    : (_currentStep == _steps.length - 1
                                        ? 'Complete Setup'
                                        : 'Next'),
                                style: GoogleFonts.dmSans(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProgressBar(double progress, Color color) {
    return Container(
      height: 4,
      decoration: BoxDecoration(
        color: PigeonColors.glassFill(context),
        borderRadius: BorderRadius.circular(2),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: progress,
        child: AnimatedContainer(
          duration: PigeonSpacing.durationNormal,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color, color.withValues(alpha: 0.6)],
            ),
            borderRadius: BorderRadius.circular(2),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.5),
                blurRadius: 8,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepContent(BuildContext context) {
    switch (_currentStep) {
      case 0:
        return Column(
          children: [
            GlassInputField(
              controller: _nameController,
              hintText: 'Enter your display name',
              textInputAction: TextInputAction.done,
              prefixIcon: Icon(Icons.badge_outlined,
                  color: PigeonColors.textTertiary(context), size: 20),
              suffixIcon: _buildDisplayNameStatusIcon(),
            ),
            if (!_isDisplayNameAvailable && _nameController.text.isNotEmpty && !_isCheckingDisplayName)
              Padding(
                padding: const EdgeInsets.only(top: 8, left: 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'That display name is taken',
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      color: PigeonColors.red(context),
                      fontWeight: FontWeight.w500,
                    ),
                  ).animate().fadeIn(duration: 200.ms),
                ),
              ),
          ],
        );
      case 1:
        return Column(
          children: [
            GlassInputField(
              controller: _usernameController,
              hintText: 'Choose a username',
              textInputAction: TextInputAction.done,
              inputFormatters: [
                TextInputFormatter.withFunction((oldValue, newValue) {
                  return newValue.copyWith(text: newValue.text.toLowerCase());
                }),
              ],
              prefixIcon: Padding(
                padding: const EdgeInsets.only(left: 16, right: 4),
                child: Text('@',
                    style: TextStyle(
                      color: PigeonColors.accentPink(context),
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    )),
              ),
              suffixIcon: _buildUsernameStatusIcon(),
            ),
            if (!_isUsernameAvailable && _usernameController.text.isNotEmpty && !_isCheckingUsername)
              Padding(
                padding: const EdgeInsets.only(top: 8, left: 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'That username is taken',
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      color: PigeonColors.red(context),
                      fontWeight: FontWeight.w500,
                    ),
                  ).animate().fadeIn(duration: 200.ms),
                ),
              ),
          ],
        );
      case 2:
        return GlassInputField(
          controller: _bioController,
          hintText: 'Write something about yourself...',
          maxLines: 8,
          maxLength: 300,
          prefixIcon: null,
        );
      case 3:
        return _buildAvatarPicker(context);
      default:
        return const SizedBox();
    }
  }

  Widget _buildDisplayNameStatusIcon() {
    if (_nameController.text.trim().isEmpty) return const SizedBox();
    
    if (_isCheckingDisplayName) {
      return Padding(
        padding: const EdgeInsets.all(12),
        child: SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: PigeonColors.primaryBlue(context),
          ),
        ),
      );
    }
    
    if (_isDisplayNameAvailable) {
      return Icon(Icons.check_circle_rounded, 
          color: PigeonColors.green(context), size: 20)
          .animate().scale(duration: 200.ms);
    } else {
      return Icon(Icons.error_rounded, 
          color: PigeonColors.red(context), size: 20)
          .animate().scale(duration: 200.ms);
    }
  }

  Widget _buildUsernameStatusIcon() {
    if (_usernameController.text.trim().isEmpty) return const SizedBox();
    
    if (_isCheckingUsername) {
      return Padding(
        padding: const EdgeInsets.all(12),
        child: SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: PigeonColors.primaryBlue(context),
          ),
        ),
      );
    }
    
    if (_isUsernameAvailable) {
      return Icon(Icons.check_circle_rounded, 
          color: PigeonColors.green(context), size: 20)
          .animate().scale(duration: 200.ms);
    } else {
      return Icon(Icons.error_rounded, 
          color: PigeonColors.red(context), size: 20)
          .animate().scale(duration: 200.ms);
    }
  }

  Widget _buildAvatarPicker(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      alignment: WrapAlignment.center,
      children: List.generate(_avatarEmojis.length, (index) {
        final isSelected = _selectedAvatarIndex == index;
        final color = PigeonColors
            .avatarGradients[index % PigeonColors.avatarGradients.length];
        return GestureDetector(
          onTap: () => setState(() => _selectedAvatarIndex = index),
          child: AnimatedContainer(
            duration: PigeonSpacing.durationFast,
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [color, color.withValues(alpha: 0.6)],
              ),
              border: Border.all(
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.8)
                    : PigeonColors.glassBorder(context),
                width: isSelected ? 3 : 1.5,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: color.withValues(alpha: 0.5),
                        blurRadius: 20,
                      )
                    ]
                  : null,
            ),
            child: Center(
              child: Text(
                _avatarEmojis[index],
                style: const TextStyle(fontSize: 28),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _StepInfo {
  final String title;
  final String subtitle;
  final IconData icon;
  final int colorIndex;

  const _StepInfo({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colorIndex,
  });
}
