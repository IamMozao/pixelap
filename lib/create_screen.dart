import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

import 'bead_painter.dart';
import 'models.dart';
import 'pixelizer.dart';
import 'work_screen.dart';

class CreateScreen extends StatefulWidget {
  const CreateScreen({super.key});

  @override
  State<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends State<CreateScreen> {
  Uint8List? _bytes;
  img.Image? _square;
  List<int>? _cells;
  int _n = 29;
  double _vivid = 1.0;
  bool _loading = false;

  Future<void> _pick(ImageSource source) async {
    try {
      final f = await ImagePicker().pickImage(source: source, maxWidth: 2000);
      if (f == null) return;
      setState(() => _loading = true);
      final bytes = await f.readAsBytes();
      final sq = await Pixelizer.prepare(bytes);
      setState(() {
        _bytes = bytes;
        _square = sq;
        _loading = false;
      });
      _recompute();
    } catch (e) {
      setState(() => _loading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Ops: $e')));
    }
  }

  void _recompute() {
    final sq = _square;
    if (sq == null) return;
    setState(() => _cells = Pixelizer.quantize(sq, _n, _vivid));
  }

  Future<void> _save() async {
    final cells = _cells;
    if (cells == null) return;
    final project = PixelProject(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: 'Pixel ${_n}x$_n',
      size: _n,
      cells: cells,
    );
    await ProjectStore.save(project);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => WorkScreen(project: project)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cells = _cells;
    return Scaffold(
      appBar: AppBar(title: const Text('Novo molde')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : cells == null
                      ? const Center(
                          child: Text('Escolha uma foto 📷',
                              style: TextStyle(fontSize: 16)),
                        )
                      : Padding(
                          padding: const EdgeInsets.all(10),
                          child: CustomPaint(
                            painter: BeadGridPainter(
                              project: PixelProject(
                                id: 'preview',
                                name: 'preview',
                                size: _n,
                                cells: cells,
                              ),
                            ),
                          ),
                        ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: () => _pick(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_rounded),
                  label: const Text('Galeria'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: () => _pick(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera_rounded),
                  label: const Text('Câmera'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Tamanho: $_n × $_n  (${_n * _n} beads)',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          Slider(
            value: _n.toDouble(),
            min: 10,
            max: 64,
            divisions: 54,
            label: '$_n',
            onChanged: (v) {
              _n = v.round();
              _recompute();
              if (_cells == null) setState(() {});
            },
          ),
          const Text('Dica: 29 cabe na placa quadrada grande 😉',
              style: TextStyle(color: Colors.black54)),
          const SizedBox(height: 16),
          Text(
            'Vivacidade das cores: ${_vivid.toStringAsFixed(1)}×',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          Slider(
            value: _vivid,
            min: 0.8,
            max: 2.5,
            onChanged: (v) {
              _vivid = v;
              _recompute();
              if (_cells == null) setState(() {});
            },
          ),
          const Text(
            'Aumente se a foto tem cores apagadas e o resultado ficou cinza/marrom.',
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: cells == null ? null : _save,
            icon: const Icon(Icons.favorite_rounded),
            label: const Text('Salvar e começar'),
          ),
          if (_bytes != null) ...[
            const SizedBox(height: 20),
            const Text('Foto original',
                style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.memory(_bytes!, height: 140, fit: BoxFit.cover),
            ),
          ],
        ],
      ),
    );
  }
}
