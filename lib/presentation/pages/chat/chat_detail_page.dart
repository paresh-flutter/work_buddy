import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ChatDetailPage extends StatefulWidget {
  final String chatId;
  final String chatType; // 'direct', 'group', 'channel'

  const ChatDetailPage({
    super.key,
    required this.chatId,
    required this.chatType,
  });

  @override
  State<ChatDetailPage> createState() => _ChatDetailPageState();
}

class _ChatDetailPageState extends State<ChatDetailPage> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  
  List<Map<String, dynamic>> _messages = [];
  Map<String, dynamic>? _chatInfo;

  @override
  void initState() {
    super.initState();
    _loadChatData();
  }

  void _loadChatData() {
    // Mock chat data
    _chatInfo = _getMockChatInfo();
    _messages = _getMockMessages();
  }

  @override
  Widget build(BuildContext context) {
    if (_chatInfo == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_chatInfo!['name']),
            if (_chatInfo!['subtitle'] != null)
              Text(
                _chatInfo!['subtitle'],
                style: const TextStyle(fontSize: 12),
              ),
          ],
        ),
        actions: [
          if (widget.chatType == 'direct')
            IconButton(
              icon: const Icon(Icons.videocam),
              onPressed: _startVideoCall,
            ),
          IconButton(
            icon: const Icon(Icons.call),
            onPressed: _startVoiceCall,
          ),
          PopupMenuButton<String>(
            onSelected: _handleMenuAction,
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'info',
                child: Text('Chat Info'),
              ),
              if (widget.chatType != 'direct')
                const PopupMenuItem(
                  value: 'members',
                  child: Text('Members'),
                ),
              const PopupMenuItem(
                value: 'media',
                child: Text('Media & Files'),
              ),
              const PopupMenuItem(
                value: 'mute',
                child: Text('Mute Notifications'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Messages List
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                return _buildMessage(_messages[index]);
              },
            ),
          ),
          
          // Message Input
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              border: Border(
                top: BorderSide(color: Colors.grey[300]!),
              ),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.attach_file),
                  onPressed: _attachFile,
                ),
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                    ),
                    maxLines: null,
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessage(Map<String, dynamic> message) {
    final isMe = message['senderId'] == 'current_user';
    final isSystemMessage = message['type'] == 'system';

    if (isSystemMessage) {
      return Center(
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            message['content'],
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 12,
            ),
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isMe) ...[
            CircleAvatar(
              radius: 16,
              child: Text(message['senderName'][0]),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                if (!isMe && widget.chatType != 'direct')
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      message['senderName'],
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: isMe 
                      ? Theme.of(context).primaryColor 
                      : Colors.grey[200],
                    borderRadius: BorderRadius.circular(16).copyWith(
                      bottomLeft: isMe ? const Radius.circular(16) : const Radius.circular(4),
                      bottomRight: isMe ? const Radius.circular(4) : const Radius.circular(16),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (message['replyTo'] != null)
                        Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: (isMe ? Colors.white : Colors.grey[300])?.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            message['replyTo'],
                            style: TextStyle(
                              fontSize: 12,
                              color: isMe ? Colors.white70 : Colors.grey[600],
                            ),
                          ),
                        ),
                      Text(
                        message['content'],
                        style: TextStyle(
                          color: isMe ? Colors.white : Colors.black87,
                        ),
                      ),
                      if (message['attachment'] != null)
                        _buildAttachment(message['attachment'], isMe),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        message['timestamp'],
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey[500],
                        ),
                      ),
                      if (isMe) ...[
                        const SizedBox(width: 4),
                        Icon(
                          message['status'] == 'read' 
                            ? Icons.done_all 
                            : Icons.done,
                          size: 12,
                          color: message['status'] == 'read' 
                            ? Colors.blue 
                            : Colors.grey[500],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (isMe) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 16,
              child: Text(message['senderName'][0]),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAttachment(Map<String, dynamic> attachment, bool isMe) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: (isMe ? Colors.white : Colors.grey[300])?.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getAttachmentIcon(attachment['type']),
            color: isMe ? Colors.white70 : Colors.grey[600],
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              attachment['name'],
              style: TextStyle(
                color: isMe ? Colors.white70 : Colors.grey[600],
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getAttachmentIcon(String type) {
    switch (type) {
      case 'image':
        return Icons.image;
      case 'document':
        return Icons.description;
      case 'video':
        return Icons.videocam;
      case 'audio':
        return Icons.audiotrack;
      default:
        return Icons.attach_file;
    }
  }

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;

    final newMessage = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'content': _messageController.text.trim(),
      'senderId': 'current_user',
      'senderName': 'You',
      'timestamp': _formatTime(DateTime.now()),
      'status': 'sent',
      'type': 'text',
    };

    setState(() {
      _messages.add(newMessage);
    });

    _messageController.clear();
    _scrollToBottom();

    // Mock message delivery
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _messages.last['status'] = 'delivered';
        });
      }
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _attachFile() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Camera'),
              onTap: () {
                Navigator.pop(context);
                // Handle camera
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Photo & Video Library'),
              onTap: () {
                Navigator.pop(context);
                // Handle photo library
              },
            ),
            ListTile(
              leading: const Icon(Icons.insert_drive_file),
              title: const Text('Document'),
              onTap: () {
                Navigator.pop(context);
                // Handle document
              },
            ),
          ],
        ),
      ),
    );
  }

  void _startVideoCall() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Starting video call...')),
    );
  }

  void _startVoiceCall() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Starting voice call...')),
    );
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'info':
        _showChatInfo();
        break;
      case 'members':
        _showMembers();
        break;
      case 'media':
        _showMediaFiles();
        break;
      case 'mute':
        _toggleMute();
        break;
    }
  }

  void _showChatInfo() {
    // Navigate to chat info page
    context.push('/chat/${widget.chatId}/info');
  }

  void _showMembers() {
    // Show members list
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Members',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            // Mock members list
            ...['John Doe', 'Jane Smith', 'Mike Johnson'].map(
              (name) => ListTile(
                leading: CircleAvatar(child: Text(name[0])),
                title: Text(name),
                subtitle: const Text('Online'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showMediaFiles() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Media & Files view coming soon')),
    );
  }

  void _toggleMute() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Notifications muted')),
    );
  }

  Map<String, dynamic> _getMockChatInfo() {
    switch (widget.chatType) {
      case 'direct':
        return {
          'name': 'John Doe',
          'subtitle': 'Online',
          'type': 'direct',
        };
      case 'group':
        return {
          'name': 'Project Team',
          'subtitle': '5 members',
          'type': 'group',
        };
      case 'channel':
        return {
          'name': 'General Announcements',
          'subtitle': '25 members',
          'type': 'channel',
        };
      default:
        return {
          'name': 'Unknown Chat',
          'subtitle': null,
          'type': 'unknown',
        };
    }
  }

  List<Map<String, dynamic>> _getMockMessages() {
    return [
      {
        'id': '1',
        'content': 'Welcome to the team chat!',
        'senderId': 'system',
        'senderName': 'System',
        'timestamp': '10:00 AM',
        'type': 'system',
      },
      {
        'id': '2',
        'content': 'Hey everyone! How\'s the project going?',
        'senderId': 'user1',
        'senderName': 'John Doe',
        'timestamp': '10:15 AM',
        'status': 'read',
        'type': 'text',
      },
      {
        'id': '3',
        'content': 'Great! We\'re making good progress on the UI redesign.',
        'senderId': 'current_user',
        'senderName': 'You',
        'timestamp': '10:16 AM',
        'status': 'read',
        'type': 'text',
      },
      {
        'id': '4',
        'content': 'I\'ve uploaded the latest mockups to the shared folder.',
        'senderId': 'user2',
        'senderName': 'Jane Smith',
        'timestamp': '10:20 AM',
        'status': 'delivered',
        'type': 'text',
        'attachment': {
          'type': 'document',
          'name': 'UI_Mockups_v2.pdf',
        },
      },
    ];
  }

  String _formatTime(DateTime time) {
    final hour = time.hour > 12 ? time.hour - 12 : time.hour;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
