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
import '../../widgets/pigeon_emoji_picker.dart';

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
  final _bioFocusNode = FocusNode();
  final _pronounsController = TextEditingController();
  final _locationController = TextEditingController();
  final _websiteController = TextEditingController();

  // Bio links (up to 5)
  final List<TextEditingController> _linkTitleControllers = [];
  final List<TextEditingController> _linkUrlControllers = [];

  int _selectedAvatarIndex = 0;
  bool _isLoading = false;
  bool _initialized = false;
  bool _showBioEmojiPicker = false;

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
    _bioFocusNode.dispose();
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
    _selectedAvatarIndex = _avatarEmojis.indexOf(user.avatarValue);
    if (_selectedAvatarIndex < 0) _selectedAvatarIndex = 0;

    // Bio links
    for (final link in user.bioLinks) {
      _linkTitleControllers.add(TextEditingController(text: link['title'] ?? ''));
      _linkUrlControllers.add(TextEditingController(text: link['url'] ?? ''));
    }


    _usernameController.addListener(_onUsernameChanged);
    _nameController.addListener(_onDisplayNameChanged);
    _bioFocusNode.addListener(() {
      if (_bioFocusNode.hasFocus && _showBioEmojiPicker) {
        setState(() => _showBioEmojiPicker = false);
      }
    });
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

  void _showPronounsBottomSheet() {
    final initial = _pronounsController.text.split('/').where((e) => e.trim().isNotEmpty).toList();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _PronounsSelector(initialPronouns: initial),
    ).then((selected) {
      if (!mounted) return;
      if (selected != null && selected is List<String>) {
        setState(() {
          _pronounsController.text = selected.join('/');
        });
      }
    });
  }

  void _showLocationBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _LocationSelector(),
    ).then((selected) {
      if (!mounted) return;
      if (selected != null && selected is String) {
        setState(() {
          _locationController.text = selected;
        });
      }
    });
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
                          focusNode: _bioFocusNode,
                          hintText: 'Write about yourself...',
                          maxLines: 4,
                          maxLength: 200,
                          prefixIcon: null,
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(() {
                                _showBioEmojiPicker = !_showBioEmojiPicker;
                                if (_showBioEmojiPicker) {
                                  _bioFocusNode.unfocus();
                                } else {
                                  _bioFocusNode.requestFocus();
                                }
                              });
                            },
                            icon: Icon(
                              _showBioEmojiPicker ? Icons.keyboard_rounded : Icons.emoji_emotions_outlined,
                              color: PigeonColors.textTertiary(context),
                              size: 20,
                            ),
                          ),
                        ),
                        if (_showBioEmojiPicker) ...[
                          const Gap(8),
                          PigeonEmojiPicker(textEditingController: _bioController),
                        ],
                        const Gap(20),

                        // ─── Details ──────────
                        _buildSectionLabel(context, 'DETAILS'),
                        const Gap(8),
                        GlassInputField(
                          controller: _pronounsController,
                          hintText: 'Add pronouns...',
                          readOnly: true,
                          onTap: _showPronounsBottomSheet,
                          prefixIcon: Icon(Icons.person_outline_rounded,
                              color: PigeonColors.textTertiary(context), size: 20),
                        ),
                        const Gap(10),
                        GlassInputField(
                          controller: _locationController,
                          hintText: 'Add location...',
                          readOnly: true,
                          onTap: _showLocationBottomSheet,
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

class _PronounsSelector extends StatefulWidget {
  final List<String> initialPronouns;
  const _PronounsSelector({required this.initialPronouns});

  @override
  State<_PronounsSelector> createState() => _PronounsSelectorState();
}

class _PronounsSelectorState extends State<_PronounsSelector> {
  final TextEditingController _searchController = TextEditingController();
  final List<String> _selectedPronouns = [];
  
  static const List<String> _allPronouns = [
    'he', 'him', 'his', 'she', 'her', 'hers', 'they', 'them', 'theirs', 
    'ce', 'cir', 'co', 'cos', 'cy', 'ey', 'em', 'eir', 'fae', 'faer', 
    'mer', 'mers', 'ne', 'nir', 'nirs', 'nee', 'ner', 'per', 'pers', 
    'te', 'tem', 've', 'ver', 'vis', 'vi', 'vir', 'xe', 'xem', 'xyr', 
    'ze', 'zir', 'zie', 'hir', 'zhe', 'zher'
  ];

  List<String> get _filteredPronouns {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _allPronouns;
    return _allPronouns.where((p) => p.startsWith(query)).toList();
  }

  @override
  void initState() {
    super.initState();
    _selectedPronouns.addAll(widget.initialPronouns);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: BoxDecoration(
        color: PigeonColors.bgBase(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: PigeonColors.textTertiary(context).withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Pronouns',
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: PigeonColors.textPrimary(context),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Text(
              'Add up to 4 pronouns to your profile so people know how to refer to you.',
              textAlign: TextAlign.center,
              style: GoogleFonts.dmSans(
                fontSize: 13,
                color: PigeonColors.textSecondary(context),
              ),
            ),
          ),
          const Gap(8),
          if (_selectedPronouns.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _selectedPronouns.map((p) => Chip(
                  label: Text(p, style: TextStyle(color: PigeonColors.textPrimary(context))),
                  backgroundColor: PigeonColors.glassFill(context),
                  deleteIcon: Icon(Icons.close, size: 16, color: PigeonColors.textSecondary(context)),
                  onDeleted: () {
                    setState(() => _selectedPronouns.remove(p));
                  },
                )).toList(),
              ),
            ),
          const Gap(12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: GlassInputField(
              controller: _searchController,
              hintText: 'Search for pronouns...',
              prefixIcon: Icon(Icons.search, color: PigeonColors.textTertiary(context)),
              onChanged: (_) => setState(() {}),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: _filteredPronouns.length,
              itemBuilder: (context, index) {
                final p = _filteredPronouns[index];
                final isSelected = _selectedPronouns.contains(p);
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                  title: Text(p, style: TextStyle(color: PigeonColors.textPrimary(context))),
                  trailing: isSelected ? Icon(Icons.check, color: PigeonColors.primaryBlue(context)) : null,
                  onTap: () {
                    setState(() {
                      if (isSelected) {
                        _selectedPronouns.remove(p);
                      } else {
                        if (_selectedPronouns.length < 4) {
                          _selectedPronouns.add(p);
                          _searchController.clear();
                        }
                      }
                    });
                  },
                );
              },
            ),
          ),
          Container(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 16, left: 20, right: 20, top: 16),
            decoration: BoxDecoration(
              color: PigeonColors.bgBase(context),
              border: Border(top: BorderSide(color: PigeonColors.glassBorder(context))),
            ),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: PigeonColors.primaryBlue(context),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                ),
                onPressed: () => Navigator.pop(context, _selectedPronouns),
                child: const Text('Save', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LocationSelector extends StatefulWidget {
  const _LocationSelector();

  @override
  State<_LocationSelector> createState() => _LocationSelectorState();
}

class _LocationSelectorState extends State<_LocationSelector> {
  final TextEditingController _searchController = TextEditingController();
  
  static const List<String> _indianLocations = [
    'Agartala, Tripura', 'Agra, Uttar Pradesh', 'Ahmedabad, Gujarat', 'Ahmednagar, Maharashtra', 'Aizawl, Mizoram', 'Ajmer, Rajasthan', 'Akola, Maharashtra', 'Alappuzha, Kerala', 'Aligarh, Uttar Pradesh', 'Allahabad, Uttar Pradesh', 'Alwar, Rajasthan', 'Ambala, Haryana', 'Ambernath, Maharashtra', 'Ambattur, Tamil Nadu', 'Amravati, Maharashtra', 'Amreli, Gujarat', 'Amritsar, Punjab', 'Amroha, Uttar Pradesh', 'Anand, Gujarat', 'Anantapur, Andhra Pradesh', 'Ananthapur, Andhra Pradesh', 'Anjar, Gujarat', 'Ankleshwar, Gujarat', 'Arrah, Bihar', 'Asansol, West Bengal', 'Aurangabad, Maharashtra', 'Avadi, Tamil Nadu',
    'Bahraich, Uttar Pradesh', 'Bally, West Bengal', 'Bangalore, Karnataka', 'Baranagar, West Bengal', 'Barasat, West Bengal', 'Bardhaman, West Bengal', 'Bareilly, Uttar Pradesh', 'Bathinda, Punjab', 'Begusarai, Bihar', 'Belgaum, Karnataka', 'Bellary, Karnataka', 'Berhampore, West Bengal', 'Berhampur, Odisha', 'Bettiah, Bihar', 'Bhagalpur, Bihar', 'Bhalswa Jahangir Pur, Delhi', 'Bharatpur, Rajasthan', 'Bharuch, Gujarat', 'Bhatpara, West Bengal', 'Bhavnagar, Gujarat', 'Bhilai, Chhattisgarh', 'Bhilwara, Rajasthan', 'Bhimavaram, Andhra Pradesh', 'Bhind, Madhya Pradesh', 'Bhiwandi, Maharashtra', 'Bhiwani, Haryana', 'Bhopal, Madhya Pradesh', 'Bhubaneswar, Odisha', 'Bhuj, Gujarat', 'Bidar, Karnataka', 'Bidhannagar, West Bengal', 'Bihar Sharif, Bihar', 'Bijapur, Karnataka', 'Bikaner, Rajasthan', 'Bilaspur, Chhattisgarh', 'Bokaro, Jharkhand', 'Botad, Gujarat', 'Bulandshahr, Uttar Pradesh', 'Burhanpur, Madhya Pradesh', 'Buxar, Bihar',
    'Chandigarh, Chandigarh', 'Chandrapur, Maharashtra', 'Chapra, Bihar', 'Chennai, Tamil Nadu', 'Chinsurah, West Bengal', 'Chittoor, Andhra Pradesh', 'Coimbatore, Tamil Nadu', 'Cuttack, Odisha', 'Dahod, Gujarat', 'Danapur, Bihar', 'Darbhanga, Bihar', 'Davanagere, Karnataka', 'Deesa, Gujarat', 'Dehradun, Uttarakhand', 'Dehri, Bihar', 'Delhi, NCR', 'Deoghar, Jharkhand', 'Dewas, Madhya Pradesh', 'Dhanbad, Jharkhand', 'Dharmavaram, Andhra Pradesh', 'Dholka, Gujarat', 'Dhule, Maharashtra', 'Dibrugarh, Assam', 'Dindigul, Tamil Nadu', 'Durg, Chhattisgarh', 'Durgapur, West Bengal',
    'Eluru, Andhra Pradesh', 'Erode, Tamil Nadu', 'Etawah, Uttar Pradesh', 'Faridabad, Haryana', 'Farrukhabad, Uttar Pradesh', 'Fatehpur, Uttar Pradesh', 'Firozabad, Uttar Pradesh', 'Gandhidham, Gujarat', 'Gandhinagar, Gujarat', 'Gaya, Bihar', 'Ghaziabad, Uttar Pradesh', 'Gondal, Gujarat', 'Gopalpur, West Bengal', 'Gudivada, Andhra Pradesh', 'Gulbarga, Karnataka', 'Guna, Madhya Pradesh', 'Guntakal, Andhra Pradesh', 'Guntur, Andhra Pradesh', 'Guwahati, Assam', 'Gwalior, Madhya Pradesh',
    'Hajipur, Bihar', 'Haldia, West Bengal', 'Hapur, Uttar Pradesh', 'Haridwar, Uttarakhand', 'Hazaribagh, Jharkhand', 'Hindupur, Andhra Pradesh', 'Hospet, Karnataka', 'Howrah, West Bengal', 'Hubli-Dharwad, Karnataka', 'Hyderabad, Telangana', 'Ichalkaranji, Maharashtra', 'Imphal, Manipur', 'Indore, Madhya Pradesh', 'Jabalpur, Madhya Pradesh', 'Jaipur, Rajasthan', 'Jalandhar, Punjab', 'Jalgaon, Maharashtra', 'Jalna, Maharashtra', 'Jamalpur, Bihar', 'Jammu, Jammu and Kashmir', 'Jamnagar, Gujarat', 'Jamshedpur, Jharkhand', 'Jaunpur, Uttar Pradesh', 'Jetpur, Gujarat', 'Jhansi, Uttar Pradesh', 'Jodhpur, Rajasthan', 'Jorhat, Assam', 'Junagadh, Gujarat',
    'Kadapa, Andhra Pradesh', 'Kakinada, Andhra Pradesh', 'Kalyan-Dombivli, Maharashtra', 'Kamarhati, West Bengal', 'Kanpur, Uttar Pradesh', 'Karawal Nagar, Delhi', 'Karimnagar, Telangana', 'Karnal, Haryana', 'Katihar, Bihar', 'Katni, Madhya Pradesh', 'Khammam, Telangana', 'Khandwa, Madhya Pradesh', 'Kharagpur, West Bengal', 'Kirari Suleman Nagar, Delhi', 'Kishanganj, Bihar', 'Kochi, Kerala', 'Kolhapur, Maharashtra', 'Kolkata, West Bengal', 'Kollam, Kerala', 'Korba, Chhattisgarh', 'Kota, Rajasthan', 'Kottayam, Kerala', 'Kozhikode, Kerala', 'Kulti, West Bengal', 'Kurnool, Andhra Pradesh',
    'Latur, Maharashtra', 'Loni, Uttar Pradesh', 'Lucknow, Uttar Pradesh', 'Ludhiana, Punjab', 'Machilipatnam, Andhra Pradesh', 'Madanapalle, Andhra Pradesh', 'Madhyamgram, West Bengal', 'Madurai, Tamil Nadu', 'Mahesana, Gujarat', 'Maheshtala, West Bengal', 'Mahbubnagar, Telangana', 'Malda, West Bengal', 'Malegaon, Maharashtra', 'Mangalore, Karnataka', 'Mango, Jharkhand', 'Mathura, Uttar Pradesh', 'Mau, Uttar Pradesh', 'Meerut, Uttar Pradesh', 'Mira-Bhayandar, Maharashtra', 'Mirzapur, Uttar Pradesh', 'Moradabad, Uttar Pradesh', 'Morbi, Gujarat', 'Morena, Madhya Pradesh', 'Motihari, Bihar', 'Mumbai, Maharashtra', 'Munger, Bihar', 'Muzaffarnagar, Uttar Pradesh', 'Muzaffarpur, Bihar', 'Mysore, Karnataka',
    'Nadiad, Gujarat', 'Nagaon, Assam', 'Nagercoil, Tamil Nadu', 'Nagpur, Maharashtra', 'Naihati, West Bengal', 'Nalgonda, Telangana', 'Nanded, Maharashtra', 'Nandyal, Andhra Pradesh', 'Nangloi Jat, Delhi', 'Nashik, Maharashtra', 'Navi Mumbai, Maharashtra', 'Navsari, Gujarat', 'Nellore, Andhra Pradesh', 'New Delhi, Delhi', 'Nizamabad, Telangana', 'Noida, Uttar Pradesh', 'North Dumdum, West Bengal', 'Ongole, Andhra Pradesh', 'Orai, Uttar Pradesh', 'Ozhukarai, Puducherry',
    'Palanpur, Gujarat', 'Pali, Rajasthan', 'Pallavaram, Tamil Nadu', 'Panchkula, Haryana', 'Panihati, West Bengal', 'Panipat, Haryana', 'Panvel, Maharashtra', 'Parbhani, Maharashtra', 'Patan, Gujarat', 'Patiala, Punjab', 'Patna, Bihar', 'Pimpri-Chinchwad, Maharashtra', 'Porbandar, Gujarat', 'Proddatur, Andhra Pradesh', 'Puducherry, Puducherry', 'Pune, Maharashtra', 'Purnia, Bihar', 'Raebareli, Uttar Pradesh', 'Raichur, Karnataka', 'Raiganj, West Bengal', 'Raipur, Chhattisgarh', 'Rajahmundry, Andhra Pradesh', 'Rajkot, Gujarat', 'Rajpur Sonarpur, West Bengal', 'Ramagundam, Telangana', 'Rampur, Uttar Pradesh', 'Ranchi, Jharkhand', 'Ratlam, Madhya Pradesh', 'Rewa, Madhya Pradesh', 'Rohtak, Haryana', 'Rourkela, Odisha',
    'Sagar, Madhya Pradesh', 'Saharanpur, Uttar Pradesh', 'Saharsa, Bihar', 'Salem, Tamil Nadu', 'Sambalpur, Odisha', 'Sambhal, Uttar Pradesh', 'Sangli-Miraj & Kupwad, Maharashtra', 'Sasaram, Bihar', 'Satara, Maharashtra', 'Satna, Madhya Pradesh', 'Secunderabad, Telangana', 'Serampore, West Bengal', 'Shahjahanpur, Uttar Pradesh', 'Shimla, Himachal Pradesh', 'Shivamogga, Karnataka', 'Shivpuri, Madhya Pradesh', 'Sikar, Rajasthan', 'Silchar, Assam', 'Siliguri, West Bengal', 'Singrauli, Madhya Pradesh', 'Sirsa, Haryana', 'Solapur, Maharashtra', 'Sonipat, Haryana', 'South Dumdum, West Bengal', 'Sri Ganganagar, Rajasthan', 'Srinagar, Jammu and Kashmir', 'Sultan Pur Majra, Delhi', 'Surat, Gujarat', 'Surendranagar Dudhrej, Gujarat',
    'Tadipatri, Andhra Pradesh', 'Tenali, Andhra Pradesh', 'Thane, Maharashtra', 'Thanjavur, Tamil Nadu', 'Thiruvananthapuram, Kerala', 'Thoothukudi, Tamil Nadu', 'Thrissur, Kerala', 'Tiruchirappalli, Tamil Nadu', 'Tirunelveli, Tamil Nadu', 'Tirupati, Andhra Pradesh', 'Tiruvottiyur, Tamil Nadu', 'Tumkur, Karnataka', 'Udaipur, Rajasthan', 'Udupi, Karnataka', 'Ujjain, Madhya Pradesh', 'Ulhasnagar, Maharashtra', 'Uluberia, West Bengal', 'Unnao, Uttar Pradesh', 'Vadodara, Gujarat', 'Valsad, Gujarat', 'Vapi, Gujarat', 'Varanasi, Uttar Pradesh', 'Vasai-Virar, Maharashtra', 'Vellore, Tamil Nadu', 'Vijayawada, Andhra Pradesh', 'Vijayanagaram, Andhra Pradesh', 'Visakhapatnam, Andhra Pradesh', 'Warangal, Telangana', 'Yamunanagar, Haryana'
  ];

  List<String> get _filteredLocations {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _indianLocations;
    return _indianLocations.where((loc) => loc.toLowerCase().contains(query)).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim();
    final items = _filteredLocations;
    final showCustomOption = query.isNotEmpty && !items.any((l) => l.toLowerCase() == query.toLowerCase());

    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: BoxDecoration(
        color: PigeonColors.bgBase(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: PigeonColors.textTertiary(context).withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Location',
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: PigeonColors.textPrimary(context),
              ),
            ),
          ),
          const Gap(16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: GlassInputField(
              controller: _searchController,
              hintText: 'Search location...',
              prefixIcon: Icon(Icons.search, color: PigeonColors.textTertiary(context)),
              onChanged: (_) => setState(() {}),
            ),
          ),
          const Gap(8),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: items.length + (showCustomOption ? 2 : 1), 
              itemBuilder: (context, index) {
                if (showCustomOption && index == 0) {
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                    leading: Icon(Icons.add_location_alt_outlined, color: PigeonColors.primaryBlue(context)),
                    title: Text('Use "$query"', style: TextStyle(color: PigeonColors.primaryBlue(context))),
                    onTap: () => Navigator.pop(context, query),
                  );
                }
                final localIndex = showCustomOption ? index - 1 : index;
                if (localIndex == items.length) {
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                    leading: Icon(Icons.public_rounded, color: PigeonColors.textSecondary(context)),
                    title: Text('Others', style: TextStyle(color: PigeonColors.textSecondary(context))),
                    onTap: () => Navigator.pop(context, 'Others'),
                  );
                }
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                  leading: Icon(Icons.location_on_outlined, color: PigeonColors.textSecondary(context)),
                  title: Text(items[localIndex], style: TextStyle(color: PigeonColors.textPrimary(context))),
                  onTap: () => Navigator.pop(context, items[localIndex]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
