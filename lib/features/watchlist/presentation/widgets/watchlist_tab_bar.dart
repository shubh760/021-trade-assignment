import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

const List<String> kTabLabels = [
  'Watchlist 1',
  'Tech Stocks',
  'Dividend Kings',
  'My Portfolio',
];

class WatchlistTabBar extends StatelessWidget {
  final int activeIndex;
  final ValueChanged<int> onTabSelected;

  const WatchlistTabBar({
    super.key,
    required this.activeIndex,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: kTabLabels.length,
        separatorBuilder: (_, x) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final isActive = index == activeIndex;
          return GestureDetector(
            onTap: () => onTabSelected(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
              decoration: BoxDecoration(
                color: isActive
                    ? AppColors.tabSelected
                    : AppColors.tabUnselected,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isActive
                      ? AppColors.tabSelected
                      : AppColors.tabBorder,
                ),
              ),
              child: Text(
                kTabLabels[index],
                style: TextStyle(
                  fontSize: 13,
                  fontWeight:
                      isActive ? FontWeight.w600 : FontWeight.w500,
                  color: isActive ? Colors.white : AppColors.primaryText,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
