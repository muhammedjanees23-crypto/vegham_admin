import 'package:flutter/material.dart';

import '../../../app/layouts/widgets/admin_visuals.dart';
import '../models/shop_record.dart';

class ShopDetailsDialog extends StatelessWidget {
  const ShopDetailsDialog({super.key, required this.shop, required this.onEdit, required this.onProducts});

  final ShopRecord shop;
  final VoidCallback onEdit;
  final VoidCallback onProducts;

  @override
  Widget build(BuildContext context) {
    final entries = <String, String>{
      'Owner': shop.ownerName, 'Phone': shop.mobile, 'Email': shop.email,
      'Category': shop.category, 'Delivery zone': shop.zone,
      'Address': shop.address, 'GPS': '${shop.latitude}, ${shop.longitude}',
      'Approval status': shop.status.label, 'Active': shop.active ? 'Yes' : 'No',
    };
    return AlertDialog(
      title: Text(shop.shopName),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  height: 150,
                  child: shop.signedImage == null
                      ? const ColoredBox(color: AdminVisuals.paleGreen,
                          child: Icon(Icons.storefront, size: 55, color: AdminVisuals.green))
                      : Image.network(shop.signedImage!, fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const Icon(Icons.broken_image)),
                ),
              ),
              const SizedBox(height: 12),
              for (final entry in entries.entries)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: Text(entry.key, style: const TextStyle(color: AdminVisuals.muted))),
                      const SizedBox(width: 12),
                      Expanded(flex: 2, child: SelectableText(entry.value.isEmpty ? '—' : entry.value,
                        style: const TextStyle(fontWeight: FontWeight.w600))),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: onProducts, child: const Text('Products')),
        TextButton(onPressed: onEdit, child: const Text('Edit')),
        ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
      ],
    );
  }
}
