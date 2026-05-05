import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:printick/screens/payment/payment_screen.dart';
import 'package:printick/screens/user/order/order_success_screen.dart';
import 'package:printick/services/supabase_storage_service.dart';
import 'package:printick/services/order_supa_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:printick/providers/upload_provider.dart';
import 'package:provider/provider.dart';

class CheckoutScreen extends StatelessWidget {
  final String fileName;
  final String fileUrl;
  final int pages;
  final int copies;
  final bool isColor;
  final double price; // price per page

  const CheckoutScreen({
    super.key,
    required this.fileName,
    required this.fileUrl,
    required this.pages,
    required this.copies,
    required this.isColor,
    required this.price,
  });

  @override
  Widget build(BuildContext context) {
    /// 🔥 CALCULATIONS
    final double printingCost = pages * price;
    final double copiesCost = printingCost * copies;
    const double serviceFee = 2.0;

    final double total = copiesCost + serviceFee;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFB1BAF6), Color(0xFFEABFE9)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              /// 🔹 HEADER
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    _iconBtn(Icons.arrow_back, () {
                      Navigator.pop(context);
                    }),
                    const SizedBox(width: 10),
                    const Text(
                      "Checkout",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              /// 🔹 CONTENT
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    /// 🔥 FILE CARD (SMALL + CLEAN)
                    _glassCard(
                      child: Row(
                        children: [
                          Container(
                            height: 40,
                            width: 40,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.7),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.picture_as_pdf, size: 20),
                          ),
                          const SizedBox(width: 10),

                          /// TEXT INFO
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  fileName,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  "$pages pages • $copies copies • ${isColor ? "Color" : "B/W"}",
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    /// 🔥 BILLING (WITH + VISUAL FLOW)
                    _glassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Billing Summary",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 12),

                          /// STEP 1
                          _row(
                            "Pages ($pages × ₹${price.toStringAsFixed(0)})",
                            "₹${printingCost.toStringAsFixed(2)}",
                          ),

                          /// STEP 2
                          _row(
                            "Copies (× $copies)",
                            "₹${copiesCost.toStringAsFixed(2)}",
                          ),

                          _plusDivider(),

                          /// STEP 3
                          _row(
                            "Service Fee",
                            
                            "₹${serviceFee.toStringAsFixed(2)}",

                          ),

                          const Divider(height: 25),

                          /// TOTAL
                          _row(
                            "Grand Total",
                            "₹${total.toStringAsFixed(2)}",
                            bold: true,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              /// 🔥 BOTTOM BAR
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    /// PRICE
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Total", style: TextStyle(fontSize: 14)),
                        Text(
                          "₹${total.toStringAsFixed(2)}",
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    /// PAY BUTTON
                    ElevatedButton(
                      onPressed: () async {
  HapticFeedback.lightImpact();

  final user = FirebaseAuth.instance.currentUser;

  if (user == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Please login first")),
    );
    return;
  }

  /// 🔥 CALCULATE TOTAL
  final double printingCost = pages * price;
  final double copiesCost = printingCost * copies;
  const double serviceFee = 2.0;
  final double total = copiesCost + serviceFee;

  
  /// 🔥 STEP 1: OPEN PAYMENT SCREEN
  final result = await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => PaymentScreen(amount: total),
    ),
  );

  /// 🔥 USER CANCELLED / FAILED
  if (result != "success") return;

  /// 🔥 Step 2 SHOW LOADING (FAKE PAYMENT)
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => const Center(child: CircularProgressIndicator()),
  );
  // await Future.delayed(const Duration(seconds: 2)); // fake payment

  try {
    /// 🔥 step3  CREATE ORDER (AFTER "PAYMENT")
   final order= await OrderService.createOrder(
      userId: user.uid,
      userName: user.displayName ?? "User",
      userEmail: user.email ?? "",

      fileUrl: fileUrl,
      fileName: fileName,
      filePath: context.read<UploadProvider>().uploadedFilePath!,
      pageCount: pages,

      copies: copies,
      isColor: isColor,

      price: total,

      /// 🔥 IMPORTANT
      paymentStatus: "paid",
      
    );

    Navigator.pop(context); // close loader
    
      /// 🔥 STEP 4: RESET UPLOAD SCREEN
    context.read<UploadProvider>().resetStateOnly();

    /// 🔥 STEP 5: GO TO SUCCESS SCREEN (WITH DATA)
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => OrderSuccessScreen(
      orderId: order['id'],
      token: order['token_number']?.toString() ?? "--",
      queue: int.tryParse(order['queue_number'].toString()) ?? 1,
      status: order['status']?.toString() ?? "pending",
      pages: pages,
      copies: copies,
      isColor: isColor,
      fileName: fileName,
        ),
      ),
    );

    // Navigator.pushReplacement(
    //   context,
    //   MaterialPageRoute(
    //     builder: (_) => const OrderSuccessScreen(),
    //   ),
    // );
  } catch (e) {
    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Payment failed")),
    );
  }
},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(255, 66, 153, 42),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                      "Pay ₹${total.toStringAsFixed(2)}",
  style: const TextStyle(color: Colors.white),
),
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

  /// 🔹 GLASS CARD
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
  Widget _row(String title, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  /// 🔹 + DIVIDER (KEY IMPROVEMENT 🔥)
  Widget _plusDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: const [
          Icon(Icons.add, size: 18, color: Color.fromARGB(255, 4, 0, 0)),
        ],
      ),
    );
  }

  /// 🔹 ICON BUTTON
  Widget _iconBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 40,
        width: 40,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.7),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon),
      ),
    );
  }
}
