import 'dart:developer' as developer;
import 'dart:io'; // required for File

import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:wallpaper_manager_plus/wallpaper_manager_plus.dart';

class FullScreen extends StatefulWidget {
  final String imageurl;

  const FullScreen({
    super.key,
    required this.imageurl,
  });

  @override
  State<FullScreen> createState() => _FullScreenState();
}

class _FullScreenState extends State<FullScreen> {
  bool _isLoading = false;
  String? _message;

  Future<void> _setWallpaper(int location) async {
    setState(() {
      _isLoading = true;
      _message = null;
    });

    try {
      developer.log('Downloading image from: ${widget.imageurl}');

      final File file = await DefaultCacheManager().getSingleFile(widget.imageurl);

      developer.log('Downloaded to: ${file.path}');
      developer.log('Setting wallpaper for location: $location');

      // FIXED: pass the File object (not file.path)
      final String? result = await WallpaperManagerPlus().setWallpaper(
        file,           // ← File object here
        location,
      );

      developer.log('Result from plugin: $result');

      if (!mounted) return;

      if (result == null) {
        setState(() {
          _message = 'Wallpaper set successfully! 🎉';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Wallpaper set successfully! 🎉'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 4),
          ),
        );
      } else {
        setState(() {
          _message = 'Failed: $result';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed: $result'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e, stack) {
      developer.log('Exception: $e');
      developer.log('Stack: $stack');

      if (!mounted) return;

      setState(() {
        _message = 'Error: $e';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to set wallpaper: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        alignment: Alignment.center,
        children: [
          Image.network(
            widget.imageurl,
            fit: BoxFit.contain,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return const CircularProgressIndicator(color: Colors.white);
            },
            errorBuilder: (context, error, stackTrace) => const Icon(
              Icons.broken_image,
              color: Colors.red,
              size: 100,
            ),
          ),
          if (_isLoading) const CircularProgressIndicator(color: Colors.white70),
          if (_message != null)
            Positioned(
              bottom: 120,
              left: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _message!,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: BottomAppBar(
        color: Colors.black87,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Flexible(
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : () => _setWallpaper(WallpaperManagerPlus.homeScreen),
                  icon: const Icon(Icons.home, size: 18),
                  label: const Text('Home', overflow: TextOverflow.ellipsis),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueGrey,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : () => _setWallpaper(WallpaperManagerPlus.lockScreen),
                  icon: const Icon(Icons.lock, size: 18),
                  label: const Text('Lock', overflow: TextOverflow.ellipsis),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueGrey,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : () => _setWallpaper(WallpaperManagerPlus.bothScreens),
                  icon: const Icon(Icons.phone_android, size: 18),
                  label: const Text('Both', overflow: TextOverflow.ellipsis),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}