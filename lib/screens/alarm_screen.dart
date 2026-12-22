import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../models/media_models.dart';
import '../providers/app_provider.dart';
import '../services/alarm_service.dart';
import '../widgets/media_artwork.dart';

class AlarmScreen extends StatelessWidget {
  final RadioStation? initialStation;

  const AlarmScreen({super.key, this.initialStation});

  Future<void> _openEditor(
    BuildContext context,
    AppProvider app, {
    RadioAlarm? existing,
    RadioStation? presetStation,
  }) async {
    final saved = await showModalBottomSheet<RadioAlarm>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _AlarmEditorSheet(
        existing: existing,
        presetStation: presetStation,
      ),
    );
    if (saved == null) return;
    await app.addOrUpdateAlarm(saved);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(app.s.alarmSaved)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final alarms = app.alarms;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(app.s.alarmClock),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(context, app, presetStation: initialStation),
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.alarm_add_rounded),
        label: Text(app.s.addAlarm),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: isDark ? 0.14 : 0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.accent.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.notifications_active_outlined, color: AppColors.accent),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    app.s.alarmExactPermissionNote,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (alarms.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 56, horizontal: 24),
              child: Column(
                children: [
                  Container(
                    width: 78,
                    height: 78,
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.alarm_rounded,
                      size: 40,
                      color: AppColors.accent,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    app.s.noAlarms,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    app.s.noAlarmsHint,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                  ),
                ],
              ),
            )
          else
            ...alarms.map((alarm) {
              final remaining = AlarmService.timeUntilNext(
                hour: alarm.hour,
                minute: alarm.minute,
              );
              final timeText = AlarmService.formatTime12h(
                alarm.hour,
                alarm.minute,
                isArabic: app.isArabic,
              );
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(
                    color: alarm.enabled
                        ? AppColors.accent.withValues(alpha: 0.55)
                        : Theme.of(context).dividerColor,
                    width: alarm.enabled ? 1.4 : 1,
                  ),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => _openEditor(context, app, existing: alarm),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    timeText,
                                    style: TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w900,
                                      color: alarm.enabled
                                          ? (isDark
                                              ? AppColors.darkTextPrimary
                                              : AppColors.lightTextPrimary)
                                          : (isDark
                                              ? AppColors.darkTextSecondary
                                              : AppColors.lightTextSecondary),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: alarm.repeatDaily
                                              ? AppColors.teal.withValues(alpha: 0.16)
                                              : AppColors.indigo.withValues(alpha: 0.16),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          alarm.repeatDaily ? app.s.daily : app.s.oneTime,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: alarm.repeatDaily
                                                ? AppColors.teal
                                                : AppColors.indigo,
                                          ),
                                        ),
                                      ),
                                      if (alarm.enabled)
                                        Text(
                                          app.s.alarmNextIn(
                                            AlarmService.formatRemaining(
                                              remaining,
                                              isArabic: app.isArabic,
                                            ),
                                          ),
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: isDark
                                                ? AppColors.darkTextSecondary
                                                : AppColors.lightTextSecondary,
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: alarm.enabled,
                              activeThumbColor: AppColors.accent,
                              onChanged: (val) => app.toggleAlarmEnabled(alarm.id, val),
                            ),
                          ],
                        ),
                        const Divider(height: 20),
                        Row(
                          children: [
                            MediaArtwork(
                              imageUrl: alarm.logoUrl,
                              fallbackLabel: alarm.stationName,
                              size: 40,
                              borderRadius: 10,
                              fallbackIcon: Icons.radio_rounded,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                alarm.stationName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: app.s.delete,
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                color: AppColors.liveRed,
                              ),
                              onPressed: () async {
                                await app.deleteAlarm(alarm.id);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(app.s.alarmDeleted)),
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _AlarmEditorSheet extends StatefulWidget {
  final RadioAlarm? existing;
  final RadioStation? presetStation;

  const _AlarmEditorSheet({this.existing, this.presetStation});

  @override
  State<_AlarmEditorSheet> createState() => _AlarmEditorSheetState();
}

class _AlarmEditorSheetState extends State<_AlarmEditorSheet> {
  late TimeOfDay _time;
  late bool _repeatDaily;
  late bool _enabled;
  RadioStation? _selectedStation;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    if (existing != null) {
      _time = TimeOfDay(hour: existing.hour, minute: existing.minute);
      _repeatDaily = existing.repeatDaily;
      _enabled = existing.enabled;
      _selectedStation = existing.toStation();
    } else {
      _time = const TimeOfDay(hour: 7, minute: 0);
      _repeatDaily = true;
      _enabled = true;
      _selectedStation = widget.presetStation;
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time,
    );
    if (picked != null) {
      setState(() => _time = picked);
    }
  }

  Future<void> _pickStation(AppProvider app) async {
    final picked = await showModalBottomSheet<RadioStation>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _StationPickerSheet(selectedId: _selectedStation?.id),
    );
    if (picked != null) {
      setState(() => _selectedStation = picked);
    }
  }

  void _save(AppProvider app) {
    final station = _selectedStation;
    if (station == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(app.s.alarmStationRequired),
          backgroundColor: AppColors.liveRed,
        ),
      );
      return;
    }

    final alarm = RadioAlarm(
      id: widget.existing?.id ?? 'alarm_${DateTime.now().millisecondsSinceEpoch}',
      stationId: station.id,
      stationName: station.name,
      streamUrl: station.streamUrl,
      logoUrl: station.logoUrl,
      country: station.country,
      hour: _time.hour,
      minute: _time.minute,
      enabled: _enabled,
      repeatDaily: _repeatDaily,
    );
    Navigator.pop(context, alarm);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    _selectedStation ??= app.favoriteRadios.isNotEmpty
        ? app.favoriteRadios.first
        : (app.allRadios.isNotEmpty ? app.allRadios.first : null);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            widget.existing == null ? app.s.addAlarm : app.s.editAlarm,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 18),
          InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: _pickTime,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppColors.accent.withValues(alpha: 0.4),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    app.s.alarmTime,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    AlarmService.formatTime12h(
                      _time.hour,
                      _time.minute,
                      isArabic: app.isArabic,
                    ),
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      color: AppColors.accent,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            margin: EdgeInsets.zero,
            child: ListTile(
              onTap: () => _pickStation(app),
              leading: _selectedStation != null
                  ? MediaArtwork(
                      imageUrl: _selectedStation!.logoUrl,
                      fallbackLabel: _selectedStation!.name,
                      size: 42,
                      borderRadius: 10,
                    )
                  : const Icon(Icons.radio_rounded, color: AppColors.accent),
              title: Text(
                _selectedStation?.name ?? app.s.selectStation,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(app.s.chooseStationHint, style: const TextStyle(fontSize: 12)),
              trailing: const Icon(Icons.chevron_right_rounded),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            margin: EdgeInsets.zero,
            child: SwitchListTile(
              secondary: const Icon(Icons.repeat_rounded, color: AppColors.teal),
              title: Text(app.s.repeatDaily),
              subtitle: Text(_repeatDaily ? app.s.daily : app.s.oneTime),
              value: _repeatDaily,
              onChanged: (v) => setState(() => _repeatDaily = v),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(app.s.cancel),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: () => _save(app),
                  icon: const Icon(Icons.alarm_on_rounded),
                  label: Text(app.s.save),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StationPickerSheet extends StatefulWidget {
  final String? selectedId;

  const _StationPickerSheet({this.selectedId});

  @override
  State<_StationPickerSheet> createState() => _StationPickerSheetState();
}

class _StationPickerSheetState extends State<_StationPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final q = _query.trim().toLowerCase();

    final favs = app.favoriteRadios.where((st) {
      if (q.isEmpty) return true;
      return st.name.toLowerCase().contains(q) || st.country.toLowerCase().contains(q);
    }).toList();

    final favIds = app.favoriteRadios.map((e) => e.id).toSet();
    final others = app.allRadios.where((st) {
      if (favIds.contains(st.id)) return false;
      if (q.isEmpty) return true;
      return st.name.toLowerCase().contains(q) || st.country.toLowerCase().contains(q);
    }).toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      expand: false,
      builder: (context, scrollCtrl) => Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  app.s.selectStation,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 10),
                TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search_rounded),
                    hintText: app.s.searchRadioHint,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              controller: scrollCtrl,
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
              children: [
                if (favs.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(
                      app.s.alarmFavoriteStations,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: AppColors.accent,
                      ),
                    ),
                  ),
                  ...favs.map((st) => _stationTile(context, app, st)),
                ],
                if (others.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(0, 12, 0, 6),
                    child: Text(
                      app.s.alarmFeaturedStations,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: AppColors.teal,
                      ),
                    ),
                  ),
                  ...others.map((st) => _stationTile(context, app, st)),
                ],
                if (favs.isEmpty && others.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Center(child: Text(app.s.noResults)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _stationTile(BuildContext context, AppProvider app, RadioStation st) {
    final selected = widget.selectedId == st.id;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: () => Navigator.pop(context, st),
        leading: MediaArtwork(
          imageUrl: st.logoUrl,
          fallbackLabel: st.name,
          size: 42,
          borderRadius: 10,
        ),
        title: Text(st.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${app.s.categoryLabel(st.category)} • ${app.s.countryLabel(st.countryCode)}',
          style: const TextStyle(fontSize: 12),
        ),
        trailing: selected
            ? const Icon(Icons.check_circle_rounded, color: AppColors.accent)
            : const Icon(Icons.radio_button_unchecked_rounded),
      ),
    );
  }
}
