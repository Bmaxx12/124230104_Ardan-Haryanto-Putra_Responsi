
import 'package:flutter/material.dart';
import 'package:responsi/services/apiServices.dart';
import 'package:responsi/models/cafeModels.dart';
import 'package:responsi/views/detailPage.dart';
import 'package:responsi/views/favPage.dart';
import 'package:responsi/controller/authController.dart';
import 'package:responsi/views/loginPage.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ApiService _apiService = ApiService();
  final AuthController _authController = AuthController();
  
  List<Restaurant> _restaurants = [];
  List<Restaurant> _filteredRestaurants = [];
  bool _isLoading = true;
  bool _isFiltering = false;
  String _username = '';
  String _selectedCategory = 'Semua';
  
  // Daftar kategori yang tersedia
  final List<String> _categories = [
    'Semua',
    'Italia',
    'Modern',
    'Sunda',
    'Jawa',
    'Bali',
    'Medan',
    'Surabaya',
    'Malang',
    'Gorontalo',
  ];

  @override
  void initState() {
    super.initState();
    _loadUsername();
    _loadRestaurants();
  }

  Future<void> _loadUsername() async {
    String? username = await _authController.getLoggedInUsername();
    setState(() {
      _username = username ?? 'User';
    });
  }

  Future<void> _loadRestaurants() async {
    setState(() => _isLoading = true);
    try {
      final response = await _apiService.getRestaurantList();
      setState(() {
        _restaurants = response.restaurants;
        _filteredRestaurants = response.restaurants;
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

  Future<void> _filterByCategory(String category) async {
    setState(() {
      _selectedCategory = category;
    });

    if (category == 'Semua') {
      setState(() {
        _filteredRestaurants = _restaurants;
      });
      return;
    }

    setState(() => _isFiltering = true);
    try {
      final response = await _apiService.searchRestaurant(category.toLowerCase());
      setState(() {
        _filteredRestaurants = response.restaurants;
        _isFiltering = false;
      });
    } catch (e) {
      setState(() => _isFiltering = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _logout() async {
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Apakah Anda yakin ingin keluar?'),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: TextButton.styleFrom(
                foregroundColor: const Color.fromARGB(255, 252, 139, 18),
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      try {
        bool success = await _authController.logout();
        if (success && mounted) {
          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const LoginPage(),
                            ),
                          );
        } else if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Gagal logout. Silakan coba lagi.'),
              backgroundColor: const Color.fromARGB(255, 252, 139, 18),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${e.toString()}'),
              backgroundColor: const Color.fromARGB(255, 252, 139, 18),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Halo, $_username!'),
        backgroundColor: const Color.fromARGB(255, 252, 139, 18),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite, color: Colors.white,),
            tooltip: 'Favorites',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const FavoritePage()),
              ).then((_) {
                // Refresh list setelah kembali dari favorite page
                if (_selectedCategory == 'Semua') {
                  _loadRestaurants();
                }
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white,),
            tooltip: 'Logout',
            onPressed: _logout,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color:const Color.fromARGB(255, 252, 139, 18),
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final category = _categories[index];
                  final isSelected = _selectedCategory == category;
                  
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(category),
                      selected: isSelected,
                      onSelected: (bool selected) {
                        if (selected) {
                          _filterByCategory(category);
                        }
                      },
                      backgroundColor: Colors.white,
                      selectedColor: const Color.fromARGB(255, 252, 139, 18),
                      checkmarkColor: Colors.white,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.black87,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      elevation: isSelected ? 4 : 0,
                      side: BorderSide(
                        color: isSelected ? const Color.fromARGB(255, 252, 139, 18) : Colors.grey.shade300,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          Expanded(
            child: _isLoading || _isFiltering
                ? const Center(child: CircularProgressIndicator())
                : _filteredRestaurants.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.restaurant,
                                size: 80, color: Colors.grey[400]),
                            const SizedBox(height: 16),
                            Text(
                              'Tidak ada restaurant ditemukan',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextButton.icon(
                              onPressed: () => _filterByCategory('Semua'),
                              icon: const Icon(Icons.refresh),
                              label: const Text('Reset Filter'),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadRestaurants,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _filteredRestaurants.length,
                          itemBuilder: (context, index) {
                            final restaurant = _filteredRestaurants[index];
                            return RestaurantListItem(restaurant: restaurant);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}


class RestaurantListItem extends StatelessWidget {
  final Restaurant restaurant;

  const RestaurantListItem({Key? key, required this.restaurant}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailPage(restaurantId: restaurant.id),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 1,
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                restaurant.mediumPictureUrl,
                width: 100,
                height: 100,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 100,
                    height: 100,
                    color: Colors.grey[300],
                    child: const Icon(Icons.broken_image, size: 40),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    restaurant.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.location_on,
                          size: 14, color: const Color.fromARGB(255, 252, 139, 18)),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          restaurant.city,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 13,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.star, size: 14, color: Colors.amber),
                      const SizedBox(width: 4),
                      Text(
                        restaurant.rating.toString(),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            

            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

