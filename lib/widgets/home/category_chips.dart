import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/category_style.dart';
import '../../data/models/category_model.dart';
import '../../router/app_routes.dart';
import '../../bloc/event/event_bloc.dart';
import '../../bloc/event/event_event.dart';

/// Chip kategori horizontal. Tap = terapkan filter lalu buka tab Jelajahi.
class CategoryChips extends StatelessWidget {
  const CategoryChips({super.key, required this.categories});
  final List<CategoryModel> categories;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final c = categories[i];
          final color = CategoryStyle.color(c.categoryId);
          return Material(
            color: Colors.white,
            shape: const StadiumBorder(
                side: BorderSide(color: AppColors.border)),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: () {
                context
                    .read<EventBloc>()
                    .add(EventCategoryFilterChanged(c.categoryId));
                context.go(Routes.explore);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(CategoryStyle.icon(c.icon), size: 18, color: color),
                    const SizedBox(width: 8),
                    Text(c.name,
                        style: Theme.of(context)
                            .textTheme
                            .labelLarge
                            ?.copyWith(fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
