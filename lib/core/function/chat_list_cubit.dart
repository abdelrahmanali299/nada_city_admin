import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../features/models/chat_model.dart';
import '../services/chat_repository.dart';

// ─── States ──────────────────────────────────────────────────────────────────

abstract class ChatListState extends Equatable {
  const ChatListState();
  @override
  List<Object?> get props => [];
}

class ChatListLoading extends ChatListState {}

class ChatListLoaded extends ChatListState {
  final List<ChatModel> chats;
  final String searchQuery;

  const ChatListLoaded({required this.chats, this.searchQuery = ''});

  List<ChatModel> get filtered {
    if (searchQuery.isEmpty) return chats;
    return chats
        .where(
          (c) =>
              c.userName.toLowerCase().contains(searchQuery.toLowerCase()) ||
              c.lastMessage.toLowerCase().contains(searchQuery.toLowerCase()),
        )
        .toList();
  }

  @override
  List<Object?> get props => [chats, searchQuery];
}

class ChatListError extends ChatListState {
  final String message;
  const ChatListError(this.message);
  @override
  List<Object?> get props => [message];
}

// ─── Cubit ───────────────────────────────────────────────────────────────────

class ChatListCubit extends Cubit<ChatListState> {
  final ChatRepository _repo;
  StreamSubscription<List<ChatModel>>? _sub;

  ChatListCubit(this._repo) : super(ChatListLoading()) {
    _listenToChats();
  }

  void _listenToChats() {
    _sub = _repo.chatsStream().listen((chats) {
      final current = state;
      final query = current is ChatListLoaded ? current.searchQuery : '';
      emit(ChatListLoaded(chats: chats, searchQuery: query));
    }, onError: (e) => emit(ChatListError(e.toString())));
  }

  void search(String query) {
    final current = state;
    if (current is ChatListLoaded) {
      emit(ChatListLoaded(chats: current.chats, searchQuery: query));
    }
  }

  Future<void> updateStatus(String chatId, ChatStatus status) async {
    await _repo.updateChatStatus(chatId, status);
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
