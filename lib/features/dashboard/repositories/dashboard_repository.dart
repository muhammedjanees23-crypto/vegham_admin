import 'package:flutter/material.dart';

import '../models/dashboard_data.dart';

/// UI-only preview source for Step 8. Replace with the Supabase repository
/// in Step 9. These are fictional example records, NOT database records.
class DashboardRepository {
  DashboardData getPreview() => const DashboardData(
        totalShops: 248,
        activeShops: 196,
        pendingShops: 32,
        rejectedShops: 20,
        totalProducts: 3462,
        categories: [
          ShopCategoryCount('Food & Restaurant', 78, Color(0xFF078C36)),
          ShopCategoryCount('Groceries', 52, Color(0xFF83D925)),
          ShopCategoryCount('Vegetables & Fruits', 36, Color(0xFFB2F643)),
          ShopCategoryCount('Bakery', 28, Color(0xFFF6C83A)),
          ShopCategoryCount('Stationery', 22, Color(0xFFA6E4D2)),
          ShopCategoryCount('Medicines', 20, Color(0xFF51CFC5)),
          ShopCategoryCount('Others', 12, Color(0xFFCFD9D5)),
        ],
        recentShops: [
          ShopPreview(
            id: 'preview-1',
            name: 'Fresh Bite Restaurant',
            category: 'Food & Restaurant',
            zone: 'Zone 1',
            owner: 'Ramesh K.',
            registeredOn: '17 Dec 2026, 10:24 AM',
            status: ShopStatus.pending,
          ),
          ShopPreview(
            id: 'preview-2',
            name: 'City Mart Groceries',
            category: 'Groceries',
            zone: 'Zone 3',
            owner: 'Aisha M.',
            registeredOn: '17 Dec 2026, 09:18 AM',
            status: ShopStatus.pending,
          ),
          ShopPreview(
            id: 'preview-3',
            name: 'Green Valley Vegetables',
            category: 'Vegetables & Fruits',
            zone: 'Zone 2',
            owner: 'Suresh P.',
            registeredOn: '16 Dec 2026, 08:45 PM',
            status: ShopStatus.approved,
            isActive: true,
          ),
          ShopPreview(
            id: 'preview-4',
            name: 'Sweet Oven Bakery',
            category: 'Bakery',
            zone: 'Zone 4',
            owner: 'Nikhil S.',
            registeredOn: '16 Dec 2026, 05:20 PM',
            status: ShopStatus.approved,
            isActive: true,
          ),
          ShopPreview(
            id: 'preview-5',
            name: 'CarePlus Pharmacy',
            category: 'Medicines',
            zone: 'Zone 5',
            owner: 'Dr. Fathima N.',
            registeredOn: '15 Dec 2026, 02:31 PM',
            status: ShopStatus.rejected,
          ),
        ],
      );
}
