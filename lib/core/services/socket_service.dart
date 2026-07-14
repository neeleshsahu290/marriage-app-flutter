import 'dart:developer';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:swan_match/core/constants/api_constants.dart';

class SocketService {
  static final SocketService _instance = SocketService._internal();

  factory SocketService() => _instance;

  SocketService._internal();

  static Future<void> initialize() async {
    _instance.connect();
  }

  IO.Socket? socket;

  bool get isConnected => socket?.connected ?? false;

  void connect() {
    socket = IO.io(
      ApiConstants.socketBase,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .enableReconnection()
          .setReconnectionAttempts(5)
          .setReconnectionDelay(2000)
          .disableAutoConnect()
          .build(),
    );

    socket!.connect();

    socket!.onConnect((_) {
      log("✅ Socket connected");
    });

    socket!.onDisconnect((_) {
      log("⚠️ Socket disconnected");
    });

    socket!.onConnectError((e) {
      log("❌ Socket connect error: $e");
    });

    socket!.onError((e) {
      log("❌ Socket error: $e");
    });
  }

  void joinConversation(String conversationId) {
    socket?.emit("join", conversationId);
  }

  void sendMessage({
    required String conversationId,
    required String senderId,
    required String message,
  }) {
    socket?.emit("send_message", {
      "conversationId": conversationId,
      "senderId": senderId,
      "message": message,
    });
  }

  void listenMessages(Function(dynamic data) callback) {
    socket?.on("receive_message", callback);
  }

  void removeMessageListener() {
    socket?.off("receive_message");
  }

  void disconnect() {
    socket?.disconnect();
    socket?.dispose();
  }
}
