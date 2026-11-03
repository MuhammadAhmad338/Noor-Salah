import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../data/duas.dart';
import '../data/models.dart';

class DuasScreen extends StatelessWidget {
  const DuasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Text('Daily duas', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text(
            'Short remembrances you can keep with you throughout the day.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 18),
          for (final dua in duas) ...[
            _DuaTile(dua: dua),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _DuaTile extends StatelessWidget {
  const _DuaTile({required this.dua});

  final Dua dua;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.parchment,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          backgroundColor: AppColors.parchment,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          builder: (_) => _DuaSheet(dua: dua),
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                dua.title,
                style: const TextStyle(
                  fontFamily: AppTheme.font,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                dua.arabic,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: AppTheme.arabicFont,
                  fontSize: 22,
                  height: 1.6,
                  color: AppColors.forest,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DuaSheet extends StatelessWidget {
  const _DuaSheet({required this.dua});

  final Dua dua;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        22,
        12,
        22,
        24 + MediaQuery.paddingOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.line,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(dua.title, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 6),
            Text(
              dua.source,
              style: const TextStyle(
                fontFamily: AppTheme.font,
                color: AppColors.emerald,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              dua.arabic,
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              style: const TextStyle(
                fontFamily: AppTheme.arabicFont,
                fontSize: 28,
                height: 1.8,
                color: AppColors.forest,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              dua.transliteration,
              style: const TextStyle(
                fontFamily: AppTheme.font,
                fontStyle: FontStyle.italic,
                color: AppColors.muted,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 14),
            Text(dua.translation, style: Theme.of(context).textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}
