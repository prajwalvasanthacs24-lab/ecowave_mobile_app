import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/validators.dart';
import '../providers/product_provider.dart';
import '../../auth/providers/auth_provider.dart';

/// Screen for adding a new product listing.
class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();

  String _selectedCategory = AppConstants.categories.first;
  String _selectedCondition = AppConstants.conditions.first;
  bool _isUsed = true;
  bool _isSustainable = false;
  bool _isSubmitting = false;

  final ImagePicker _picker = ImagePicker();
  List<File> _selectedImages = [];

  Future<void> _pickImages() async {
    try {
      final List<XFile> pickedFiles = await _picker.pickMultiImage();
      if (pickedFiles.isNotEmpty) {
        setState(() {
          // Take only the first 5 images if they select more
          final newImages = pickedFiles.map((xfile) => File(xfile.path)).toList();
          _selectedImages.addAll(newImages);
          if (_selectedImages.length > 5) {
            _selectedImages = _selectedImages.sublist(0, 5);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Maximum 5 images allowed.')),
            );
          }
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to pick images: $e')),
      );
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final auth = context.read<AuthProvider>();
    final productProvider = context.read<ProductProvider>();

    // Simulate upload delay
    await Future.delayed(const Duration(milliseconds: 1200));

    productProvider.addProduct(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      price: double.parse(_priceController.text.trim()),
      imageUrls: _selectedImages.map((f) => f.path).toList(),
      category: _selectedCategory,
      condition: _selectedCondition,
      isUsed: _isUsed,
      isSustainable: _isSustainable,
      sellerId: auth.currentUser!.id,
      sellerName: auth.currentUser!.name,
      sellerPhotoUrl: auth.currentUser!.photoUrl,
      sellerLat: auth.currentUser!.latitude,
      sellerLon: auth.currentUser!.longitude,
      sellerLocation: auth.currentUser!.location,
    );

    setState(() => _isSubmitting = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🌿 Product listed successfully!'),
          backgroundColor: AppColors.primary,
        ),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('List an Item'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Image Upload Area ──
              if (_selectedImages.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 120,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _selectedImages.length < 5 ? _selectedImages.length + 1 : 5,
                        separatorBuilder: (context, index) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          if (index == _selectedImages.length) {
                            return GestureDetector(
                              onTap: _pickImages,
                              child: Container(
                                width: 120,
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceVariant,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppColors.divider, width: 2, style: BorderStyle.solid),
                                ),
                                child: const Icon(Icons.add_photo_alternate_outlined, color: AppColors.textTertiary, size: 32),
                              ),
                            );
                          }
                          return Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.file(
                                  _selectedImages[index],
                                  width: 120,
                                  height: 120,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                top: 4,
                                right: 4,
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _selectedImages.removeAt(index);
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: Colors.black54,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.close, color: Colors.white, size: 16),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('${_selectedImages.length}/5 photos added', style: AppTextStyles.bodySmall),
                  ],
                ).animate().fadeIn()
              else
                GestureDetector(
                  onTap: _pickImages,
                  child: Container(
                    height: 180,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.divider,
                        style: BorderStyle.solid,
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.add_photo_alternate_outlined,
                            size: 48,
                            color: AppColors.textTertiary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Add Photos',
                            style: AppTextStyles.labelLarge.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Up to 5 photos',
                            style: AppTextStyles.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ).animate().fadeIn(duration: 400.ms),

              const SizedBox(height: 24),

              // ── Title ──
              CustomTextField(
                label: 'Title',
                hint: 'What are you selling?',
                controller: _titleController,
                validator: (v) => Validators.required(v, 'Title'),
              ).animate().fadeIn(delay: 100.ms),

              const SizedBox(height: 20),

              // ── Description ──
              CustomTextField(
                label: 'Description',
                hint: 'Describe your item, condition, and why someone should buy it...',
                controller: _descriptionController,
                validator: (v) => Validators.required(v, 'Description'),
                maxLines: 4,
              ).animate().fadeIn(delay: 200.ms),

              const SizedBox(height: 20),

              // ── Price ──
              CustomTextField(
                label: 'Price (₹)',
                hint: '0.00',
                controller: _priceController,
                validator: Validators.price,
                keyboardType: TextInputType.number,
                prefixIcon: const Padding(
                  padding: EdgeInsets.only(left: 12),
                  child: Text('₹', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                ),
              ).animate().fadeIn(delay: 300.ms),

              const SizedBox(height: 20),

              // ── Category ──
              Text('Category', style: AppTextStyles.labelLarge),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedCategory,
                    isExpanded: true,
                    items: AppConstants.categories.map((c) {
                      final emoji = AppConstants.categoryIcons[c] ?? '📦';
                      return DropdownMenuItem(
                        value: c,
                        child: Text('$emoji  $c'),
                      );
                    }).toList(),
                    onChanged: (v) => setState(() => _selectedCategory = v!),
                  ),
                ),
              ).animate().fadeIn(delay: 400.ms),

              const SizedBox(height: 20),

              // ── Condition ──
              Text('Condition', style: AppTextStyles.labelLarge),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedCondition,
                    isExpanded: true,
                    items: AppConstants.conditions.map((c) {
                      return DropdownMenuItem(value: c, child: Text(c));
                    }).toList(),
                    onChanged: (v) => setState(() => _selectedCondition = v!),
                  ),
                ),
              ).animate().fadeIn(delay: 500.ms),

              const SizedBox(height: 24),

              // ── Toggles ──
              _buildToggle(
                'Used Item',
                'This item has been previously owned',
                Icons.recycling_rounded,
                _isUsed,
                (v) => setState(() => _isUsed = v),
              ).animate().fadeIn(delay: 600.ms),

              const SizedBox(height: 12),

              _buildToggle(
                'Sustainable',
                'Made from eco-friendly materials',
                Icons.eco_rounded,
                _isSustainable,
                (v) => setState(() => _isSustainable = v),
              ).animate().fadeIn(delay: 700.ms),

              const SizedBox(height: 32),

              // ── Submit ──
              CustomButton(
                text: 'List Item',
                isLoading: _isSubmitting,
                onPressed: _handleSubmit,
                icon: Icons.publish_rounded,
              ).animate().fadeIn(delay: 800.ms),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildToggle(String title, String subtitle, IconData icon, bool value, ValueChanged<bool> onChanged) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: value ? AppColors.primaryLightest.withValues(alpha: 0.5) : AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: value ? AppColors.primaryLighter : AppColors.divider,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: value ? AppColors.primary : AppColors.textTertiary, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.labelLarge),
                Text(subtitle, style: AppTextStyles.bodySmall),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeTrackColor: AppColors.primary,
          ),
        ],
      ),
    );
  }
}
