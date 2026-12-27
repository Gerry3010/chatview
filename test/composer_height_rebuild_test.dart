import 'package:chatview/chatview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// p32: a rebuild of the chat view must not move the message list. The
/// measured composer height used to start over at 0 with every rebuild, so the
/// list lost its bottom inset for exactly one frame.
void main() {
  testWidgets('a rebuild keeps the list inset in every frame', (tester) async {
    final controller = ChatController(
      initialMessageList: [
        for (var i = 0; i < 40; i++)
          Message(
            id: '$i',
            message: 'message $i',
            createdAt: DateTime(2026, 1, 1, 0, i),
            sentBy: 'other',
          ),
      ],
      scrollController: ScrollController(),
      currentUser: const ChatUser(id: 'me', name: 'Me'),
      otherUsers: const [ChatUser(id: 'other', name: 'Other')],
    );
    late StateSetter rebuild;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              rebuild = setState;
              return ChatView(
                chatController: controller,
                chatViewState: ChatViewState.hasMessages,
                onSendTap: (_, __, ___) {},
                sendMessageBuilder: (_) => const SizedBox(height: 64),
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    EdgeInsetsGeometry? inset() =>
        tester.widget<ListView>(find.byType(ListView).first).padding;
    expect(inset(), const EdgeInsets.only(bottom: 64));

    for (var frame = 0; frame < 3; frame++) {
      rebuild(() {});
      await tester.pump();
      expect(inset(), const EdgeInsets.only(bottom: 64), reason: '$frame');
    }

    // Leaving the chat disposes the notifiers without a late listener call.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  });
}
