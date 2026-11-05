import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../router/app_routes.dart';
import '../../bloc/event/event_bloc.dart';
import '../../bloc/event/event_event.dart';

/// Search bar: submit membawa kata kunci ke tab Jelajahi.
class HomeSearchBar extends StatefulWidget {
  const HomeSearchBar({super.key});

  @override
  State<HomeSearchBar> createState() => _HomeSearchBarState();
}

class _HomeSearchBarState extends State<HomeSearchBar> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit(String value) {
    context.read<EventBloc>().add(EventSearchRequested(value));
    _controller.clear();
    FocusScope.of(context).unfocus();
    context.go(Routes.explore);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            textInputAction: TextInputAction.search,
            onSubmitted: _submit,
            decoration: const InputDecoration(
              hintText: 'Cari nama acara atau penyelenggara',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Tooltip(
          message: 'Filter',
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => context.go(Routes.explore),
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.tune_rounded, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}
