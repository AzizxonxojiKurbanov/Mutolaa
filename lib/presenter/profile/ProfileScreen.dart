import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mutolaa/presenter/auth/LoginScreen.dart';
import 'package:mutolaa/supabase_config.dart';
import 'package:mutolaa/utils/AppColors.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthException, GoTrueClient, UserAttributes;

class ProfileScreen extends StatefulWidget {
  final bool showBackButton;

  const ProfileScreen({super.key, this.showBackButton = true});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _notificationsEnabled = true;
  bool _darkModeEnabled = true;
  bool _isUpdatingName = false;
  String? _editedName;

  @override
  Widget build(BuildContext context) {
    final user = SupabaseConfig.isConfigured
        ? SupabaseConfig.client.auth.currentUser
        : null;
    final email = user?.email ?? 'reader@mutolaa.app';
    final savedName = user?.userMetadata?['full_name']?.toString().trim();
    final userName =
        _editedName ??
        (savedName != null && savedName.isNotEmpty
            ? savedName
            : _userName(email));

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: MyCol.background,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
    );

    return Scaffold(
      backgroundColor: MyCol.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
            child: Column(
              children: [
                _ProfileHeader(
                  email: email,
                  userName: userName,
                  showBackButton: widget.showBackButton,
                  isUpdatingName: _isUpdatingName,
                  onEditName: () => _editName(userName),
                ),
                const SizedBox(height: 18),
                _ProfilePanel(
                  children: [
                    _ProfileInfoRow(title: 'Name', value: userName),
                    _ProfileInfoRow(title: 'Email', value: email),
                    _ProfileSwitchRow(
                      title: 'Notification',
                      icon: Icons.notifications_none_rounded,
                      value: _notificationsEnabled,
                      onChanged: (value) {
                        setState(() {
                          _notificationsEnabled = value;
                        });
                      },
                    ),
                    _ProfileSwitchRow(
                      title: 'Enable Dark Mode',
                      icon: Icons.dark_mode_outlined,
                      value: _darkModeEnabled,
                      onChanged: (value) {
                        setState(() {
                          _darkModeEnabled = value;
                        });
                      },
                    ),
                    _ProfileActionRow(
                      title: 'Log out',
                      icon: Icons.logout_rounded,
                      onTap: _logout,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _logout() async {
    if (SupabaseConfig.isConfigured) {
      await SupabaseConfig.client.auth.signOut();
    }

    if (!mounted) {
      return;
    }

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _editName(String currentName) async {
    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) => _EditNameDialog(initialName: currentName),
    );

    if (newName == null) {
      return;
    }

    if (newName.isEmpty) {
      _showMessage('Name cannot be empty.');
      return;
    }

    if (newName.length > 60) {
      _showMessage('Name must be 60 characters or fewer.');
      return;
    }

    if (newName == currentName) {
      return;
    }

    if (!SupabaseConfig.isConfigured ||
        SupabaseConfig.client.auth.currentUser == null) {
      _showMessage('User session not found.');
      return;
    }

    setState(() {
      _isUpdatingName = true;
    });

    try {
      await _updateName(SupabaseConfig.client.auth, newName);

      if (!mounted) {
        return;
      }

      setState(() {
        _editedName = newName;
      });
      _showMessage('Name updated.');
    } on AuthException catch (error) {
      if (mounted) {
        _showMessage(_nameUpdateError(error));
      }
    } catch (_) {
      if (mounted) {
        _showMessage(
          'Name could not be updated. Check your internet connection and try again.',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUpdatingName = false;
        });
      }
    }
  }

  Future<void> _updateName(GoTrueClient auth, String newName) async {
    var session = auth.currentSession;
    if (session == null) {
      throw const AuthException('User session not found.');
    }

    if (session.isExpired) {
      final response = await auth.refreshSession();
      session = response.session;
      if (session == null) {
        throw const AuthException('User session expired.');
      }
    }

    try {
      await auth.updateUser(UserAttributes(data: {'full_name': newName}));
    } on AuthException catch (error) {
      if (!_isSessionError(error)) {
        rethrow;
      }

      final response = await auth.refreshSession();
      if (response.session == null) {
        rethrow;
      }
      await auth.updateUser(UserAttributes(data: {'full_name': newName}));
    }
  }

  bool _isSessionError(AuthException error) {
    final message = error.message.toLowerCase();
    return message.contains('session') ||
        message.contains('jwt') ||
        message.contains('token');
  }

  String _nameUpdateError(AuthException error) {
    if (_isSessionError(error)) {
      return 'Session expired. Please log in again.';
    }

    final message = error.message.toLowerCase();
    if (message.contains('network') || message.contains('socket')) {
      return 'Internet connection unavailable. Please try again.';
    }

    return 'Name could not be updated. Please try again.';
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _EditNameDialog extends StatefulWidget {
  final String initialName;

  const _EditNameDialog({required this.initialName});

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF121319),
      title: const Text('Edit name', style: TextStyle(color: Colors.white)),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.name,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.done,
        style: const TextStyle(color: Colors.white),
        cursorColor: MyCol.primary,
        onSubmitted: (_) => _save(),
        decoration: InputDecoration(
          labelText: 'Name',
          labelStyle: const TextStyle(color: Color(0xFF8F909B)),
          prefixIcon: const Icon(Icons.person_outline, color: MyCol.primary),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF30313A)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: MyCol.primary),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(
            'Cancel',
            style: TextStyle(color: Color(0xFF8F909B)),
          ),
        ),
        FilledButton(
          onPressed: _save,
          style: FilledButton.styleFrom(
            backgroundColor: MyCol.primary,
            foregroundColor: Colors.black,
          ),
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final String email;
  final String userName;
  final bool showBackButton;
  final bool isUpdatingName;
  final VoidCallback onEditName;

  const _ProfileHeader({
    required this.email,
    required this.userName,
    required this.showBackButton,
    required this.isUpdatingName,
    required this.onEditName,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 34),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2B2418), Color(0xFFF5A623)],
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(22),
          topRight: Radius.circular(22),
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              if (showBackButton)
                _HeaderIconButton(
                  icon: Icons.arrow_back_rounded,
                  onTap: () => Navigator.of(context).pop(),
                )
              else
                const SizedBox(width: 42, height: 42),
              const Expanded(
                child: Text(
                  'Profile',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              _HeaderIconButton(
                icon: isUpdatingName
                    ? Icons.hourglass_top_rounded
                    : Icons.edit_square,
                onTap: isUpdatingName ? () {} : onEditName,
              ),
            ],
          ),
          const SizedBox(height: 44),
          CircleAvatar(
            radius: 58,
            backgroundColor: const Color(0xFF17181D),
            child: CircleAvatar(
              radius: 53,
              backgroundColor: MyCol.background,
              child: Text(
                _initials(userName),
                style: const TextStyle(
                  color: MyCol.primary,
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            userName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            email,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.14),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, color: Colors.white, size: 24),
        ),
      ),
    );
  }
}

class _ProfilePanel extends StatelessWidget {
  final List<Widget> children;

