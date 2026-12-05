import 'package:barbearia_pacheco/core/utils/error_messages.dart';
import 'package:barbearia_pacheco/core/widgets/branding_images.dart';
import 'package:barbearia_pacheco/features/auth/data/auth_repository.dart';
import 'package:barbearia_pacheco/features/auth/models/user_model.dart';
import 'package:barbearia_pacheco/features/auth/widgets/modal_edit_name.dart';
import 'package:barbearia_pacheco/features/config/controllers/branding_cubit.dart';
import 'package:barbearia_pacheco/features/config/data/device_gallery_image_picker.dart';
import 'package:barbearia_pacheco/features/config/data/gallery_image.dart';
import 'package:barbearia_pacheco/features/config/data/media_repository.dart';
import 'package:barbearia_pacheco/features/config/models/shop_branding.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum _MediaKind { avatar, logo, background }

class ManageBarberScreen extends StatefulWidget {
  final GalleryImagePicker? galleryPicker;

  const ManageBarberScreen({super.key, this.galleryPicker});

  @override
  State<ManageBarberScreen> createState() => _ManageBarberScreenState();
}

class _ManageBarberScreenState extends State<ManageBarberScreen> {
  UserModel? _currentUser;
  bool _isLoading = true;
  bool _isSaving = false;
  _MediaKind? _uploading;
  late final GalleryImagePicker _gallery;

