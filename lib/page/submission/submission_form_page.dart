import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/auth/auth_state.dart';
import '../../bloc/event/event_bloc.dart';
import '../../bloc/event/event_state.dart';
import '../../bloc/submission/submission_bloc.dart';
import '../../bloc/submission/submission_event.dart';
import '../../bloc/submission/submission_state.dart';
import '../../core/constants/cloudinary_config.dart';
import '../../core/constants/default_categories.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/poster_validator.dart';
import '../../core/utils/validators.dart';
import '../../data/models/category_model.dart';
import '../../data/models/submission_draft.dart';
import '../../router/app_routes.dart';
import '../../widgets/submission/picker_field.dart';
import '../../widgets/submission/poster_picker.dart';

class SubmissionFormPage extends StatefulWidget {
  const SubmissionFormPage({super.key});

  @override
  State<SubmissionFormPage> createState() => _SubmissionFormPageState();
}

class _SubmissionFormPageState extends State<SubmissionFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _organizer = TextEditingController();
  final _location = TextEditingController();
  final _quota = TextEditingController();
  final _url = TextEditingController();
  final _dateText = TextEditingController();
  final _startText = TextEditingController();
  final _endText = TextEditingController();
  final _deadlineText = TextEditingController();

  final _picker = ImagePicker();
  String? _categoryId;
  DateTime? _eventDate;
  DateTime? _deadline;
  TimeOfDay? _start;
  TimeOfDay? _end;
  Uint8List? _posterBytes;
  String? _posterError;

  @override
  void dispose() {
    for (final c in [
      _title,
      _description,
      _organizer,
      _location,
      _quota,
      _url,
      _dateText,
      _startText,
      _endText,
      _deadlineText,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickPoster() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600, // kompresi: batasi dimensi
      imageQuality: 85, // kompresi: kualitas JPEG
    );
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    final error = PosterValidator.validate(bytes);
    if (!mounted) return;
    setState(() {
      _posterBytes = error == null ? bytes : null;
      _posterError = error;
    });
  }

  Future<DateTime?> _pickDate({DateTime? initial, DateTime? last}) {
    final now = DateTime.now();
    final first = DateTime(now.year, now.month, now.day);
    var init = initial ?? first;
    if (init.isBefore(first)) init = first;
    return showDatePicker(
      context: context,
      initialDate: init,
      firstDate: first,
      lastDate: last ?? first.add(const Duration(days: 365 * 2)),
      locale: const Locale('id', 'ID'),
    );
  }

  Future<void> _chooseEventDate() async {
    final d = await _pickDate(initial: _eventDate);
    if (d == null) return;
    setState(() {
      _eventDate = d;
      _dateText.text = AppDateFormat.date(d);
    });
  }

  Future<void> _chooseDeadline() async {
    final d = await _pickDate(initial: _deadline, last: _eventDate);
    if (d == null) return;
    setState(() {
      _deadline = DateTime(d.year, d.month, d.day, 23, 59);
      _deadlineText.text = AppDateFormat.date(d);
    });
  }

  Future<void> _chooseTime({required bool isStart}) async {
    final t = await showTimePicker(
      context: context,
      initialTime: (isStart ? _start : _end) ??
          const TimeOfDay(hour: 9, minute: 0),
    );
    if (t == null) return;
    setState(() {
      if (isStart) {
        _start = t;
        _startText.text = AppDateFormat.time(t);
      } else {
        _end = t;
        _endText.text = AppDateFormat.time(t);
      }
    });
  }

  String? _validateEnd(String? v) {
    if (v == null || v.isEmpty) return 'Wajib diisi';
    if (_start != null && _end != null) {
      final s = _start!.hour * 60 + _start!.minute;
      final e = _end!.hour * 60 + _end!.minute;
      if (e <= s) return 'Harus setelah waktu mulai';
    }
    return null;
  }

  String? _validateDeadline(String? v) {
    if (v == null || v.isEmpty) return 'Batas pendaftaran wajib diisi';
    if (_deadline != null &&
        _eventDate != null &&
        _deadline!.isAfter(
            DateTime(_eventDate!.year, _eventDate!.month, _eventDate!.day, 23, 59))) {
      return 'Tidak boleh setelah tanggal acara';
    }
    return null;
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    final formOk = _formKey.currentState!.validate();
    if (_posterBytes == null) {
      setState(() => _posterError ??= 'Poster event wajib diunggah.');
    }
    if (!formOk || _posterBytes == null) return;

    final auth = context.read<AuthBloc>().state;
    if (auth is! AuthAuthenticated) return;

    context.read<SubmissionBloc>().add(SubmissionCreateRequested(
          SubmissionDraft(
            userId: auth.user.uid,
            title: _title.text,
            description: _description.text,
            categoryId: _categoryId!,
            organizer: _organizer.text,
            eventDate: _eventDate!,
            startTime: AppDateFormat.time(_start!),
            endTime: AppDateFormat.time(_end!),
            location: _location.text,
            quota: int.parse(_quota.text.trim()),
            registrationDeadline: _deadline!,
            registrationUrl: _url.text,
            posterBytes: _posterBytes!,
          ),
        ));
  }

  @override
  Widget build(BuildContext context) {
    final eventState = context.watch<EventBloc>().state;
    final List<CategoryModel> categories =
        eventState is EventLoaded && eventState.categories.isNotEmpty
            ? eventState.categories
            : defaultCategories;
    final t = Theme.of(context).textTheme;

    return BlocConsumer<SubmissionBloc, SubmissionState>(
      listener: (context, state) {
        final messenger = ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar();
        if (state is SubmissionSuccess) {
          messenger.showSnackBar(const SnackBar(
              content: Text(
                  'Pengajuan terkirim! Menunggu pemeriksaan admin.')));
          context.pushReplacement(Routes.submissionStatus);
        } else if (state is SubmissionError) {
          messenger.showSnackBar(SnackBar(
            content: Text(state.message),
            backgroundColor: AppColors.error,
          ));
        }
      },
      builder: (context, state) {
        final loading = state is SubmissionLoading;
        return Scaffold(
          appBar: AppBar(title: const Text('Ajukan Event')),
          body: AbsorbPointer(
            absorbing: loading,
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                children: [
                  if (!CloudinaryConfig.isConfigured) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Cloudinary belum dikonfigurasi, upload poster akan '
                        'gagal. Isi cloud name & upload preset lalu jalankan '
                        'ulang aplikasi sepenuhnya.',
                        style: TextStyle(color: AppColors.error, fontSize: 12),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Text(
                    'Isi informasi event dengan lengkap. Event akan tampil '
                    'setelah disetujui admin.',
                    style: t.bodySmall
                        ?.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  PosterPicker(
                    bytes: _posterBytes,
                    error: _posterError,
                    onPick: _pickPoster,
                    enabled: !loading,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _title,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                    validator: (v) =>
                        Validators.requiredField(v, 'Nama event'),
                    decoration: const InputDecoration(
                      labelText: 'Nama Event',
                      prefixIcon: Icon(Icons.title_rounded),
                    ),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    value: _categoryId,
                    isExpanded: true,
                    validator: (v) =>
                        v == null ? 'Kategori wajib dipilih' : null,
                    onChanged: (v) => setState(() => _categoryId = v),
                    decoration: const InputDecoration(
                      labelText: 'Kategori',
                      prefixIcon: Icon(Icons.category_outlined),
                    ),
                    items: [
                      for (final c in categories)
                        DropdownMenuItem(
                            value: c.categoryId, child: Text(c.name)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _organizer,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    validator: (v) =>
                        Validators.requiredField(v, 'Nama penyelenggara'),
                    decoration: const InputDecoration(
                      labelText: 'Nama Penyelenggara',
                      prefixIcon: Icon(Icons.apartment_rounded),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _description,
                    minLines: 4,
                    maxLines: 8,
                    textCapitalization: TextCapitalization.sentences,
                    validator: (v) {
                      final empty = Validators.requiredField(v, 'Deskripsi');
                      if (empty != null) return empty;
                      return v!.trim().length < 20
                          ? 'Deskripsi minimal 20 karakter'
                          : null;
                    },
                    decoration: const InputDecoration(
                      labelText: 'Deskripsi Lengkap',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Jadwal & Lokasi',
                      style: t.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 10),
                  PickerField(
                    controller: _dateText,
                    label: 'Tanggal Pelaksanaan',
                    icon: Icons.calendar_today_outlined,
                    onTap: _chooseEventDate,
                    validator: (v) => (v == null || v.isEmpty)
                        ? 'Tanggal pelaksanaan wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: PickerField(
                          controller: _startText,
                          label: 'Mulai',
                          icon: Icons.schedule_rounded,
                          onTap: () => _chooseTime(isStart: true),
                          validator: (v) =>
                              (v == null || v.isEmpty) ? 'Wajib diisi' : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: PickerField(
                          controller: _endText,
                          label: 'Selesai',
                          icon: Icons.schedule_rounded,
                          onTap: () => _chooseTime(isStart: false),
                          validator: _validateEnd,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _location,
                    textInputAction: TextInputAction.next,
                    validator: (v) => Validators.requiredField(v, 'Lokasi'),
                    decoration: const InputDecoration(
                      labelText: 'Lokasi / Tautan Online',
                      prefixIcon: Icon(Icons.location_on_outlined),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Kuota & Pendaftaran',
                      style: t.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _quota,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.next,
                          validator: Validators.quota,
                          decoration: const InputDecoration(
                            labelText: 'Kuota Peserta',
                            prefixIcon: Icon(Icons.people_alt_outlined),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: PickerField(
                          controller: _deadlineText,
                          label: 'Batas Daftar',
                          icon: Icons.event_available_outlined,
                          onTap: _chooseDeadline,
                          validator: _validateDeadline,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _url,
                    keyboardType: TextInputType.url,
                    textInputAction: TextInputAction.done,
                    validator: Validators.url,
                    decoration: const InputDecoration(
                      labelText: 'Link Pendaftaran Eksternal',
                      hintText: 'https://...',
                      prefixIcon: Icon(Icons.link_rounded),
                    ),
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: SafeArea(
              top: false,
              child: FilledButton.icon(
                onPressed: loading ? null : _submit,
                icon: loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.5, color: Colors.white),
                      )
                    : const Icon(Icons.send_rounded, size: 18),
                label: Text(loading ? 'Mengirim...' : 'Kirim Pengajuan'),
              ),
            ),
          ),
        );
      },
    );
  }
}
