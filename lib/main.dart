import 'package:flutter/material.dart';

import 'theme/app_theme.dart';
import 'theme/app_dimens.dart';
import 'theme/app_text_styles.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Таблетниця',
      theme: AppTheme.darkTheme,
      home: const HomePage(),
    );
  }
}

// ******** ЧАС ДОБИ ДЛЯ ЛІКІВ ********

enum PillTimeOfDay { morning, day, evening }

String timeOfDayLabelUa(PillTimeOfDay t) {
  switch (t) {
    case PillTimeOfDay.morning:
      return 'Ранок';
    case PillTimeOfDay.day:
      return 'День';
    case PillTimeOfDay.evening:
      return 'Вечір';
  }
}

IconData timeOfDayIcon(PillTimeOfDay t) {
  switch (t) {
    case PillTimeOfDay.morning:
      return Icons.wb_sunny_outlined;
    case PillTimeOfDay.day:
      return Icons.cloud_outlined;
    case PillTimeOfDay.evening:
      return Icons.nights_stay_outlined;
  }
}

PillTimeOfDay classifyTimeOfDay(TimeOfDay t) {
  if (t.hour < 12) {
    return PillTimeOfDay.morning;
  } else if (t.hour < 18) {
    return PillTimeOfDay.day;
  } else {
    return PillTimeOfDay.evening;
  }
}

String formatTimeOfDay(TimeOfDay t) {
  final h = t.hour.toString().padLeft(2, '0');
  final m = t.minute.toString().padLeft(2, '0');
  return '$h:$m';
}

// ******** МОДЕЛЬ ЛІКІВ ********

class PillItem {
  final String name;
  final int quantity;
  final PillTimeOfDay timeOfDay;
  final String time;

  PillItem({
    required this.name,
    required this.quantity,
    required this.timeOfDay,
    required this.time,
  });
}

