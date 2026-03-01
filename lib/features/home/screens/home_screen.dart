import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../widgets/city_card.dart';
import '../widgets/attraction_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final User? _user = FirebaseAuth.instance.currentUser;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hello, ${_user?.displayName ?? 'Traveler'}!',
                        style: const TextStyle(fontSize: 16, color: AppColors.textGray),
                      ),
                      const Text(
                        'Discover New Places',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textDark),
                      ),
                    ],
                  ),
                  const CircleAvatar(
                    radius: 24,
                    backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=traveler'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Search Bar
              GestureDetector(
                onTap: () => context.push('/search'),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.search, color: AppColors.textGray),
                      SizedBox(width: 12),
                      Text('Search for cities, attractions...', style: TextStyle(color: AppColors.textGray)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              // Popular Cities
              const Text(
                'Popular Cities',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textDark),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 200,
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('cities').snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) return const Text('Something went wrong');
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    
                    final cities = snapshot.data?.docs ?? [];
                    if (cities.isEmpty) {
                      return _buildMockCities();
                    }

                    return ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: cities.length,
                      separatorBuilder: (context, index) => const SizedBox(width: 16),
                      itemBuilder: (context, index) {
                        final data = cities[index].data() as Map<String, dynamic>;
                        return CityCard(
                          imageUrl: data['imageUrl'] ?? '',
                          cityName: data['name'] ?? '',
                          country: data['country'] ?? '',
                        );
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 32),
              // Trending Attractions
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Trending Attractions',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textDark),
                  ),
                  TextButton(onPressed: () {}, child: const Text('See all')),
                ],
              ),
              const SizedBox(height: 16),
              FutureBuilder<QuerySnapshot>(
                future: FirebaseFirestore.instance.collection('attractions').limit(5).get(),
                builder: (context, snapshot) {
                   if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    
                    final attractions = snapshot.data?.docs ?? [];
                    if (attractions.isEmpty) {
                      return _buildMockAttractions();
                    }

                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: attractions.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        final data = attractions[index].data() as Map<String, dynamic>;
                        return AttractionCard(
                          imageUrl: data['imageUrl'] ?? '',
                          title: data['name'] ?? '',
                          location: data['location'] ?? '',
                          rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
                          reviews: data['reviewCount'] ?? 0,
                          onTap: () => context.push('/attraction/${attractions[index].id}'),
                        );
                      },
                    );
                },
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textGray,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.explore_rounded), label: 'Explore'),
          BottomNavigationBarItem(icon: Icon(Icons.map_rounded), label: 'Map'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite_rounded), label: 'Saved'),
          BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildMockCities() {
     return ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: 3,
      separatorBuilder: (context, index) => const SizedBox(width: 16),
      itemBuilder: (context, index) => const CityCard(
        imageUrl: 'https://images.unsplash.com/photo-1513635269975-59663e0ac1ad?q=80&w=400',
        cityName: 'London',
        country: 'UK',
      ),
    );
  }

  Widget _buildMockAttractions() {
    return Column(
      children: List.generate(3, (index) => AttractionCard(
        imageUrl: 'https://images.unsplash.com/photo-1543349689-9a4d426bee8e?q=80&w=400',
        title: 'Eiffel Tower',
        location: 'Paris, France',
        rating: 4.9,
        reviews: 1240,
        onTap: () => context.push('/attraction/mock_$index'),
      )).map((e) => Padding(padding: const EdgeInsets.only(bottom: 16), child: e)).toList(),
    );
  }
}
