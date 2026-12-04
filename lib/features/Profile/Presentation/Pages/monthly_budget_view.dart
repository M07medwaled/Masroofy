
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/widgets/customAppBar.dart';
import '../../../../core/utils/app_messages.dart';

class MonthlyBudgetView extends StatefulWidget {
  const MonthlyBudgetView({super.key});

  @override
  State<MonthlyBudgetView> createState() => _MonthlyBudgetViewState();
}

class _MonthlyBudgetViewState extends State<MonthlyBudgetView> {
  final TextEditingController budgetController = TextEditingController();

  final TextEditingController alertPercentageController =
      TextEditingController(text: '80');

  final TextEditingController expensesController =
      TextEditingController(text: '0');

  double targetBudget = 0;
  double alertPercentage = 80;
  double totalExpenses = 0;
  bool _saving = false;

  DateTime selectedMonth = DateTime.now();

  final Color backgroundColor = const Color(0xFFF8F9FB);
  final Color primaryColor = const Color(0xFF0F766E);
  final Color textColor = const Color(0xFF3E4947);

  // أسماء الشهور
  String get currentMonth {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${months[selectedMonth.month - 1]} ${selectedMonth.year}';
  }

  // هل الشهر الحالي هو شهر اليوم؟
  bool get isCurrentMonth {
    final now = DateTime.now();

    return selectedMonth.year == now.year &&
        selectedMonth.month == now.month;
  }

  // هل توجد ميزانية مسجلة لهذا الشهر؟
  bool get hasBudget {
    return targetBudget > 0;
  }

  // قيمة التنبيه
  double get alertAmount {
    return targetBudget * alertPercentage / 100;
  }

  // نسبة استهلاك الميزانية
  double get spendingPercentage {
    if (targetBudget <= 0) {
      return 0;
    }

    return (totalExpenses / targetBudget).clamp(0.0, 1.0);
  }

  // المبلغ المتبقي
  double get remainingBudget {
    return targetBudget - totalExpenses;
  }

  // تنسيق الأرقام
  String formatAmount(double amount) {
    return amount.toStringAsFixed(2).replaceAll(
      RegExp(r'\.00$'),
      '',
    );
  }

  @override
  void initState() {
    super.initState();
    _loadMonth();
  }

  // بداية الشهر بصيغة YYYY-MM-DD
  String _monthStart(DateTime d) =>
      DateTime(d.year, d.month, 1).toIso8601String().substring(0, 10);

  // تحميل بيانات الشهر من Supabase
  Future<void> _loadMonth() async {
    final db = Supabase.instance.client;
    final key = _monthStart(selectedMonth);

    try {
       final budget = await db
          .from('budgets')
          .select('amount, alert_percent')
          .eq('month_key', key)
          .maybeSingle();

      final summary = await db
          .from('monthly_summaries')
          .select('total_expense')
          .eq('month_key', key)
          .maybeSingle();

      if (!mounted) return;

      setState(() {
        targetBudget =
            (budget?['amount'] as num?)?.toDouble() ?? 0;

        totalExpenses =
            (summary?['total_expense'] as num?)?.toDouble() ?? 0;

        alertPercentage =
            (budget?['alert_percent'] as num?)?.toDouble() ?? 80;

        budgetController.text =
            targetBudget == 0 ? '' : formatAmount(targetBudget);

        alertPercentageController.text = formatAmount(alertPercentage);
        expensesController.text = formatAmount(totalExpenses);
      });
    } catch (e) {
      if (mounted) {
        showAppMessage(context, dbErrorMessage(e));
      }
    }
  }

  // الانتقال إلى شهر آخر
  void changeMonth(DateTime newMonth) {
    if (newMonth.isAfter(
      DateTime(DateTime.now().year, DateTime.now().month),
    )) {
      return;
    }

    setState(() {
      selectedMonth = DateTime(newMonth.year, newMonth.month);
    });

    _loadMonth();
  }

  // الشهر السابق
  void previousMonth() {
    changeMonth(
      DateTime(
        selectedMonth.year,
        selectedMonth.month - 1,
      ),
    );
  }

  // الشهر التالي
  void nextMonth() {
    changeMonth(
      DateTime(
        selectedMonth.year,
        selectedMonth.month + 1,
      ),
    );
  }

