import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../bloc/organizer/organizer_bloc.dart';
import '../../bloc/organizer/organizer_event.dart';
import '../../bloc/organizer/organizer_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/cloudinary_url.dart';
import '../../data/models/user_model.dart';
import '../../router/app_routes.dart';
import '../../widgets/common/adaptive_layout.dart';
import '../../widgets/common/state_widgets.dart';
import '../../widgets/event/event_list_skeleton.dart';

/// Tab "Penyelenggara": direktori organisasi/penyelenggara kegiatan.
class OrganizersPage extends StatelessWidget {
  const OrganizersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<OrganizerBloc, OrganizerState>(
          builder: (context, state) {
            if (state is OrganizerLoaded) return _Content(state: state);
            if (state is OrganizerError) {
              return ErrorState(
                message: state.message,
                onRetry: () => context
                    .read<OrganizerBloc>()
                    .add(const OrganizersFetchRequested()),
              );
            }
            return const EventListSkeleton();
          },
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.state});
  final OrganizerLoaded state;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final items = state.filtered;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Penyelenggara',
                  style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
              Text('Kenali organisasi dan penyelenggara kegiatan di UNESA',
                  style: t.bodySmall?.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 14),
              TextField(
                onChanged: (v) => context
                    .read<OrganizerBloc>()
                    .add(OrganizersSearchChanged(v)),
                decoration: const InputDecoration(
                  hintText: 'Cari penyelenggara',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? EmptyState(
                  title: state.organizers.isEmpty
                      ? 'Belum Ada Penyelenggara'
                      : 'Penyelenggara Tidak Ditemukan',
                  message: state.organizers.isEmpty
                      ? 'Akun penyelenggara ditambahkan oleh admin.'
                      : 'Coba kata kunci lain.',
                  icon: Icons.groups_outlined,
                )
              : AdaptiveCardList<UserModel>(
                  items: items,
                  minItemWidth: 340,
                  spacing: 10,
                  itemBuilder: (context, u) => _OrganizerCard(user: u),
                ),
        ),
      ],
    );
  }
}

class _OrganizerCard extends StatelessWidget {
  const _OrganizerCard({required this.user});
  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final photo = user.photoUrl;
    final hasPhoto = photo != null && photo.isNotEmpty;
    final initial = user.fullName.isNotEmpty
        ? user.fullName.characters.first.toUpperCase()
        : '?';

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push(Routes.organizerProfilePath(user.uid)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.accent.withValues(alpha: 0.25),
                backgroundImage: hasPhoto
                    ? NetworkImage(CloudinaryUrl.avatar(photo, size: 128))
                    : null,
                child: hasPhoto
                    ? null
                    : Text(initial,
                        style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.fullName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: t.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text('Penyelenggara',
                        style: t.bodySmall
                            ?.copyWith(color: AppColors.textSecondary)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
