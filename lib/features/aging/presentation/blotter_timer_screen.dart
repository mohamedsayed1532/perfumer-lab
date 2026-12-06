import 'dart:async';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:perfumery_lab/core/l10n/l10n_ext.dart';
import 'package:perfumery_lab/core/services/lab_notification_service.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/core/theme/app_typography.dart';
import 'package:perfumery_lab/core/theme/liquid_glass.dart';

class _BlotterLogEntry {
  final String stage;
  final Duration elapsed;
  final String note;
  const _BlotterLogEntry({
    required this.stage,
    required this.elapsed,
    required this.note,
  });
}

/// Interactive blotter evaporation stopwatch & stage-by-stage scent logger.
class BlotterTimerScreen extends StatefulWidget {
  final String? formulaName;
  const BlotterTimerScreen({super.key, this.formulaName});

  @override
  State<BlotterTimerScreen> createState() => _BlotterTimerScreenState();
}

class _BlotterTimerScreenState extends State<BlotterTimerScreen> {
  Timer? _timer;
  bool _running = false;
  Duration _elapsed = Duration.zero;
  final _noteController = TextEditingController();
  final List<_BlotterLogEntry> _logs = [];

  @override
  void dispose() {
    _timer?.cancel();
    _noteController.dispose();
    super.dispose();
  }

  String _currentStage(BuildContext context, Duration d) {
    final l10n = context.l10n;
    if (d.inMinutes < 15) return l10n.blotterTopNotesStage;
    if (d.inHours < 4) return l10n.blotterHeartNotesStage;
    if (d.inHours < 12) return l10n.blotterBaseNotesStage;
    return l10n.blotterDeepDrydownStage;
  }

  String _formatDuration(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  void _toggleTimer() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }
    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsed += const Duration(seconds: 1));
    });
  }

  void _addNote() {
    final txt = _noteController.text.trim();
    if (txt.isEmpty) return;
    setState(() {
      _logs.insert(
        0,
        _BlotterLogEntry(
          stage: _currentStage(context, _elapsed),
          elapsed: _elapsed,
          note: txt,
        ),
      );
      _noteController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final accent = AppColors.accent.resolveFrom(context);
    final stage = _currentStage(context, _elapsed);

    return LiquidGlassBackground(
      child: CupertinoPageScaffold(
        backgroundColor: CupertinoColors.transparent,
        navigationBar: CupertinoNavigationBar(
          backgroundColor: AppColors.liquidGlassBg.resolveFrom(context),
          middle: Text(widget.formulaName == null
              ? l10n.blotterTimerTitle
              : l10n.blotterWithName(widget.formulaName!)),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              LiquidGlass(
                borderRadius: BorderRadius.circular(18),
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      stage.toUpperCase(),
                      style: AppTypography.caption1(context).copyWith(
                        fontWeight: FontWeight.w700,
                        color: accent,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _formatDuration(_elapsed),
                      style: AppTypography.precisionNumber(context, fontSize: 40),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CupertinoButton.filled(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 10),
                          onPressed: _toggleTimer,
                          child: Text(_running ? l10n.pauseLabel : l10n.startStripLabel),
                        ),
                        const SizedBox(width: 10),
                        CupertinoButton(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          color:
                              AppColors.recessedWell.resolveFrom(context),
                          onPressed: () {
                            _timer?.cancel();
                            setState(() {
                              _running = false;
                              _elapsed = Duration.zero;
                            });
                          },
                          child: Text(
                            l10n.resetLabel,
                            style: TextStyle(
                                color: AppColors.label.resolveFrom(context)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CupertinoButton(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          onPressed: () {
                            LabNotificationService.instance
                                .scheduleAgingReadyNotification(
                              batchId: 'blotter_30m',
                              batchTitle: l10n.blotterHeartCheck30m(
                                widget.formulaName ?? l10n.blotterGenericName,
                              ),
                              readyAt: DateTime.now()
                                  .add(const Duration(minutes: 30)),
                            );
                          },
                          child: Text(l10n.remind30mBtn),
                        ),
                        CupertinoButton(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          onPressed: () {
                            LabNotificationService.instance
                                .scheduleAgingReadyNotification(
                              batchId: 'blotter_4h',
                              batchTitle: l10n.blotterBaseCheck4h(
                                widget.formulaName ?? l10n.blotterGenericName,
                              ),
                              readyAt:
                                  DateTime.now().add(const Duration(hours: 4)),
                            );
                          },
                          child: Text(l10n.remind4hBtn),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              LiquidGlass(
                borderRadius: BorderRadius.circular(14),
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: CupertinoTextField(
                        controller: _noteController,
                        placeholder: l10n.blotterLogPlaceholder,
                        padding: const EdgeInsets.all(10),
                      ),
                    ),
                    const SizedBox(width: 8),
                    CupertinoButton.filled(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      onPressed: _addNote,
                      child: Text(l10n.logBtn),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              for (final entry in _logs)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: LiquidGlass(
                    borderRadius: BorderRadius.circular(12),
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _formatDuration(entry.elapsed),
                          style: AppTypography.monoData(
                            context,
                            fontSize: 12,
                            color: accent,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(entry.stage,
                                  style: AppTypography.caption1(context)),
                              const SizedBox(height: 2),
                              Text(entry.note,
                                  style: AppTypography.body(context)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
