import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

class AudioPlayerScreen extends StatefulWidget {
  final String path;

  const AudioPlayerScreen({super.key, required this.path});

  @override
  State<AudioPlayerScreen> createState() => _AudioPlayerScreenState();
}

class _AudioPlayerScreenState extends State<AudioPlayerScreen> {
  final AudioPlayer _player = AudioPlayer();
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      await _player.setFilePath(widget.path);
      _duration = _player.duration ?? Duration.zero;
      _player.positionStream.listen((pos) {
        if (!mounted) return;
        setState(() {
          _position = pos;
        });
      });
      await _player.play();
      setState(() {
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  String _format(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    final minutes = two(d.inMinutes.remainder(60));
    final seconds = two(d.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reproduzir áudio'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: _isLoading
              ? const CircularProgressIndicator()
              : _hasError
                  ? const Text('Não foi possível reproduzir este áudio.')
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.audiotrack,
                          size: 64,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(height: 24),
                        Slider(
                          min: 0,
                          max: _duration.inMilliseconds
                              .toDouble()
                              .clamp(0, double.infinity),
                          value: _position.inMilliseconds
                              .clamp(0, _duration.inMilliseconds)
                              .toDouble(),
                          onChanged: (value) {
                            final newPosition =
                                Duration(milliseconds: value.toInt());
                            _player.seek(newPosition);
                          },
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(_format(_position)),
                            Text(_format(_duration)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        StreamBuilder<PlayerState>(
                          stream: _player.playerStateStream,
                          builder: (context, snapshot) {
                            final state = snapshot.data;
                            final playing = state?.playing ?? false;
                            final processingState =
                                state?.processingState ?? ProcessingState.idle;

                            final isCompleted =
                                processingState == ProcessingState.completed;

                            return IconButton.filled(
                              iconSize: 56,
                              icon: Icon(
                                isCompleted || !playing
                                    ? Icons.play_arrow_rounded
                                    : Icons.pause_rounded,
                              ),
                              onPressed: () async {
                                if (isCompleted) {
                                  await _player.seek(Duration.zero);
                                  await _player.play();
                                } else if (playing) {
                                  await _player.pause();
                                } else {
                                  await _player.play();
                                }
                              },
                            );
                          },
                        ),
                      ],
                    ),
        ),
      ),
    );
  }
}
