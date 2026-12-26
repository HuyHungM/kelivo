import 'dart:async';

sealed class ChatNavigationAction {
  const ChatNavigationAction();
}

final class PrefillChatImage extends ChatNavigationAction {
  const PrefillChatImage(this.path);
  final String path;
}

final class OpenCreationArtwork extends ChatNavigationAction {
  const OpenCreationArtwork(this.itemId);
  final String itemId;
}

final class OpenConversationMessage extends ChatNavigationAction {
  const OpenConversationMessage(
    this.conversationId,
    this.messageId, {
    this.selectVersion = false,
  });
  final bool selectVersion;
  final String conversationId, messageId;
}

class ChatActionBus {
  ChatActionBus._();
  static final ChatActionBus instance = ChatActionBus._();

  final _navigationController =
      StreamController<ChatNavigationAction>.broadcast();
  Stream<ChatNavigationAction> get navigationStream =>
      _navigationController.stream;

  void fireNavigation(ChatNavigationAction action) {
    _navigationController.add(action);
  }
}
