import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_palette.dart';
import '../core/theme.dart';
import '../data/dhikr.dart';
import '../data/duas.dart';
import '../data/models.dart';
import '../data/names_of_allah.dart';
import '../widgets/ui.dart';

class DuasScreen extends StatelessWidget {
  const DuasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DefaultTabController(
      length: 3,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: ScreenHeader(
                title: 'Remembrance',
                arabic: 'ذِكْر',
                subtitle: 'Duas, dhikr, and the 99 names of Allah.',
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                height: 44,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: palette.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: palette.line),
                ),
                child: TabBar(
                  dividerColor: Colors.transparent,
                  indicatorSize: TabBarIndicatorSize.tab,
                  splashBorderRadius: BorderRadius.circular(10),
                  indicator: BoxDecoration(
                    color: dark ? AppColors.gold : AppColors.forest,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  labelColor: dark ? AppColors.forest : Colors.white,
                  unselectedLabelColor: palette.muted,
                  labelStyle: AppTheme.style(size: 13, weight: FontWeight.w700),
                  unselectedLabelStyle: AppTheme.style(
                    size: 13,
                    weight: FontWeight.w500,
                  ),
                  tabs: const [
                    Tab(text: 'Duas'),
                    Tab(text: 'Dhikr'),
                    Tab(text: '99 Names'),
                  ],
                ),
              ),
            ),
            const Expanded(
              child: TabBarView(
                children: [_DuasTab(), _DhikrTab(), _NamesTab()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DuasTab extends StatelessWidget {
  const _DuasTab();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      itemCount: duas.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, i) => _DuaTile(dua: duas[i]),
    );
  }
}

class _DhikrTab extends StatelessWidget {
  const _DhikrTab();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        Row(
          children: [
            Icon(Icons.touch_app_rounded, size: 16, color: palette.muted),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Tap the circle for each repetition. Long-press to reset.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        for (final item in dhikrItems) ...[
          _DhikrCard(item: item),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _NamesTab extends StatefulWidget {
  const _NamesTab();

  @override
  State<_NamesTab> createState() => _NamesTabState();
}

class _NamesTabState extends State<_NamesTab> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final q = _query.toLowerCase();
    final filtered = namesOfAllah.where((name) {
      if (q.isEmpty) return true;
      return name.transliteration.toLowerCase().contains(q) ||
          name.meaning.toLowerCase().contains(q) ||
          name.arabic.contains(_query) ||
          '${name.index}' == q;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: TextField(
            controller: _controller,
            onChanged: (value) => setState(() => _query = value.trim()),
            style: AppTheme.style(size: 14, color: palette.ink),
            decoration: InputDecoration(
              hintText: 'Search by name, meaning or number',
              prefixIcon: const Icon(Icons.search_rounded, size: 22),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close_rounded, size: 20),
                      onPressed: () {
                        _controller.clear();
                        setState(() => _query = '');
                      },
                    ),
            ),
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Text(
                    'No names match “$_query”',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    mainAxisExtent: 172,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) =>
                      _NameTile(name: filtered[index]),
                ),
        ),
      ],
    );
  }
}

class _DuaTile extends StatelessWidget {
  const _DuaTile({required this.dua});

  final Dua dua;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Pressable(
      onTap: () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: false,
        backgroundColor: palette.sheet,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        builder: (sheetContext) => _DuaSheet(dua: dua),
      ),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: palette.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const IconBadge(icon: Icons.menu_book_rounded, size: 34),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dua.title,
                        style: AppTheme.style(
                          size: 15,
                          weight: FontWeight.w700,
                          color: palette.ink,
                        ),
                      ),
                      Text(
                        dua.source,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: palette.muted),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              dua.arabic,
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: AppTheme.arabicFont,
                fontSize: 19,
                height: 1.7,
                color: palette.arabic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DuaSheet extends StatelessWidget {
  const _DuaSheet({required this.dua});

  final Dua dua;

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(
      ClipboardData(
        text: '${dua.title}\n\n${dua.arabic}\n\n${dua.transliteration}\n\n'
            '${dua.translation}\n— ${dua.source}',
      ),
    );
    if (!context.mounted) return;
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Dua copied to clipboard')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.88,
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          22,
          12,
          22,
          24 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHandle(),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dua.title,
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dua.source,
                        style: AppTheme.style(
                          size: 13,
                          weight: FontWeight.w600,
                          color: palette.accent,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'Copy',
                  onPressed: () => _copy(context),
                  icon: const Icon(Icons.copy_rounded, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
              decoration: BoxDecoration(
                color: palette.cream,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: palette.line),
              ),
              child: Text(
                dua.arabic,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: AppTheme.arabicFont,
                  fontSize: 26,
                  height: 1.9,
                  color: palette.arabic,
                ),
              ),
            ),
            const SizedBox(height: 20),
            _SheetLabel('Transliteration'),
            const SizedBox(height: 6),
            Text(
              dua.transliteration,
              style: AppTheme.style(
                size: 14,
                color: palette.ink,
                height: 1.55,
              ).copyWith(fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 18),
            _SheetLabel('Meaning'),
            const SizedBox(height: 6),
            Text(
              dua.translation,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.55),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetLabel extends StatelessWidget {
  const _SheetLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: AppTheme.style(
        size: 11,
        weight: FontWeight.w700,
        letterSpacing: 1,
        color: context.palette.muted,
      ),
    );
  }
}