  @override
  void initState() {
    super.initState();
    _gallery = widget.galleryPicker ?? DeviceGalleryImagePicker();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);
    try {
      final user = await context.read<AuthRepository>().getCurrentUser();
      if (mounted) {
        setState(() {
          _currentUser = user;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _toggleActive(bool value) async {
    final user = _currentUser;
    if (user == null) return;

    setState(() => _isSaving = true);
    try {
      await context.read<AuthRepository>().updateActiveStatus(
        userId: user.id,
        isActive: value,
      );
      if (mounted) {
        setState(() {
          _currentUser = user.copyWith(isActive: value);
        });
      }
    } catch (_) {
      _showMessage('Erro ao atualizar disponibilidade.', error: true);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _openEditNameModal() {
    final user = _currentUser;
    if (user == null) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF141414),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => ModalEditName(
        currentName: user.name,
        onSave: (newName) async {
          try {
            await this.context.read<AuthRepository>().updateName(
              userId: user.id,
              newName: newName,
            );
            await _loadProfile();
          } catch (error) {
            _showMessage(error.toString(), error: true);
          }
        },
      ),
    );
  }

  Future<void> _changeImage(_MediaKind kind) async {
    if (_uploading != null) return;
    final user = _currentUser;
    if (user == null) return;

    final GalleryImage? image;
    try {
      image = await _gallery.pick();
    } catch (error) {
      _showMessage(userFacingError(error), error: true);
      return;
    }
    if (image == null || !mounted) return;

    setState(() => _uploading = kind);
    try {
      final media = context.read<MediaRepository>();
      switch (kind) {
        case _MediaKind.avatar:
          final url = await media.uploadAvatar(
            userId: user.id,
            bytes: image.bytes,
            mimeType: image.mimeType,
          );
          if (mounted) {
            setState(() => _currentUser = user.copyWith(avatarUrl: url));
          }
          _showMessage('Foto de perfil atualizada.');
        case _MediaKind.logo:
          final branding = await media.uploadLogo(
            bytes: image.bytes,
            mimeType: image.mimeType,
          );
          if (mounted) context.read<BrandingCubit>().replace(branding);
          _showMessage('Logo atualizada.');
        case _MediaKind.background:
          final branding = await media.uploadBackground(
            bytes: image.bytes,
            mimeType: image.mimeType,
          );
          if (mounted) context.read<BrandingCubit>().replace(branding);
          _showMessage('Foto de fundo atualizada.');
      }
    } catch (error) {
      _showMessage(userFacingError(error), error: true);
    } finally {
      if (mounted) setState(() => _uploading = null);
    }
  }

  void _showMessage(String message, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.redAccent : Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double textScale = MediaQuery.textScaleFactorOf(context);
    final ShopBranding branding = context.watch<BrandingCubit>().state;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF141414),
        automaticallyImplyLeading: false,
        title: const Text(
          "Configurações",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.account_circle_outlined,
              color: Colors.white,
            ),
            onPressed: () {
              Navigator.pushNamed(context, '/profile');
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.amber))
          : _currentUser == null
          ? const Center(
              child: Text(
                "Não foi possível carregar seu perfil.",
                style: TextStyle(color: Colors.white54),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Center(
                  child: GestureDetector(
                    onTap: _uploading == null
                        ? () => _changeImage(_MediaKind.avatar)
                        : null,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        AvatarPhoto(url: _currentUser!.avatarUrl, radius: 48),
                        Positioned(
                          right: -2,
                          bottom: -2,
                          child: CircleAvatar(
                            radius: 16,
                            backgroundColor: Colors.amber,
                            child: _uploading == _MediaKind.avatar
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.black,
                                    ),
                                  )
                                : const Icon(
                                    Icons.camera_alt,
                                    size: 16,
                                    color: Colors.black,
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  _currentUser!.name,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: (22.0 / textScale).clamp(18.0, 26.0),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _currentUser!.email,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white54, fontSize: 14),
                ),
                const SizedBox(height: 32),
                Material(
                  color: const Color(0xFF141414),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: Colors.white10),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        "Disponível para agendamentos",
                        style: TextStyle(color: Colors.white),
                      ),
                      subtitle: Text(
                        _currentUser!.isActive
                            ? "Clientes podem te escolher na agenda"
                            : "Você não aparece na lista de barbeiros",
                        style: const TextStyle(color: Colors.white54),
                      ),
                      value: _currentUser!.isActive,
                      activeThumbColor: Colors.amber,
                      onChanged: _isSaving ? null : _toggleActive,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _optionTile(
                  icon: Icons.edit_outlined,
                  title: "Alterar nome",
                  onTap: _openEditNameModal,
                ),
                const SizedBox(height: 12),
                _optionTile(
                  icon: Icons.people_outline,
                  title: "Clientes",
                  subtitle: "Ver cadastros e tornar um cliente barbeiro",
                  onTap: () => Navigator.pushNamed(context, '/clients'),
                ),
                const SizedBox(height: 24),
                const Text(
                  "Aparência",
                  style: TextStyle(
                    color: Colors.white70,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                _optionTile(
                  title: "Alterar foto de perfil",
                  subtitle: "Visível quando o cliente escolhe o barbeiro",
                  preview: AvatarPhoto(
                    url: _currentUser!.avatarUrl,
                    radius: 18,
                  ),
                  busy: _uploading == _MediaKind.avatar,
                  onTap: () => _changeImage(_MediaKind.avatar),
                ),
                const SizedBox(height: 12),
                _optionTile(
                  title: "Alterar logo do app",
                  subtitle: "Aparece na tela inicial, no login e no cadastro",
                  preview: _imagePreview(
                    url: branding.logoUrl,
                    asset: 'assets/images/barbearia_logo.png',
                  ),
                  busy: _uploading == _MediaKind.logo,
                  onTap: () => _changeImage(_MediaKind.logo),
                ),
                const SizedBox(height: 12),
                _optionTile(
                  title: "Alterar foto de fundo",
                  subtitle: "Fundo da tela inicial, do login e do cadastro",
                  preview: _imagePreview(
                    url: branding.backgroundUrl,
                    asset: 'assets/images/barbearia_bg.png',
                  ),
                  busy: _uploading == _MediaKind.background,
                  onTap: () => _changeImage(_MediaKind.background),
                ),
                const SizedBox(height: 12),
                _optionTile(
                  icon: Icons.person_outline,
                  title: "Meu perfil",
                  onTap: () => Navigator.pushNamed(context, '/profile'),
                ),
              ],
            ),
    );
  }

  Widget _imagePreview({required String? url, required String asset}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: 36,
        height: 36,
        child: url == null || url.isEmpty
            ? Image.asset(asset, fit: BoxFit.cover)
            : Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) =>
                    Image.asset(asset, fit: BoxFit.cover),
              ),
      ),
    );
  }

  Widget _optionTile({
    IconData? icon,
    Widget? preview,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
    bool busy = false,
  }) {
    return ListTile(
      enabled: _uploading == null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Colors.white10),
      ),
      tileColor: const Color(0xFF141414),
      leading: preview ?? Icon(icon, color: Colors.white70),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      subtitle: subtitle == null
          ? null
          : Text(subtitle, style: const TextStyle(color: Colors.white54)),
      trailing: busy
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.amber,
              ),
            )
          : const Icon(Icons.chevron_right, color: Colors.white30),
      onTap: _uploading == null ? onTap : null,
    );
  }
}
