import 'package:flutter/material.dart';
import '../upload/upload_screen.dart';
import 'package:provider/provider.dart';
import 'package:printick/providers/auth_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  final PageController _controller = PageController();
  int _currentPage = 0;
  late AnimationController _animationController;
  late Animation<double> _animation;

List<Widget> get _screens => [
  _buildHomeContent(),
  const UploadScreen(),
  // const OrdersScreen(),
  // const ProfileScreen(),
];
@override
void initState() {
  super.initState(); // ✅ ALWAYS FIRST

  _animationController = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  )..repeat(reverse: true);

  _animation = Tween<double>(begin: 0, end: 1)
      .animate(_animationController);

  Future.delayed(const Duration(seconds: 2), _autoSlide);

  /// 🔥 ADD THIS (AUTH VALIDATION)
  Future.microtask(() {
    context.read<AppAuthProvider>().validateUser();
  });
}

@override
void dispose() {
  _animationController.dispose();
  super.dispose();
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
    body: IndexedStack(
  index: _selectedIndex,
  children: _screens,
),

    /// 🔽 BOTTOM NAV
    bottomNavigationBar: NavigationBar(
      height: 70,
      backgroundColor: Colors.white,
      elevation: 10,
      indicatorColor: const Color(0xFF4D48FF).withOpacity(0.12),
selectedIndex: _selectedIndex,
onDestinationSelected: (index) {
  setState(() {
    _selectedIndex = index;
  });
},
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home_rounded),
          label: "Home",
        ),
        
        NavigationDestination(
          icon: Icon(Icons.upload_file_outlined),
          selectedIcon: Icon(Icons.upload_file_rounded),
          label: "Upload",
        ),

        NavigationDestination(
          icon: Icon(Icons.receipt_long_outlined),
          selectedIcon: Icon(Icons.receipt_long_rounded),
          label: "Orders",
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

Widget _buildHomeContent() {
  return Container( 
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
                    height: 220,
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
                          title: "Only ₹1 per page💸",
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
      duration: const Duration(milliseconds: 300),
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
                  const SizedBox(height: 25),
                  
//// 🔥 PREMIUM LIVE STATUS CARD
Container(
  height: 220,
  padding: const EdgeInsets.all(20),
  decoration: BoxDecoration(
    gradient: const LinearGradient(
    colors: [
      Color.fromARGB(255, 224, 224, 241),
      Color.fromARGB(255, 188, 162, 241),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  ),
    borderRadius: BorderRadius.circular(24),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.06),
        blurRadius: 12,
        offset: const Offset(0, 6),
      ),
    ],
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [

      /// 🔹 TITLE + LIVE INDICATOR
      Row(
        children: [
          const Text(
            "Library Printing Status",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 8),

          /// LIVE DOT
          AnimatedBuilder(
  animation: _animationController,
  builder: (context, child) {
    double scale = 1 + (_animation.value * 0.8);

    return Transform.scale(
      scale: scale,
      child: Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: Colors.green,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.green.withOpacity(0.95),
              blurRadius: 10,
              spreadRadius: 3,
            ),
          ],
        ),
      ),
    );
  },
),
        ],
      ),

      const SizedBox(height: 22),

      /// 🔹 STATUS ITEMS
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: const [
          _StatusItem(
            icon: Icons.print,
            label: "Printer",
            value: "Active",
            color: Colors.green,
          ),
          _StatusItem(
            icon: Icons.people,
            label: "Queue",
            value: "12",
            color: Color.fromARGB(255, 176, 8, 22),
          ),
          _StatusItem(
            icon: Icons.timer,
            label: "Wait",
            value: "5-7 min",
            color: Colors.blue,
          ),
        ],
      ),

      const SizedBox(height: 20),
    ],
  ),
),
                  
                ],
                
              ),
            ),
          ],
        ),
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
    padding: const EdgeInsets.all(30),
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
                  fontSize: 15,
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

class _StatusItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatusItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }
}