class _DhikrCard extends StatefulWidget {
  const _DhikrCard({required this.item});

  final DhikrItem item;

  @override
  State<_DhikrCard> createState() => _DhikrCardState();
}

class _DhikrCardState extends State<_DhikrCard> {
  int _count = 0;

  void _increment() {
    final target = widget.item.suggestedCount;
    setState(() => _count++);
    if (target != null && _count == target) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.lightImpact();
    }
  }

  void _reset() {
    if (_count == 0) return;
    HapticFeedback.mediumImpact();
    setState(() => _count = 0);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final target = widget.item.suggestedCount;
    final done = target != null && _count >= target;
    final progress = target == null ? 0.0 : (_count / target).clamp(0.0, 1.0);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: done ? AppColors.gold.withValues(alpha: 0.08) : palette.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: done ? AppColors.gold : palette.line,
          width: done ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.item.title,
                  style: AppTheme.style(
                    size: 15,
                    weight: FontWeight.w700,
                    color: palette.ink,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.item.arabic,
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontFamily: AppTheme.arabicFont,
                    fontSize: 22,
                    height: 1.6,
                    color: palette.arabic,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.item.translation,
                  style: AppTheme.style(
                    size: 13,
                    color: palette.muted,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  target == null
                      ? '$_count times'
                      : done
                      ? 'Completed · $_count'
                      : '$_count of $target',
                  style: AppTheme.style(
                    size: 12,
                    weight: FontWeight.w700,
                    color: done ? AppColors.gold : palette.accent,
                  ).copyWith(fontFeatures: tabular),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          _TapCounter(
            count: _count,
            progress: progress,
            done: done,
            onTap: _increment,
            onLongPress: _reset,
          ),
        ],
      ),
    );
  }
}

class _TapCounter extends StatelessWidget {
  const _TapCounter({
    required this.count,
    required this.progress,
    required this.done,
    required this.onTap,
    required this.onLongPress,
  });

  final int count;
  final double progress;
  final bool done;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    const size = 76.0;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(end: progress),
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            builder: (context, value, _) => CircularProgressIndicator(
              value: value,
              strokeWidth: 4,
              strokeCap: StrokeCap.round,
              backgroundColor: palette.line,
              color: AppColors.gold,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Material(
              color: done ? AppColors.gold : AppColors.forest,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onTap,
                onLongPress: onLongPress,
                child: Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 150),
                    transitionBuilder: (child, anim) =>
                        ScaleTransition(scale: anim, child: child),
                    child: Text(
                      '$count',
                      key: ValueKey(count),
                      style: AppTheme.style(
                        size: 20,
                        weight: FontWeight.w700,
                        color: done ? AppColors.forest : Colors.white,
                      ).copyWith(fontFeatures: tabular),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NameTile extends StatelessWidget {
  const _NameTile({required this.name});

  final AllahName name;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: palette.accent.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Text(
                '${name.index}',
                style: AppTheme.style(
                  size: 11,
                  weight: FontWeight.w700,
                  color: palette.accent,
                ),
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  name.arabic,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontFamily: AppTheme.arabicFont,
                    fontSize: 26,
                    height: 1.4,
                    color: palette.arabic,
                  ),
                ),
              ),
            ),
          ),
          Text(
            name.transliteration,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.style(
              size: 14,
              weight: FontWeight.w700,
              color: palette.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            name.meaning,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.style(size: 11.5, color: palette.muted, height: 1.3),
          ),
        ],
      ),
    );
  }
}