// ******** ГОЛОВНИЙ ЕКРАН ********

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();

  final List<PillItem> _pills = [];

  int _totalPlanned = 0;
  int _totalTaken = 0;

  PillTimeOfDay? _activeFilter;
  TimeOfDay _selectedTime = const TimeOfDay(hour: 9, minute: 0);

  double get _progress {
    if (_totalPlanned == 0) return 0.0;
    return _totalTaken / _totalPlanned;
  }

  List<PillItem> get _visiblePills {
    if (_activeFilter == null) return _pills;
    return _pills.where((p) => p.timeOfDay == _activeFilter).toList();
  }

  void _addPill() {
    final name = _nameController.text.trim();
    final quantityText = _quantityController.text.trim();

    if (name.isEmpty || quantityText.isEmpty) return;

    final quantity = int.tryParse(quantityText);
    if (quantity == null || quantity <= 0) return;

    final category = classifyTimeOfDay(_selectedTime);
    final timeString = formatTimeOfDay(_selectedTime);

    setState(() {
      _pills.add(
        PillItem(
          name: name,
          quantity: quantity,
          timeOfDay: category,
          time: timeString,
        ),
      );
      _totalPlanned += quantity;
      _nameController.clear();
      _quantityController.clear();
    });
  }

  void _removePill(PillItem pill) {
    setState(() {
      _totalTaken += pill.quantity;
      _pills.remove(pill);
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.gradientStart,
              AppColors.gradientMiddle,
              AppColors.gradientEnd,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.all(AppDimens.screenPadding),
                child: Column(
                  children: [
                    // --- ВЕРХНІЙ БАР ---
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                                AppDimens.cardRadius),
                            border: Border.all(
                              color: colorScheme.primary.withOpacity(0.5),
                            ),
                            color: AppColors.card,
                          ),
                          child: Row(
                            children: const [
                              Icon(
                                Icons.medication_outlined,
                                size: 18,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Таблетниця',
                                style: TextStyle(
                                  fontSize: 13,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: AppDimens.gapM),

                    // --- ПРОГРЕС (ДІАГРАМА) ---
                    _ProgressCard(
                      progress: _progress,
                      totalPlanned: _totalPlanned,
                      totalTaken: _totalTaken,
                    ),

                    const SizedBox(height: AppDimens.gapM),

                    // --- ФІЛЬТРИ ---
                    _FilterRow(
                      activeFilter: _activeFilter,
                      onFilterChanged: (value) {
                        setState(() {
                          _activeFilter = value;
                        });
                      },
                    ),

                    const SizedBox(height: AppDimens.gapS),

                    // --- СПИСОК ЛІКІВ ---
                    _PillList(
                      visiblePills: _visiblePills,
                      onTaken: _removePill,
                    ),

                    const SizedBox(height: AppDimens.gapM),

                    // --- ФОРМА ДОДАВАННЯ ---
                    _AddPanel(
                      nameController: _nameController,
                      quantityController: _quantityController,
                      selectedTime: _selectedTime,
                      onTimeChanged: (t) {
                        setState(() {
                          _selectedTime = t;
                        });
                      },
                      onAdd: _addPill,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ******** ВІДЖЕТИ ДАШБОРДУ ********

class _ProgressCard extends StatelessWidget {
  final double progress;
  final int totalPlanned;
  final int totalTaken;

  const _ProgressCard({
    required this.progress,
    required this.totalPlanned,
    required this.totalTaken,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppDimens.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppDimens.cardRadius),
        border: Border.all(
          color: Colors.white.withOpacity(0.04),
          width: AppDimens.borderWidthThin,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.progressShadow.withOpacity(0.18),
            blurRadius: 18,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: AppDimens.progressSize,
            height: AppDimens.progressSize,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Transform.scale(
                  scale: 2.7,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 16,
                    backgroundColor:
                        colorScheme.primary.withOpacity(0.12),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      colorScheme.primary,
                    ),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Transform.translate(
                      offset: const Offset(0, -34),
                      child: Text(
                        totalPlanned == 0
                            ? '0%'
                            : '${(progress * 100).round()}%',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppDimens.gapXS),
                    Transform.translate(
                      offset: const Offset(0, 10),
                      child: const Text(
                        'прогрес за день',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppDimens.gapL),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Сьогоднішній прийом ліків',
                  style: AppTextStyles.titleMain,
                ),
                const SizedBox(height: AppDimens.gapS),
                Text(
                  totalPlanned == 0
                      ? 'Поки що немає запланованих ліків. Додай їх у формі нижче.'
                      : 'Випито $totalTaken з $totalPlanned запланованих таблеток.',
                  style: AppTextStyles.bodySmallMuted.copyWith(
                    color: Colors.blueGrey.shade200,
                  ),
                ),
                const SizedBox(height: AppDimens.gapM),
                Wrap(
                  spacing: AppDimens.gapS,
                  runSpacing: AppDimens.gapS,
                  children: [
                    _StatChip(
                      label: 'Заплановано',
                      value: totalPlanned.toString(),
                      color: Colors.amber,
                    ),
                    _StatChip(
                      label: 'Випито',
                      value: totalTaken.toString(),
                      color: Colors.greenAccent,
                    ),
                    _StatChip(
                      label: 'Залишилось',
                      value:
                          (totalPlanned - totalTaken).clamp(0, 999).toString(),
                      color: Colors.redAccent,
                    ),
                  ],
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatChip({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDimens.chipRadius),
        color: Colors.white.withOpacity(0.02),
        border: Border.all(color: color.withOpacity(0.7)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              borderRadius:
                  BorderRadius.circular(AppDimens.chipRadius),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '$label:',
            style: TextStyle(
              fontSize: 11,
              color: Colors.blueGrey.shade200,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterRow extends StatelessWidget {
  final PillTimeOfDay? activeFilter;
  final ValueChanged<PillTimeOfDay?> onFilterChanged;

  const _FilterRow({
    required this.activeFilter,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Ліки на сьогодні:',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppDimens.gapS),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              FilterChip(
                selected: activeFilter == null,
                label: const Text('Усі'),
                onSelected: (_) => onFilterChanged(null),
              ),
              const SizedBox(width: 8),
              ...PillTimeOfDay.values.map((t) {
                final selected = activeFilter == t;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    selected: selected,
                    avatar: Icon(
                      timeOfDayIcon(t),
                      size: 16,
                    ),
                    label: Text(timeOfDayLabelUa(t)),
                    onSelected: (_) => onFilterChanged(t),
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }
}

class _PillList extends StatelessWidget {
  final List<PillItem> visiblePills;
  final ValueChanged<PillItem> onTaken;

  const _PillList({
    required this.visiblePills,
    required this.onTaken,
  });

  @override
  Widget build(BuildContext context) {
    if (visiblePills.isEmpty) {
      return Padding(
        padding:
            const EdgeInsets.symmetric(vertical: AppDimens.gapM),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.inbox_outlined,
                size: 48,
                color: Colors.blueGrey.shade500,
              ),
              const SizedBox(height: AppDimens.gapS),
              Text(
                'За обраним фільтром ліків немає',
                style: TextStyle(
                  color: Colors.blueGrey.shade200,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: visiblePills.length,
      separatorBuilder: (_, __) =>
          const SizedBox(height: AppDimens.gapS),
      itemBuilder: (context, index) {
        final pill = visiblePills[index];
        final colorScheme = Theme.of(context).colorScheme;

        return Container(
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius:
                BorderRadius.circular(AppDimens.listItemRadius),
            border: Border.all(
              color: Colors.white.withOpacity(0.06),
            ),
          ),
          child: ListTile(
            leading: Container(
              width: AppDimens.leadingSize,
              height: AppDimens.leadingSize,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(
                    AppDimens.listItemRadius),
                gradient: LinearGradient(
                  colors: [
                    colorScheme.primary.withOpacity(0.25),
                    colorScheme.secondary.withOpacity(0.25),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Center(
                child: Text(
                  pill.quantity.toString(),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            title: Text(
              pill.name,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
            subtitle: Row(
              children: [
                Icon(
                  timeOfDayIcon(pill.timeOfDay),
                  size: 15,
                  color: Colors.blueGrey.shade300,
                ),
                const SizedBox(width: 4),
                Text(
                  '${pill.time} · ${timeOfDayLabelUa(pill.timeOfDay)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.blueGrey.shade300,
                  ),
                ),
              ],
            ),
            trailing: TextButton.icon(
              onPressed: () => onTaken(pill),
              icon: const Icon(
                Icons.check_circle_outline,
                size: 18,
              ),
              label: const Text('Випито'),
              style: TextButton.styleFrom(
                foregroundColor: Colors.greenAccent,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AddPanel extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController quantityController;
  final TimeOfDay selectedTime;
  final ValueChanged<TimeOfDay> onTimeChanged;
  final VoidCallback onAdd;

  const _AddPanel({
    required this.nameController,
    required this.quantityController,
    required this.selectedTime,
    required this.onTimeChanged,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(top: AppDimens.gapS),
      padding: const EdgeInsets.all(AppDimens.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppDimens.cardRadius),
        border: Border.all(
          color: Colors.white.withOpacity(0.06),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Додати ліки',
            style: AppTextStyles.sectionTitle,
          ),
          const SizedBox(height: AppDimens.gapS),
          Text(
            'Заплануй, що й коли потрібно випити сьогодні.',
            style: AppTextStyles.bodySmallMuted.copyWith(
              color: Colors.blueGrey.shade200,
            ),
          ),
          const SizedBox(height: AppDimens.gapM),
          TextField(
            controller: nameController,
            style: const TextStyle(fontSize: 14),
            decoration: InputDecoration(
              labelText: 'Назва ліків',
              hintText: 'Наприклад: Вітамін D',
              prefixIcon:
                  const Icon(Icons.medical_services_outlined),
              filled: true,
              fillColor: AppColors.card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: quantityController,
            keyboardType: TextInputType.number,
            style: const TextStyle(fontSize: 14),
            decoration: InputDecoration(
              labelText: 'Кількість таблеток',
              hintText: '1, 2, 3...',
              prefixIcon:
                  const Icon(Icons.format_list_numbered),
              filled: true,
              fillColor: AppColors.card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: AppDimens.gapS),
          const Text(
            'Час прийому',
            style: AppTextStyles.smallHint,
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                final result = await showTimePicker(
                  context: context,
                  initialTime: selectedTime,
                );
                if (result != null) {
                  onTimeChanged(result);
                }
              },
              icon: const Icon(Icons.schedule),
              label: Text(
                formatTimeOfDay(selectedTime),
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ),
          const SizedBox(height: AppDimens.gapM),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Додати до списку'),
              style: FilledButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
