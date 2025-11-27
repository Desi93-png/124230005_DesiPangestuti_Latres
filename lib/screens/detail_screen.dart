import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../models/amiibo_model.dart';
import '../services/database_helper.dart';

class DetailScreen extends StatefulWidget {
  final AmiiboModel amiibo;

  const DetailScreen({super.key, required this.amiibo});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _checkFavoriteStatus();
  }

  void _checkFavoriteStatus() async {
    final status = await DatabaseHelper.instance.isFavorite(widget.amiibo.id);
    if (!mounted) return;
    setState(() {
      _isFavorite = status;
    });
  }

  void _toggleFavorite() async {
    if (_isFavorite) {
      await DatabaseHelper.instance.deleteFavorite(widget.amiibo.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Dihapus dari favorit'),
          duration: Duration(milliseconds: 700),
        ),
      );
    } else {
      await DatabaseHelper.instance.insertFavorite(widget.amiibo);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ditambahkan ke favorit'),
          backgroundColor: AppColors.primaryBlue,
          duration: Duration(milliseconds: 700),
        ),
      );
    }

    setState(() {
      _isFavorite = !_isFavorite;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Amiibo Details'),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _toggleFavorite,
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? Colors.red : Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 1. GAMBAR BESAR
            Hero(
              tag: widget.amiibo.id,
              child: Container(
                height: 250,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Image.network(
                  widget.amiibo.image,
                  fit: BoxFit.contain,
                  errorBuilder: (ctx, _, __) =>
                      const Icon(Icons.broken_image, size: 50),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // 2. JUDUL NAMA
            Align(
              alignment: Alignment.center,
              child: Text(
                widget.amiibo.name,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
            ),
            const SizedBox(height: 24),

            _buildDetailRow('Amiibo Series', widget.amiibo.amiiboSeries),
            _buildDetailRow('Character', widget.amiibo.character),
            _buildDetailRow('Game Series', widget.amiibo.gameSeries),
            _buildDetailRow('Type', widget.amiibo.type),
            _buildDetailRow('Head', widget.amiibo.head),
            _buildDetailRow('Tail', widget.amiibo.tail),

            const SizedBox(height: 30),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.cream,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: const Text(
                      'Release',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  Divider(
                    thickness: 1,
                    color: AppColors.primaryBlue.withOpacity(0.2),
                  ),
                  const SizedBox(height: 10),

                  _buildDetailRow('Australia', widget.amiibo.releaseAu ?? '-'),
                  _buildDetailRow('Europe', widget.amiibo.releaseEu ?? '-'),
                  _buildDetailRow('Japan', widget.amiibo.releaseJp ?? '-'),
                  _buildDetailRow(
                    'North America',
                    widget.amiibo.releaseNa ?? '-',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(fontSize: 15, color: Colors.grey[600]),
            ),
          ),
        ],
      ),
    );
  }
}
