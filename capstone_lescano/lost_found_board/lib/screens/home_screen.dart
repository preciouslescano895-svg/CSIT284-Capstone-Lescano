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

  // Check post ownership
  bool _ownsItem(LostFoundItem item) {
    final user = FirebaseAuth.instance.currentUser;
    return user != null && item.ownerId == user.uid;
  }

  // CREATE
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

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Item posted successfully!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error posting item: $e')),
      );
    }
  }

  // UPDATE: Edit post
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

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Post updated successfully!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating post: $e')),
      );
    }
  }

  // DELETE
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

      if (!mounted) return true;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Post deleted successfully!'),
        ),
      );

      return true;
    } catch (e) {
      if (!mounted) return false;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting post: $e')),
      );

      return false;
    }
  }

  // UPDATE: Mark as claimed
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

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Item marked as claimed!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating item: $e')),
      );
    }
  }

  // Bottom navigation
  void _navigate(int index) {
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

  // READ: View item details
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
                        onPressed: () {
                          _editItem(updatedItem);
                        },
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
                  padding: const EdgeInsets.all(20),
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
                                bottom: 15,
                              ),
                              padding: const EdgeInsets.all(15),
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
    return Container(
      color: AppColors.texturedPlaster,
      child: const Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          color: AppColors.secondaryText,
          size: 35,
        ),
      ),
    );
  }

  Widget _buildImage(LostFoundItem item) {
    if (item.imageUrl.startsWith('base64:')) {
      try {
        return Image.memory(
          base64Decode(item.imageUrl.substring(7)),
          width: double.infinity,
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
      decoration: InputDecoration(
        hintText: 'Find an item...',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _searchController.text.isNotEmpty
            ? IconButton(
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
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: AppColors.darkWalnut,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'CAMPUS COMMUNITY',
            style: TextStyle(
              color: AppColors.antiqueBrass,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 3,
            ),
          ),

          const SizedBox(height: 15),

          const Text(
            'Lost & Found.',
            style: TextStyle(
              fontFamily: 'Georgia',
              color: AppColors.texturedPlaster,
              fontSize: 38,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          const Text(
            "Lost something? You're in the right place.",
            style: TextStyle(
              color: AppColors.borderColor,
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 25),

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
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: foreground, size: 26),

              const SizedBox(height: 12),

              Text(
                count.toString().padLeft(2, '0'),
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: foreground,
                ),
              ),

              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  color: foreground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _filterChip(String label, ItemType? type) {
    final selected = _selectedType == type;

    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: AppColors.darkWalnut,
      backgroundColor: AppColors.cardBackground,
      labelStyle: TextStyle(
        color: selected
            ? AppColors.texturedPlaster
            : AppColors.darkWalnut,
        fontWeight: FontWeight.w500,
      ),
      onSelected: (_) {
        setState(() {
          _selectedType = type;
        });
      },
    );
  }

  Widget _itemPreview(LostFoundItem item) {
    final isLost = item.type == ItemType.lost;

    return Material(
      color: AppColors.cardBackground,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openItemDetails(item),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.texturedPlaster,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: _buildImage(item),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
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
                    letterSpacing: 1,
                  ),
                ),
              ),

              const SizedBox(height: 8),

              Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.darkWalnut,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                item.description,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.secondaryText,
                ),
              ),

              const Divider(),

              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.isClaimed
                          ? 'Claimed'
                          : 'Available',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.oliveLeather,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  const Icon(
                    Icons.arrow_forward,
                    size: 18,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(
              Icons.inventory_2_outlined,
              color: AppColors.antiqueBrass,
            ),

            SizedBox(width: 10),

            Flexible(
              child: Text('Lost & Found Board'),
            ),
          ],
        ),
      ),

      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _itemsStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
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
                  const BoxConstraints(maxWidth: 1000),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final columns =
                      constraints.maxWidth < 350 ? 1 : 2;

                  return CustomScrollView(
                    controller: _scrollController,
                    slivers: [
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              if (_selectedPage == 0) ...[
                                _dashboardHeader(),

                                const SizedBox(height: 20),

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

                                    const SizedBox(width: 12),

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

                                const SizedBox(height: 30),
                              ] else ...[
                                const Text(
                                  'Browse items.',
                                  style: TextStyle(
                                    fontFamily: 'Georgia',
                                    fontSize: 34,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.darkWalnut,
                                  ),
                                ),

                                const SizedBox(height: 10),

                                const Text(
                                  'Search and discover lost or found belongings.',
                                ),

                                const SizedBox(height: 20),

                                _searchBar(),

                                const SizedBox(height: 25),
                              ],

                              Row(
                                children: [
                                  const Expanded(
                                    child: Text(
                                      'Explore items',
                                      style: TextStyle(
                                        fontFamily: 'Georgia',
                                        fontSize: 26,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.darkWalnut,
                                      ),
                                    ),
                                  ),

                                  Text(
                                    '${filteredItems.length} posts',
                                  ),
                                ],
                              ),

                              const SizedBox(height: 15),

                              Wrap(
                                spacing: 10,
                                children: [
                                  _filterChip('All items', null),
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
                        const SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.all(40),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.search_off,
                                  size: 45,
                                  color: AppColors.secondaryText,
                                ),

                                SizedBox(height: 12),

                                Text('No matching items found.'),
                              ],
                            ),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(
                            20, 0, 20, 30,
                          ),
                          sliver: SliverGrid(
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: columns,
                              crossAxisSpacing: 15,
                              mainAxisSpacing: 15,
                              mainAxisExtent:
                                  constraints.maxWidth > 700
                                      ? 340
                                      : 260,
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

      // Bottom navigation without Account
      bottomNavigationBar: NavigationBarTheme(
        data: const NavigationBarThemeData(
          labelTextStyle: WidgetStatePropertyAll(
            TextStyle(
              color: AppColors.texturedPlaster,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _selectedPage,
          onDestinationSelected: _navigate,
          backgroundColor: AppColors.darkWalnut,
          indicatorColor: AppColors.antiqueBrass,
          surfaceTintColor: Colors.transparent,
          height: 75,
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
