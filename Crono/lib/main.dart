import 'package:flutter/material.dart';
import 'dart:async';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cronometro',
      theme: ThemeData(
        primarySwatch: Colors.purple,
        brightness: Brightness.dark,
      ),
      home: const CronometroPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// ==========================================
// ENUMERAZIONI E MODELLI DATI
// ==========================================

enum CronometroState {
  stopped,
  running,
  paused,
}

class CronometroData {
  final CronometroState state;
  final int totalSeconds;
  final int tickCount;

  CronometroData({
    required this.state,
    required this.totalSeconds,
    required this.tickCount,
  });

  String get formattedTime {
    final mins = totalSeconds ~/ 60;
    final secs = totalSeconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  CronometroData copyWith({
    CronometroState? state,
    int? totalSeconds,
    int? tickCount,
  }) {
    return CronometroData(
      state: state ?? this.state,
      totalSeconds: totalSeconds ?? this.totalSeconds,
      tickCount: tickCount ?? this.tickCount,
    );
  }
}

// ==========================================
// PAGINA PRINCIPALE DEL CRONOMETRO
// ==========================================

class CronometroPage extends StatefulWidget {
  const CronometroPage({Key? key}) : super(key: key);

  @override
  State<CronometroPage> createState() => _CronometroPageState();
}

class _CronometroPageState extends State<CronometroPage> {
  // Stato del cronometro
  CronometroData _data = CronometroData(
    state: CronometroState.stopped,
    totalSeconds: 0,
    tickCount: 0,
  );

  // Stream subscriptions
  StreamSubscription<void>? _tickSubscription;
  StreamSubscription<void>? _secondSubscription;

  // Stream controllers
  StreamController<void>? _tickController;
  StreamController<void>? _secondController;

  @override
  void initState() {
    super.initState();
    _initializeStreams();
  }

  // Inizializza gli stream
  void _initializeStreams() {
    // Stream tick: ogni 200ms
    _tickController = StreamController<void>.broadcast();
    Timer.periodic(const Duration(milliseconds: 200), (timer) {
      if (!_tickController!.isClosed) {
        _tickController!.add(null);
      }
    });

    // Stream secondi: ogni 1000ms
    _secondController = StreamController<void>.broadcast();
    Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_secondController!.isClosed) {
        _secondController!.add(null);
      }
    });

    // Sottoscrizione agli stream
    _tickSubscription = _tickController!.stream.listen((_) {
      if (_data.state == CronometroState.running) {
        setState(() {
          _data = _data.copyWith(tickCount: _data.tickCount + 1);
        });
      }
    });

    _secondSubscription = _secondController!.stream.listen((_) {
      if (_data.state == CronometroState.running) {
        setState(() {
          _data = _data.copyWith(totalSeconds: _data.totalSeconds + 1);
        });
      }
    });
  }

  // Bottone principale: START/STOP
  void _handleMainButton() {
    setState(() {
      if (_data.state == CronometroState.stopped) {
        _data = _data.copyWith(state: CronometroState.running);
      } else {
        _data = _data.copyWith(state: CronometroState.stopped);
      }
    });
  }

  // Bottone RESET
  void _handleReset() {
    setState(() {
      _data = CronometroData(
        state: CronometroState.stopped,
        totalSeconds: 0,
        tickCount: 0,
      );
    });
  }

  // Bottone PAUSE/RESUME
  void _handlePauseResume() {
    setState(() {
      if (_data.state == CronometroState.running) {
        _data = _data.copyWith(state: CronometroState.paused);
      } else if (_data.state == CronometroState.paused) {
        _data = _data.copyWith(state: CronometroState.running);
      }
    });
  }

  String _getMainButtonLabel() {
    if (_data.state == CronometroState.stopped) return 'START';
    return 'STOP';
  }

  String _getPauseResumeLabel() {
    return _data.state == CronometroState.running ? 'PAUSE' : 'RESUME';
  }

  Color _getStateColor() {
    switch (_data.state) {
      case CronometroState.running:
        return Colors.green;
      case CronometroState.paused:
        return Colors.orange;
      case CronometroState.stopped:
        return Colors.grey;
    }
  }

  String _getStateLabel() {
    switch (_data.state) {
      case CronometroState.running:
        return '● RUNNING';
      case CronometroState.paused:
        return '❚❚ PAUSED';
      case CronometroState.stopped:
        return '■ STOPPED';
    }
  }

  @override
  void dispose() {
    _tickSubscription?.cancel();
    _secondSubscription?.cancel();
    _tickController?.close();
    _secondController?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1a1a2e),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              // Titolo
              const Text(
                'CRONOMETRO',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 40),

              // Display Cronometro
              Container(
                padding: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                ),
                child: Column(
                  children: [
                    Text(
                      _data.formattedTime,
                      style: const TextStyle(
                        fontSize: 80,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontFamily: 'monospace',
                        letterSpacing: 8,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'MINUTI : SECONDI',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.purple[300],
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // Contatore Tick
              Container(
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                ),
                child: Column(
                  children: [
                    Text(
                      'TICK COUNT',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.purple[300],
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${_data.tickCount}',
                      style: const TextStyle(
                        fontSize: 56,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF34d399),
                        fontFamily: 'monospace',
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '(ogni 200ms)',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // Indicatore Stato
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: _getStateColor().withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _getStateColor().withOpacity(0.5)),
                ),
                child: Text(
                  _getStateLabel(),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: _getStateColor(),
                    letterSpacing: 2,
                  ),
                ),
              ),
              const Spacer(),

              // Pulsanti di controllo
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // RESET
                  ElevatedButton(
                    onPressed: _handleReset,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.withOpacity(0.2),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: Colors.red.withOpacity(0.5)),
                      ),
                    ),
                    child: const Text(
                      'RESET',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // START/STOP
                  ElevatedButton(
                    onPressed: _handleMainButton,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _data.state == CronometroState.stopped
                          ? Colors.green.withOpacity(0.2)
                          : Colors.red.withOpacity(0.2),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: _data.state == CronometroState.stopped
                              ? Colors.green.withOpacity(0.5)
                              : Colors.red.withOpacity(0.5),
                        ),
                      ),
                    ),
                    child: Text(
                      _getMainButtonLabel(),
                      style: TextStyle(
                        color: _data.state == CronometroState.stopped
                            ? Colors.green
                            : Colors.red,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // PAUSE/RESUME
                  ElevatedButton(
                    onPressed: _data.state == CronometroState.stopped
                        ? null
                        : _handlePauseResume,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _data.state == CronometroState.running
                          ? Colors.orange.withOpacity(0.2)
                          : Colors.blue.withOpacity(0.2),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: _data.state == CronometroState.running
                              ? Colors.orange.withOpacity(0.5)
                              : Colors.blue.withOpacity(0.5),
                        ),
                      ),
                      disabledBackgroundColor: Colors.grey.withOpacity(0.1),
                    ),
                    child: Text(
                      _getPauseResumeLabel(),
                      style: TextStyle(
                        color: _data.state == CronometroState.stopped
                            ? Colors.grey
                            : (_data.state == CronometroState.running
                                ? Colors.orange
                                : Colors.blue),
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Info tecnica
              const Text(
                'Stream tick: 200ms | Stream secondi: 1000ms',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}