import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../bloc/profile/profile_bloc.dart';
import '../../bloc/profile/profile_event.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/cloudinary_url.dart';
import '../../core/utils/poster_validator.dart';
import '../../data/models/user_model.dart';
import '../common/app_dialog.dart';

/// Avatar pengguna dengan tombol kamera untuk mengganti foto.
/// Butuh ProfileBloc di atasnya (lihat router).
class ProfileAvatarEditor extends StatelessWidget {
  const ProfileAvatarEditor({super.key, required this.user, this.radius = 46});

  final UserModel user;
  final double radius;

  Future<void> _pick(BuildContext context) async {
    final bloc = context.read<ProfileBloc>();
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024, // kompresi: batasi dimensi
      imageQuality: 85, // kompresi: kualitas JPEG
    );
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    final problem = PosterValidator.validate(bytes);
    if (problem != null) {
      if (context.mounted) {
        showErrorDialog(context, title: 'Foto Tidak Valid', message: problem);
      }
      return;
    }
    bloc.add(ProfilePhotoSelected(bytes));
  }

  @override
  Widget build(BuildContext context) {
    final photo = user.photoUrl;
    final hasPhoto = photo != null && photo.isNotEmpty;
    final initial = user.fullName.isNotEmpty
        ? user.fullName.characters.first.toUpperCase()
        : '?';

    return Semantics(
      button: true,
      label: 'Ganti foto profil',
      child: SizedBox(
        width: radius * 2 + 8,
        height: radius * 2 + 8,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            InkWell(
              customBorder: const CircleBorder(),
              onTap: () => _pick(context),
              child: CircleAvatar(
                radius: radius,
                backgroundColor: AppColors.accent.withValues(alpha: 0.25),
                backgroundImage: hasPhoto
                    ? NetworkImage(
                        CloudinaryUrl.avatar(photo, size: (radius * 6).round()))
                    : null,
                child: hasPhoto
                    ? null
                    : Text(
                        initial,
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary),
                      ),
              ),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: Material(
                color: AppColors.primary,
                shape: const CircleBorder(
                    side: BorderSide(color: Colors.white, width: 2)),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => _pick(context),
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(Icons.camera_alt_rounded,
                        size: 16, color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
