import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_theme.dart';

class DateRangeBannerWidget extends StatelessWidget {
  final DateTime rangeStart;
  final DateTime? rangeEnd;
  final VoidCallback onClear;

  const DateRangeBannerWidget({
    super.key,
    required this.rangeStart,
    this.rangeEnd,
    required this.onClear,
  });

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  String _fmt(DateTime d) => '${_months[d.month - 1]} ${d.day}, ${d.year}';

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primary.withAlpha(31),
            AppTheme.primaryLight.withAlpha(20),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primary.withAlpha(77)),
      ),
      child: Row(
        children: [
          Icon(Icons.date_range_rounded, color: AppTheme.primary, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: AppTheme.onSurface,
                ),
                children: [
                  TextSpan(
                    text: _fmt(rangeStart),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  if (rangeEnd != null) ...[
                    const TextSpan(text: ' → '),
                    TextSpan(
                      text: _fmt(rangeEnd!),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ] else
                    TextSpan(
                      text: ' → Select end date',
                      style: TextStyle(
                        color: AppTheme.onSurfaceMuted,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                ],
              ),
            ),
          ),
          InkWell(
            onTap: onClear,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Icon(
                Icons.close_rounded,
                size: 18,
                color: AppTheme.onSurfaceMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
