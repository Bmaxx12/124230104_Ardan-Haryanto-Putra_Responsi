
import 'package:flutter/material.dart';
import '../services/apiServices.dart';
import '../services/dbHelper.dart';
import '../models/cafeModels.dart';

class DetailPage extends StatefulWidget {
  final String restaurantId;

  const DetailPage({Key? key, required this.restaurantId}) : super(key: key);

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  final ApiService _apiService = ApiService();
  final DatabaseHelper _dbHelper = DatabaseHelper();
  
  RestaurantDetail? _restaurant;
  bool _isLoading = true;
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _loadRestaurantDetail();
    _checkFavorite();
  }

  Future<void> _loadRestaurantDetail() async {
    try {
      final response = await _apiService.getRestaurantDetail(widget.restaurantId);
      setState(() {
        _restaurant = response.restaurant;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _checkFavorite() async {
    bool favorite = await _dbHelper.isFavorite(widget.restaurantId);
    setState(() => _isFavorite = favorite);
  }

  Future<void> _toggleFavorite() async {
    if (_restaurant == null) return;

    if (_isFavorite) {
      // Remove from favorite
      await _dbHelper.deleteFavorite(widget.restaurantId);
      setState(() => _isFavorite = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Terhapus dari favorit'),
            backgroundColor: const Color.fromARGB(255, 252, 139, 18),
            duration: Duration(seconds: 1),
          ),
        );
      }
    } else {
      await _dbHelper.insertFavorite({
        'id': _restaurant!.id,
        'name': _restaurant!.name,
        'description': _restaurant!.description,
        'pictureId': _restaurant!.pictureId,
        'city': _restaurant!.city,
        'rating': _restaurant!.rating,
      });
      setState(() => _isFavorite = true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Added to favorites'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 1),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _restaurant == null
              ? const Center(child: Text('Failed to load data'))
              : CustomScrollView(
                  slivers: [
                    SliverAppBar(
                      expandedHeight: 300,
                      pinned: true,
                      flexibleSpace: FlexibleSpaceBar(
                        background: Image.network(
                          _restaurant!.largePictureUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.grey[300],
                              child: const Icon(Icons.broken_image, size: 80),
                            );
                          },
                        ),
                      ),
                      actions: [
                        IconButton(
                          icon: Icon(
                            _isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: _isFavorite ? const Color.fromARGB(255, 252, 139, 18) : Colors.white,
                          ),
                          onPressed: _toggleFavorite,
                        ),
                      ],
                    ),
                    
                    // Content
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Name
                            Text(
                              _restaurant!.name,
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            
                            // Location & Rating
                            Row(
                              children: [
                                const Icon(Icons.location_on,
                                    size: 20, color: const Color.fromARGB(255, 252, 139, 18)),
                                const SizedBox(width: 4),
                                Text(
                                  _restaurant!.city,
                                  style: const TextStyle(fontSize: 16),
                                ),
                                const SizedBox(width: 16),
                                const Icon(Icons.star,
                                    size: 20, color: Colors.amber),
                                const SizedBox(width: 4),
                                Text(
                                  _restaurant!.rating.toString(),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            
                            // Address
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.place, size: 20),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    _restaurant!.address,
                                    style: TextStyle(color: Colors.grey[600]),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 32),
                            const Text(
                              'Kategori',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              children: _restaurant!.categories
                                  .map((category) => Chip(
                                        label: Text(category),
                                        backgroundColor: Colors.deepOrange[100],
                                      ))
                                  .toList(),
                            ),
                            const Divider(height: 32),
                            const Text(
                              'Deskripsi',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _restaurant!.description,
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[700],
                                height: 1.5,
                              ),
                              textAlign: TextAlign.justify,
                            ),
                            const Divider(height: 32),
                            const Text(
                              'Menu',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Makanan',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _restaurant!.menus.foods
                                  .map((food) => Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.orange[50],
                                          borderRadius: BorderRadius.circular(20),
                                          border: Border.all(
                                            color: Colors.orange[200]!,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(Icons.restaurant,
                                                size: 16, color: const Color.fromARGB(255, 252, 139, 18)),
                                            const SizedBox(width: 4),
                                            Text(food.name),
                                          ],
                                        ),
                                      ))
                                  .toList(),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Minuman',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _restaurant!.menus.drinks
                                  .map((drink) => Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.blue[50],
                                          borderRadius: BorderRadius.circular(20),
                                          border: Border.all(
                                            color: Colors.blue[200]!,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(Icons.local_drink,
                                                size: 16, color: Colors.blue),
                                            const SizedBox(width: 4),
                                            Text(drink.name),
                                          ],
                                        ),
                                      ))
                                  .toList(),
                            ),
                            const Divider(height: 32),
                            const Text(
                              'Review Kustomer',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ...(_restaurant!.customerReviews.map((review) {
                              return Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          CircleAvatar(
                                            child: Text(
                                              review.name[0].toUpperCase(),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  review.name,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                Text(
                                                  review.date,
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.grey[600],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(review.review),
                                    ],
                                  ),
                                ),
                              );
                            }).toList()),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}

