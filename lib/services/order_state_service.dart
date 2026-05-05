import 'package:printick/services/supabase_service.dart';

class OrderStateService {
  /// ✅ KEEP (fallback / single fetch)
  static Future<Map<String, dynamic>?> getActiveOrder(String userId) async {
    final response = await SupabaseService.client
        .from('orders')
        .select()
        .eq('user_id', userId)
        .filter('status', 'in', '(pending,printing)')
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();

    return response;
  }

  /// 🔥 NEW → STREAM ACTIVE ORDERS (REALTIME)
static Stream<List<Map<String, dynamic>>> streamActiveOrders(String userId) {
  return SupabaseService.client
      .from('orders')
      .stream(primaryKey: ['id'])
      .eq('user_id', userId)
      .order('created_at', ascending: false)
      .map((orders) => orders.where((order) {
            final status = order['status'];
            return status == 'pending' || status == 'printing';
          }).toList());
}

  /// 🔥 NEW → STREAM HISTORY (COMPLETED)
static Stream<List<Map<String, dynamic>>> streamHistoryOrders(String userId) {
  return SupabaseService.client
      .from('orders')
      .stream(primaryKey: ['id'])
      .eq('user_id', userId)
      .order('created_at', ascending: false)
      .map((orders) => orders.where((order) {
            return order['status'] == 'completed';
          }).take(10).toList());
}
}