import 'package:flutter/material.dart';
import 'package:youtube_clone/heper.dart';
import 'package:youtube_clone/models/video_model.dart';
import 'package:youtube_clone/screens/video_page.dart';
import 'package:youtube_clone/services/youtube_api_service.dart';
import 'package:youtube_clone/widgets/botttom_navigation_bar.dart';
import 'package:youtube_clone/widgets/categorywise_widget.dart';
import 'package:youtube_clone/widgets/video_list_widget.dart';
import 'package:youtube_clone/widgets/yt_appbar.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<StatefulWidget> createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  int selectedCategoryIndex = 1;
  final YoutubeApiService _apiService = YoutubeApiService();
  bool _isLoading = true;
  bool _isLoadingMore = false;
  List<VideoModel> _videos = [];
  final List<String> _categories = [
    "Explore",
    "ALl",
    "New to you",
    "AI",
    "Flutter",
    "JS",
  ];
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadVideos();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      _loadMoreVideos();
    }
  }

  Future<void> _loadVideos() async {
    await Helper.handleRequest(() async {
      if (mounted) {
        setState(() {
          _isLoading = true;
        });
      }
      final videos = await _apiService.fetchVideos();
      if (mounted) {
        setState(() {
          _isLoading = false;
          _videos = videos;
        });
      }
      debugPrint(videos.length.toString());
    });
  }

  Future<void> _loadMoreVideos() async {
    if (_isLoadingMore) return;

    final nextPageToken = _apiService.nextPageToken;

    await Helper.handleRequest(() async {
      if (mounted) {
        setState(() {
          _isLoadingMore = true;
        });
      }

      final moreVideos = await _apiService.fetchVideos(
        pageToken: nextPageToken,
      );

      if (mounted) {
        setState(() {
          _videos.addAll(moreVideos);
          _isLoadingMore = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const YoutubeAppbar(),
      body: Column(
        children: [
          CategoryWise(
            categories: _categories,
            selectedCategoryIndex: selectedCategoryIndex,
            onCategorySelected: (index) {
              setState(() {
                selectedCategoryIndex = index;
              });
            },
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadVideos,
              child: CustomScrollView(
                controller: _scrollController,
                slivers: [
                  SliverList(
                    delegate: SliverChildListDelegate([
                      VideoListWidget(
                        videos: _videos,
                        isLoading: _isLoading,
                        onVideoSelected: (video) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => VideoPage(video: video),
                            ),
                          );
                        },
                      ),
                    ]),
                  ),
                  if (_isLoadingMore)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const BottomNavigationBarWidget(),
    );
  }
}
