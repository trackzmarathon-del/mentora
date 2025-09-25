import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const MindoraChatApp());
}

class MindoraChatApp extends StatelessWidget {
  const MindoraChatApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ));
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Inter',
        scaffoldBackgroundColor: const Color(0xFFf6f8f7),
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF36e27b),
          background: Color(0xFFf6f8f7),
          onBackground: Colors.black,
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Colors.black),
          bodyMedium: TextStyle(color: Colors.black54),
        ),
      ),
      darkTheme: ThemeData(
        fontFamily: 'Inter',
        scaffoldBackgroundColor: const Color(0xFF112117),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF36e27b),
          background: Color(0xFF112117),
          onBackground: Colors.white,
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Colors.white),
          bodyMedium: TextStyle(color: Colors.white70),
        ),
      ),
      home: const MindoraChatPage(),
    );
  }
}

class MindoraChatPage extends StatelessWidget {
  const MindoraChatPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Main content with chat list
          Positioned.fill(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Header
                  _buildHeader(context),
                  // Search bar
                  _buildSearchBar(context),
                  // Chat list
                  _buildChatList(context),
                  const SizedBox(height: 100), // To make space for the find peer button and nav bar
                ],
              ),
            ),
          ),
          // Find Peer button
          _buildFindPeerButton(context),
         
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.background.withOpacity(0.8),
      padding: const EdgeInsets.only(top: 48, left: 16, right: 16, bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SizedBox(width: 24),
          Text(
            'Chats',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
          ),
          IconButton(
            icon: Icon(Icons.edit_square, color: Theme.of(context).textTheme.bodyLarge?.color),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Search',
          prefixIcon: Icon(Icons.search, color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.5)),
          filled: true,
          fillColor: Theme.of(context).colorScheme.onBackground.withOpacity(0.05),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 2),
          ),
        ),
        style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
      ),
    );
  }

  Widget _buildChatList(BuildContext context) {
    final List<Map<String, String>> chats = [
      {'name': 'Sarah Miller', 'message': 'I\'m here to listen. What\'s on your mind?', 'time': '2:45 PM', 'image': 'https://lh3.googleusercontent.com/aida-public/AB6AXuCuRtc3ULXYP1oRWbgCvdd_CccjmZ-5z-RqddbbWyV340K85prb72FRajA5kDycBqhloWzY7mV9WBpdPp3noOzP3VAAeW2OVcxg2-dUfBDd_O9f9a-9rZp3NrsgHbkyhz-TxpWS83FjlspcvA88F603yEn7ouw1AvC2WEzFs_3cU3rw_0c1XFL-dIFuQcZoGyi29m7HpO7g3fWYOgzjIgdJm4b4NwyYHESvB613ax7MExwrzInRUqVY3BEaqmfzkf4ubVRMdA3OJH0', 'isOnline': 'true'},
      {'name': 'Ethan Clark', 'message': 'It\'s been a tough week, but I\'m hanging in there.', 'time': 'Yesterday', 'image': 'https://lh3.googleusercontent.com/aida-public/AB6AXuC3Q4kapKJePUyVx3eS3SfTkAnirAzr00pLHMVJyg4oghNNKwQ82a-QdLBNV_v1ZkXeA-ZNSRhEaBSvuQ137weBHUVi-ntbcQmwmBBIWPI1aFplcCIERwMXSRWsZaDuaJ0sT2Msp_1m80oSgelV9kzVvcJp37kwmBUOxFHcybkASYnGawtdEEeKfLphePbuJfiKCFLrqVPIUmYlr5DhS67ObFB3oSsJnkHb54oq7Bwmpfm068R6gVBfk9swPbnxR0V4M0QZbKLgijY', 'isOnline': 'false'},
      {'name': 'Olivia Bennett', 'message': 'Just wanted to check in and see how you\'re doing.', 'time': 'Mon', 'image': 'https://lh3.googleusercontent.com/aida-public/AB6AXuCozVlr5sdCFBFhUpKbLkquiOx2nXcl8QacSpU350ZtG1cjrmBtFJ98ZEoHtkUd8cKhz8ozDshCzW3LiyTTo_jf1-bEuYhqYtlLvd1CHSgTp08kUc87PycR3OxNgRbiXQsMF-OSCm_wFDiNHbLrKeI9fw6ir0LQIMB07BMxi1qjROGJzqt75ktK_n_m5eXBWN4ni7GAySNjqZ7Md8e9CppaCjsKSR-iUrPqrnkI2rGHSTXfANB1vOn2wbBd9ApIlZfHyJyOkk6-YIE', 'isOnline': 'false'},
      {'name': 'Liam Carter', 'message': 'Remember, you\'re not alone in this. We\'re here for you.', 'time': 'Apr 12', 'image': 'https://lh3.googleusercontent.com/aida-public/AB6AXuAGERlYJgNXI9tzH-wjVfTn757XySmz_xV7FwCXqtksjvMJ4-6gIbrnQIjewYh2ZW2hQwtlsZSU6LHiiaJDpTFq4feLW3v_9jVZxXbiskqLwtosTW_bfd9ctd8LvWrc2VdfDZ0tH4NAWaW1vumxssG3n7Nnf1shLvXlcV3ihCBmfvE_WuWWuCptDK_l6t4FEs_5-tj6bCHV9EOi0-4kmhfZ0_DdCKZs-gUXWX_x4X2HpTokCvdAqihtdrl36KMl1GprYr7klhbEzfM', 'isOnline': 'false'},
    ];

    return Column(
      children: chats.map((chat) => _buildChatTile(context, chat)).toList(),
    );
  }

  Widget _buildChatTile(BuildContext context, Map<String, String> chat) {
    final bool isOnline = chat['isOnline'] == 'true';
    return InkWell(
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundImage: NetworkImage(chat['image']!),
                ),
                if (isOnline)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Theme.of(context).colorScheme.background,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          chat['name']!,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        chat['time']!,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    chat['message']!,
                    style: Theme.of(context).textTheme.bodyMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFindPeerButton(BuildContext context) {
    return Positioned(
      bottom: 100,
      right: 16,
      child: ElevatedButton.icon(
        onPressed: () {},
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Colors.white,
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          elevation: 8,
        ),
        icon: Stack(
          clipBehavior: Clip.none,
          children: [
            const Icon(Icons.person_search),
            Positioned(
              top: -4,
              right: -4,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Theme.of(context).colorScheme.primary,
                    width: 2,
                  ),
                ),
              ),
            ),
          ],
        ),
        label: const Row(
          children: [
            Text(
              'Find Peer',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            SizedBox(width: 4),
            Text(
              '(23)',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildNavItem(BuildContext context, IconData icon, String label, bool isSelected) {
    return InkWell(
      onTap: () {},
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isSelected ? Theme.of(context).colorScheme.primary : Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.6),
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isSelected ? Theme.of(context).colorScheme.primary : Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }
}