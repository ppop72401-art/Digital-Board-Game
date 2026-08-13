import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

void main() => runApp(const MysteryMansionApp());

class MysteryMansionApp extends StatelessWidget {
  const MysteryMansionApp({super.key});
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(debugShowCheckedModeBanner: false, home: ServerScreen());
  }
}

class ServerScreen extends StatefulWidget {
  const ServerScreen({super.key});
  @override
  State<ServerScreen> createState() => _ServerScreenState();
}

class _ServerScreenState extends State<ServerScreen> {
  String status = "جاري تهيئة القصر...";
  List<WebSocket> clients = [];

  @override
  void initState() {
    super.initState();
    _startServer();
  }

  Future<void> _startServer() async {
    List<String> ips = [];
    for (var interface in await NetworkInterface.list()) {
      for (var addr in interface.addresses) {
        if (addr.type == InternetAddressType.IPv4) ips.add(addr.address);
      }
    }
    
    setState(() {
      status = "السيرفر يعمل!\nرابط انضمام المحققين:\nhttp://${ips.isNotEmpty ? ips.first : 'localhost'}:8080\n\nرابط لعبك أنت:\nhttp://127.0.0.1:8080";
    });

    String htmlContent = await rootBundle.loadString('assets/index.html');
    HttpServer server = await HttpServer.bind(InternetAddress.anyIPv4, 8080);
    
    server.listen((HttpRequest request) {
      if (request.uri.path == '/ws') {
        WebSocketTransformer.upgrade(request).then((WebSocket ws) {
          clients.add(ws);
          ws.listen((data) {
            for (var client in clients) {
              if (client.readyState == WebSocket.open) client.add(data);
            }
          }, onDone: () => clients.remove(ws));
        });
      } else {
        request.response
          ..headers.contentType = ContentType.html
          ..write(htmlContent)
          ..close();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.search, size: 80, color: Color(0xFFD4AF37)),
              const SizedBox(height: 20),
              SelectableText(status, textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold, height: 1.5)),
            ],
          ),
        ),
      ),
    );
  }
}
