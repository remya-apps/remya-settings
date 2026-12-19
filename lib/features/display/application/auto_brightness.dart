const autoBrightnessEnabledId = 'auto-brightness.enabled';
const autoBrightnessSourceId = 'auto-brightness.source';
const autoBrightnessIntervalId = 'auto-brightness.interval';
const autoBrightnessOutputId = 'auto-brightness.output';
const autoBrightnessResetId = 'auto-brightness.reset';

const autoBrightnessSettingIds = {
  autoBrightnessEnabledId,
  autoBrightnessSourceId,
  autoBrightnessIntervalId,
  autoBrightnessOutputId,
  autoBrightnessResetId,
};

/// Core's `auto-brightness` state.
class AutoBrightness {
  AutoBrightness(Map<String, dynamic> map)
    : enabled = map['enabled'] as bool,
      source = map['source'] as String?,
      sources = {
        for (final raw in map['sources'] as List)
          raw['id'] as String: (
            available: raw['available'] as bool,
            reason: raw['reason'] as String,
          ),
      },
      interval = map['interval'] as int,
      readAt = switch (map['read_at']) {
        final int seconds => DateTime.fromMillisecondsSinceEpoch(
          seconds * 1000,
        ),
        _ => null,
      },
      paused = map['paused'] as String?,
      error = map['error'] as String?,
      outputs = {
        for (final raw in map['outputs'] as List)
          raw['output'] as String: (
            enabled: raw['enabled'] as bool,
            held: raw['held'] as bool,
            error: raw['error'] as String?,
          ),
      };

  final bool enabled;
  final String? source;
  final Map<String, ({bool available, String reason})> sources;

  /// Minutes between camera readings.
  final int interval;
  final DateTime? readAt;
  final String? paused;
  final String? error;
  final Map<String, ({bool enabled, bool held, String? error})> outputs;

  bool get usable => enabled || sources.values.any((s) => s.available);
}
