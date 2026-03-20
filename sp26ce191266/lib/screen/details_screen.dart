import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/product.dart';

class DetailsScreen extends ConsumerWidget {
  const DetailsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screenSize = MediaQuery.of(context).size;
    final rowGap = screenSize.width * 0.1;

    final args = ModalRoute.of(context)?.settings.arguments;

    Widget body = Center(
      child: Text('Artwork not found', style: TextStyle(fontSize: 18)),
    );

    if (args != null && args is Product) {
      body = _buildDetails(context, args, rowGap: rowGap);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Artwork Detail', style: TextStyle(fontSize: 18)),
        centerTitle: false,
        backgroundColor: Colors.white.withValues(alpha: 0.1),
      ),
      body: body,
      backgroundColor: Colors.white.withValues(alpha: 0.9),
    );
  }

  Widget _buildDetails(
    BuildContext context,
    Product product, {
    double rowGap = 100,
  }) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(8),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: .min,
            crossAxisAlignment: .start,
            children: [
              Text(product.title, style: TextStyle(fontSize: 36)),
              const SizedBox(height: 8),
              Row(
                spacing: rowGap,
                children: [
                  Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text(
                        'Artist:',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Year:',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Category:',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: .start,
                      children: [
                        Text(product.artist, style: TextStyle(fontSize: 18)),
                        Text('${product.year}', style: TextStyle(fontSize: 18)),
                        Text(product.category, style: TextStyle(fontSize: 18)),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),
              Text(
                'Description',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text('${product.description}', style: TextStyle(fontSize: 16)),
            ],
          ),
        ),
      ),
    );
  }
}
