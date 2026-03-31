import 'dart:async';
import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import '../../theme/pigeon_colors.dart';
import '../../theme/pigeon_spacing.dart';
import '../../services/firebase_auth_service.dart';
import '../../services/user_service.dart';
import '../../widgets/avatar_widget.dart';
import '../../widgets/glass/glass_card.dart';
import '../../widgets/glass/glass_input_field.dart';

/// PIGEON™ — Instagram-Style Edit Profile Screen
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _bioController = TextEditingController();
  final _pronounsController = TextEditingController();
  final _locationController = TextEditingController();
  final _websiteController = TextEditingController();

  // Bio links (up to 5)
  final List<TextEditingController> _linkTitleControllers = [];
  final List<TextEditingController> _linkUrlControllers = [];


  String _selectedAvatar = '';
  int _selectedAvatarIndex = 0;
  bool _isLoading = false;
  bool _initialized = false;

  // Username availability check
  Timer? _usernameDebounce;
  bool _isCheckingUsername = false;
  bool _isUsernameAvailable = true;
  String _originalUsername = '';

  // Display name availability check
  Timer? _displayNameDebounce;
  bool _isCheckingDisplayName = false;
  bool _isDisplayNameAvailable = true;
  String _originalDisplayName = '';

  static const _avatarEmojis = ['🤖', '⚽', '🚀', '🎨', '🌟', '🎮', '🕊️', '💎', '🦊', '🎵', '🌈', '🔥'];


  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    _pronounsController.dispose();
    _locationController.dispose();
    _websiteController.dispose();
    for (var c in _linkTitleControllers) {
      c.dispose();
    }
    for (var c in _linkUrlControllers) {
      c.dispose();
    }
    _usernameDebounce?.cancel();
    _displayNameDebounce?.cancel();
    super.dispose();
  }

  void _initFields(dynamic user) {
    if (_initialized || user == null) return;
    _nameController.text = user.displayName;
    _usernameController.text = user.username;
    _originalUsername = user.username;
    _originalDisplayName = user.displayName;
    _bioController.text = user.bio;
    _pronounsController.text = user.pronouns ?? '';
    _locationController.text = user.location ?? '';
    _websiteController.text = user.website ?? '';
    _selectedAvatar = user.avatarValue;
    _selectedAvatarIndex = _avatarEmojis.indexOf(user.avatarValue);
    if (_selectedAvatarIndex < 0) _selectedAvatarIndex = 0;

    // Bio links
    for (final link in user.bioLinks) {
      _linkTitleControllers.add(TextEditingController(text: link['title'] ?? ''));
      _linkUrlControllers.add(TextEditingController(text: link['url'] ?? ''));
    }


    _usernameController.addListener(_onUsernameChanged);
    _nameController.addListener(_onDisplayNameChanged);
    _initialized = true;
  }

  void _onUsernameChanged() {
    if (_usernameDebounce?.isActive ?? false) _usernameDebounce?.cancel();
    final username = _usernameController.text.trim().toLowerCase();

    // Enforce lowercase — if the text isn't already lowercase, fix it
    if (_usernameController.text != _usernameController.text.toLowerCase()) {
      final sel = _usernameController.selection;
      _usernameController.text = _usernameController.text.toLowerCase();
      _usernameController.selection = sel;
    }

    if (username.isEmpty || username == _originalUsername) {
      if (mounted) {
        setState(() {
          _isCheckingUsername = false;
          _isUsernameAvailable = true;
        });
      }
      return;
    }

    if (mounted) setState(() => _isCheckingUsername = true);

    _usernameDebounce = Timer(const Duration(milliseconds: 500), () async {
      final isAvailable = await ref.read(userServiceProvider).isUsernameAvailable(username);
      if (mounted) {
        setState(() {
          _isUsernameAvailable = isAvailable;
          _isCheckingUsername = false;
        });
      }
    });
  }

  void _onDisplayNameChanged() {
    if (_displayNameDebounce?.isActive ?? false) _displayNameDebounce?.cancel();
    final displayName = _nameController.text.trim();

    if (displayName.isEmpty || displayName == _originalDisplayName) {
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

  Future<void> _save() async {
    final authUser = ref.read(firebaseAuthProvider).currentUser;
    if (authUser == null) return;

    final username = _usernameController.text.trim().toLowerCase();
    if (username != _originalUsername && !_isUsernameAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Username is taken'), backgroundColor: PigeonColors.red(context)),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final bioLinks = <Map<String, String>>[];
      for (int i = 0; i < _linkTitleControllers.length; i++) {
        final title = _linkTitleControllers[i].text.trim();
        final url = _linkUrlControllers[i].text.trim();
        if (title.isNotEmpty || url.isNotEmpty) {
          bioLinks.add({'title': title, 'url': url});
        }
      }

      await ref.read(userServiceProvider).updateUser(authUser.uid, {
        'displayName': _nameController.text.trim(),
        'username': username,
        'bio': _bioController.text.trim(),
        'avatarValue': _avatarEmojis[_selectedAvatarIndex],
        'avatarType': 'emoji',
        'pronouns': _pronounsController.text.trim().isEmpty ? null : _pronounsController.text.trim(),
        'location': _locationController.text.trim().isEmpty ? null : _locationController.text.trim(),
        'website': _websiteController.text.trim().isEmpty ? null : _websiteController.text.trim(),
        'bioLinks': bioLinks,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Profile updated'),
            backgroundColor: PigeonColors.green(context),
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: PigeonColors.red(context)),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = PigeonColors.isDark(context);
    final authUser = ref.watch(firebaseAuthProvider).currentUser;

    if (authUser == null) {
      return const Scaffold(body: Center(child: Text('Not authenticated')));
    }

    final userStream = ref.watch(userServiceProvider).streamUser(authUser.uid);

    return StreamBuilder(
      stream: userStream,
      builder: (context, snapshot) {
        final user = snapshot.data;
        if (user != null) _initFields(user);

        return Scaffold(
          backgroundColor: PigeonColors.bgBase(context),
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            surfaceTintColor: Colors.transparent,
            leading: IconButton(
              icon: Icon(Icons.arrow_back_ios_new_rounded,
                  color: PigeonColors.textPrimary(context), size: 20),
              onPressed: () => context.pop(),
            ),
            title: Text(
              'EDIT PROFILE',
              style: GoogleFonts.outfit(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: PigeonColors.textPrimary(context),
              ),
            ),
            centerTitle: true,
            actions: [
              Container(
                margin: const EdgeInsets.only(right: 12),
                child: GestureDetector(
                  onTap: _isLoading ? null : _save,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: PigeonColors.primaryGradient(context),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'Save',
                            style: GoogleFonts.dmSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
          body: Container(
            decoration: BoxDecoration(
              color: PigeonColors.bgBase(context),
              gradient: RadialGradient(
                center: const Alignment(0, -0.6),
                radius: 1.5,
                colors: [
                  PigeonColors.primaryBlue(context).withValues(alpha: dark ? 0.06 : 0.10),
                  PigeonColors.bgBase(context),
                ],
              ),
            ),
            child: user == null
                ? const Center(child: CircularProgressIndicator())
                : SafeArea(
                    child: ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        // ─── Avatar Section ──────────
                        _buildAvatarSection(context).animate().fadeIn(),
                        const Gap(28),

                        // ─── Username ──────────
                        _buildSectionLabel(context, 'USERNAME'),
                        const Gap(8),
                        _buildUsernameField(context),
                        const Gap(20),

                        // ─── Display Name ──────────
                        _buildSectionLabel(context, 'DISPLAY NAME'),
                        const Gap(8),
                        _buildDisplayNameField(context),
                        const Gap(20),

                        // ─── Bio ──────────
                        _buildSectionLabel(context, 'BIO'),
                        const Gap(8),
                        GlassInputField(
                          controller: _bioController,
                          hintText: 'Write about yourself...',
                          maxLines: 4,
                          maxLength: 200,
                          prefixIcon: null,
                        ),
                        const Gap(20),

                        // ─── Details ──────────
                        _buildSectionLabel(context, 'DETAILS'),
                        const Gap(8),
                        GlassInputField(
                          controller: _pronounsController,
                          hintText: 'Pronouns',
                          prefixIcon: Icon(Icons.person_outline_rounded,
                              color: PigeonColors.textTertiary(context), size: 20),
                        ),
                        const Gap(10),
                        GlassInputField(
                          controller: _locationController,
                          hintText: 'Location',
                          prefixIcon: Icon(Icons.location_on_outlined,
                              color: PigeonColors.textTertiary(context), size: 20),
                        ),
                        const Gap(10),
                        GlassInputField(
                          controller: _websiteController,
                          hintText: 'Website URL',
                          prefixIcon: Icon(Icons.link_rounded,
                              color: PigeonColors.textTertiary(context), size: 20),
                        ),
                        const Gap(24),

                        // ─── Bio Links ──────────
                        _buildSectionLabel(context, 'BIO LINKS (MAX 5)'),
                        const Gap(8),
                        _buildBioLinksSection(context),
                        const Gap(24),


                        // ─── Profile Share Card ──────────
                        _buildSectionLabel(context, 'PROFILE SHARE CARD'),
                        const Gap(8),
                        _buildShareCard(context, user),
                        const Gap(80),
                      ],
                    ),
                  ),
          ),
        );
      },
    );
  }

  Widget _buildSectionLabel(BuildContext context, String label) {
    return Text(
      label,
      style: GoogleFonts.dmSans(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: PigeonColors.textTertiary(context),
        letterSpacing: 1.5,
      ),
    );
  }

  Widget _buildAvatarSection(BuildContext context) {
    return Column(
      children: [
        AvatarWidget(
          displayName: _nameController.text.isEmpty ? 'User' : _nameController.text,
          userId: 'preview',
          avatarValue: _avatarEmojis[_selectedAvatarIndex],
          size: 80,
          showOnlineIndicator: false,
        ),
        const Gap(16),
        Text(
          'Choose Avatar',
          style: GoogleFonts.dmSans(
            fontSize: 13,
            color: PigeonColors.textSecondary(context),
            fontWeight: FontWeight.w500,
          ),
        ),
        const Gap(12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: List.generate(_avatarEmojis.length, (index) {
            final isSelected = _selectedAvatarIndex == index;
            final color = PigeonColors.avatarGradients[index % PigeonColors.avatarGradients.length];
            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedAvatarIndex = index;
                  _selectedAvatar = _avatarEmojis[index];
                });
              },
              child: AnimatedContainer(
                duration: PigeonSpacing.durationFast,
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [color, color.withValues(alpha: 0.5)],
                  ),
                  border: Border.all(
                    color: isSelected ? Colors.white.withValues(alpha: 0.8) : PigeonColors.glassBorder(context),
                    width: isSelected ? 3 : 1,
                  ),
                  boxShadow: isSelected
                      ? [BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 16)]
                      : null,
                ),
                child: Center(
                  child: Text(
                    _avatarEmojis[index],
                    style: const TextStyle(fontSize: 22),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildDisplayNameField(BuildContext context) {
    return Column(
      children: [
        GlassInputField(
          controller: _nameController,
          hintText: 'Your display name',
          maxLength: 30,
          prefixIcon: Icon(Icons.badge_outlined,
              color: PigeonColors.textTertiary(context), size: 20),
          suffixIcon: _buildDisplayNameStatusIcon(),
        ),
        if (!_isDisplayNameAvailable &&
            _nameController.text.isNotEmpty &&
            !_isCheckingDisplayName &&
            _nameController.text.trim() != _originalDisplayName)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'That display name is already taken',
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
  }

  Widget _buildDisplayNameStatusIcon() {
    final displayName = _nameController.text.trim();
    if (displayName.isEmpty || displayName == _originalDisplayName) return const SizedBox();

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

    return Icon(
      _isDisplayNameAvailable ? Icons.check_circle_rounded : Icons.error_rounded,
      color: _isDisplayNameAvailable ? PigeonColors.green(context) : PigeonColors.red(context),
      size: 20,
    );
  }

  Widget _buildUsernameField(BuildContext context) {
    return Column(
      children: [
        GlassInputField(
          controller: _usernameController,
          hintText: 'your_username',
          readOnly: true,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[a-z0-9._]')),
            TextInputFormatter.withFunction((oldValue, newValue) {
              return newValue.copyWith(text: newValue.text.toLowerCase());
            }),
          ],
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 16, right: 4),
            child: Text(
              '@',
              style: TextStyle(
                color: PigeonColors.accentPink(context),
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          suffixIcon: _buildUsernameStatusIcon(),
        ),
        if (!_isUsernameAvailable &&
            _usernameController.text.isNotEmpty &&
            !_isCheckingUsername &&
            _usernameController.text.trim().toLowerCase() != _originalUsername)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'That username is already taken',
                style: GoogleFonts.dmSans(
                  fontSize: 12,
                  color: PigeonColors.red(context),
                  fontWeight: FontWeight.w500,
                ),
              ).animate().fadeIn(duration: 200.ms),
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(top: 6, left: 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Letters, numbers, and dots only',
              style: GoogleFonts.dmSans(
                fontSize: 11,
                color: PigeonColors.textTertiary(context),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUsernameStatusIcon() {
    final username = _usernameController.text.trim().toLowerCase();
    if (username.isEmpty || username == _originalUsername) return const SizedBox();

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

    return Icon(
      _isUsernameAvailable ? Icons.check_circle_rounded : Icons.error_rounded,
      color: _isUsernameAvailable ? PigeonColors.green(context) : PigeonColors.red(context),
      size: 20,
    );
  }

  Widget _buildBioLinksSection(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          ...List.generate(_linkTitleControllers.length, (index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: PigeonColors.primaryBlue(context).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.link_rounded, size: 16, color: PigeonColors.primaryBlue(context)),
                  ),
                  const Gap(10),
                  Expanded(
                    child: Column(
                      children: [
                        GlassInputField(
                          controller: _linkTitleControllers[index],
                          hintText: 'Link title',
                          prefixIcon: null,
                        ),
                        const Gap(6),
                        GlassInputField(
                          controller: _linkUrlControllers[index],
                          hintText: 'https://...',
                          prefixIcon: null,
                        ),
                      ],
                    ),
                  ),
                  const Gap(8),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _linkTitleControllers[index].dispose();
                        _linkUrlControllers[index].dispose();
                        _linkTitleControllers.removeAt(index);
                        _linkUrlControllers.removeAt(index);
                      });
                    },
                    child: Icon(Icons.remove_circle_outline_rounded,
                        color: PigeonColors.red(context), size: 20),
                  ),
                ],
              ),
            );
          }),
          if (_linkTitleControllers.length < 5)
            GestureDetector(
              onTap: () {
                setState(() {
                  _linkTitleControllers.add(TextEditingController());
                  _linkUrlControllers.add(TextEditingController());
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: PigeonColors.primaryBlue(context).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: PigeonColors.primaryBlue(context).withValues(alpha: 0.2),
                    style: BorderStyle.solid,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_rounded, size: 18, color: PigeonColors.primaryBlue(context)),
                    const Gap(6),
                    Text(
                      'Add Link',
                      style: GoogleFonts.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: PigeonColors.primaryBlue(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }


  Widget _buildShareCard(BuildContext context, dynamic user) {
    final dark = PigeonColors.isDark(context);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            PigeonColors.primaryBlue(context).withValues(alpha: 0.15),
            PigeonColors.accentPink(context).withValues(alpha: 0.10),
            PigeonColors.violet(context).withValues(alpha: 0.08),
          ],
        ),
        border: Border.all(
          color: PigeonColors.primaryBlue(context).withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: PigeonColors.primaryBlue(context).withValues(alpha: 0.1),
            blurRadius: 20,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // Mini brand
                ShaderMask(
                  shaderCallback: (bounds) => PigeonColors.primaryGradient(context).createShader(bounds),
                  child: Text(
                    'PIGEON™',
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 2.0,
                    ),
                  ),
                ),
                const Gap(16),
                AvatarWidget(
                  displayName: _nameController.text.isEmpty ? user?.displayName ?? 'User' : _nameController.text,
                  userId: user?.id ?? 'preview',
                  avatarValue: _avatarEmojis[_selectedAvatarIndex],
                  size: 60,
                  showOnlineIndicator: false,
                ),
                const Gap(12),
                Text(
                  _nameController.text.isEmpty ? user?.displayName ?? 'User' : _nameController.text,
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: PigeonColors.textPrimary(context),
                  ),
                ),
                Text(
                  '@${_usernameController.text.isEmpty ? user?.username ?? 'username' : _usernameController.text}',
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    color: PigeonColors.primaryBlue(context),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (_bioController.text.isNotEmpty) ...[
                  const Gap(8),
                  Text(
                    _bioController.text,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      color: PigeonColors.textSecondary(context),
                    ),
                  ),
                ],
                const Gap(16),
                // Share button
                GestureDetector(
                  onTap: () {
                    final shareText = 'Check out my PIGEON™ profile: @${user?.username ?? _usernameController.text}\nhttps://pigeon.app/user/${user?.id ?? "preview"}';
                    Clipboard.setData(ClipboardData(text: shareText));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Profile link copied to clipboard!'),
                        backgroundColor: PigeonColors.green(context),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      gradient: PigeonColors.primaryGradient(context),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.share_rounded, color: Colors.white, size: 16),
                        const Gap(6),
                        Text(
                          'Share Profile',
                          style: GoogleFonts.dmSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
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
    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.05);
  }
}
