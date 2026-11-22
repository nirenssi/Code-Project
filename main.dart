import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

// Root application
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Niren Navigation App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const HomeScreen(),
    );
  }
}

// SCREEN 1: Home Screen
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String welcomeText = 'Welcome to My Flutter App';

  // Tap gesture
  void handleTap() {
    setState(() {
      welcomeText = 'You tapped the welcome message!';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hello World!'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: handleTap,
              child: Container(
                padding: const EdgeInsets.all(20),
                margin: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  border: Border.all(),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  welcomeText,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Text('Tap the message above'),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MessageScreen(),
                  ),
                );
              },
              child: const Text('Open Message Screen'),
            ),
          ],
        ),
      ),
    );
  }
}

// SCREEN 2: Message Screen
class MessageScreen extends StatefulWidget {
  const MessageScreen({super.key});

  @override
  State<MessageScreen> createState() => _MessageScreenState();
}

class _MessageScreenState extends State<MessageScreen> {
  final TextEditingController controller = TextEditingController();

  String message = '';
  Color messageAreaColor = Colors.white;

  // Validate input and pass the message to Screen 3
  Future<void> openPreview() async {
    final enteredMessage = controller.text.trim();

    if (enteredMessage.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a message before continuing.'),
        ),
      );
      return;
    }

    final returnedMessage = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => PreviewScreen(
          initialMessage: enteredMessage,
        ),
      ),
    );

    // Receive the updated message from Screen 3
    if (!mounted) return;

    if (returnedMessage != null) {
      setState(() {
        message = returnedMessage;
      });

      controller.text = returnedMessage;
    }
  }

  // Long-press gesture
  void handleLongPress() {
    setState(() {
      messageAreaColor = messageAreaColor == Colors.white
          ? Colors.lightBlue.shade50
          : Colors.white;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Long press detected!'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  // Swipe left to return to Home Screen
  void handleSwipeLeft() {
    Navigator.pop(context);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Message Screen'),
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onHorizontalDragEnd: (details) {
          if (details.primaryVelocity != null &&
              details.primaryVelocity! < -300) {
            handleSwipeLeft();
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.message),
                        labelText: 'Type a message:',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: openPreview,
                  icon: const Icon(Icons.preview),
                  label: const Text('Preview Message'),
                ),
              ),
              const SizedBox(height: 25),

              // Long-press interaction area
              GestureDetector(
                onLongPress: handleLongPress,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(30),
                  decoration: BoxDecoration(
                    color: messageAreaColor,
                    border: Border.all(),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Your Message',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 15),
                      Text(
                        message.isEmpty ? 'No message yet' : message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 18),
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        'Long press this area to change its color',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 25),
              const Text(
                'Swipe left to return to the Home Screen.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// SCREEN 3: Preview Screen
class PreviewScreen extends StatefulWidget {
  final String initialMessage;

  const PreviewScreen({
    super.key,
    required this.initialMessage,
  });

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  late TextEditingController previewController;

  @override
  void initState() {
    super.initState();
    previewController = TextEditingController(
      text: widget.initialMessage,
    );
  }

  // Return the edited message to Screen 2
  void saveAndReturn() {
    final updatedMessage = previewController.text.trim();

    if (updatedMessage.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Message cannot be empty.'),
        ),
      );
      return;
    }

    Navigator.pop(context, updatedMessage);
  }

  @override
  void dispose() {
    previewController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Preview Screen'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.message,
                size: 50,
                color: Colors.blue,
              ),
              const SizedBox(height: 20),
              const Text(
                'Review Your Message',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: previewController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Edit your message',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: saveAndReturn,
                  icon: const Icon(Icons.save),
                  label: const Text('Save & Return'),
                ),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Go Back Without Saving'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
