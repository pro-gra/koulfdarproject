import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class OrderChatScreen extends StatefulWidget {
  const OrderChatScreen({super.key, required this.orderId});
  final String orderId;
  @override
  State<OrderChatScreen> createState() => _OrderChatScreenState();
}

class _OrderChatScreenState extends State<OrderChatScreen> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  bool _sending = false;
  DocumentReference<Map<String, dynamic>> get _chat =>
      FirebaseFirestore.instance.collection('chats').doc(widget.orderId);

  @override
  void dispose() { _controller.dispose(); _scroll.dispose(); super.dispose(); }

  Future<void> _send() async {
    final user = FirebaseAuth.instance.currentUser;
    final message = _controller.text.trim();
    if (user == null || message.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      final db = FirebaseFirestore.instance;
      final chat = await _chat.get();
      if (!chat.exists || chat.data()?['isOpen'] != true) {
        throw StateError('This conversation is no longer open.');
      }
      final batch = db.batch();
      batch.set(_chat.collection('messages').doc(), {
        'senderId': user.uid, 'text': message, 'createdAt': FieldValue.serverTimestamp(),
      });
      batch.update(_chat, {
        'lastMessage': message,
        'lastMessageAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      await batch.commit();
      _controller.clear();
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString().replaceFirst('Bad state: ', ''))),
      );
    } finally { if (mounted) setState(() => _sending = false); }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return Scaffold(
      appBar: AppBar(title: const Text('Order conversation', style: TextStyle(fontWeight: FontWeight.w800))),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: _chat.snapshots(),
        builder: (context, chatSnapshot) {
          if (chatSnapshot.hasError) return Center(child: Text('Could not open this conversation: \${chatSnapshot.error}'));
          if (!chatSnapshot.hasData) return const Center(child: CircularProgressIndicator());
          final chat = chatSnapshot.data!.data();
          if (chat == null) return const Center(child: Text('Chat opens after the chef accepts this order.'));
          final isOpen = chat['isOpen'] == true;
          final otherName = chat['buyerId'] == uid ? 'Chef' : 'Customer';
          return Column(children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: Text(isOpen ? 'Chat with your \${otherName} about this order.' : 'This order conversation is closed.'),
            ),
            Expanded(child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _chat.collection('messages').orderBy('createdAt').snapshots(),
              builder: (context, messagesSnapshot) {
                if (messagesSnapshot.hasError) return Center(child: Text(messagesSnapshot.error.toString()));
                if (!messagesSnapshot.hasData) return const Center(child: CircularProgressIndicator());
                final messages = messagesSnapshot.data!.docs;
                if (messages.isEmpty) return const Center(child: Padding(
                  padding: EdgeInsets.all(28),
                  child: Text('Say salam and discuss the order, ingredients, delivery or special requests.', textAlign: TextAlign.center),
                ));
                return ListView.builder(
                  controller: _scroll, padding: const EdgeInsets.all(16), itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final data = messages[index].data();
                    final mine = data['senderId'] == uid;
                    final stamp = data['createdAt'];
                    final time = stamp is Timestamp ? TimeOfDay.fromDateTime(stamp.toDate()).format(context) : '';
                    return Align(
                      alignment: mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
                      child: Container(
                        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .78),
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: mine ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(17),
                        ),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                          Text(data['text'] as String? ?? '', style: TextStyle(
                            color: mine ? Theme.of(context).colorScheme.onPrimary : null)),
                          if (time.isNotEmpty) Text(time, style: TextStyle(fontSize: 10,
                            color: mine ? Theme.of(context).colorScheme.onPrimary.withValues(alpha: .7) : Theme.of(context).hintColor)),
                        ]),
                      ),
                    );
                  },
                );
              },
            )),
            if (isOpen) SafeArea(top: false, child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(children: [
                Expanded(child: TextField(
                  controller: _controller, minLines: 1, maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(hintText: 'Write a message…', border: OutlineInputBorder()),
                  onSubmitted: (_) => _send(),
                )),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _sending ? null : _send,
                  icon: _sending ? const SizedBox(width: 18, height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.send_rounded),
                ),
              ]),
            )),
          ]);
        },
      ),
    );
  }
}