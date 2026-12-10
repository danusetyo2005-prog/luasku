import 'package:flutter/material.dart';
import 'package:luasku_app/screens/asisten_screen.dart';
import 'package:luasku_app/utils/progress_store.dart';

/// Tombol akses Chat AI. Pasang hanya pada MateriScreen dan LatihanScreen.
class ChatAiButton extends StatelessWidget {
  const ChatAiButton({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      heroTag: 'luasku_chat_ai',
      tooltip: 'Tanya Kak Segi',
      shape: const CircleBorder(),
      child: const Icon(Icons.interests_outlined),
      onPressed: () {
        if (!ProgressStore.i.masuk) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Login terlebih dahulu untuk menggunakan Chat AI.'),
            ),
          );
          return;
        }

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                const AsistenScreen(dariHalamanDiizinkan: true),
          ),
        );
      },
    );
  }
}
