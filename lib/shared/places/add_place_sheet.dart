import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/errors/exceptions.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/shared/location/device_locator.dart';
import 'package:flutter_template/shared/matches/match_request.dart';
import 'package:flutter_template/shared/matches/match_requests_repository.dart';
import 'package:flutter_template/shared/places/places_repository.dart';
import 'package:flutter_template/shared/widgets/buttons.dart';
import 'package:flutter_template/theme/tokens/colors.dart';
import 'package:flutter_template/theme/tokens/typography.dart';

/// Adds a Place (a home, a garden, a hall you can use) and returns it, or
/// null when the sheet is closed. The name is public; the API refuses one that
/// holds the street address (api#840), and its sentence is shown.
Future<MyPlace?> showAddPlaceSheet(BuildContext context) =>
    showModalBottomSheet<MyPlace>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => const FractionallySizedBox(
        heightFactor: 0.9,
        child: AddPlaceSheet(),
      ),
    );

class AddPlaceSheet extends ConsumerStatefulWidget {
  const AddPlaceSheet({super.key});

  @override
  ConsumerState<AddPlaceSheet> createState() => _AddPlaceSheetState();
}

class _AddPlaceSheetState extends ConsumerState<AddPlaceSheet> {
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _notes = TextEditingController();
  Province? _province;
  String _city = '';
  List<String> _cities = const [];
  bool _loadingCities = false;
  bool _citiesFailed = false;
  ({double lat, double lng})? _pin;
  bool _locating = false;
  bool _saving = false;
  String? _problem;

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickProvince(Province p) async {
    setState(() {
      _province = p;
      _city = '';
      _cities = const [];
      _loadingCities = true;
      _citiesFailed = false;
    });
    List<String>? cities;
    try {
      cities = await ref.read(placesRepositoryProvider).cities(p.code);
    } on Object {
      // Shown with a retry below, never as an empty list of cities.
      cities = null;
    }
    if (!mounted || _province != p) return;
    setState(() {
      _cities = cities ?? const [];
      _citiesFailed = cities == null;
      _loadingCities = false;
    });
  }

  Future<void> _useMyLocation() async {
    setState(() {
      _locating = true;
      _problem = null;
    });
    final found = await ref.read(deviceLocatorProvider).locate();
    if (!mounted) return;
    setState(() {
      _locating = false;
      if (found.isOk) {
        _pin = (lat: found.lat!, lng: found.lng!);
      } else {
        _problem = context.l10n.placeLocateFailed;
      }
    });
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final province = _province;
    if (_name.text.trim().isEmpty ||
        _address.text.trim().isEmpty ||
        province == null ||
        _city.isEmpty) {
      setState(() => _problem = l10n.placeRequired);
      return;
    }
    setState(() {
      _saving = true;
      _problem = null;
    });
    try {
      final geocoder = ref.read(placeGeocoderProvider);
      final area = '$_city, ${province.name}, $placeCountry';
      final pin = _pin ??
          await geocoder.find('${_address.text.trim()}, $area') ??
          await geocoder.find(area);
      if (pin == null) {
        if (mounted) setState(() => _problem = l10n.placeNoPin);
        return;
      }
      final place = await ref.read(placesRepositoryProvider).create(
            NewPlace(
              name: _name.text,
              addressLine: _address.text,
              city: _city,
              state: province.name,
              lat: pin.lat,
              lng: pin.lng,
              notes: _notes.text,
            ),
          );
      ref.invalidate(myPlacesProvider);
      if (mounted) Navigator.pop(context, place);
    } on Object catch (e) {
      if (mounted) {
        setState(
          () => _problem = e is AppException ? e.message : l10n.placeSaveFailed,
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provinces = ref.watch(provincesProvider);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.placeAdd, style: AppTypography.display(size: 20)),
          const SizedBox(height: 4),
          Text(
            l10n.placeAddressPrivate,
            style: AppTypography.body(size: 13, color: AppColors.textMuted),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView(
              children: [
                TextField(
                  key: const ValueKey('place-name'),
                  controller: _name,
                  maxLength: 120,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: l10n.placeName,
                    helperText: l10n.placeNamePublic,
                    helperMaxLines: 2,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  key: const ValueKey('place-address'),
                  controller: _address,
                  maxLength: 200,
                  decoration: InputDecoration(labelText: l10n.placeAddress),
                ),
                const SizedBox(height: 8),
                provinces.when(
                  loading: () =>
                      const LinearProgressIndicator(color: AppColors.accent),
                  error: (_, __) => Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.placeProvincesFailed,
                          style: AppTypography.body(size: 13),
                        ),
                      ),
                      TextButton(
                        onPressed: () => ref.invalidate(provincesProvider),
                        child: Text(l10n.retry),
                      ),
                    ],
                  ),
                  data: (list) => _Menu(
                    label: l10n.placeProvince,
                    value: _province?.name ?? '',
                    options: [for (final p in list) p.name],
                    onPicked: (name) =>
                        _pickProvince(list.firstWhere((p) => p.name == name)),
                  ),
                ),
                if (_loadingCities)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 16),
                    child: LinearProgressIndicator(color: AppColors.accent),
                  )
                else if (_citiesFailed && _province != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.placeCitiesFailed,
                            style: AppTypography.body(size: 13),
                          ),
                        ),
                        TextButton(
                          onPressed: () => _pickProvince(_province!),
                          child: Text(l10n.retry),
                        ),
                      ],
                    ),
                  )
                else if (_province != null)
                  _Menu(
                    label: l10n.placeCity,
                    value: _city,
                    options: _cities,
                    onPicked: (c) => setState(() => _city = c),
                  ),
                TextField(
                  controller: _notes,
                  maxLength: 500,
                  maxLines: 3,
                  minLines: 2,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(labelText: l10n.placeNotes),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: _locating ? null : _useMyLocation,
                    icon: _locating
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            _pin == null
                                ? Icons.my_location_rounded
                                : Icons.check_rounded,
                            size: 18,
                          ),
                    label: Text(
                      _pin == null
                          ? l10n.placeUseMyLocation
                          : l10n.placePinFromDevice,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_problem != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                _problem!,
                style: AppTypography.body(size: 13, color: AppColors.warning),
              ),
            ),
          PrimaryButton(
            label: l10n.placeSave,
            isLoading: _saving,
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    );
  }
}

/// A dropdown you can type into to narrow a long list.
class _Menu extends StatelessWidget {
  const _Menu({
    required this.label,
    required this.value,
    required this.options,
    required this.onPicked,
  });

  final String label;
  final String value;
  final List<String> options;
  final ValueChanged<String> onPicked;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: DropdownMenu<String>(
          key: ValueKey('$label|$value|${options.length}'),
          label: Text(label),
          initialSelection: options.contains(value) ? value : null,
          expandedInsets: EdgeInsets.zero,
          enableFilter: true,
          requestFocusOnTap: true,
          menuHeight: 280,
          dropdownMenuEntries: [
            for (final o in options) DropdownMenuEntry(value: o, label: o),
          ],
          onSelected: (v) {
            if (v != null) onPicked(v);
          },
        ),
      );
}
