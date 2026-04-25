import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 4), _autoSlide);
  }

  void _autoSlide() async {
    while (mounted) {
      await Future.delayed(const Duration(seconds: 4));

      if (_currentPage < 5) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }

      _controller.animateToPage(
        _currentPage,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      );
    }
  }

@override
Widget build(BuildContext context) {
  return Scaffold(
    body: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color.fromARGB(255, 183, 191, 242),
            Color.fromARGB(255, 229, 177, 228),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [

            /// 🔝 HEADER
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [

                  /// Greeting
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        "Hello 👋",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color.fromARGB(255, 57, 57, 100),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        "Printick User",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  /// Icons
                  Row(
                    children: [
                      _iconButton(Icons.search),
                      const SizedBox(width: 10),
                      _iconButton(Icons.notifications_none),
                    ],
                  )
                ],
              ),
            ),

            /// 🔥 BODY
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [

                  const SizedBox(height: 20),
                  SizedBox(
                    height: 180,
                    child: PageView(
                        controller: _controller,
                        onPageChanged: (index) {
                        setState(() {
                        _currentPage = index;
                        });
                         },
                      children: [
                            _featureCard(
                          title: "Upload and Print Effortlessly 🚀",
                          subtitle: "Do your work freely, We'll handle the printing",
                          icon: Icons.print_rounded,
                        ),

                        _featureCard(
                          title: "No More “Bheed-Bhaad” 😌",
                          subtitle: "Skip library lines and waiting Time",
                          icon: Icons.groups_rounded,
                        ),

                        _featureCard(
                          title: "Pick Anytime ⏰",
                          subtitle: "Collect your prints from library When it's Ready",
                          icon: Icons.flash_on_rounded,
                        ),
                        _featureCard(
                          title: "Token-Based Orders 🎟️",
                          subtitle: "Place your order based on available slots",
                          icon: Icons.confirmation_number_rounded,
                        ),

                         _featureCard(
                          title: "Smart Queue System 🔢",
                          subtitle: "Your print will be processed as per your turn",
                          icon: Icons.schedule_rounded,
                        ),


                        _featureCard(
                          title: "Only ₹1 per page",
                          subtitle: "Affordable for every student",
                          icon: Icons.currency_rupee_rounded,
                        ),

                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
  mainAxisAlignment: MainAxisAlignment.center,
  children: List.generate(6, (index) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: _currentPage == index ? 16 : 8,
      curve: Curves.easeInOutCubic,
      height: 10,
      decoration: BoxDecoration(
        color: _currentPage == index
            ? const Color(0xFF4D48FF)
            : const Color.fromARGB(255, 62, 62, 62),
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }),
),

                  const SizedBox(height: 20),

                  Container(
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Center(
                      child: Text("No orders yet"),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),

    /// 🔽 BOTTOM NAV
    bottomNavigationBar: NavigationBar(
      height: 70,
      backgroundColor: Colors.white,
      elevation: 10,
      indicatorColor: const Color(0xFF4D48FF).withOpacity(0.12),
      selectedIndex: 0,
      onDestinationSelected: (index) {},
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home_rounded),
          label: "Home",
        ),
        NavigationDestination(
          icon: Icon(Icons.receipt_long_outlined),
          selectedIcon: Icon(Icons.receipt_long_rounded),
          label: "Orders",
        ),
        NavigationDestination(
          icon: Icon(Icons.upload_file_outlined),
          selectedIcon: Icon(Icons.upload_file_rounded),
          label: "Upload",
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person_rounded),
          label: "Profile",
        ),
      ],
    ),
  );
}

  /// 🔘 ICON BUTTON
  static Widget _iconButton(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: 20),
    );
  }
  Widget _featureCard({
  required String title,
  required String subtitle,
  required IconData icon,
}) {
  return Container(
    margin: const EdgeInsets.only(right: 10),
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [
          Color(0xFF4D48FF),
          Color(0xFF7A64FF),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(24),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF4D48FF).withOpacity(0.25),
          blurRadius: 18,
          offset: const Offset(0, 8),
        ),
      ],
    ),
    child: Row(
      children: [

        /// TEXT
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),

        /// ICON
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(
            icon,
            color: Colors.white,
            size: 30,
          ),
        ),
      ],
    ),
  );
}
}

/// 🔹 ACTION ITEM
class _ActionItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ActionItem({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, color: Color(0xFF4D48FF)),
        ),
        const SizedBox(height: 8),
        Text(label),
      ],
    );
  }
}