import 'package:flutter/material.dart';

class WeekStrip extends StatelessWidget {
  const WeekStrip({
    super.key,
    required this.selectedDate,
    required this.onDateSelected,
    this.onHeaderTap,
  });

  final DateTime selectedDate;
  final void Function(DateTime date) onDateSelected;
  final void Function()? onHeaderTap; // moze da bude null

  String _dateKey(DateTime d) {
    return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}'; //za pretvaranje datuma u string
  }

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    const accent = Color(0xFF283618);

    // pon te nedelje, kako da se vratis do njega da bi ponedeljak bio prvi prikazan
    final monday = selectedDate.subtract(
      Duration(days: selectedDate.weekday - 1),
    );
    final days = List.generate(
      7,
      (i) => monday.add(Duration(days: i)),
    ); //lista dana

    Future<void> _pickDate() async {
      final picked = await showDatePicker(
        context: context,
        initialDate: selectedDate,
        firstDate: DateTime(2020),
        lastDate: DateTime(2100),
      );
      if (picked == null) return;

      onDateSelected(picked);
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: onHeaderTap ?? _pickDate,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.calendar_month_rounded,
                    size: 18,
                    color: textColor.withValues(alpha: 0.7),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'TRENUTNA NEDELJA',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: textColor.withValues(alpha: 0.75),
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    Icons.arrow_drop_down_rounded,
                    size: 22,
                    color: textColor.withValues(alpha: 0.7),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),

          SizedBox(
            height: 62,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: days.length,
              itemBuilder: (ctx, i) {
                final d = days[i];
                final isSelected = _dateKey(d) == _dateKey(selectedDate);

                final weekDay = const [
                  'NED',
                  'PON',
                  'UTO',
                  'SRE',
                  'ČET',
                  'PET',
                  'SUB',
                ][d.weekday % 7];

                return GestureDetector(
                  onTap: () => onDateSelected(d),
                  child: Container(
                    width: 58,
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          weekDay,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? accent
                                : textColor.withValues(alpha: 0.45),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected ? accent : Colors.transparent,
                            border: Border.all(
                              color: isSelected
                                  ? accent
                                  : textColor.withValues(alpha: 0.15),
                              width: 1,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '${d.day}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: isSelected
                                  ? Colors.white
                                  : textColor.withValues(alpha: 0.8),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
