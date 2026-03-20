import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sp26ce191266/providers/product_notifier.dart';
import 'package:sp26ce191266/providers/shared_prefs_provider.dart';

import '../models/product.dart';

class FormScreen extends ConsumerStatefulWidget {
  const FormScreen({super.key, required this.action});

  final String action;

  @override
  ConsumerState<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends ConsumerState<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _artistCtrl = TextEditingController();
  final _yearCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();

  var _category = 'Abstract';
  var _id;
  bool _isInitialized = false;

  @override
  void didChangeDependencies() {
    // TODO: implement didChangeDependencies
    super.didChangeDependencies();

    if (!_isInitialized) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args != null && args is Product) {
        _id = args.id;
        _titleCtrl.text = args.title;
        _artistCtrl.text = args.artist;
        _yearCtrl.text = '${args.year}';
        _category = args.category;
        _descriptionCtrl.text = args.description;
      }
    }
    _isInitialized = true;
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    _titleCtrl.dispose();
    _artistCtrl.dispose();
    _yearCtrl.dispose();
    _descriptionCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final action = widget.action;
    var appBarTitle = action == 'add'
        ? 'Add Artwork'
        : action == 'edit'
        ? 'Edit Artwork'
        : '';

    var formTitle = action == 'add'
        ? 'New Artwork'
        : action == 'edit'
        ? 'Artwork to Edit'
        : '';

    return Scaffold(
      appBar: AppBar(title: Text(appBarTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Text(
                formTitle,
                style: TextStyle(fontSize: 24),
                textAlign: TextAlign.left,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  floatingLabelBehavior: FloatingLabelBehavior.never,
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.title),
                ),
                // keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty)
                    return 'Title is required!';
                  return null;
                },
              ),

              const SizedBox(height: 16),
              TextFormField(
                controller: _artistCtrl,
                decoration: const InputDecoration(
                  labelText: 'Artist',
                  floatingLabelBehavior: FloatingLabelBehavior.never,
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person_outline),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty)
                    return 'Artist is required!';
                  // if (!RegExp(
                  //   r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                  // ).hasMatch(value)) {
                  //   return 'Invalid email!';
                  // }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _yearCtrl,
                decoration: const InputDecoration(
                  labelText: 'Year',
                  floatingLabelBehavior: FloatingLabelBehavior.never,
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_month),
                ),
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Year is required';
                  // if (value.length < 6)
                  //   return 'Password needs at least 6 characters!';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(Icons.category_outlined),
                  floatingLabelBehavior: FloatingLabelBehavior.always,
                  border: OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem(value: 'Abstract', child: Text('Abstract')),
                  DropdownMenuItem(
                    value: 'Landscape',
                    child: Text('Landscape'),
                  ),
                  DropdownMenuItem(value: 'Realism', child: Text('Realism')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    _category = value;
                  }
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Category is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                minLines: 5,
                maxLines: 10,
                controller: _descriptionCtrl,
                decoration: const InputDecoration(
                  label: Text('Description'),
                  floatingLabelBehavior: FloatingLabelBehavior.always,
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.menu),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty)
                    return 'Description is required!';
                  return null;
                },
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  onPressed: () {
                    _submit(action);
                  },
                  child: const Text(
                    'Save Artwork',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submit(String action) async {
    final notifier = ref.read(productProvider.notifier);
    final userId = ref.read(sharedPreferencesProvider).getInt('logged_in_id');

    if (userId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Unauthorized access!')));
      return;
    }

    if (_formKey.currentState!.validate()) {
      final id = _id;
      final title = _titleCtrl.text.trim();
      final artist = _artistCtrl.text.trim();
      final year = _yearCtrl.text.trim();
      final category = _category;
      final desc = _descriptionCtrl.text.trim();

      final product = Product(
        id: id,
        title: title,
        artist: artist,
        year: int.tryParse(year)!,
        category: category,
        description: desc,
        createdBy: userId,
      );

      Product? savedProduct = action == 'add'
          ? await notifier.insert(product)
          : action == 'edit'
          ? await notifier.edit(product)
          : null;

      if (savedProduct != null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Artwork has been saved successfully!'),
            ),
          );

          Navigator.pop(context);
        }
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Fail to save artwork!')));
      }
    }
  }
}
