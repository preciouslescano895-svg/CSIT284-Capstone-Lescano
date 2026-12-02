import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/lost_found_item.dart';
import '../widgets/item_card.dart';
import '../theme/app_theme.dart';
import 'post_item_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _itemsCollection =
      FirebaseFirestore.instance.collection('items');

  late final Stream<QuerySnapshot<Map<String, dynamic>>>
      _itemsStream;

  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  ItemType? _selectedType;
  String _searchQuery = '';
  int _selectedPage = 0;

  @override
  void initState() {
    super.initState();
    _itemsStream = _itemsCollection.snapshots();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  bool _ownsItem(LostFoundItem item) {
    final user = FirebaseAuth.instance.currentUser;
    return user != null && item.ownerId == user.uid;
  }

  Future<void> _openPostScreen() async {
    final newItem = await Navigator.push<LostFoundItem>(
      context,
      MaterialPageRoute(
        builder: (context) => const PostItemScreen(),
      ),
    );

    if (!mounted || newItem == null) return;

    try {
      await _itemsCollection.add(newItem.toMap());

      if (!mounted) return;

      setState(() {
        _selectedPage = 0;
        _selectedType = null;
        _searchQuery = '';
        _searchController.clear();
      });

      _showMessage('Item posted successfully!');
    } catch (e) {
      _showMessage('Error posting item: $e');
    }
  }

  Future<void> _editItem(LostFoundItem item) async {
    if (!_ownsItem(item)) return;

    final updatedItem = await Navigator.push<LostFoundItem>(
      context,
      MaterialPageRoute(
        builder: (context) => PostItemScreen(
          existingItem: item,
        ),
      ),
    );

    if (!mounted || updatedItem == null) return;

    try {
      await _itemsCollection.doc(item.id).update({
        'title': updatedItem.title,
        'description': updatedItem.description,
        'contact': updatedItem.contact,
        'imageUrl': updatedItem.imageUrl,
        'type': updatedItem.type.name,
      });

      _showMessage('Post updated successfully!');
    } catch (e) {
      _showMessage('Error updating post: $e');
    }
  }

  Future<bool> _deleteItem(LostFoundItem item) async {
    if (!_ownsItem(item)) return false;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Post'),
          content: Text(
            'Are you sure you want to delete ${item.title}? '
            'This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white,
              ),
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return false;

    try {
      await _itemsCollection.doc(item.id).delete();

      _showMessage('Post deleted successfully!');
      return true;
    } catch (e) {
      _showMessage('Error deleting post: $e');
      return false;
    }
  }

  // MARK AS CLAIMED
  Future<void> _markClaimed(LostFoundItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Mark as Claimed'),
          content: Text(
            'Are you sure you want to mark '
            '${item.title} as claimed?',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    try {
      await _itemsCollection.doc(item.id).update({
        'isClaimed': true,
      });

      _showMessage('Item marked as claimed!');
    } catch (e) {
      _showMessage('Error updating item: $e');
    }
  }

  // NAVIGATION
  void _navigate(int index) {
    FocusScope.of(context).unfocus();

    if (index == 2) {
      _openPostScreen();
      return;
    }

    setState(() {
      _selectedPage = index;

      if (index == 0) {
        _selectedType = null;
        _searchQuery = '';
        _searchController.clear();
      }
    });

    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void _openItemDetails(LostFoundItem item) {
    final itemStream =
        _itemsCollection.doc(item.id).snapshots();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (detailContext) {
          return StreamBuilder<
              DocumentSnapshot<Map<String, dynamic>>>(
            stream: itemStream,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Scaffold(
                  appBar: AppBar(
                    title: const Text('Item Details'),
                  ),
                  body: const Center(
                    child: Text('Unable to load item.'),
                  ),
                );
              }

              if (!snapshot.hasData) {
                return Scaffold(
                  appBar: AppBar(
                    title: const Text('Item Details'),
                  ),
                  body: const Center(
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              final data = snapshot.data!.data();

              if (data == null) {
                return Scaffold(
                  appBar: AppBar(
                    title: const Text('Item Details'),
                  ),
                  body: const Center(
                    child: Text('Item unavailable.'),
                  ),
                );
              }

              final updatedItem = LostFoundItem.fromMap(
                snapshot.data!.id,
                data,
              );

              final isOwner = _ownsItem(updatedItem);

              return Scaffold(
                appBar: AppBar(
                  title: const Text('Item Details'),
                  actions: [
                    if (isOwner) ...[
                      IconButton(
                        tooltip: 'Edit Post',
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () =>
                            _editItem(updatedItem),
                      ),
                      IconButton(
                        tooltip: 'Delete Post',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          final deleted =
                              await _deleteItem(updatedItem);

                          if (deleted &&
                              detailContext.mounted &&
                              ModalRoute.of(detailContext)
                                      ?.isCurrent ==
                                  true) {
                            Navigator.pop(detailContext);
                          }
                        },
                      ),
                    ],
                  ],
                ),

                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: ConstrainedBox(
                      constraints:
                          const BoxConstraints(maxWidth: 650),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.stretch,
                        children: [
                          if (isOwner)
                            Container(
                              margin: const EdgeInsets.only(
                                bottom: 14,
                              ),
                              padding:
                                  const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.antiqueBrass,
                                borderRadius:
                                    BorderRadius.circular(12),
                              ),
                              child: const Row(
                                children: [
                                  Icon(
                                    Icons.person_outline,
                                    color: AppColors.darkWalnut,
                                  ),
                                  SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'This is your post',
                                      style: TextStyle(
                                        fontWeight:
                                            FontWeight.bold,
                                        color:
                                            AppColors.darkWalnut,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          ItemCard(
                            item: updatedItem,
                            onClaim: () =>
                                _markClaimed(updatedItem),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _imagePlaceholder() {
    return const Center(
      child: Icon(
        Icons.image_not_supported_outlined,
        color: AppColors.secondaryText,
        size: 30,
      ),
    );
  }

  Widget _buildImage(LostFoundItem item) {
    if (item.imageUrl.isEmpty) {
      return _imagePlaceholder();
    }

    if (item.imageUrl.startsWith('base64:')) {
      try {
        return Image.memory(
          base64Decode(item.imageUrl.substring(7)),
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) =>
              _imagePlaceholder(),
        );
      } catch (e) {
        return _imagePlaceholder();
      }
    }

    return Image.network(
      item.imageUrl,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) =>
          _imagePlaceholder(),
    );
  }

  Widget _searchBar() {
    return TextField(
      controller: _searchController,
      onChanged: (value) {
        setState(() {
          _searchQuery = value.trim().toLowerCase();
        });
      },
      style: const TextStyle(
        fontSize: 14,
        color: AppColors.darkWalnut,
      ),
      decoration: InputDecoration(
        hintText: 'Search for an item...',
        prefixIcon: const Icon(
          Icons.search,
          size: 22,
          color: AppColors.oliveLeather,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        filled: true,
        fillColor: AppColors.cardBackground,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.borderColor,
          ),
        ),
        suffixIcon: _searchController.text.isNotEmpty
            ? IconButton(
                tooltip: 'Clear search',
                icon: const Icon(Icons.close),
                onPressed: () {
                  setState(() {
                    _searchController.clear();
                    _searchQuery = '';
                  });
                },
              )
            : null,
      ),
    );
  }

  Widget _dashboardHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.darkWalnut,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.school_outlined,
                size: 16,
                color: AppColors.antiqueBrass,
              ),

              SizedBox(width: 7),

              Expanded(
                child: Text(
                  'CAMPUS COMMUNITY',
                  style: TextStyle(
                    color: AppColors.antiqueBrass,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 9),

          const Text(
            'Find what matters.',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppColors.texturedPlaster,
              letterSpacing: -0.8,
            ),
          ),

          const SizedBox(height: 5),

          const Text(
            "Lost something? We're here to help.",
            style: TextStyle(
              fontSize: 12,
              color: AppColors.borderColor,
            ),
          ),

          const SizedBox(height: 16),

          _searchBar(),
        ],
      ),
    );
  }

  Widget _statCard({
    required String label,
    required int count,
    required IconData icon,
    required Color background,
    required Color foreground,
    required VoidCallback onTap,
  }) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 14,
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: foreground.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: foreground,
                  size: 22,
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      count.toString().padLeft(2, '0'),
                      style: TextStyle(
                        fontSize: 26,
                        height: 1.1,
                        fontWeight: FontWeight.bold,
                        color: foreground,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: foreground,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // CATEGORY FILTER
  Widget _filterChip(String label, ItemType? type) {
    final selected = _selectedType == type;

    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: AppColors.darkWalnut,
      backgroundColor: AppColors.cardBackground,
      labelPadding: const EdgeInsets.symmetric(
        horizontal: 5,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30),
      ),
      side: BorderSide(
        color: selected
            ? AppColors.darkWalnut
            : AppColors.borderColor,
      ),
      labelStyle: TextStyle(
        fontSize: 12,
        color: selected
            ? AppColors.texturedPlaster
            : AppColors.darkWalnut,
        fontWeight: FontWeight.w600,
      ),
      onSelected: (_) {
        setState(() {
          _selectedType = type;
        });
      },
    );
  }

  Widget _categoryBadge(LostFoundItem item) {
    final isLost = item.type == ItemType.lost;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: isLost
            ? AppColors.darkWalnut
            : AppColors.oliveLeather,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        isLost ? 'LOST' : 'FOUND',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _itemPreview(LostFoundItem item) {
    return Material(
      color: AppColors.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(
          color: AppColors.borderColor,
          width: 0.7,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openItemDetails(item),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.texturedPlaster,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.all(5),
                      child: _buildImage(item),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 9),

              _categoryBadge(item),

              const SizedBox(height: 7),

              SizedBox(
                height: 38,
                child: Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.darkWalnut,
                    fontSize: 15,
                    height: 1.2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 3),

              Text(
                item.description,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.secondaryText,
                ),
              ),

              const SizedBox(height: 8),

              const Divider(
                height: 1,
                thickness: 0.7,
                color: AppColors.borderColor,
              ),

              const SizedBox(height: 9),

              Row(
                children: [
                  Icon(
                    item.isClaimed
                        ? Icons.check_circle
                        : Icons.circle_outlined,
                    size: 13,
                    color: AppColors.oliveLeather,
                  ),

                  const SizedBox(width: 5),

                  Expanded(
                    child: Text(
                      item.isClaimed
                          ? 'Claimed'
                          : 'Available',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.oliveLeather,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  const Icon(
                    Icons.arrow_forward,
                    size: 16,
                    color: AppColors.oliveLeather,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: AppColors.cardBackground,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.search_off,
              size: 40,
              color: AppColors.oliveLeather,
            ),
          ),

          const SizedBox(height: 16),

          const Text(
            'No matching items',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.darkWalnut,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Try another keyword or category.',
            style: TextStyle(
              color: AppColors.secondaryText,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 12),

          TextButton(
            onPressed: () {
              setState(() {
                _selectedType = null;
                _searchQuery = '';
                _searchController.clear();
              });
            },
            child: const Text('Clear filters'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 55,
        title: const Row(
          children: [
            Icon(
              Icons.inventory_2_outlined,
              color: AppColors.antiqueBrass,
              size: 23,
            ),

            SizedBox(width: 9),

            Flexible(
              child: Text(
                'Lost & Found Board',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),

      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _itemsStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Unable to load items. Check your connection.',
                textAlign: TextAlign.center,
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final items = snapshot.data!.docs.map((doc) {
            return LostFoundItem.fromMap(
              doc.id,
              doc.data(),
            );
          }).toList();

          final lostCount = items
              .where((item) => item.type == ItemType.lost)
              .length;

          final foundCount = items
              .where((item) => item.type == ItemType.found)
              .length;

          final filteredItems = items.where((item) {
            final matchesType =
                _selectedType == null ||
                item.type == _selectedType;

            final matchesSearch = item.title
                    .toLowerCase()
                    .contains(_searchQuery) ||
                item.description
                    .toLowerCase()
                    .contains(_searchQuery);

            return matchesType && matchesSearch;
          }).toList();

          return Center(
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: 1100),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;

                  final columns = width >= 900
                      ? 3
                      : width >= 360
                          ? 2
                          : 1;

                  final horizontalPadding =
                      width >= 700 ? 24.0 : 14.0;

                  return CustomScrollView(
                    controller: _scrollController,
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior
                            .onDrag,
                    slivers: [
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            horizontalPadding,
                            14,
                            horizontalPadding,
                            8,
                          ),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              if (_selectedPage == 0) ...[
                                _dashboardHeader(),

                                const SizedBox(height: 12),

                                Row(
                                  children: [
                                    Expanded(
                                      child: _statCard(
                                        label: 'Lost items',
                                        count: lostCount,
                                        icon: Icons.search,
                                        background:
                                            AppColors.oliveLeather,
                                        foreground:
                                            AppColors.texturedPlaster,
                                        onTap: () {
                                          setState(() {
                                            _selectedType =
                                                ItemType.lost;
                                          });
                                        },
                                      ),
                                    ),

                                    const SizedBox(width: 10),

                                    Expanded(
                                      child: _statCard(
                                        label: 'Found items',
                                        count: foundCount,
                                        icon:
                                            Icons.inventory_2_outlined,
                                        background:
                                            AppColors.antiqueBrass,
                                        foreground:
                                            AppColors.darkWalnut,
                                        onTap: () {
                                          setState(() {
                                            _selectedType =
                                                ItemType.found;
                                          });
                                        },
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 20),
                              ] else ...[
                                const Text(
                                  'Browse items.',
                                  style: TextStyle(
                                    fontSize: 27,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.darkWalnut,
                                  ),
                                ),

                                const SizedBox(height: 5),

                                const Text(
                                  'Find and discover reported belongings.',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color:
                                        AppColors.secondaryText,
                                  ),
                                ),

                                const SizedBox(height: 14),

                                _searchBar(),

                                const SizedBox(height: 18),
                              ],

                              Row(
                                children: [
                                  const Expanded(
                                    child: Text(
                                      'Explore items',
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight:
                                            FontWeight.bold,
                                        color:
                                            AppColors.darkWalnut,
                                      ),
                                    ),
                                  ),

                                  Text(
                                    '${filteredItems.length} '
                                    '${filteredItems.length == 1 ? 'post' : 'posts'}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color:
                                          AppColors.secondaryText,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 6),

                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                children: [
                                  _filterChip(
                                    'All items',
                                    null,
                                  ),
                                  _filterChip(
                                    'Lost',
                                    ItemType.lost,
                                  ),
                                  _filterChip(
                                    'Found',
                                    ItemType.found,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      if (filteredItems.isEmpty)
                        SliverToBoxAdapter(
                          child: _emptyState(),
                        )
                      else
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(
                            horizontalPadding,
                            4,
                            horizontalPadding,
                            24,
                          ),
                          sliver: SliverGrid(
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: columns,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              mainAxisExtent:
                                  width >= 700 ? 310 : 250,
                            ),
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                return _itemPreview(
                                  filteredItems[index],
                                );
                              },
                              childCount: filteredItems.length,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          );
        },
      ),

      // BOTTOM NAVIGATION
      bottomNavigationBar: NavigationBarTheme(
        data: const NavigationBarThemeData(
          labelTextStyle: WidgetStatePropertyAll(
            TextStyle(
              color: AppColors.texturedPlaster,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _selectedPage,
          onDestinationSelected: _navigate,
          backgroundColor: AppColors.darkWalnut,
          indicatorColor: AppColors.antiqueBrass,
          surfaceTintColor: Colors.transparent,
          height: 65,
          destinations: const [
            NavigationDestination(
              icon: Icon(
                Icons.home_outlined,
                color: AppColors.texturedPlaster,
              ),
              selectedIcon: Icon(
                Icons.home,
                color: AppColors.darkWalnut,
              ),
              label: 'Home',
            ),

            NavigationDestination(
              icon: Icon(
                Icons.search,
                color: AppColors.texturedPlaster,
              ),
              selectedIcon: Icon(
                Icons.search,
                color: AppColors.darkWalnut,
              ),
              label: 'Browse',
            ),

            NavigationDestination(
              icon: Icon(
                Icons.add_circle_outline,
                color: AppColors.antiqueBrass,
              ),
              label: 'Post',
            ),
          ],
        ),
      ),
    );
  }
}
