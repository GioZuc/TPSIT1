import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const MastermindApp());
}

class MastermindApp extends StatelessWidget {
  const MastermindApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const StartScreen(),
    );
  }
}

// ──────────────── START SCREEN ────────────────

class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  int colorPoolSize = 6;
  int attempts = 10;

  String calculateDifficulty() {
    if (colorPoolSize <= 5 && attempts >= 10) return "Facile";
    if (colorPoolSize <= 7 && attempts >= 8) return "Medio";
    if (colorPoolSize <= 9 && attempts >= 6) return "Difficile";
    return "Impossibile";
  }

  @override
  Widget build(BuildContext context) {
    String difficulty = calculateDifficulty();

    return Scaffold(
      backgroundColor: Colors.grey.shade900,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Mastermind",
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 40),
            const Text(
              "Dimensione pool colori",
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
            Slider(
              value: colorPoolSize.toDouble(),
              min: 4,
              max: 8,
              divisions: 6,
              label: "$colorPoolSize",
              onChanged: (v) {
                setState(() {
                  colorPoolSize = v.toInt();
                });
              },
            ),
            const SizedBox(height: 20),
            const Text(
              "Numero tentativi",
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
            Slider(
              value: attempts.toDouble(),
              min: 5,
              max: 15,
              divisions: 10,
              label: "$attempts",
              onChanged: (v) {
                setState(() {
                  attempts = v.toInt();
                });
              },
            ),
            const SizedBox(height: 20),
            Text(
              "Difficoltà stimata: $difficulty",
              style: const TextStyle(
                  color: Colors.orange,
                  fontSize: 20,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MastermindGame(
                      colorPoolSize: colorPoolSize,
                      attemptsAllowed: attempts,
                    ),
                  ),
                );
              },
              child: const Text("Inizia partita"),
            ),
          ],
        ),
      ),
    );
  }
}

// ──────────────── GAME SCREEN ────────────────

class MastermindGame extends StatefulWidget {
  final int colorPoolSize;
  final int attemptsAllowed;

  const MastermindGame({
    super.key,
    required this.colorPoolSize,
    required this.attemptsAllowed,
  });

  @override
  State<MastermindGame> createState() => _MastermindGameState();
}

class _MastermindGameState extends State<MastermindGame> {
  final List<Color> fullColorPool = [
  Color(0xFF0033FF), // Blu profondo
  Color(0xFF00D5FF), // Ciano brillante
  Color(0xFFFFD800), // Giallo oro
  Color(0xFF6A00FF), // Viola intenso
  Color(0xFFFF00CC), // Magenta puro
  Color(0xFFFF77FF), // Rosa neon
  Color(0xFFFFFFFF), // Bianco
  Color(0xFF000000), // Nero
];


  late List<Color> gameColors;
  late List<int> secret;
  List<int> attempt = [0, 0, 0, 0];
  List<Map<String, int>> results = [];
  late int attemptsLeft;

  @override
  void initState() {
    super.initState();
    gameColors = fullColorPool.sublist(0, widget.colorPoolSize);
    attemptsLeft = widget.attemptsAllowed;
    generateSecretCode();
  }

  void generateSecretCode() {
    Random rnd = Random();
    secret = List.generate(4, (_) => rnd.nextInt(gameColors.length));
    print("DEBUG: Codice segreto = $secret");
  }

  Map<String, int> checkAttempt(List<int> attempt, List<int> secret) {
    int correctPos = 0;
    int correctColor = 0;

    List<int> tempSecret = List.from(secret);
    List<int> tempAttempt = List.from(attempt);

    for (int i = 0; i < 4; i++) {
      if (tempAttempt[i] == tempSecret[i]) {
        correctPos++;
        tempSecret[i] = -1;
        tempAttempt[i] = -2;
      }
    }

    for (int i = 0; i < 4; i++) {
      if (tempAttempt[i] != -2) {
        int idx = tempSecret.indexOf(tempAttempt[i]);
        if (idx != -1) {
          correctColor++;
          tempSecret[idx] = -1;
        }
      }
    }

    return {"correctPos": correctPos, "correctColor": correctColor};
  }

