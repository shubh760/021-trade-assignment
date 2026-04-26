import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/stock.dart';
import 'sparkline_chart.dart';

/// Stock row for Screen 1 — shows symbol, company, sparkline, price, % change.
class StockListTile extends StatelessWidget {
  final Stock stock;
  final VoidCallback? onTap;

  const StockListTile({super.key, required this.stock, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isGain = stock.isGain;
    final changeColor = isGain ? AppColors.gain : AppColors.loss;
    final changePrefix = isGain ? '+' : '';

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            // Symbol + Company
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stock.symbol,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    stock.companyName,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),

            // Sparkline
            SparklineChart(
              data: stock.sparklineData,
              isGain: isGain,
              width: 80,
              height: 38,
            ),

            const SizedBox(width: 12),

            // Price + Change
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '\$${stock.price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$changePrefix${stock.changePercent.toStringAsFixed(2)}%',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: changeColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
