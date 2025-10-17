import 'package:flutter/material.dart';

const double kMediumWidth = 450;
const double kLargeWidth = 800;

enum ReplyDisplayType {
  compact,
  medium,
  expanded,
}

ReplyDisplayType getReplyDisplayType(double width) {
  if (width < kMediumWidth) return ReplyDisplayType.compact;
  if (width < kLargeWidth) return ReplyDisplayType.medium;
  return ReplyDisplayType.expanded;
}

// Ejemplo de mensajes simulados
final List<Map<String, String>> messages = [
  {
    'subject': 'Bienvenido a Flutter',
    'sender': 'Equipo Flutter',
    'body': '¡Gracias por probar Flutter Adaptive App!',
  },
  {
    'subject': 'Tu cita',
    'sender': 'Recepción',
    'body': 'Recuerda tu cita a las 10:00am mañana.',
  },
  {
    'subject': 'Descuento exclusivo',
    'sender': 'Tienda',
    'body': 'Aprovecha el 30% de descuento con este código: FLUTTER30',
  },
];

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedMessage = 0;

  void _onMessageTap(int index, ReplyDisplayType displayType) {
    if (displayType == ReplyDisplayType.compact) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => MessageDetailScreen(message: messages[index]),
        ),
      );
    } else {
      setState(() {
        selectedMessage = index;
      });
    }
  }

  Widget buildMessageList(ReplyDisplayType displayType) {
    return ListView.builder(
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final msg = messages[index];
        return ListTile(
          title: Text(msg['subject'] ?? ''),
          subtitle: Text(msg['sender'] ?? ''),
          selected: selectedMessage == index,
          onTap: () => _onMessageTap(index, displayType),
        );
      },
    );
  }

  Widget buildDetailPanel(int index) {
    final msg = messages[index];
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset(
            'assets/images/reply_logo.png',
            width: 64,
            height: 64,
          ),
          const SizedBox(height: 24),
          Text(msg['subject'] ?? '', style: Theme.of(context).textTheme.headlineMedium),
          Text('De: ${msg['sender']}', style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 24),
          Text(msg['body'] ?? '', style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final displayType = getReplyDisplayType(constraints.maxWidth);

        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                Image.asset(
                  'assets/images/reply_logo.png',
                  width: 32,
                  height: 32,
                ),
                const SizedBox(width: 8),
                const Text('Reply Adaptive'),
              ],
            ),
          ),
          body: _buildAdaptiveBody(displayType, constraints),
        );
      },
    );
  }

  Widget _buildAdaptiveBody(ReplyDisplayType displayType, BoxConstraints constraints) {
    if (displayType == ReplyDisplayType.expanded) {
      // Escritorio: lista y detalle juntos
      return Row(
        children: [
          SizedBox(
            width: 320,
            child: buildMessageList(displayType),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: buildDetailPanel(selectedMessage),
          ),
        ],
      );
    } else if (displayType == ReplyDisplayType.medium) {
      // Tablet: lista y detalle juntos pero más comprimido
      return Row(
        children: [
          SizedBox(
            width: 240,
            child: buildMessageList(displayType),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: buildDetailPanel(selectedMessage),
          ),
        ],
      );
    } else {
      // Compacto: solo lista, navega a detalle en otra pantalla
      return buildMessageList(displayType);
    }
  }
}

class MessageDetailScreen extends StatelessWidget {
  final Map<String, String> message;
  const MessageDetailScreen({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(message['subject'] ?? 'Detalle'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.asset(
              'assets/images/reply_logo.png',
              width: 64,
              height: 64,
            ),
            const SizedBox(height: 24),
            Text(message['subject'] ?? '', style: Theme.of(context).textTheme.headlineMedium),
            Text('De: ${message['sender']}', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 24),
            Text(message['body'] ?? '', style: Theme.of(context).textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}