  // اختيار شهر وسنة من التقويم
  Future<void> selectMonth() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedMonth,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      helpText: 'Select Month',
    );

    if (pickedDate != null) {
      changeMonth(pickedDate);
    }
  }

  // تحديث الميزانية
  void updateBudget(String value) {
    setState(() {
      targetBudget = double.tryParse(value) ?? 0;
    });
  }
  // تحديث نسبة التنبيه
  void updateAlertPercentage(String value) {
    setState(() {
      alertPercentage = double.tryParse(value) ?? 0;

      if (alertPercentage > 100) {
        alertPercentage = 100;
        alertPercentageController.text = '100';
        alertPercentageController.selection = TextSelection.fromPosition(
          TextPosition(offset: alertPercentageController.text.length),
        );
      }
    });
  }
  // حفظ الميزانية في Supabase
  Future<void> saveBudget() async {
  if (_saving) return;

  if (targetBudget <= 0) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Please enter a valid budget amount'),
      ),
    );
    return;
  }

  if (alertPercentage < 1 || alertPercentage > 100) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Alert percentage must be between 1 and 100'),
      ),
    );
    return;
  }

  setState(() => _saving = true);

  try {
    final db = Supabase.instance.client;

    await db.from('budgets').upsert({
      'user_id': db.auth.currentUser!.id,
      'month_key': _monthStart(selectedMonth),
      'amount': targetBudget,
      'alert_percent': alertPercentage.round(),
    }, onConflict: 'user_id,month_key');

    if (!mounted) return;

    showAppMessage(
      context,
      'Budget saved successfully',
      isError: false,
    );
  } catch (e) {
    if (mounted) {
      showAppMessage(context, dbErrorMessage(e));
    }
  } finally {
    if (mounted) {
      setState(() => _saving = false);
    }
  }
}
  // حذف ميزانية الشهر المختار
  void removeBudget() {
    if (!hasBudget) {
      return;
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Remove Budget'),
          content: Text(
            'Are you sure you want to remove the budget for $currentMonth?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);

                try {
                  await Supabase.instance.client
                      .from('budgets')
                      .delete()
                      .eq('month_key', _monthStart(selectedMonth));

                  if (!mounted) return;

                  setState(() {
                    targetBudget = 0;
                    budgetController.clear();
                  });
                } catch (e) {
                  if (mounted) {
                    showAppMessage(context, dbErrorMessage(e));
                  }
                }
              },
              child: const Text(
                'Remove',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  // أيقونة حالة الميزانية
  IconData get budgetStatusIcon {
    if (!hasBudget) {
      return Icons.remove_circle_outline;
    }

    if (totalExpenses >= targetBudget) {
      return Icons.cancel_outlined;
    }

    if (totalExpenses >= alertAmount) {
      return Icons.warning_amber_rounded;
    }

    return Icons.check_circle_outline;
  }

  Color get budgetStatusColor {
    if (!hasBudget) {
      return Colors.grey;
    }

    if (totalExpenses >= targetBudget) {
      return Colors.red;
    }

    if (totalExpenses >= alertAmount) {
      return Colors.orange;
    }

    return primaryColor;
  }

  String get budgetStatusText {
    if (!hasBudget) {
      return 'No budget recorded';
    }

    if (totalExpenses >= targetBudget) {
      return 'Budget exceeded';
    }

    if (totalExpenses >= alertAmount) {
      return 'Alert limit reached';
    }

    return 'Within budget';
  }

  // حقل إدخال قابل للتغيير
  Widget buildInputField({
    required String label,
    required TextEditingController controller,
    required String suffix,
    required Function(String) onChanged,
    bool allowDecimal = false,
    bool enabled = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),

        const SizedBox(height: 10),

        TextField(
          controller: controller,
          enabled: enabled,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
          ),
          inputFormatters: [
            FilteringTextInputFormatter.allow(
              allowDecimal
                  ? RegExp(r'^\d*\.?\d*')
                  : RegExp(r'^\d*'),
            ),
          ],
          onChanged: onChanged,
          decoration: InputDecoration(
            suffixText: suffix,
            filled: true,
            fillColor: enabled
                ? Colors.white
                : const Color(0xFFF2F4F6),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFFEDEEF0),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFFEDEEF0),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: primaryColor,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ملخص الشهر
  Widget buildMonthSummary() {
    if (!hasBudget) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFEDEEF0),
          ),
        ),
        child: Column(
          children: [
            Icon(
              Icons.history,
              size: 35,
              color: Colors.grey.shade500,
            ),

            const SizedBox(height: 12),

            const Text(
              'No Budget History',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'There is no budget recorded for $currentMonth.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.grey,
                height: 1.5,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFEDEEF0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Monthly Summary',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Target Budget',
                style: TextStyle(color: Colors.grey),
              ),
              Text(
                '${formatAmount(targetBudget)} EGP',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Alert Percentage',
                style: TextStyle(color: Colors.grey),
              ),
              Text(
                '${formatAmount(alertPercentage)}%',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Alert Amount',
                style: TextStyle(color: Colors.grey),
              ),
              Text(
                '${formatAmount(alertAmount)} EGP',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Spent',
                style: TextStyle(color: Colors.grey),
              ),
              Text(
                '${formatAmount(totalExpenses)} EGP',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Remaining Budget',
                style: TextStyle(color: Colors.grey),
              ),
              Text(
                '${formatAmount(remainingBudget)} EGP',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: remainingBudget < 0
                      ? Colors.red
                      : primaryColor,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Budget Usage',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${(totalExpenses / targetBudget * 100).toStringAsFixed(0)}%',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: budgetStatusColor,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: spendingPercentage,
              minHeight: 12,
              backgroundColor: const Color(0xFFEDEEF0),
              valueColor: AlwaysStoppedAnimation<Color>(
                budgetStatusColor,
              ),
            ),
          ),

          const SizedBox(height: 18),

          Row(
            children: [
              Icon(
                budgetStatusIcon,
                color: budgetStatusColor,
              ),

              const SizedBox(width: 8),

              Text(
                budgetStatusText,
                style: TextStyle(
                  color: budgetStatusColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    budgetController.dispose();
    alertPercentageController.dispose();
    expensesController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: CustomAppBar(
        title: 'Monthly Budget',
        icon: Icons.arrow_back_ios,
        ontap: () {
          Navigator.pop(context);
        },
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Month Selector
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFD8E5E2),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: selectedMonth.year == 2020 &&
                              selectedMonth.month == 1
                          ? null
                          : previousMonth,
                      icon: const Icon(
                        Icons.chevron_left,
                      ),
                      visualDensity: VisualDensity.compact,
                    ),

                    InkWell(
                      onTap: selectMonth,
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_month_outlined,
                            color: textColor,
                            size: 20,
                          ),

                          const SizedBox(width: 8),

                          Text(
                            currentMonth,
                            style: TextStyle(
                              color: textColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(width: 4),

                          Icon(
                            Icons.keyboard_arrow_down,
                            color: textColor,
                            size: 20,
                          ),
                        ],
                      ),
                    ),

                    IconButton(
                      onPressed: isCurrentMonth ? null : nextMonth,
                      icon: const Icon(
                        Icons.chevron_right,
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Previous Month Information
            if (!isCurrentMonth)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: const Color(0xFFD8E5E2).withOpacity(0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.history,
                      color: primaryColor,
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: Text(
                        'You are viewing the history of $currentMonth',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Monthly Summary
            buildMonthSummary(),

            const SizedBox(height: 24),

            // Monthly Limit
            Text(
              'Monthly Limit',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),

            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFFEDEEF0),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Target Budget',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),

                  const SizedBox(height: 12),

                  buildInputField(
                    label: 'Budget Amount',
                    controller: budgetController,
                    suffix: 'EGP',
                    onChanged: updateBudget,
                    allowDecimal: true,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Alert Settings
            Text(
              'Alert Settings',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),

            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFFEDEEF0),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   buildInputField(
                    label: 'Alert Percentage',
                    controller: alertPercentageController,
                    suffix: '%',
                    onChanged: updateAlertPercentage,
                    allowDecimal: false,
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Alert Amount',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    '${formatAmount(alertAmount)} EGP',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Expenses
            Text(
              'Expenses',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),

            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFFEDEEF0),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildInputField(
                    label: 'Total Expenses',
                    controller: expensesController,
                    suffix: 'EGP',
                    onChanged: (_) {},
                    allowDecimal: true,
                    enabled: false,
                  ),

                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Budget Usage',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      Text(
                        '${(spendingPercentage * 100).toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: budgetStatusColor,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: LinearProgressIndicator(
                      value: spendingPercentage,
                      minHeight: 12,
                      backgroundColor: const Color(0xFFEDEEF0),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        budgetStatusColor,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Spent',
                        style: TextStyle(color: Colors.grey),
                      ),

                      Text(
                        '${formatAmount(totalExpenses)} EGP',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Remaining Budget',
                        style: TextStyle(color: Colors.grey),
                      ),

                      Text(
                        '${formatAmount(remainingBudget)} EGP',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: remainingBudget < 0
                              ? Colors.red
                              : primaryColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Information Message
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFD8E5E2).withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    color: primaryColor,
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Text(
                      'Alerts are sent when you reach '
                      '${formatAmount(alertPercentage)}% of your budget '
                      'and when it is exceeded.',
                      style: TextStyle(
                        fontSize: 13,
                        color: textColor,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // Save Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: saveBudget,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Save Budget',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Remove Budget
            Center(
              child: TextButton(
                onPressed: removeBudget,
                child: const Text(
                  'Remove Budget',
                  style: TextStyle(
                    color: Color(0xFFBA1A1A),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
