import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/product.dart';
import '../providers/product_notifier.dart';
import '../providers/user_notifier.dart';
import 'login_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key, required this.title});

  final String title;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productProvider);

    final screenSize = MediaQuery.of(context).size;
    final floatingButtonHeight = screenSize.height * 0.08;
    final floatingButtonWidth = screenSize.width * 0.5;
    final messageHeight = screenSize.height * 0.5;

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Text('Home - Artwork List'),
        backgroundColor: Colors.white.withValues(alpha: 0.1),
        actions: [
          IconButton(
            onPressed: () {
              ref.read(userProvider.notifier).logout();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => LoginScreen()),
              );
            },
            icon: Icon(Icons.logout),
          ),
        ],
      ),
      backgroundColor: Colors.white.withValues(alpha: 0.9),
      body: productsAsync.when(
        data: (products) {
          return SingleChildScrollView(
            padding: EdgeInsets.all(8),
            child: Column(
              children: [
                Container(
                  height: screenSize.height * 0.1,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/banner.jpg'),
                      fit: BoxFit.cover,
                      colorFilter: ColorFilter.mode(
                        Colors.black.withValues(alpha: 0.4),
                        BlendMode.darken,
                      ),
                    ),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: ListTile(
                    leading: Icon(Icons.museum, color: Colors.white),
                    title: Text(
                      'Welcome ${widget.title}',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                // _buildList(products, height: messageHeight),
                _buildGrid(products, height: messageHeight),
                SizedBox(height: floatingButtonHeight * 2),
              ],
            ),
          );
        },
        loading: () => const CircularProgressIndicator(),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: _buildFloatingButton(
        context,
        width: floatingButtonWidth,
        height: floatingButtonHeight,
      ),
    );
  }

  Widget _buildFloatingButton(
    BuildContext context, {
    double width = 50,
    double height = 30,
  }) {
    return SizedBox(
      width: width,
      height: height,
      child: FloatingActionButton(
        backgroundColor: Colors.greenAccent,
        tooltip: 'Add Artwork',
        child: Text('+   Add Artwork', style: TextStyle(fontSize: 18)),
        onPressed: () {
          Navigator.pushNamed(context, '/add');
        },
      ),
    );
  }

  Widget _buildList(List<Product> products, {double height = 150}) {
    if (products.isEmpty) {
      return SizedBox(
        height: height,
        child: Center(
          child: Text('No artworks found', style: TextStyle(fontSize: 18)),
        ),
      );
    }
    final notifier = ref.read(productProvider.notifier);

    return ListView.builder(
      shrinkWrap: true,

      //MUST USE this when wrap the ListView with SingleChildScrollView
      physics: const NeverScrollableScrollPhysics(),

      itemCount: products.length,
      itemBuilder: (_, index) {
        final item = products[index];
        return Container(
          margin: EdgeInsets.symmetric(vertical: 8),
          height: height / 5,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
          ),
          child: ListTile(
            leading: Icon(Icons.palette_outlined),
            title: Text(item.title, style: TextStyle(fontSize: 20)),
            subtitle: Text(
              '${item.artist} - ${item.year}',
              style: TextStyle(fontSize: 16),
            ),
            trailing: Row(
              mainAxisSize: .min,
              children: [
                IconButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/edit', arguments: item);
                  },
                  icon: Icon(Icons.edit),
                ),
                IconButton(
                  icon: Icon(Icons.delete_outlined),
                  onPressed: () {
                    _showDeleteDialog(context, notifier, item.id!);
                  },
                ),
              ],
            ),
            onTap: () {
              Navigator.pushNamed(context, '/details', arguments: item);
            },
          ),
        );
      },
    );
  }

  Widget _buildGrid(List<Product> products, {double height = 150}) {
    if (products.isEmpty) {
      return SizedBox(
        height: height,
        child: Center(
          child: Text('No artworks found', style: TextStyle(fontSize: 18)),
        ),
      );
    }

    final notifier = ref.read(productProvider.notifier);
    return GridView.builder(
      shrinkWrap: true,

      //MUST USE this when wrap the ListView with SingleChildScrollView
      physics: const NeverScrollableScrollPhysics(),

      // Define the 2-column layout
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, // 2 columns
        crossAxisSpacing: 10, // Horizontal space between items
        mainAxisSpacing: 10, // Vertical space between items
        childAspectRatio: 1.0, // Control the height/width ratio of the cards
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        if (index >= products.length) return const SizedBox.shrink();
        final item = products[index];
        void detailCallback() {
          Navigator.pushNamed(context, '/details', arguments: item);
        }

        void deleteCallback() {
          _showDeleteDialog(context, notifier, item.id!);
        }

        void editCallback() {
          Navigator.pushNamed(context, '/edit', arguments: item);
        }

        return GestureDetector(
          onTap: detailCallback,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              // color: note.color,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.black12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Row(
                    mainAxisSize: .min,
                    crossAxisAlignment: .start,
                    children: [
                      Icon(Icons.palette_outlined),
                      Expanded(
                        child: Text(
                          item.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${item.artist} - ${item.year}',
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.black.withValues(alpha: 0.7)),
                ),

                const Spacer(),

                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(onPressed: editCallback, icon: Icon(Icons.edit)),
                    IconButton(
                      onPressed: deleteCallback,
                      icon: Icon(Icons.delete),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showDeleteDialog(
    BuildContext context,
    ProductNotifier notifier,
    int id,
  ) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Artwork'),
        content: Text('Are you sure you want to delete this artwork?'),
        actions: [
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Colors.green,
              alignment: Alignment.topRight,
            ),
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text('Cancel'),
          ),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                String message = 'Artwork deleted successfully';
                if (!await notifier.delete(id)) {
                  message = 'Fail to delete artwork!';
                }
                if (context.mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(message)));
                  Navigator.pop(context);
                }
              },
              child: Text('Delete'),
            ),
          ),
        ],
      ),
    );
  }
}
