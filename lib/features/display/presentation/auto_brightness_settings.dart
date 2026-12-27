import 'package:material_ui/material_ui.dart';
import 'package:remya_ui/remya_ui.dart';
import 'package:remya_ui/settings_ui.dart';

import '../../settings/domain/settings_catalog.dart';
import '../application/auto_brightness.dart';
import '../application/display_controller.dart';

const _sources = {
  'sensor': 'Light sensor',
  'daylight': 'Daylight',
  'camera': 'Camera',
};

/// One automatic brightness row of the Display page.
class AutoBrightnessRow extends StatelessWidget {
  const AutoBrightnessRow({
    super.key,
    required this.setting,
    required this.controller,
  });
  final SettingSpec setting;
  final DisplayController controller;

  @override
  Widget build(BuildContext context) {
    final state = controller.autoBrightness;
    final text = Theme.of(context).textTheme;
    final details = state == null
        ? const ['Reading…']
        : _details(state, RemyaFormats.of(context));
    return SettingRow(
      id: setting.id,
      label: Column(
        crossAxisAlignment: .start,
        children: [
          Text(setting.title, style: text.bodyLarge),
          const SizedBox(height: 6),
          Text(setting.reason, style: text.bodySmall),
          for (final detail in details) ...[
            const SizedBox(height: 4),
            Text(detail, style: text.bodyMedium),
          ],
        ],
      ),
      control: Semantics(
        label: setting.title,
        child: KeyedSubtree(
          key: ValueKey('display-control-${setting.id}'),
          child: _control(state),
        ),
      ),
    );
  }

  List<String> _details(AutoBrightness state, RemyaFormats formats) {
    final output = state.outputs[controller.selected?.name];
    return switch (setting.id) {
      autoBrightnessEnabledId when state.enabled => [_status(state, formats)],
      autoBrightnessEnabledId when !state.usable => [
        'No light source is available.',
      ],
      autoBrightnessSourceId => [
        if (state.source == 'daylight')
          'Estimated from the time of day and your time zone, not measured.',
        if (state.source == 'camera')
          'Takes a short reading every '
              '${state.interval == 1 ? 'minute' : '${state.interval} minutes'}. '
              'The camera light turns on. Images are never saved.',
        for (final MapEntry(:key, :value) in state.sources.entries)
          if (!value.available) '${_sources[key] ?? key}: ${value.reason}',
      ],
      autoBrightnessOutputId when output != null => [
        if (output.error case final error?)
          error
        else if (output.held)
          'Keeping your brightness until the light changes',
      ],
      _ => const [],
    };
  }

  String _status(AutoBrightness state, RemyaFormats formats) {
    if (state.error ?? state.paused case final reason?) return reason;
    final source = _sources[state.source] ?? 'No light source';
    return switch (state.readAt) {
      final at? when state.source == 'camera' =>
        '$source, checked ${formats.time(at)}',
      _ => source,
    };
  }

  Widget _control(AutoBrightness? state) {
    void write(String value, [String suffix = '']) =>
        controller.setAutoBrightness('${setting.id}$suffix', value);
    switch (setting.id) {
      case autoBrightnessEnabledId:
        return Switch(
          value: state?.enabled ?? false,
          onChanged: state == null || !state.usable
              ? null
              : (value) => write('$value'),
        );
      case autoBrightnessSourceId:
        return SettingsDropdown<String>.options(
          width: 232,
          options: [
            for (final MapEntry(:key, :value) in _sources.entries)
              SettingsChoiceOption(
                value: key,
                label: value,
                enabled: state?.sources[key]?.available ?? false,
              ),
          ],
          selected: state?.source,
          hintText: 'Unavailable',
          onSelected: state == null ? null : write,
        );
      case autoBrightnessIntervalId:
        return SettingsNumberField(
          // A failed write must drop the value the field still shows.
          key: ValueKey(controller.errorMessage),
          value: state?.interval ?? 5,
          min: 1,
          max: 120,
          suffix: 'min',
          onChanged: state == null ? null : (value) => write('$value'),
        );
      case autoBrightnessOutputId:
        final name = controller.selected?.name;
        final output = state?.outputs[name];
        return Switch(
          value: output?.enabled ?? false,
          onChanged: output == null
              ? null
              : (value) => write('$value', ':$name'),
        );
      default:
        return SettingsButton(
          label: 'Reset',
          onPressed: state == null ? null : () => write('reset'),
        );
    }
  }
}
