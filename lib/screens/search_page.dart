import 'package:flutter/material.dart';

import 'package:youtube_clone/heper.dart';
import 'package:youtube_clone/models/video_model.dart';
import 'package:youtube_clone/screens/video_page.dart';
import 'package:youtube_clone/services/youtube_api_service.dart';
import 'package:youtube_clone/widgets/video_list_widget.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<StatefulWidget> createState() => SearchPageState();
}

class SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  final YoutubeApiService _apiService = YoutubeApiService();
  bool _isLoading = false;
  List<VideoModel> _searchResults = [];

  Future<void> _performSearch(String query) async {
    await Helper.handleRequest(() async {
      setState(() {
        _isLoading = true;
      });

      final videos = await _apiService.fetchVideos(query: query);

      debugPrint(videos.toString());

      setState(() {
        _searchResults = videos;
        _isLoading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: TextField(
          controller: _searchController,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Search Youtube',
            hintStyle: TextStyle(color: Colors.grey),
            border: InputBorder.none,
          ),
          onSubmitted: (value) {
            if (value.isNotEmpty) {
              _performSearch(value);
            }
          },
        ),
        actions: [
          IconButton(
            onPressed: () {
              if (_searchController.text.isNotEmpty) {
                _performSearch(_searchController.text.toString());
              }
            },
            icon: const Icon(Icons.search, color: Colors.white),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  )
                : SingleChildScrollView(
                    child: VideoListWidget(
                      videos: _searchResults,
                      isLoading: false,
                      onVideoSelected: (video) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => VideoPage(video: video),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
