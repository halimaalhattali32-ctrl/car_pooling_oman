import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CustomDrawer extends StatelessWidget {
  const CustomDrawer({super.key});

  // ================= LOGOUT =================
  Future<void> logout(BuildContext context) async {
    await Supabase.instance.client.auth.signOut();

    if (context.mounted) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/welcome',
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Stack(
        children: [

          // ================= BACKGROUND IMAGE =================
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage(
                  "assets/images/side.png",
                ),
                fit: BoxFit.cover,
              ),
            ),
          ),

          // ================= DARK OVERLAY =================
          Container(
            color: Colors.black.withOpacity(0.45),
          ),

          // ================= CONTENT =================
          SafeArea(
            child: Column(
              children: [

                // ================= HEADER =================
                Padding(
                  padding: const EdgeInsets.only(
                    top: 40,
                    left: 20,
                    right: 20,
                  ),

                  child: Column(
                    children: [

                      const Text(
                        "Car Pooling Oman",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      const Text(
                        "Ride Together, Save Together 🚗",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 50),

                // ================= HOME =================
                drawerItem(
                  context,
                  icon: Icons.home,
                  title: "Home",
                  onTap: () {
                    Navigator.pop(context);

                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      '/home',
                      (route) => false,
                    );
                  },
                ),

                // ================= OFFER RIDE =================
                drawerItem(
                  context,
                  icon: Icons.add_circle_outline,
                  title: "Offer Ride",
                  onTap: () {
                    Navigator.pop(context);

                    Navigator.pushNamed(
                      context,
                      '/offer',
                    );
                  },
                ),

                // ================= BOOKINGS =================
                drawerItem(
                  context,
                  icon: Icons.book_online,
                  title: "My Bookings",
                  onTap: () {
                    Navigator.pop(context);

                    Navigator.pushNamed(
                      context,
                      '/bookings',
                    );
                  },
                ),

                const Spacer(),

                // ================= LOGOUT BUTTON =================
                Padding(
                  padding: const EdgeInsets.all(20),

                  child: SizedBox(
                    width: double.infinity,
                    height: 55,

                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(18),
                        ),
                      ),

                      onPressed: () => logout(context),

                      icon: const Icon(
                        Icons.logout,
                        color: Colors.white,
                      ),

                      label: const Text(
                        "Logout",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================= DRAWER ITEM =================
  Widget drawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ),

      child: Material(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(18),

        child: ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),

          leading: Icon(
            icon,
            color: Colors.white,
            size: 28,
          ),

          title: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),

          trailing: const Icon(
            Icons.arrow_forward_ios,
            color: Colors.white70,
            size: 18,
          ),

          onTap: onTap,
        ),
      ),
    );
  }
}