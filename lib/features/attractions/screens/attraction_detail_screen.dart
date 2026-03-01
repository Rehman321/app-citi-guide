import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';

class AttractionDetailScreen extends StatefulWidget {
  final String attractionId;

  const AttractionDetailScreen({super.key, required this.attractionId});

  @override
  State<AttractionDetailScreen> createState() => _AttractionDetailScreenState();
}

class _AttractionDetailScreenState extends State<AttractionDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final User? _user = FirebaseAuth.instance.currentUser;
  bool _isBookmarked = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _checkBookmarkStatus();
  }

  Future<void> _checkBookmarkStatus() async {
    if (_user == null) return;
    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(_user!.uid).get();
      if (doc.exists) {
        final favorites = List<String>.from(doc.data()?['favouriteIds'] ?? []);
        setState(() => _isBookmarked = favorites.contains(widget.attractionId));
      }
    } catch (e) {
      debugPrint('Error checking bookmark: $e');
    }
  }

  Future<void> _toggleBookmark() async {
    if (_user == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please login to bookmark')));
      return;
    }

    setState(() => _isBookmarked = !_isBookmarked);

    try {
      final userRef = FirebaseFirestore.instance.collection('users').doc(_user!.uid);
      if (_isBookmarked) {
        await userRef.update({
          'favouriteIds': FieldValue.arrayUnion([widget.attractionId])
        });
      } else {
        await userRef.update({
          'favouriteIds': FieldValue.arrayRemove([widget.attractionId])
        });
      }
    } catch (e) {
      // Revert if error
      setState(() => _isBookmarked = !_isBookmarked);
    }
  }

  Future<void> _launchDirections(String query) async {
    final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.collection('attractions').doc(widget.attractionId).get(),
      builder: (context, snapshot) {
        final data = snapshot.data?.data() as Map<String, dynamic>?;
        final name = data?['name'] ?? 'City Landmark';
        final imageUrl = data?['imageUrl'] ?? 'https://images.unsplash.com/photo-1496442226666-8d4d0e62e6e9?q=80&w=800';
        final location = data?['location'] ?? 'Downtown';
        final description = data?['description'] ?? 'A must-visit spot with incredible views and rich history.';
        final rating = (data?['rating'] as num?)?.toDouble() ?? 4.8;

        return Scaffold(
          body: Stack(
            children: [
              CustomScrollView(
                slivers: [
                  _buildAppBar(imageUrl, name, rating),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 4),
                                  Text(location, style: const TextStyle(color: AppColors.textGray)),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.star, color: Colors.amber, size: 20),
                                    const SizedBox(width: 4),
                                    Text(rating.toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          TabBar(
                            controller: _tabController,
                            isScrollable: true,
                            labelColor: AppColors.primary,
                            unselectedLabelColor: AppColors.textGray,
                            indicatorColor: AppColors.primary,
                            tabs: const [
                              Tab(text: 'Overview'),
                              Tab(text: 'Photos'),
                              Tab(text: 'Reviews'),
                              Tab(text: 'Map'),
                            ],
                          ),
                          SizedBox(
                            height: 400, // Fixed height for tab content in scroll view
                            child: TabBarView(
                              controller: _tabController,
                              children: [
                                _buildOverviewTab(description),
                                const Center(child: Text('Photos Grid Placeholder')),
                                const Center(child: Text('Reviews List Placeholder')),
                                const Center(child: Text('Map View Placeholder')),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              _buildBottomBar(name),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAppBar(String imageUrl, String title, double rating) {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      backgroundColor: AppColors.primary,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: Icon(_isBookmarked ? Icons.bookmark : Icons.bookmark_border, color: Colors.white),
          onPressed: _toggleBookmark,
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Hero(
          tag: 'attraction_${widget.attractionId}',
          child: Image.network(imageUrl, fit: BoxFit.cover),
        ),
      ),
    );
  }

  Widget _buildOverviewTab(String description) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('About', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Text(description, style: const TextStyle(color: AppColors.textGray, height: 1.5)),
          const SizedBox(height: 24),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _InfoCard(icon: Icons.access_time, title: 'Hours', subtitle: '6 AM - 1 AM'),
              _InfoCard(icon: Icons.phone, title: 'Call', subtitle: 'NYC Parks'),
              _InfoCard(icon: Icons.language, title: 'Web', subtitle: 'Visit Site'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(String name) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -4))],
        ),
        child: ElevatedButton(
          onPressed: () => _launchDirections(name),
          child: const Text('Get Directions'),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _InfoCard({required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          Text(subtitle, style: const TextStyle(color: AppColors.textGray, fontSize: 10), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
