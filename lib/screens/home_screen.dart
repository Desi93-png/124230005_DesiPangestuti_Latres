import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../models/amiibo_model.dart';
import '../services/api_service.dart';
import '../services/database_helper.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<AmiiboModel> _amiiboList = [];
  List<AmiiboModel> _filteredList = [];
  Set<String> _favoriteIds = {};

  String _selectedType = 'All';
  List<String> _allTypes = ['All'];

  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  void _initializeData() async {
    await _fetchAmiibos();
    await _loadFavorites();
  }

  Future<void> _fetchAmiibos() async {
    try {
      final data = await ApiService().getAllAmiibos();

      final types = data.map((e) => e.type).toSet().toList();
      types.sort();

      if (!mounted) return;
      setState(() {
        _amiiboList = data;
        _filteredList = data;
        _allTypes = ['All', ...types];
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Future<void> _loadFavorites() async {
    final favorites = await DatabaseHelper.instance.getFavorites();
    if (!mounted) return;
    setState(() {
      _favoriteIds = favorites.map((e) => e.id).toSet();
    });
  }

  void _runFilter() {
    final keyword = _searchController.text.toLowerCase();

    setState(() {
      _filteredList = _amiiboList.where((item) {
        final name = item.name.toLowerCase();
        final series = item.gameSeries.toLowerCase();
        final matchesKeyword =
            keyword.isEmpty ||
            name.contains(keyword) ||
            series.contains(keyword);

        final matchesType =
            _selectedType == 'All' || item.type == _selectedType;

        return matchesKeyword && matchesType;
      }).toList();
    });
  }

  void _clearSearch() {
    setState(() {
      _searchController.clear();
      _selectedType = 'All';
      _filteredList = _amiiboList;
      FocusScope.of(context).unfocus();
    });
  }

  void _toggleFavorite(AmiiboModel amiibo) async {
    final isFav = _favoriteIds.contains(amiibo.id);

    if (isFav) {
      await DatabaseHelper.instance.deleteFavorite(amiibo.id);
      setState(() {
        _favoriteIds.remove(amiibo.id);
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${amiibo.name} dihapus dari favorit'),
          backgroundColor: Colors.grey,
          duration: const Duration(milliseconds: 700),
        ),
      );
    } else {
      await DatabaseHelper.instance.insertFavorite(amiibo);
      setState(() {
        _favoriteIds.add(amiibo.id);
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${amiibo.name} ditambahkan ke favorit!'),
          backgroundColor: AppColors.primaryBlue,
          duration: const Duration(milliseconds: 700),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Nintendo Amiibo List'), elevation: 0),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            color: AppColors.primaryBlue,
            child: Row(
              children: [
                if (_searchController.text.isNotEmpty) ...[
                  IconButton(
                    onPressed: _clearSearch,
                    icon: const Icon(Icons.chevron_left, color: Colors.white),
                    tooltip: 'Reset Pencarian',
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) => _runFilter(),
                    decoration: InputDecoration(
                      hintText: 'Cari data...',
                      hintStyle: TextStyle(color: Colors.grey[400]),
                      suffixIcon: const Icon(
                        Icons.search,
                        color: AppColors.primaryBlue,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Container(
            width: double.infinity,
            color: AppColors.primaryBlue,
            padding: const EdgeInsets.only(bottom: 16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: _allTypes.map((type) {
                  final isSelected = _selectedType == type;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(
                        type,
                        style: TextStyle(
                          color: isSelected
                              ? AppColors.primaryBlue
                              : Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: Colors.white,
                      backgroundColor: AppColors.primaryBlue,

                      side: BorderSide(
                        color: Colors.white.withOpacity(0.5),
                        width: 1,
                      ),

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: isSelected
                              ? Colors.transparent
                              : Colors.white.withOpacity(0.5),
                        ),
                      ),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _selectedType = type;
                            _runFilter();
                          });
                        }
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryBlue,
                    ),
                  )
                : _filteredList.isEmpty
                ? const Center(child: Text("Data tidak ditemukan"))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _filteredList.length,
                    itemBuilder: (context, index) {
                      final amiibo = _filteredList[index];
                      return _buildAmiiboCard(amiibo);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmiiboCard(AmiiboModel amiibo) {
    final isFavorite = _favoriteIds.contains(amiibo.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.cream.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DetailScreen(amiibo: amiibo),
              ),
            ).then((_) {
              _loadFavorites();
            });
          },
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                Hero(
                  tag: amiibo.id,
                  child: Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.grey.shade50,
                    ),
                    child: Image.network(
                      amiibo.image,
                      fit: BoxFit.contain,
                      errorBuilder: (ctx, _, __) =>
                          const Icon(Icons.broken_image),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        amiibo.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Game Series: ${amiibo.gameSeries}',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),

                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          amiibo.type,
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.primaryBlue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite ? Colors.red : Colors.grey,
                  ),
                  onPressed: () => _toggleFavorite(amiibo),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
