import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/lost_found_item.dart';
import '../theme/app_theme.dart';

class ItemCard extends StatelessWidget {
  final LostFoundItem item;
  final VoidCallback onClaim;

  const ItemCard({
    super.key,
    required this.item,
    required this.onClaim,
  });

  Widget _imageError() {
    return const Center(
      child: Icon(
        Icons.image_not_supported_outlined,
        size: 50,
        color: AppColors.secondaryText,
      ),
    );
  }

  Widget _buildImage() {
    if (item.imageUrl.startsWith('base64:')) {
      try {
        return Image.memory(
          base64Decode(item.imageUrl.substring(7)),
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => _imageError(),
        );
      } catch (e) {
        return _imageError();
      }
    }

    return Image.network(
      item.imageUrl,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => _imageError(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLost = item.type == ItemType.lost;

    return Card(
      color: AppColors.cardBackground,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),
      clipBehavior: Clip.antiAlias,

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Item photo
          Container(
            height: 300,
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            color: AppColors.texturedPlaster,
            child: _buildImage(),
          ),

          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isLost
                            ? AppColors.darkWalnut
                            : AppColors.oliveLeather,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        isLost ? 'LOST ITEM' : 'FOUND ITEM',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    ),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.antiqueBrass,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        item.isClaimed
                            ? 'CLAIMED'
                            : 'AVAILABLE',
                        style: const TextStyle(
                          color: AppColors.darkWalnut,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                Text(
                  item.title,
                  style: const TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkWalnut,
                  ),
                ),

                const SizedBox(height: 20),

                Container(
                  height: 3,
                  width: 50,
                  color: AppColors.antiqueBrass,
                ),

                const SizedBox(height: 25),

                const Text(
                  'ABOUT THIS ITEM',
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 2,
                    fontWeight: FontWeight.bold,
                    color: AppColors.oliveLeather,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  item.description,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.6,
                    color: AppColors.darkWalnut,
                  ),
                ),

                const SizedBox(height: 25),

                const Divider(),

                const SizedBox(height: 20),

                const Text(
                  'CONTACT INFORMATION',
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 2,
                    fontWeight: FontWeight.bold,
                    color: AppColors.oliveLeather,
                  ),
                ),

                const SizedBox(height: 15),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.texturedPlaster,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.oliveLeather,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.contact_mail_outlined,
                          color: Colors.white,
                        ),
                      ),

                      const SizedBox(width: 15),

                      Expanded(
                        child: SelectableText(
                          item.contact,
                          style: const TextStyle(
                            color: AppColors.darkWalnut,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: FilledButton.icon(
                    onPressed: item.isClaimed
                        ? null
                        : onClaim,
                    icon: Icon(
                      item.isClaimed
                          ? Icons.check_circle
                          : Icons.check_circle_outline,
                    ),
                    label: Text(
                      item.isClaimed
                          ? 'Already Claimed'
                          : 'Mark as Claimed',
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                Center(
                  child: Text(
                    item.isClaimed
                        ? 'This item has already been claimed.'
                        : 'Only mark this item as claimed once it has been returned.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
