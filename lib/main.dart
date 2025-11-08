import 'package:flutter/material.dart';

void main() {
  runApp(const FlashcardApp());
}

class FlashcardApp extends StatelessWidget {
  const FlashcardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flashcard Quiz',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.deepPurple),
      home: const FlashcardHome(),
    );
  }
}

class FlashcardHome extends StatefulWidget {
  const FlashcardHome({super.key});

  @override
  State<FlashcardHome> createState() => _FlashcardHomeState();
}

class _FlashcardHomeState extends State<FlashcardHome> {
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();

  List<Map<String, String>> _flashcards = [
    {"question": "What is Flutter?", "answer": "A UI toolkit for building apps."},
    {"question": "What is Dart?", "answer": "A programming language used by Flutter."},
    {"question": "What widget is used for layouts?", "answer": "Column or Row."},
    {"question": "What is a StatefulWidget?", "answer": "A widget that can change its state."},
  ];

  Set<int> _learned = {};

  Future<void> _refreshList() async {
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      _flashcards.shuffle();
      _learned.clear();
    });
  }

  void _addNewCard() {
    final newCard = {
      "question": "New Question #${_flashcards.length + 1}",
      "answer": "This is a dynamically added answer."
    };
    _flashcards.insert(0, newCard);
    _listKey.currentState?.insertItem(0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _addNewCard,
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: _refreshList,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              floating: true,
              pinned: true,
              expandedHeight: 150,
              flexibleSpace: FlexibleSpaceBar(
                title: Text("Learned ${_learned.length} of ${_flashcards.length}"),
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.deepPurple, Colors.deepPurpleAccent],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: AnimatedList(
                key: _listKey,
                initialItemCount: _flashcards.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context, index, animation) {
                  final card = _flashcards[index];
                  return SizeTransition(
                    sizeFactor: animation,
                    child: Dismissible(
                      key: Key(card["question"]!),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: Colors.green,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: const Icon(Icons.check, color: Colors.white),
                      ),
                      onDismissed: (_) {
                        setState(() {
                          _learned.add(index);
                          _flashcards.removeAt(index);
                          _listKey.currentState?.removeItem(
                            index,
                            (context, animation) => SizeTransition(
                              sizeFactor: animation,
                              child: Card(
                                color: Colors.redAccent,
                                child: ListTile(
                                  title: Text(card["question"]!),
                                ),
                              ),
                            ),
                          );
                        });
                      },
                      child: FlashcardItem(
                        question: card["question"]!,
                        answer: card["answer"]!,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FlashcardItem extends StatefulWidget {
  final String question;
  final String answer;

  const FlashcardItem({super.key, required this.question, required this.answer});

  @override
  State<FlashcardItem> createState() => _FlashcardItemState();
}

class _FlashcardItemState extends State<FlashcardItem> {
  bool _showAnswer = false;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        title: Text(
          _showAnswer ? widget.answer : widget.question,
          style: TextStyle(
            fontSize: 16,
            fontWeight: _showAnswer ? FontWeight.normal : FontWeight.bold,
            color: _showAnswer ? Colors.black87 : Colors.deepPurple,
          ),
        ),
        onTap: () => setState(() => _showAnswer = !_showAnswer),
      ),
    );
  }
}
