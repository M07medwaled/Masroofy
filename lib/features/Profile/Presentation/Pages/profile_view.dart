import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/utils/app_messages.dart';
import '../../../Authentication/Presentation/Pages/login.dart';
import '../../../Category/Presentation/Pages/category_view.dart';
import 'Widgets/initial_balance_card.dart';
import 'Widgets/profile_header.dart';
import 'Widgets/profile_logout_button.dart';
import 'Widgets/profile_settings_card.dart';
import 'Widgets/reminders_card.dart';
import 'monthly_budget_view.dart';
import '../../../../core/services/notification_service.dart';

class ProfileView extends StatefulWidget {
  final String userName;
  final Future<void> Function()? onChanged;

  const ProfileView({
    super.key,
    required this.userName,
    this.onChanged,
  });

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final _db = Supabase.instance.client;
  Map<String, dynamic>? _profile;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final p = await _db.from('profiles').select(
          'name, initial_balance, daily_reminder_enabled, daily_reminder_time, budget_alerts_enabled, monthly_summary_enabled').single();
      if (!mounted) return;
      setState(() => _profile = p);
      if (!_reminderSynced) {
        _reminderSynced = true;
        _syncReminder(); // re-schedules the reminder on every app start
      }
    } catch (e) {
      if (mounted) showAppMessage(context, dbErrorMessage(e));
    }
  }

  // updates the screen right away, then saves (and reloads if it fails)
  Future<void> _update(Map<String, dynamic> values) async {
    setState(() => _profile = {...?_profile, ...values});
    try {
      await _db
          .from('profiles')
          .update(values)
          .eq('id', _db.auth.currentUser!.id);
      await widget.onChanged?.call();
    } catch (e) {
      if (mounted) showAppMessage(context, dbErrorMessage(e));
      _load();
    }
  }
    bool _reminderSynced = false;

  Future<void> _syncReminder() async {
    final p = _profile;
    if (p == null) return;
    final ok = await NotificationService.instance.syncDailyReminder(
      enabled: p['daily_reminder_enabled'] as bool,
      time: _parseTime(p['daily_reminder_time'] as String),
    );
    if (!ok && mounted) {
      showAppMessage(
          context, 'Allow notifications for Masroofy in your phone settings');
    }
  }

  Future<void> _editName() async {
    final controller =
        TextEditingController(text: _profile?['name'] as String? ?? '');
    final value = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit name'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'Full name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (value == null || value.isEmpty) return;
    await _update({'name': value});
  }

  Future<void> _editBalance() async {
    final current = (_profile?['initial_balance'] as num?)?.toDouble() ?? 0;
    final controller = TextEditingController(
      text: current == 0 ? '' : current.toString().replaceAll(RegExp(r'\.0$'), ''),
    );
    final value = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Initial balance'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(suffixText: 'EGP', hintText: '0'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (value == null) return;

    final amount =
        value.isEmpty ? 0.0 : double.tryParse(value.replaceAll(',', ''));
    if (amount == null || amount < 0) {
      if (mounted) showAppMessage(context, 'Enter a valid balance');
      return;
    }
    await _update({'initial_balance': amount});
  }

  TimeOfDay _parseTime(String s) {
    final parts = s.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _parseTime(_profile!['daily_reminder_time'] as String),
    );
    if (picked == null) return;
    final hh = picked.hour.toString().padLeft(2, '0');
    final mm = picked.minute.toString().padLeft(2, '0');
    await _update({'daily_reminder_time': '$hh:$mm:00'});
    await _syncReminder();
  }

  @override
  Widget build(BuildContext context) {
    final p = _profile;
    if (p == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final name = (p['name'] as String).isEmpty
        ? widget.userName
        : p['name'] as String;
    final balance = (p['initial_balance'] as num).toDouble();

    return Container(
      color: const Color(0xFFF8F9FB),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProfileHeader(
              userName: name,
              email: _db.auth.currentUser?.email ?? '',
              onEditName: _editName,
            ),

            const SizedBox(height: 24),

            InitialBalanceCard(
              balance: '${NumberFormat('#,##0.##').format(balance)} EGP',
              onEdit: _editBalance,
            ),

            const SizedBox(height: 24),

            ProfileSettingsCard(
              onManageCategories: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CategoriesView(),
                  ),
                );
              },
              onMonthlyBudget: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MonthlyBudgetView(),
                  ),
                );
              },
            ),

            const SizedBox(height: 24),

            RemindersCard(
              dailyReminder: p['daily_reminder_enabled'] as bool,
              dailyTime:
                  _parseTime(p['daily_reminder_time'] as String).format(context),
              budgetAlerts: p['budget_alerts_enabled'] as bool,
              monthlySummary: p['monthly_summary_enabled'] as bool,
              onPickTime: _pickTime,
              onDailyChanged: (v) async {
                await _update({'daily_reminder_enabled': v});
                await _syncReminder();
              },
              onBudgetChanged: (v) => _update({'budget_alerts_enabled': v}),
              onSummaryChanged: (v) => _update({'monthly_summary_enabled': v}),
            ),

            const SizedBox(height: 24),

                        ProfileLogoutButton(
                            onLogout: () async {
                await NotificationService.instance.cancelDailyReminder();
                await Supabase.instance.client.auth
                    .signOut(scope: SignOutScope.local);
                if (!context.mounted) return;
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const Login()),
                  (_) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}