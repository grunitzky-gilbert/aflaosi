import 'package:flutter/material.dart';
import 'package:aflaosi/Widgets/video_preview_widget.dart';

class AboutUsPage extends StatelessWidget {
  static const String routeName = '/AboutUsPage';
  static Route route() {
    return MaterialPageRoute(
      settings: const RouteSettings(name: routeName),
      builder: (_) => const AboutUsPage(),
    );
  }

  const AboutUsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          // 1. Dynamic Hero Header
          _buildHeroHeader(),

          // 2. The Core Mission Section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle("Our Identity"),
                  const SizedBox(height: 12),
                  const Text(
                    "Aflaosi is not just a marketplace; it is a trust ecosystem. We bridge the gap between African quality and global standards through a decentralized network of field partners.",
                    style: TextStyle(
                        fontSize: 16, color: Colors.black87, height: 1.5),
                  ),
                ],
              ),
            ),
          ),

          // 3. Buyer's Leverage: Snap & Bid
          SliverToBoxAdapter(child: _buildBuyerLeverageSection()),

          // 4. High-Value Inspection Section (Cars, Land, Houses)
          SliverToBoxAdapter(child: _buildInspectionProtocol()),

          // 5. Partner Empowerment Section
          SliverToBoxAdapter(child: _buildPartnerLegacySection()),

          // 6. Direct Access Chat Section
          SliverToBoxAdapter(child: _buildDirectChatSection()),

          //video
          SliverToBoxAdapter(
              child: VideoPreviewWidget(
                  url: "https://www.youtube.com/watch?v=VjRiKBRKXeA")),

          // 7. Footer
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(
                  "Aflaosi © 2026 | Built for Trust.",
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroHeader() {
    return SliverAppBar(
      expandedHeight: 280.0,
      pinned: true,
      iconTheme: const IconThemeData(color: Colors.white),
      backgroundColor: Colors.deepPurple,
      flexibleSpace: FlexibleSpaceBar(
        title: const Text("ABOUT AFLAOSI",
            style: TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
                color: Colors.white)),
        background: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.deepPurple, Colors.indigo],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            const Center(
              child: Icon(Icons.verified_user_outlined,
                  size: 100, color: Colors.white24),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBuyerLeverageSection() {
    return _glassCard(
      title: "Snap. Bid. Own.",
      icon: Icons.camera_alt_rounded,
      content:
          "Have a budget? Don't search—request. Take a photo of what you want, set your price, and watch verified sellers bid for your business. The minimum bid wins.",
      color: Colors.deepPurple.shade700,
    );
  }

  Widget _buildInspectionProtocol() {
    return _glassCard(
      title: "Secure High-Value Purchases",
      icon: Icons.gavel_rounded,
      content:
          "Cars, Land, and Homes are too big to risk. Book an inspection, and we'll pair you with a field agent to supervise the process physically before you pay a single kobo.",
      color: Colors.deepPurple.shade900,
    );
  }

  Widget _buildPartnerLegacySection() {
    return _glassCard(
      title: "The Partner Ecosystem",
      icon: Icons.people_alt_rounded,
      content:
          "Our field workers earn for life. From lifetime business registration commissions to referral and inspection fees, we grow when our partners grow.",
      color: Colors.deepPurple.shade600,
    );
  }

  Widget _buildDirectChatSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.deepPurple,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Icon(Icons.chat_bubble_outline, color: Colors.white, size: 40),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text("Direct Leverage",
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18)),
                Text(
                    "Chat directly with any merchant signed up on our hub. No middlemen.",
                    style: TextStyle(color: Colors.white70, fontSize: 14)),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _glassCard(
      {required String title,
      required IconData icon,
      required String content,
      required Color color}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: color.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 35),
          const SizedBox(height: 15),
          Text(title,
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 8),
          Text(content,
              style: const TextStyle(color: Colors.black54, height: 1.4)),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
          color: Colors.deepPurple,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
          fontSize: 13),
    );
  }
}
