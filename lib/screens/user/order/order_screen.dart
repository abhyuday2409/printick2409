import 'package:flutter/material.dart';
import 'package:printick/screens/user/home/home_screen.dart';
import 'package:printick/services/supabase_service.dart';

class OrderScreen extends StatefulWidget {
  final String orderId;

  const OrderScreen({
    super.key,
    required this.orderId,
  });

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen>
    with AutomaticKeepAliveClientMixin {

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFB1BAF6),
              Color(0xFFEABFE9),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [

              /// 🔹 HEADER
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [

                    /// 🔥 BACK BUTTON
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(builder: (_) => const HomeScreen()),
                            (route) => false,
                          );
                        },
                        child: Ink(
                          height: 42,
                          width: 42,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.7),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.arrow_back_ios_new, size: 18),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    const Text(
                      "Your Order",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const Spacer(),

                    _liveBadge(),
                  ],
                ),
              ),

              /// 🔥 REALTIME BODY
              Expanded(
                child: StreamBuilder<List<Map<String, dynamic>>>(
                  stream: SupabaseService.client
                      .from('orders')
                      .stream(primaryKey: ['id'])
                      .eq('id', widget.orderId),
                  builder: (context, snapshot) {

                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final order = snapshot.data!.first;
                    final createdAt = order['created_at'];
                    /// 🔥 LIVE DATA
                    final token = order['token_number']?.toString() ?? "--";
                    // final queue = int.tryParse(order['queue_number']?.toString() ?? "0") ?? 0;
                    final status = order['status']?.toString() ?? "pending";
                    final pages = order['page_count'] ?? 0;
                    final copies = order['copies'] ?? 0;
                    final isColor = order['is_color'] ?? false;
                    final fileName = order['file_name'] ?? '';

                    return ListView(
                      padding: const EdgeInsets.all(16),
                      children: [

                        /// 🔥 STATUS
                        _glassCard(
                          child: _statusHeader(status),
                        ),

                        const SizedBox(height: 12),

                        /// 🔥 TIMELINE
                        _glassCard(
                          child: _timeline(status),
                        ),

                        const SizedBox(height: 12),

                        /// 🔥 TOKEN + QUEUE
                        _glassCard(
                          child: Column(
                            children: [
                              const Text(
                                "Your Token:",
                                style: TextStyle(color: Colors.black54),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                token,
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 10),
                            ],
                          ),
                        ),
const SizedBox(height: 12),

FutureBuilder<int>(
  future: _getDynamicQueue(createdAt),
  builder: (context, snapshot) {
    if (!snapshot.hasData) {
      return const SizedBox();
    }

    final dynamicQueue = snapshot.data!;

    return _glassCard(
      child: Column(
        children: [
          const Text(
            "Live Queue Status",
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 6),
          Text(
            _getDynamicQueueText(dynamicQueue, status),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  },
),
                        const SizedBox(height: 12),

                        /// 🔥 WAIT TIME
            

                        const SizedBox(height: 12),

                        /// 🔥 DETAILS
                        _glassCard(
                          child: ExpansionTile(
                            title: const Text("Order Details"),
                            children: [
                              _row("File", fileName),
                              _row("Pages", "$pages"),
                              _row("Copies", "$copies"),
                              _row("Type", isColor ? "Color" : "B/W"),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 🔥 STATUS HEADER
  Widget _statusHeader(String status) {
    IconData icon;
    Color color;
    String text;

    switch (status) {
      case "printing":
        icon = Icons.print;
        color = Colors.blue;
        text = "Printing...";
        break;
      case "completed":
        icon = Icons.check_circle;
        color = Colors.green;
        text = "Ready for Pickup";
        break;
      default:
        icon = Icons.hourglass_bottom;
        color = const Color.fromARGB(255, 237, 65, 2);
        text = "Pending in Queue";
    }

    return Row(
      children: [
        Icon(icon, color: color, size: 30),
        const SizedBox(width: 10),
        Text(
          text,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  /// 🔥 TIMELINE
  Widget _timeline(String status) {
    return Column(
      children: [
        _step("Queued", true),
        _step("Printing", status == "printing" || status == "completed"),
        _step("Completed", status == "completed"),
      ],
    );
  }

  Widget _step(String title, bool done) {
    return Row(
      children: [
        Icon(
          done ? Icons.check_circle : Icons.radio_button_unchecked,
          color: done ? Colors.green : Colors.grey,
        ),
        const SizedBox(width: 8),
        Text(title),
      ],
    );
  }

  /// 🔹 CARD
  Widget _glassCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.6),
        borderRadius: BorderRadius.circular(18),
      ),
      child: child,
    );
  }

  /// 🔹 ROW
  Widget _row(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(flex: 3, child: Text(title)),
          Expanded(
            flex: 7,
            child: Text(
              value,
              textAlign: TextAlign.right,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }


Future<int> _getDynamicQueue(String createdAt) async {
  final response = await SupabaseService.client
      .from('orders')
      .select('id')
      .filter('status', 'in', '(pending,printing)')
      .lt('created_at', createdAt);

  return response.length;
}

String _getDynamicQueueText(int queue, String status) {
  if (status == "printing") return "🟢 Your turn • Printing now";
  if (queue == 0) return "You are next 🥳";
  if (queue == 1) return "1 person ahead of you";
  return "$queue people ahead of you";
}

  /// 🔥 LIVE BADGE
  Widget _liveBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.green,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Text(
        "LIVE",
        style: TextStyle(color: Colors.white),
      ),
    );
  }
}