import 'package:flutter/material.dart';
import '../models/category.dart';
import '../services/meal_api.dart';
import 'meal_list_screen.dart';

class HomeScreen extends StatefulWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  const HomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Category> categories = [];
  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  Future<void> loadCategories({bool isRefresh = false}) async {
    if (!isRefresh) {
      setState(() {
        isLoading = true;
        errorMessage = '';
      });
    }

    try {
      final result = await MealApi.getCategories();

      if (!mounted) return;

      setState(() {
        // Show only five easy-to-understand categories on the home page.
        const simpleCategoryNames = [
          'Chicken',
          'Beef',
          'Seafood',
          'Pasta',
          'Vegetarian',
        
        ];

        categories = simpleCategoryNames
            .map((name) => result.where((category) => category.name == name))
            .where((matches) => matches.isNotEmpty)
            .map((matches) => matches.first)
            .toList();
        isLoading = false;
        errorMessage = '';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;

        if (!isRefresh) {
          errorMessage =
              'Failed to load categories. Please try again.';
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Foodie',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,

        actions: [
          Switch(
            value: widget.isDarkMode,
            onChanged: widget.onThemeChanged,
          ),

          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) {
                  return AlertDialog(
                    title: const Text('About Me'),                    
                    content: const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 45,
                          backgroundImage: AssetImage(
                            'assets/images/mine image.jpg',
                          ),
                        ),

                        SizedBox(height: 15),

                        Text('Name: Khatun Hasbun'),
                        Text('Student Id: 2024791258'),

                        SizedBox(height: 10),

                        Text(
                          "let's explore our app.",
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),

                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: const Text('Close'),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ],
      ),

      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )

          : errorMessage.isNotEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(errorMessage),
                      const SizedBox(height: 15),

                      ElevatedButton(
                        onPressed: loadCategories,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )

              : RefreshIndicator(
                  color: const Color(0xFFF28C78),
                  onRefresh: () =>
                      loadCategories(isRefresh: true),

                  child: GridView.builder(
                    physics:
                        const AlwaysScrollableScrollPhysics(),

                    padding: const EdgeInsets.all(12),
                    itemCount: categories.length,

                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.85,
                    ),

                    itemBuilder: (context, index) {
                      final category = categories[index];

                      return Card(
                        color: const Color.fromARGB(255, 245, 169, 220),
                        elevation: 3,
                        clipBehavior: Clip.antiAlias,

                        child: InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    MealListScreen(
                                  categoryName: category.name,
                                ),
                              ),
                            );
                          },

                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.stretch,

                            children: [
                              Expanded(
                                child: Image.network(
                                  category.image,
                                  fit: BoxFit.cover,

                                  errorBuilder:
                                      (context, error, stackTrace) {
                                    return const Icon(
                                      Icons.restaurant,
                                      size: 50,
                                    );
                                  },
                                ),
                              ),

                              Padding(
                                padding: const EdgeInsets.all(12),

                                child: Text(
                                  category.name,
                                  textAlign: TextAlign.center,

                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
