import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core.dart';

class AdhkarPage extends StatelessWidget {
  final AppState state;
  const AdhkarPage({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الأذكار اليومية')),
      body: ListenableBuilder(
        listenable: state,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'نصوص موثّقة من حصن المسلم وكتب السنة، وكل ذكر مكتوب مصدره. تقدّمك يُحفظ على جهازك ويتجدد كل يوم.',
              style: TextStyle(height: 1.6),
            ),
            const SizedBox(height: 14),
            for (final cat in adhkarCategories)
              Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: forest,
                    child: Icon(cat.icon, color: goldSoft),
                  ),
                  title: Text(cat.title,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(_progressText(cat)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _CategoryProgress(category: cat, state: state),
                      const SizedBox(width: 8),
                      const Icon(Icons.chevron_left),
                    ],
                  ),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) =>
                        AdhkarCategoryPage(state: state, category: cat),
                  )),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _progressText(AdhkarCategory cat) {
    var doneItems = 0;
    for (var i = 0; i < cat.items.length; i++) {
      if (state.adhkarDone(cat.id, i) >= cat.items[i].count) doneItems++;
    }
    return 'أنجزت $doneItems من ${cat.items.length} أذكار اليوم';
  }
}

class AdhkarCategoryPage extends StatelessWidget {
  final AppState state;
  final AdhkarCategory category;
  const AdhkarCategoryPage(
      {super.key, required this.state, required this.category});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(category.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.restart_alt),
            tooltip: 'تصفير تقدّم اليوم',
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  title: const Text('تصفير التقدّم؟'),
                  content: const Text('سيتم تصفير عدّاد هذه المجموعة لليوم فقط.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('إلغاء')),
                    FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('تصفير')),
                  ],
                ),
              );
              if (confirmed == true) state.resetAdhkarCategory(category.id);
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: state,
        builder: (context, _) => ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: category.items.length,
          itemBuilder: (context, i) {
            final dhikr = category.items[i];
            final done = state.adhkarDone(category.id, i);
            final complete = done >= dhikr.count;
            return Card(
              color: complete
                  ? Colors.green.withValues(alpha: 0.10)
                  : Theme.of(context).cardColor,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(dhikr.text,
                        style: const TextStyle(fontSize: 19, height: 1.9)),
                    const SizedBox(height: 8),
                    Text('المصدر: ${dhikr.source}',
                        style:
                            const TextStyle(color: Colors.grey, fontSize: 12)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: LinearProgressIndicator(
                              minHeight: 8,
                              value: (done / dhikr.count).clamp(0.0, 1.0),
                              color: complete ? Colors.green : forest,
                              backgroundColor: gold.withValues(alpha: 0.22),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        _DhikrCounter(done: done, target: dhikr.count),
                      ],
                    ),
                    const SizedBox(height: 10),
                    FilledButton(
                      style: FilledButton.styleFrom(
                          backgroundColor: complete ? Colors.green : forest),
                      onPressed: complete
                          ? null
                          : () {
                              HapticFeedback.lightImpact();
                              state.incrementAdhkar(
                                  category.id, i, dhikr.count);
                            },
                      child: Text(complete ? 'تم بحمد الله ✓' : 'عدّ +1'),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class TasbeehPage extends StatelessWidget {
  final AppState state;
  const TasbeehPage({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('السبحة الإلكترونية')),
      body: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          final reached = state.tasbeehCount >= state.tasbeehTarget &&
              state.tasbeehTarget > 0;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  for (var i = 0; i < AppState.tasbeehAdhkar.length; i++)
                    ChoiceChip(
                      label: Text(AppState.tasbeehAdhkar[i]),
                      selected: state.tasbeehDhikrIndex == i,
                      onSelected: (_) => state.setTasbeehDhikr(i),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                AppState.tasbeehAdhkar[state.tasbeehDhikrIndex],
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 28, color: forest, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Text('${state.tasbeehCount}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 64, fontWeight: FontWeight.bold)),
              Text('الهدف: ${state.tasbeehTarget}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey)),
              if (reached)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text('بلغت الهدف، تقبّل الله منك ✓',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Colors.green, fontWeight: FontWeight.bold)),
                ),
              const SizedBox(height: 20),
              Center(
                child: SizedBox(
                  width: 200,
                  height: 200,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: reached ? Colors.green : forest,
                      shape: const CircleBorder(),
                    ),
                    onPressed: () {
                      final before = state.tasbeehCount;
                      state.incrementTasbeeh();
                      if (before + 1 == state.tasbeehTarget) {
                        HapticFeedback.heavyImpact();
                      } else {
                        HapticFeedback.lightImpact();
                      }
                    },
                    child: const Text('تسبيح\n+1',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 24)),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text('اختر الهدف:', textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  for (final t in [33, 99, 100, 500, 1000])
                    ChoiceChip(
                      label: Text('$t'),
                      selected: state.tasbeehTarget == t,
                      onSelected: (_) => state.setTasbeehTarget(t),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextButton.icon(
                icon: const Icon(Icons.restart_alt),
                label: const Text('تصفير العداد'),
                onPressed: state.resetTasbeeh,
              ),
              const Text('العدد والهدف محفوظان على جهازك حتى بعد إغلاق التطبيق.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          );
        },
      ),
    );
  }
}


class _CategoryProgress extends StatelessWidget {
  final AdhkarCategory category;
  final AppState state;
  const _CategoryProgress({required this.category, required this.state});

  @override
  Widget build(BuildContext context) {
    final total = category.items.fold<int>(0, (sum, item) => sum + item.count);
    final done = category.items.asMap().entries.fold<int>(
      0, (sum, entry) => sum + state.adhkarDone(category.id, entry.key).clamp(0, entry.value.count));
    final value = total == 0 ? 0.0 : done / total;
    return SizedBox(
      width: 42,
      height: 42,
      child: Stack(alignment: Alignment.center, children: [
        CircularProgressIndicator(value: value, strokeWidth: 4,
          backgroundColor: gold.withValues(alpha: 0.22), color: forest),
        Text('${(value * 100).round()}%', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
      ]),
    );
  }
}

class _DhikrCounter extends StatelessWidget {
  final int done;
  final int target;
  const _DhikrCounter({required this.done, required this.target});

  @override
  Widget build(BuildContext context) {
    final value = target <= 0 ? 0.0 : (done / target).clamp(0.0, 1.0);
    return SizedBox(
      width: 48,
      height: 48,
      child: Stack(alignment: Alignment.center, children: [
        CircularProgressIndicator(value: value, strokeWidth: 4,
          backgroundColor: gold.withValues(alpha: 0.22),
          color: done >= target ? Colors.green : forest),
        FittedBox(child: Text('$done/$target', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
      ]),
    );
  }
}
