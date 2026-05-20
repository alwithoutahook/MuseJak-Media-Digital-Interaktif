import 'package:flutter/material.dart';
import '../data/quiz_data.dart';
import '../data/user_data.dart';
import '../data/auth_helper.dart';

class QuizPage extends StatefulWidget {
  const QuizPage({super.key});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  int _currentQuestionIndex = 0;
  int _score = 0;
  bool _isQuizFinished = false;
  bool _hasStarted = false;

  void _startQuiz() {
    setState(() {
      _hasStarted = true;
      _currentQuestionIndex = 0;
      _score = 0;
      _isQuizFinished = false;
    });
  }

  void _answerQuestion(int selectedIndex) {
    bool isCorrect = selectedIndex == quizData[_currentQuestionIndex].correctAnswerIndex;
    String correctAnswer = quizData[_currentQuestionIndex].options[quizData[_currentQuestionIndex].correctAnswerIndex];

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          isCorrect ? "Benar!" : "Salah!",
          style: TextStyle(
            color: isCorrect ? Colors.green : Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isCorrect ? Icons.check_circle : Icons.cancel,
              color: isCorrect ? Colors.green : Colors.red,
              size: 60,
            ),
            const SizedBox(height: 16),
            Text(
              isCorrect
                  ? "Hebat! Kamu mendapatkan 10 poin."
                  : "Sayang sekali. Jawaban yang benar adalah:\n$correctAnswer",
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );

    // Auto close after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pop(context);
        _nextQuestion(isCorrect);
      }
    });
  }

  void _nextQuestion(bool wasCorrect) {
    setState(() {
      if (wasCorrect) _score += 10;

      if (_currentQuestionIndex < quizData.length - 1) {
        _currentQuestionIndex++;
      } else {
        _isQuizFinished = true;
        if (_score > quizHighScore) {
          quizHighScore = _score;
          AuthHelper.saveHighScore(_score);
        }
        _showFinalResult();
      }
    });
  }

  void _showFinalResult() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "Kuis Selesai!",
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Total Poin Kamu:"),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Color(0xFF4E342E),
                shape: BoxShape.circle,
              ),
              child: Text(
                "$_score",
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _score >= 120 ? "Luar Biasa!" : (_score >= 80 ? "Bagus!" : "Coba lagi ya!"),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  _hasStarted = false;
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4E342E),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: const Text("Kembali ke Menu"),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          child: !_hasStarted
              ? _buildIntroScreen()
              : _isQuizFinished
                  ? _buildResultScreen()
                  : _buildQuizScreen(),
        ),
      ),
    );
  }

  Widget _buildIntroScreen() {
    return Center(
      key: const ValueKey('intro'),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.quiz, size: 100, color: Color(0xFF4E342E)),
            const SizedBox(height: 24),
            const Text(
              "Kuis Museum Jakarta",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF361F1A),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              "Uji wawasanmu tentang museum dan sejarah yang ada di Jakarta. Ada 15 soal menantang untukmu!",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.black54),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: _startQuiz,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4E342E),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text("Mulai Kuis", style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuizScreen() {
    final question = quizData[_currentQuestionIndex];
    return Padding(
      key: ValueKey('question_$_currentQuestionIndex'),
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Soal ${_currentQuestionIndex + 1} / ${quizData.length}",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
              Text(
                "Skor: $_score",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4E342E),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: (_currentQuestionIndex + 1) / quizData.length,
            backgroundColor: Colors.grey[200],
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF4E342E)),
          ),
          const SizedBox(height: 40),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Text(
              question.question,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Color(0xFF361F1A),
              ),
            ),
          ),
          const SizedBox(height: 40),
          ...List.generate(
            question.options.length,
            (index) => Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: ElevatedButton(
                onPressed: () => _answerQuestion(index),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF4E342E),
                  elevation: 0,
                  side: const BorderSide(color: Color(0xFFE0E0E0)),
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  alignment: Alignment.centerLeft,
                ),
                child: Text(
                  question.options[index],
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultScreen() {
    String message = "";
    if (_score >= 120) {
      message = "Luar Biasa! Kamu ahli sejarah Jakarta!";
    } else if (_score >= 80) {
      message = "Bagus Sekali! Wawasanmu cukup luas.";
    } else {
      message = "Ayo belajar lagi tentang museum di Jakarta!";
    }

    return Center(
      key: const ValueKey('result'),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Kuis Selesai!",
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF361F1A),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(40),
              decoration: const BoxDecoration(
                color: Color(0xFF4E342E),
                shape: BoxShape.circle,
              ),
              child: Text(
                "$_score",
                style: const TextStyle(
                  fontSize: 60,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: _startQuiz,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4E342E),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text("Coba Lagi"),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _hasStarted = false;
                });
              },
              child: const Text("Kembali ke Menu Utama", style: TextStyle(color: Color(0xFF4E342E))),
            ),
          ],
        ),
      ),
    );
  }
}