  Widget resultDot(Color color) {
    return Container(
      width: 16,
      height: 16,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }

  Widget buildResultRow(int correctPos, int correctColor, int wrong) {
    List<Widget> dots = [];
    for (int i = 0; i < correctPos; i++) dots.add(resultDot(Colors.green));
    for (int i = 0; i < correctColor; i++) dots.add(resultDot(Colors.orange));
    for (int i = 0; i < wrong; i++) dots.add(resultDot(Colors.red));
    return Row(children: dots);
  }

  void endGame(bool won) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => EndScreen(
          won: won,
          secret: secret,
          gameColors: gameColors,
        ),
      ),
    );
  }

  void makeAttempt() {
    if (attemptsLeft <= 0) {
      endGame(false);
      return;
    }

    var res = checkAttempt(attempt, secret);
    int wrong = 4 - res["correctPos"]! - res["correctColor"]!;
    print(attempt);
    setState(() {
      results.add({
        "correctPos": res["correctPos"]!,
        "correctColor": res["correctColor"]!,
        "wrong": wrong,
      });

      attemptsLeft--;

      if (res["correctPos"] == 4) {
        endGame(true);
      } else if (attemptsLeft == 0) {
        endGame(false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text("Mastermind"), backgroundColor: Colors.black87),
      backgroundColor: Colors.grey.shade900,
      body: Column(
        children: [
          const SizedBox(height: 20),
          Text(
            "Tentativi rimasti: $attemptsLeft",
            style: const TextStyle(color: Colors.white, fontSize: 20),
          ),
          const SizedBox(height: 20),

          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // LEGGENDA A SINISTRA
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Legenda colori",
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      Column(
                        children: List.generate(gameColors.length, (i) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Container(
                                  width: 25,
                                  height: 25,
                                  decoration: BoxDecoration(
                                    color: gameColors[i],
                                    borderRadius: BorderRadius.circular(5),
                                    border: Border.all(
                                        color: Colors.white, width: 1.5),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  "Colore ${i + 1}",
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 20),

                // AREA PRINCIPALE
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      // Selezione colori
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(4, (i) {
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                attempt[i] =
                                    (attempt[i] + 1) % gameColors.length;
                              });
                            },
                            child: Container(
                              width: 50,
                              height: 50,
                              margin: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: gameColors[attempt[i]],
                                borderRadius: BorderRadius.circular(10),
                                border:
                                    Border.all(color: Colors.white, width: 2),
                              ),
                            ),
                          );
                        }),
                      ),

                      ElevatedButton(
                        onPressed: makeAttempt,
                        child: const Text("TENTA"),
                      ),

                      const SizedBox(height: 20),

                      Expanded(
                        child: ListView.builder(
                          itemCount: results.length,
                          itemBuilder: (context, index) {
                            var r = results[index];
                            return Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                buildResultRow(
                                  r["correctPos"]!,
                                  r["correctColor"]!,
                                  r["wrong"]!,
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ──────────────── END SCREEN ────────────────

class EndScreen extends StatelessWidget {
  final bool won;
  final List<int> secret;
  final List<Color> gameColors;

  const EndScreen({
    super.key,
    required this.won,
    required this.secret,
    required this.gameColors,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade900,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              won ? "🎉 Hai vinto!" : "💀 Hai perso!",
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            const Text(
              "Combinazione segreta:",
              style: TextStyle(color: Colors.white, fontSize: 20),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(secret.length, (i) {
                return Container(
                  width: 40,
                  height: 40,
                  margin: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: gameColors[secret[i]],
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                );
              }),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const StartScreen()),
                );
              },
              child: const Text("Nuova partita"),
            ),
          ],
        ),
      ),
    );
  }
}