  const _ProfilePanel({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF121319),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF252631)),
      ),
      child: Column(children: children),
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  final String title;
  final String value;

  const _ProfileInfoRow({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return _ProfileRowShell(
      child: Row(
        children: [
          Expanded(child: _RowTitle(title)),
          const SizedBox(width: 14),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: Color(0xFFBDBEC7),
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileActionRow extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const _ProfileActionRow({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: _ProfileRowShell(
        child: Row(
          children: [
            Expanded(child: _RowTitle(title)),
            Icon(icon, color: const Color(0xFF8F909B)),
          ],
        ),
      ),
    );
  }
}

class _ProfileSwitchRow extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ProfileSwitchRow({
    required this.title,
    required this.icon,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return _ProfileRowShell(
      child: Row(
        children: [
          Expanded(child: _RowTitle(title)),
          Icon(icon, color: const Color(0xFF8F909B)),
          const SizedBox(width: 10),
          Switch(
            value: value,
            activeThumbColor: MyCol.primary,
            activeTrackColor: MyCol.primary.withValues(alpha: 0.28),
            inactiveThumbColor: const Color(0xFF8F909B),
            inactiveTrackColor: const Color(0xFF2B2C34),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _ProfileRowShell extends StatelessWidget {
  final Widget child;

  const _ProfileRowShell({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 58),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFF252631))),
      ),
      alignment: Alignment.center,
      child: child,
    );
  }
}

class _RowTitle extends StatelessWidget {
  final String text;

  const _RowTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        color: MyCol.primary,
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

String _userName(String email) {
  final value = email.split('@').first.trim();
  if (value.isEmpty) {
    return 'Reader';
  }

  return value;
}

String _initials(String name) {
  final parts = name
      .split(RegExp(r'[^a-zA-Z0-9]+'))
      .where((part) => part.isNotEmpty)
      .toList();

  if (parts.isEmpty) {
    return 'U';
  }

  if (parts.length == 1) {
    return parts.first.characters.first.toUpperCase();
  }

  return '${parts[0].characters.first}${parts[1].characters.first}'
      .toUpperCase();
}
