import 'dart:convert';
import 'dart:typed_data';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/lost_found_item.dart';
import '../theme/app_theme.dart';

class PostItemScreen extends StatefulWidget {
  final LostFoundItem? existingItem;

  const PostItemScreen({super.key, this.existingItem});

  @override
  State<PostItemScreen> createState() => _PostItemScreenState();
}

class _PostItemScreenState extends State<PostItemScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _contactController = TextEditingController();
  final _imageUrlController = TextEditingController();

  final ImagePicker _picker = ImagePicker();

  Uint8List? _selectedImage;
  String? _imageData;
  bool _isPicking = false;

  ItemType _type = ItemType.lost;

  @override
  void initState() {
    super.initState();

    final item = widget.existingItem;

    if (item == null) return;

    _titleController.text = item.title;
    _descriptionController.text = item.description;
    _contactController.text = item.contact;
    _type = item.type;

    if (item.imageUrl.startsWith('base64:')) {
      try {
        _selectedImage = base64Decode(
          item.imageUrl.substring(7),
        );
        _imageData = item.imageUrl.substring(7);
      } on FormatException {
        _selectedImage = null;
        _imageData = null;
      }
    } else {
      _imageUrlController.text = item.imageUrl;
    }
  }

  Future<void> _pickImage() async {
    setState(() => _isPicking = true);

    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 600,
        maxHeight: 600,
        imageQuality: 60,
      );

      if (image == null || !mounted) return;

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      if (bytes.length > 300 * 1024) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please choose a smaller photo.'),
          ),
        );
        return;
      }

      setState(() {
        _selectedImage = bytes;
        _imageData = base64Encode(bytes);
        _imageUrlController.clear();
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to select photo.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isPicking = false);
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _contactController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final user = FirebaseAuth.instance.currentUser;
    final existing = widget.existingItem;

    if (user == null ||
        (existing != null && existing.ownerId != user.uid)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You cannot manage this post.'),
        ),
      );
      return;
    }

    final item = LostFoundItem(
      id: existing?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      contact: _contactController.text.trim(),
      type: _type,
      ownerId: user.uid,
      isClaimed: existing?.isClaimed ?? false,
      imageUrl: _imageData != null
          ? 'base64:$_imageData'
          : _imageUrlController.text.trim(),
    );

    Navigator.pop(context, item);
  }

  Widget _section({
    required String number,
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.antiqueBrass,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  number,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkWalnut,
                  ),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkWalnut,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          ...children,
        ],
      ),
    );
  }

  Widget _typeCard({
    required ItemType type,
    required String title,
    required IconData icon,
  }) {
    final selected = _type == type;

    return Material(
      color: selected
          ? AppColors.oliveLeather
          : AppColors.texturedPlaster,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          setState(() => _type = type);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 20,
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 30,
                color: selected
                    ? Colors.white
                    : AppColors.darkWalnut,
              ),

              const SizedBox(height: 10),

              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: selected
                      ? Colors.white
                      : AppColors.darkWalnut,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existingItem == null
              ? 'Create a Post'
              : 'Edit Post',
        ),
      ),

      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 750),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(26),
                    decoration: BoxDecoration(
                      color: AppColors.darkWalnut,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          'RECONNECT & RETURN',
                          style: TextStyle(
                            color: AppColors.antiqueBrass,
                            fontSize: 11,
                            letterSpacing: 3,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        SizedBox(height: 15),

                        Text(
                          "Let's find it.",
                          style: TextStyle(
                            fontFamily: 'Georgia',
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: AppColors.texturedPlaster,
                          ),
                        ),

                        SizedBox(height: 10),

                        Text(
                          'Share the details and help an item find its way home.',
                          style: TextStyle(
                            color: AppColors.borderColor,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  _section(
                    number: '01',
                    title: 'Item Information',
                    children: [
                      const Text(
                        'What would you like to report?',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            child: _typeCard(
                              type: ItemType.lost,
                              title: 'Lost Item',
                              icon: Icons.search,
                            ),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: _typeCard(
                              type: ItemType.found,
                              title: 'Found Item',
                              icon: Icons.inventory_2_outlined,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 22),

                      TextFormField(
                        controller: _titleController,
                        maxLength: 100,
                        decoration: const InputDecoration(
                          labelText: 'Item Name',
                          hintText: 'e.g. Black Wallet',
                          prefixIcon:
                              Icon(Icons.inventory_2_outlined),
                        ),
                        validator: (value) =>
                            value == null ||
                                    value.trim().isEmpty
                                ? 'Enter item name'
                                : null,
                      ),

                      const SizedBox(height: 12),

                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 4,
                        maxLength: 1000,
                        decoration: const InputDecoration(
                          labelText: 'Description / Location',
                          hintText:
                              'Describe the item and where it was lost or found.',
                          alignLabelWithHint: true,
                          prefixIcon:
                              Icon(Icons.location_on_outlined),
                        ),
                        validator: (value) =>
                            value == null ||
                                    value.trim().isEmpty
                                ? 'Enter description'
                                : null,
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  _section(
                    number: '02',
                    title: 'Contact Details',
                    children: [
                      const Text(
                        'Provide a way for other users to contact you.',
                      ),

                      const SizedBox(height: 15),

                      TextFormField(
                        controller: _contactController,
                        maxLength: 200,
                        decoration: const InputDecoration(
                          labelText: 'Contact Number or Email',
                          prefixIcon:
                              Icon(Icons.contact_mail_outlined),
                        ),
                        validator: (value) =>
                            value == null ||
                                    value.trim().isEmpty
                                ? 'Enter contact information'
                                : null,
                      ),

                      const Text(
                        'Your contact details will be visible to signed-in users.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  _section(
                    number: '03',
                    title: 'Item Photo',
                    children: [
                      const Text(
                        'Add a clear photo to help others recognize the item.',
                      ),

                      const SizedBox(height: 15),

                      if (_selectedImage == null)
                        Material(
                          color: AppColors.texturedPlaster,
                          borderRadius:
                              BorderRadius.circular(16),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: _isPicking
                                ? null
                                : _pickImage,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(30),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: AppColors.antiqueBrass,
                                ),
                                borderRadius:
                                    BorderRadius.circular(16),
                              ),
                              child: Column(
                                children: [
                                  const Icon(
                                    Icons.add_photo_alternate_outlined,
                                    size: 45,
                                    color: AppColors.oliveLeather,
                                  ),

                                  const SizedBox(height: 12),

                                  Text(
                                    _isPicking
                                        ? 'Selecting photo...'
                                        : 'Choose a Photo',
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.darkWalnut,
                                    ),
                                  ),

                                  const SizedBox(height: 6),

                                  const Text(
                                    'Upload from your gallery',
                                  ),

                                  const SizedBox(height: 6),

                                  const Text(
                                    'Maximum photo size: 300 KB after resizing',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                      if (_selectedImage != null) ...[
                        Container(
                          width: double.infinity,
                          height: 230,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.texturedPlaster,
                            borderRadius:
                                BorderRadius.circular(14),
                          ),
                          child: Image.memory(
                            _selectedImage!,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) =>
                                const Center(
                                  child: Text(
                                    'Image preview unavailable',
                                  ),
                                ),
                          ),
                        ),

                        const SizedBox(height: 10),

                        Center(
                          child: TextButton.icon(
                            onPressed: () {
                              setState(() {
                                _selectedImage = null;
                                _imageData = null;
                              });
                            },
                            icon:
                                const Icon(Icons.delete_outline),
                            label: const Text('Remove Photo'),
                          ),
                        ),
                      ],

                      if (_selectedImage == null) ...[
                        const SizedBox(height: 20),

                        const Row(
                          children: [
                            Expanded(child: Divider()),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Text('OR'),
                            ),
                            Expanded(child: Divider()),
                          ],
                        ),

                        const SizedBox(height: 20),

                        TextFormField(
                          controller: _imageUrlController,
                          keyboardType: TextInputType.url,
                          maxLength: 2000,
                          onChanged: (_) {
                            setState(() {});
                          },
                          decoration: const InputDecoration(
                            labelText: 'Image URL',
                            hintText: 'https://example.com/image.jpg',
                            prefixIcon: Icon(Icons.link),
                          ),
                          validator: (value) {
                            if (_selectedImage != null) {
                              return null;
                            }

                            if (value == null ||
                                value.trim().isEmpty) {
                              return 'Choose a photo or enter an image URL';
                            }

                            final uri =
                                Uri.tryParse(value.trim());

                            if (uri == null ||
                                !uri.hasScheme ||
                                !(uri.scheme == 'http' ||
                                    uri.scheme == 'https') ||
                                uri.host.isEmpty) {
                              return 'Enter a valid image URL';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 15),

                        if (_imageUrlController.text
                            .trim()
                            .isNotEmpty)
                          Image.network(
                            _imageUrlController.text.trim(),
                            height: 180,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) =>
                                const Text(
                                  'Image preview unavailable',
                                ),
                          ),
                      ],
                    ],
                  ),

                  const SizedBox(height: 25),

                  SizedBox(
                    height: 58,
                    child: FilledButton.icon(
                      onPressed: _isPicking ? null : _submit,
                      icon: Icon(
                        widget.existingItem == null
                            ? Icons.publish
                            : Icons.save_outlined,
                      ),
                      label: Text(
                        widget.existingItem == null
                            ? 'Publish Post'
                            : 'Save Changes',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  const Text(
                    'Please make sure the information is correct before publishing.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.secondaryText,
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
