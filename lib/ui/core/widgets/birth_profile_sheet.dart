import 'package:flutter/material.dart';

import '../../../domain/models/birth_profile.dart';

/// Modal bottom sheet for editing primary or partner Vedic birth details
/// with 1-tap city coordinate presets.
class BirthProfileSheet extends StatefulWidget {
  const BirthProfileSheet({
    super.key,
    required this.title,
    required this.initial,
    required this.onSave,
  });

  final String title;
  final BirthProfile initial;
  final ValueChanged<BirthProfile> onSave;

  @override
  State<BirthProfileSheet> createState() => _BirthProfileSheetState();
}

class _BirthProfileSheetState extends State<BirthProfileSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _dobCtrl;
  late final TextEditingController _tobCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _latCtrl;
  late final TextEditingController _lonCtrl;
  late String _gender;
  late String _language;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.initial.name);
    _dobCtrl = TextEditingController(text: widget.initial.dob);
    _tobCtrl = TextEditingController(text: widget.initial.tob);
    _cityCtrl = TextEditingController(text: widget.initial.cityName);
    _latCtrl = TextEditingController(text: widget.initial.lat.toString());
    _lonCtrl = TextEditingController(text: widget.initial.lon.toString());
    _gender = widget.initial.gender;
    _language = widget.initial.language;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _dobCtrl.dispose();
    _tobCtrl.dispose();
    _cityCtrl.dispose();
    _latCtrl.dispose();
    _lonCtrl.dispose();
    super.dispose();
  }

  void _applyCity(CityPreset preset) {
    setState(() {
      _cityCtrl.text = preset.name;
      _latCtrl.text = preset.lat.toString();
      _lonCtrl.text = preset.lon.toString();
    });
  }

  void _submit() {
    final lat = double.tryParse(_latCtrl.text.trim()) ?? widget.initial.lat;
    final lon = double.tryParse(_lonCtrl.text.trim()) ?? widget.initial.lon;
    widget.onSave(
      widget.initial.copyWith(
        name: _nameCtrl.text.trim().isEmpty
            ? widget.initial.name
            : _nameCtrl.text.trim(),
        dob: _dobCtrl.text.trim().isEmpty
            ? widget.initial.dob
            : _dobCtrl.text.trim(),
        tob: _tobCtrl.text.trim().isEmpty
            ? widget.initial.tob
            : _tobCtrl.text.trim(),
        cityName: _cityCtrl.text.trim().isEmpty
            ? widget.initial.cityName
            : _cityCtrl.text.trim(),
        lat: lat,
        lon: lon,
        gender: _gender,
        language: _language,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, bottomInset + 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.title,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Full Name'),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _dobCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Date of Birth (DD/MM/YYYY)',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _tobCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Time (HH:MM 24h)',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Quick City Presets',
              style: Theme.of(context).textTheme.labelMedium,
            ),
            const SizedBox(height: 6),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final preset in CityPreset.defaults)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ActionChip(
                        label: Text(preset.name.split(',').first),
                        onPressed: () => _applyCity(preset),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _cityCtrl,
              decoration: const InputDecoration(labelText: 'Birth City'),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _latCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Latitude'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _lonCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Longitude'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'male', label: Text('Male')),
                    ButtonSegment(value: 'female', label: Text('Female')),
                  ],
                  selected: {_gender},
                  onSelectionChanged: (s) => setState(() => _gender = s.first),
                ),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'en', label: Text('English')),
                    ButtonSegment(value: 'hi', label: Text('हिन्दी')),
                  ],
                  selected: {_language},
                  onSelectionChanged: (s) =>
                      setState(() => _language = s.first),
                ),
              ],
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.check_rounded),
              label: const Text('Save Birth Profile'),
            ),
          ],
        ),
      ),
    );
  }
}
