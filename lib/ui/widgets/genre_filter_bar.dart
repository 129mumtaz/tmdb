import 'package:material_ui/material_ui.dart';
import 'package:tmdbb/model/movie_list.dart';
import 'package:tmdbb/ui/theme/vodex_theme.dart';

/// Horizontal scrollable genre filter chip bar (`All` + TMDB genres).
class GenreFilterBar extends StatelessWidget {
  const GenreFilterBar({
    super.key,
    required this.genres,
    required this.selectedGenreId,
    required this.onGenreSelected,
  });

  final List<Genre> genres;
  final int? selectedGenreId;
  final ValueChanged<Genre?> onGenreSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: genres.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          if (index == 0) {
            final isSelected = selectedGenreId == null;
            return ChoiceChip(
              label: const Text('All'),
              selected: isSelected,
              showCheckmark: false,
              selectedColor: VodexColors.crimson,
              backgroundColor: VodexColors.surface,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : VodexColors.textSecondary,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
              side: BorderSide(
                color: isSelected ? VodexColors.crimson : VodexColors.border,
              ),
              onSelected: (_) => onGenreSelected(null),
            );
          }

          final genre = genres[index - 1];
          final isSelected = selectedGenreId == genre.id;
          return ChoiceChip(
            label: Text(genre.name),
            selected: isSelected,
            showCheckmark: false,
            selectedColor: VodexColors.crimson,
            backgroundColor: VodexColors.surface,
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : VodexColors.textSecondary,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
            side: BorderSide(
              color: isSelected ? VodexColors.crimson : VodexColors.border,
            ),
            onSelected: (_) => onGenreSelected(genre),
          );
        },
      ),
    );
  }
}
