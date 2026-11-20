import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../bloc/admin_event/admin_event_bloc.dart';
import '../../bloc/admin_event/admin_event_event.dart';
import '../../bloc/admin_event/admin_event_state.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/auth/auth_state.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/common/state_widgets.dart';
import '../../widgets/event_form/event_form.dart';
import '../../widgets/submission/status_badge.dart';

/// Tambah (eventId == null) atau ubah event oleh admin.
/// Dibungkus BlocProvider<AdminEventBloc> khusus halaman ini (lihat router).
class AdminEventFormPage extends StatefulWidget {
  const AdminEventFormPage({super.key, this.eventId});
  final String? eventId;

  @override
  State<AdminEventFormPage> createState() => _AdminEventFormPageState();
}

class _AdminEventFormPageState extends State<AdminEventFormPage> {
  bool get _isEdit => widget.eventId != null;
  bool _publish = true;

  // Menyimpan data form terakhir agar form tidak hilang saat state berganti
  // (Loading/Error) selama proses simpan.
  AdminEventFormReady? _ready;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AdminEventBloc, AdminEventState>(
      listener: (context, state) {
        final messenger = ScaffoldMessenger.of(context);
        if (state is AdminEventFormReady) {
          setState(() => _ready = state);
        } else if (state is AdminEventSuccess) {
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.message)));
          context.pop();
        } else if (state is AdminEventError && _ready != null) {
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
            ));
        }
      },
      builder: (context, state) {
        final ready = state is AdminEventFormReady ? state : _ready;
        return Scaffold(
          appBar: AppBar(
            title: Text(_isEdit ? 'Ubah Acara' : 'Tambah Acara Baru'),
          ),
          body: ready == null
              ? (state is AdminEventError
                  ? ErrorState(
                      message: state.message,
                      onRetry: () => context.read<AdminEventBloc>().add(
                          AdminEventFormRequested(eventId: widget.eventId)),
                    )
                  : const Center(child: CircularProgressIndicator()))
              : _buildForm(context, ready, state is AdminEventLoading),
        );
      },
    );
  }

  Widget _buildForm(
      BuildContext context, AdminEventFormReady ready, bool saving) {
    final t = Theme.of(context).textTheme;
    final event = ready.event;

    return EventForm(
      key: ValueKey(event?.eventId ?? 'new'),
      categories: ready.categories,
      initial: event,
      loading: saving,
      submitLabel: _isEdit
          ? 'Simpan Perubahan'
          : (_publish ? 'Simpan & Publikasikan' : 'Simpan sebagai Draft'),
      intro: _isEdit
          ? 'Perubahan langsung tampil di aplikasi mahasiswa bila acara sudah '
              'dipublikasikan.'
          : 'Lengkapi informasi acara. Acara yang dipublikasikan langsung '
              'tampil di aplikasi mahasiswa.',
      extraFields: [
        const SizedBox(height: 20),
        if (_isEdit && event != null)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Status saat ini. Ubah status lewat menu Persetujuan.',
                    style: t.bodySmall?.copyWith(color: AppColors.textSecondary),
                  ),
                ),
                const SizedBox(width: 8),
                StatusBadge(status: event.status),
              ],
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: SwitchListTile(
              value: _publish,
              onChanged: saving ? null : (v) => setState(() => _publish = v),
              title: const Text('Publikasikan langsung'),
              subtitle: const Text(
                  'Matikan untuk menyimpan sebagai draft (status menunggu, '
                  'muncul di Persetujuan).'),
            ),
          ),
      ],
      onSubmit: (data) {
        final bloc = context.read<AdminEventBloc>();
        if (_isEdit && event != null) {
          bloc.add(AdminEventUpdateRequested(original: event, data: data));
          return;
        }
        final auth = context.read<AuthBloc>().state;
        if (auth is! AuthAuthenticated) return;
        bloc.add(AdminEventCreateRequested(
          data: data,
          publish: _publish,
          adminUid: auth.user.uid,
        ));
      },
    );
  }
}
