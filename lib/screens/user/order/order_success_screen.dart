import 'package:flutter/material.dart';
import 'package:printick/screens/user/order/order_screen.dart';


class OrderSuccessScreen extends StatelessWidget {
  final String orderId;
  final String token;
  final int queue;
  final String status;
  final int pages;
  final int copies;
  final bool isColor;
  final String fileName;

  const OrderSuccessScreen({
    super.key,
    required this.orderId,
    required this.token,
    required this.queue,
    required this.status,
    required this.pages,
    required this.copies,
    required this.isColor,
    required this.fileName,
  });

  @override
  Widget build(BuildContext context) {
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
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              /// 🔥 SUCCESS ICON
              Container(
                height: 100,
                width: 100,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.8),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  color: Colors.green,
                  size: 50,
                ),
              ),

              const SizedBox(height: 20),

              /// TITLE
              const Text(
                "Order Placed Successfully🎉",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                "Your print is added to queue",
                style: TextStyle(color: Colors.black54),
              ),

              const SizedBox(height: 30),

              /// 🔥 TOKEN (MAIN HIGHLIGHT)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 18,
                ),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Text(
                      "Your Token:",
                      style: TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      token.isEmpty ? "--" : token,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              /// 🔥 DETAILS CARD
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                _row(
  "Queue Position:",
  queue == 0
      ? "🟢 You are 1st\n          in Line"
      : "$queue People Ahead of You",
),
                    const SizedBox(height: 8),
                    _row("Status", status.toUpperCase()),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              /// 🔥 BUTTONS
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    /// TRACK ORDER
                    ElevatedButton(
 onPressed: () {
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (_) => OrderScreen(
  orderId: orderId,
)
    ),
  );
},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        "Track Order",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),

                    const SizedBox(height: 10),

                    /// HOME
                    OutlinedButton(

                    onPressed: () {
  Navigator.pushNamedAndRemoveUntil(
    context,
    '/home',
    (route) => false,
  );
},
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                      ),
                      child: const Text("Go Home"),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 🔹 ROW
 Widget _row(String title, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// TITLE
        Expanded(
          flex: 4,
          child: Text(title),
        ),

        /// VALUE
        Expanded(
          flex: 6,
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
}