import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class FavoritesScreen extends StatefulWidget {
  final Function(String) onNavigate;
  final Function? goBack;

  const FavoritesScreen({
    Key? key,
    required this.onNavigate,
    this.goBack,
  }) : super(key: key);

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final List<Map<String, dynamic>> _favorites = [
    {
      'id': '1',
      'restaurant': 'The Italian Place',
      'rating': 4.8,
      'reviews': 156,
      'type': 'Italian',
      'distance': '2.5 km',
    },
    {
      'id': '2',
      'restaurant': 'Pizza Hub',
      'rating': 4.5,
      'reviews': 98,
      'type': 'Pizza',
      'distance': '1.2 km',
    },
    {
      'id': '3',
      'restaurant': 'Sunset Bistro',
      'rating': 4.9,
      'reviews': 203,
      'type': 'Fine Dining',
      'distance': '3.1 km',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppTheme.darkText),
          onPressed: () => widget.onNavigate('home'),
        ),
        title: const Text('Favorites'),
        titleTextStyle: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppTheme.darkText,
              fontWeight: FontWeight.w700,
            ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        children: List.generate(
          _favorites.length,
          (index) => _buildFavoriteCard(_favorites[index]),
        ),
      ),
    );
  }

  Widget _buildFavoriteCard(Map<String, dynamic> favorite) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.apartment,
                  color: AppTheme.primary,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      favorite['restaurant'],
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppTheme.darkText,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      favorite['type'],
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.textGray,
                          ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(Icons.favorite, color: AppTheme.primary),
                onPressed: () {},
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.star, size: 16, color: const Color(0xFFFBBF24)),
              const SizedBox(width: 6),
              Text(
                '${favorite['rating']} (${favorite['reviews']} reviews)',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textGray,
                    ),
              ),
              const SizedBox(width: 12),
              Icon(Icons.location_on, size: 16, color: AppTheme.textGray),
              const SizedBox(width: 6),
              Text(
                favorite['distance'],
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textGray,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
