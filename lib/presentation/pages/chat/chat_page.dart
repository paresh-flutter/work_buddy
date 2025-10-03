import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Direct'),
            Tab(text: 'Groups'),
            Tab(text: 'Channels'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Search coming soon!')),
              );
            },
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildDirectMessages(),
          _buildGroupChats(),
          _buildChannels(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showNewChatDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildDirectMessages() {
    final directMessages = _getDirectMessages();
    
    return ListView.builder(
      itemCount: directMessages.length,
      itemBuilder: (context, index) {
        final chat = directMessages[index];
        return _buildChatTile(chat);
      },
    );
  }

  Widget _buildGroupChats() {
    final groupChats = _getGroupChats();
    
    return ListView.builder(
      itemCount: groupChats.length,
      itemBuilder: (context, index) {
        final chat = groupChats[index];
        return _buildChatTile(chat);
      },
    );
  }

  Widget _buildChannels() {
    final channels = _getChannels();
    
    return ListView.builder(
      itemCount: channels.length,
      itemBuilder: (context, index) {
        final chat = channels[index];
        return _buildChatTile(chat);
      },
    );
  }

  Widget _buildChatTile(Map<String, dynamic> chat) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: chat['isGroup'] ? Colors.blue : Colors.green,
        child: chat['isGroup'] 
          ? const Icon(Icons.group, color: Colors.white)
          : Text(chat['name'][0], style: const TextStyle(color: Colors.white)),
      ),
      title: Text(
        chat['name'],
        style: TextStyle(
          fontWeight: chat['unreadCount'] > 0 ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      subtitle: Text(
        chat['lastMessage'],
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: chat['unreadCount'] > 0 ? Colors.black87 : Colors.grey[600],
          fontWeight: chat['unreadCount'] > 0 ? FontWeight.w500 : FontWeight.normal,
        ),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            chat['time'],
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 12,
            ),
          ),
          if (chat['unreadCount'] > 0) ...[
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                chat['unreadCount'].toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
      onTap: () => context.push('/chat/${chat['id']}'),
    );
  }

  void _showNewChatDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Chat'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Direct Message'),
              onTap: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Direct message coming soon!')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.group),
              title: const Text('Group Chat'),
              onTap: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Group chat coming soon!')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.campaign),
              title: const Text('Channel'),
              onTap: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Channel creation coming soon!')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _getDirectMessages() {
    return [
      {
        'id': '1',
        'name': 'John Doe',
        'lastMessage': 'Hey, can you review the latest design?',
        'time': '2:30 PM',
        'unreadCount': 2,
        'isGroup': false,
      },
      {
        'id': '2',
        'name': 'Jane Smith',
        'lastMessage': 'Thanks for the update!',
        'time': '1:15 PM',
        'unreadCount': 0,
        'isGroup': false,
      },
      {
        'id': '3',
        'name': 'Mike Johnson',
        'lastMessage': 'Meeting at 3 PM today',
        'time': '11:45 AM',
        'unreadCount': 1,
        'isGroup': false,
      },
    ];
  }

  List<Map<String, dynamic>> _getGroupChats() {
    return [
      {
        'id': '4',
        'name': 'Development Team',
        'lastMessage': 'Sarah: The new feature is ready for testing',
        'time': '3:45 PM',
        'unreadCount': 5,
        'isGroup': true,
      },
      {
        'id': '5',
        'name': 'Project Alpha',
        'lastMessage': 'Tom: Updated the timeline',
        'time': '12:30 PM',
        'unreadCount': 0,
        'isGroup': true,
      },
    ];
  }

  List<Map<String, dynamic>> _getChannels() {
    return [
      {
        'id': '6',
        'name': 'General Announcements',
        'lastMessage': 'HR: New policy updates available',
        'time': '9:00 AM',
        'unreadCount': 3,
        'isGroup': true,
      },
      {
        'id': '7',
        'name': 'Tech Updates',
        'lastMessage': 'Admin: Server maintenance scheduled',
        'time': 'Yesterday',
        'unreadCount': 0,
        'isGroup': true,
      },
    ];
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}
