
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

  // Image placeholder
  Widget _imageError() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.image_not_supported_outlined,
            size: 40,
            color: AppColors.secondaryText,
          ),
          SizedBox(height: 8),
          Text(
            'Photo unavailable',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }

  // Load uploaded photo or image URL
  Widget _buildImage() {
    if (item.imageUrl.isEmpty) {
      return _imageError();
    }

    if (item.imageUrl.startsWith('base64:')) {
      try {
        return Image.memory(
          base64Decode(item.imageUrl.substring(7)),
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => _imageError(),
        );
      } catch (e) {
        return _imageError();
      }
    }

    return Image.network(
      item.imageUrl,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => _imageError(),
    );
  }

  // Category label
  Widget _categoryBadge() {
    final isLost = item.type == ItemType.lost;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: isLost
            ? AppColors.darkWalnut
            : AppColors.oliveLeather,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isLost
                ? Icons.search
                : Icons.inventory_2_outlined,
            size: 14,
            color: Colors.white,
          ),
          const SizedBox(width: 6),
          Text(
            isLost ? 'LOST ITEM' : 'FOUND ITEM',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }

  // Availability status
  Widget _statusBadge() {
    final claimed = item.isClaimed;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: claimed
            ? AppColors.antiqueBrass.withValues(alpha: 0.30)
            : AppColors.oliveLeather.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            claimed
                ? Icons.check_circle
                : Icons.circle_outlined,
            size: 15,
            color: claimed
                ? AppColors.darkWalnut
                : AppColors.oliveLeather,
          ),
          const SizedBox(width: 6),
          Text(
            claimed ? 'Claimed' : 'Available',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: claimed
                  ? AppColors.darkWalnut
                  : AppColors.oliveLeather,
            ),
          ),
        ],
      ),
    );
  }

  // Section heading
  Widget _sectionHeading(
    String title,
    IconData icon,
  ) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: AppColors.oliveLeather,
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.darkWalnut,
            ),
          ),
        ),
      ],
    );
  }

  // Copy contact information
  Future<void> _copyContact(BuildContext context) async {
    try {
      await Clipboard.setData(
        ClipboardData(text: item.contact),
      );

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Contact information copied!'),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to copy contact information.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEmail = item.contact.contains('@');

    return Card(
      color: AppColors.cardBackground,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(
          color: AppColors.borderColor,
          width: 0.8,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Item photo
            Container(
              width: double.infinity,
              height: 230,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.texturedPlaster,
                borderRadius: BorderRadius.circular(14),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: _buildImage(),
              ),
            ),

            const SizedBox(height: 16),

            // Category and status
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                _categoryBadge(),
                _statusBadge(),
              ],
            ),

            const SizedBox(height: 14),

            // Item name
            Text(
              item.title,
              style: const TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.bold,
                height: 1.2,
                color: AppColors.darkWalnut,
                letterSpacing: -0.5,
              ),
            ),

            const SizedBox(height: 18),

            const Divider(
              height: 1,
              color: AppColors.borderColor,
            ),

            const SizedBox(height: 18),

            // Item description
            _sectionHeading(
              'About this item',
              Icons.description_outlined,
            ),

            const SizedBox(height: 10),

            Text(
              item.description,
              style: const TextStyle(
                fontSize: 14,
                height: 1.6,
                color: AppColors.secondaryText,
              ),
            ),

            const SizedBox(height: 18),

            const Divider(
              height: 1,
              color: AppColors.borderColor,
            ),

            const SizedBox(height: 18),

            // Contact information
            _sectionHeading(
              'Contact information',
              Icons.contact_mail_outlined,
            ),

            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.texturedPlaster,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.oliveLeather,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      isEmail
                          ? Icons.email_outlined
                          : Icons.phone_outlined,
                      size: 21,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          isEmail
                              ? 'Email address'
                              : 'Contact number',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.secondaryText,
                          ),
                        ),

                        const SizedBox(height: 4),

                        SelectableText(
                          item.contact,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.darkWalnut,
                          ),
                        ),
                      ],
                    ),
                  ),

                  IconButton(
                    tooltip: 'Copy contact information',
                    onPressed: item.contact.isEmpty
                        ? null
                        : () => _copyContact(context),
                    icon: const Icon(
                      Icons.copy_outlined,
                      size: 20,
                      color: AppColors.oliveLeather,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Use the contact information to arrange the return of this item.',
              style: TextStyle(
                fontSize: 11,
                height: 1.5,
                color: AppColors.secondaryText,
              ),
            ),

            const SizedBox(height: 22),

            // Mark as claimed button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton.icon(
                onPressed: item.isClaimed
                    ? null
                    : onClaim,
                icon: Icon(
                  item.isClaimed
                      ? Icons.check_circle
                      : Icons.check_circle_outline,
                  size: 20,
                ),
                label: Text(
                  item.isClaimed
                      ? 'Already Claimed'
                      : 'Mark as Claimed',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.oliveLeather,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Status information
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline,
                  size: 16,
                  color: AppColors.secondaryText,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    item.isClaimed
                        ? 'This item has already been claimed.'
                        : 'Only mark this item as claimed once it has been returned.',
                    style: const TextStyle(
                      fontSize: 11,
                      height: 1.5,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
