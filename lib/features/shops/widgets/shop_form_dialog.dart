import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../app/layouts/widgets/admin_visuals.dart';
import '../models/shop_record.dart';
import '../viewmodels/shop_viewmodel.dart';

class ShopFormDialog extends StatefulWidget {
  const ShopFormDialog({super.key, required this.controller, required this.options, this.shop});

  final ShopViewModel controller;
  final ShopLookups options;
  final ShopRecord? shop;

  @override
  State<ShopFormDialog> createState() => _ShopFormDialogState();
}

class _ShopFormDialogState extends State<ShopFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _ownerName, _name, _phone, _email, _address, _lat, _lng;
  String? _ownerId, _categoryId, _zoneId;
  ShopPhoto? _photo;
  String _error = '';
  bool _saving = false, _picking = false, _uncertain = false;

  bool get _editing => widget.shop != null;

  @override
  void initState() {
    super.initState();
    final shop = widget.shop;
    _ownerId = shop?.ownerId;
    _categoryId = shop?.categoryId;
    _zoneId = shop?.zoneId;
    _ownerName = TextEditingController(text: shop?.ownerName);
    _name = TextEditingController(text: shop?.shopName);
    _phone = TextEditingController(text: shop?.mobile);
    _email = TextEditingController(text: shop?.email);
    _address = TextEditingController(text: shop?.address);
    _lat = TextEditingController(text: shop?.latitude.toString());
    _lng = TextEditingController(text: shop?.longitude.toString());
  }

  @override
  void dispose() {
    for (final controller in [_ownerName, _name, _phone, _email, _address, _lat, _lng]) {
      controller.dispose();
    }
    super.dispose();
  }

  String? _required(String? value) => value == null || value.trim().isEmpty ? 'Required' : null;

  String? _coordinate(String? value, double min, double max) {
    final number = double.tryParse(value?.trim() ?? '');
    if (number == null || !number.isFinite || number < min || number > max) {
      return 'Enter a value from $min to $max.';
    }
    return null;
  }

  Future<void> _pickPhoto() async {
    if (_picking || _saving) return;
    setState(() { _picking = true; _error = ''; });
    try {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (file == null || !mounted) return;
      final length = await file.length();
      if (length <= 0 || length > 5 * 1024 * 1024) {
        throw StateError('Image exceeds 5 MB or is empty.');
      }
      final ext = file.name.split('.').last.toLowerCase();
      final type = switch (ext) {
        'jpg' || 'jpeg' => 'image/jpeg',
        'png' => 'image/png',
        'webp' => 'image/webp',
        _ => null,
      };
      if (type == null) throw StateError('Choose JPG, PNG or WebP.');
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() => _photo = ShopPhoto(bytes: bytes, extension: ext, contentType: type));
    } catch (_) {
      if (mounted) setState(() => _error = 'Choose a JPG, PNG or WebP image no larger than 5 MB.');
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _save() async {
    if (_saving || _picking || _uncertain || !(_formKey.currentState?.validate() ?? false)) return;
    if (_ownerId == null || _categoryId == null || _zoneId == null) {
      setState(() => _error = 'Select an owner, category and delivery zone.');
      return;
    }
    if (_photo == null && (!_editing || (widget.shop?.imagePath.isEmpty ?? true))) {
      setState(() => _error = 'Select a shop photograph.');
      return;
    }

    final draft = ShopDraft(
      ownerId: _ownerId!, ownerName: _ownerName.text, shopName: _name.text,
      mobile: _phone.text, email: _email.text, categoryId: _categoryId!,
      zoneId: _zoneId!, address: _address.text,
      latitude: double.parse(_lat.text.trim()), longitude: double.parse(_lng.text.trim()),
      photo: _photo,
    );

    setState(() { _saving = true; _error = ''; });
    try {
      if (_editing) {
        await widget.controller.edit(widget.shop!, draft);
      } else {
        await widget.controller.create(draft);
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) {
        final message = widget.controller.message(error);
        setState(() {
          _error = message;
          _uncertain = message.contains('creation could not be confirmed');
        });
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final options = widget.options;
    final shop = widget.shop;
    final categories = options.categories.where((item) => item.active || item.id == _categoryId).toList();
    final zones = options.zones.where((item) => item.active || item.id == _zoneId).toList();
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 720, maxHeight: MediaQuery.sizeOf(context).height * .90),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(children: [
                Expanded(
                  child: Text(_editing ? 'Edit shop' : 'Add shop',
                      style: Theme.of(context).textTheme.headlineMedium),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: _saving ? null : () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ]),
              const SizedBox(height: 8),
              if (!_editing)
                const Text('Select an existing shop-owner account. New shops start pending and inactive.',
                    style: TextStyle(color: AdminVisuals.muted)),
              const SizedBox(height: 18),
              Flexible(
                child: SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        const gap = 14.0;
                        final two = constraints.maxWidth >= 520;
                        final width = two ? (constraints.maxWidth - gap) / 2 : constraints.maxWidth;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (_editing)
                              InputDecorator(
                                decoration: const InputDecoration(labelText: 'Owning account'),
                                child: Text(shop!.ownerName),
                              )
                            else
                              _dropdown(
                                label: 'Owning account', value: _ownerId,
                                options: options.owners,
                                onChanged: (value) {
                                  final owner = options.owners.firstWhere((item) => item.id == value);
                                  setState(() {
                                    _ownerId = value;
                                    if ((owner.name ?? '').isNotEmpty) _ownerName.text = owner.name!;
                                    if ((owner.phone ?? '').isNotEmpty) _phone.text = owner.phone!;
                                  });
                                },
                              ),
                            if (!_editing && options.owners.isEmpty)
                              const Padding(
                                padding: EdgeInsets.only(top: 8),
                                child: Text('No shop-owner profiles exist. Create a legitimate owner account before adding a shop.'),
                              ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: gap, runSpacing: gap,
                              children: [
                                SizedBox(width: width, child: _field('Owner name', _ownerName)),
                                SizedBox(width: width, child: _field('Shop name', _name)),
                                SizedBox(width: width, child: _field('Mobile number', _phone,
                                  keyboard: TextInputType.phone,
                                  validate: (v) {
                                    final raw = v?.trim() ?? '';
                                    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
                                    return RegExp(r'^[+0-9 ()-]+$').hasMatch(raw) &&
                                        digits.length >= 7 && digits.length <= 15 ? null : 'Enter a valid phone number.';
                                  })),
                                SizedBox(width: width, child: _field('Email address', _email,
                                  keyboard: TextInputType.emailAddress,
                                  validate: (v) => GetUtils.isEmail(v?.trim() ?? '') ? null : 'Enter a valid email.')),
                                SizedBox(width: width, child: _dropdown(
                                  label: 'Shop category', value: _categoryId, options: categories,
                                  onChanged: (value) => setState(() => _categoryId = value))),
                                SizedBox(width: width, child: _dropdown(
                                  label: 'Delivery zone', value: _zoneId, options: zones,
                                  onChanged: (value) => setState(() => _zoneId = value))),
                              ],
                            ),
                            const SizedBox(height: 14),
                            _field('Shop address', _address, lines: 2),
                            const SizedBox(height: 14),
                            Wrap(spacing: gap, runSpacing: gap, children: [
                              SizedBox(width: width, child: _field(
                                'Latitude', _lat,
                                keyboard: const TextInputType.numberWithOptions(decimal: true, signed: true),
                                validate: (value) => _coordinate(value, -90, 90))),
                              SizedBox(width: width, child: _field(
                                'Longitude', _lng,
                                keyboard: const TextInputType.numberWithOptions(decimal: true, signed: true),
                                validate: (value) => _coordinate(value, -180, 180))),
                            ]),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AdminVisuals.page,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AdminVisuals.border),
                              ),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: SizedBox(
                                      width: 76, height: 68,
                                      child: _photo != null
                                          ? Image.memory(_photo!.bytes, fit: BoxFit.cover,
                                              errorBuilder: (_, _, _) => const Icon(Icons.broken_image))
                                          : shop?.signedImage != null
                                              ? Image.network(shop!.signedImage!, fit: BoxFit.cover,
                                                  errorBuilder: (_, _, _) => const Icon(Icons.storefront))
                                              : const Icon(Icons.add_a_photo_outlined, size: 30),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(_photo != null ? 'New photo selected' : 'Shop photograph',
                                            style: const TextStyle(fontWeight: FontWeight.w600)),
                                        const Text('JPG, PNG or WebP · max 5 MB', style: TextStyle(fontSize: 12)),
                                        TextButton(
                                          onPressed: _saving || _picking ? null : _pickPhoto,
                                          child: Text(_picking ? 'Selecting…' : 'Choose photo'),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (_error.isNotEmpty) ...[
                              const SizedBox(height: 14),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFE4E7),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(_error, style: const TextStyle(color: Color(0xFF9F2937))),
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 12, runSpacing: 8,
                children: [
                  OutlinedButton(
                    onPressed: _saving ? null : () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: _saving || _picking || _uncertain ? null : _save,
                    child: Text(_saving ? 'Saving…' : _editing ? 'Save changes' : 'Create shop'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
    String label, TextEditingController controller, {
    TextInputType? keyboard, int lines = 1, String? Function(String?)? validate,
  }) => TextFormField(
    controller: controller, enabled: !_saving,
    keyboardType: keyboard, maxLines: lines,
    decoration: InputDecoration(labelText: label),
    validator: validate ?? _required,
  );

  Widget _dropdown({
    required String label,
    required String? value,
    required List<ShopOption> options,
    required ValueChanged<String> onChanged,
  }) => DropdownButtonFormField<String>(
    initialValue: options.any((item) => item.id == value) ? value : null,
    isExpanded: true,
    decoration: InputDecoration(labelText: label),
    items: options.map((option) => DropdownMenuItem(
      value: option.id,
      child: Text(option.active ? option.label : '${option.label} (inactive)',
          overflow: TextOverflow.ellipsis),
    )).toList(),
    onChanged: _saving ? null : (value) { if (value != null) onChanged(value); },
    validator: (value) => value == null || value.isEmpty ? 'Select $label' : null,
  );
}
