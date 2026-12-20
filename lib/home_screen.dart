import 'package:flutter/material.dart';

import 'bead_painter.dart';
import 'create_screen.dart';
import 'models.dart';
import 'work_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<PixelProject>? _projects;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final l = await ProjectStore.load();
    if (mounted) setState(() => _projects = l);
  }

  Future<void> _open(Widget screen) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final list = _projects;
    return Scaffold(
      appBar: AppBar(title: const Text('🧸 Bead Pixel')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _open(const CreateScreen()),
        icon: const Icon(Icons.add_photo_alternate_rounded),
        label: const Text('Novo molde'),
      ),
      body: list == null
          ? const Center(child: CircularProgressIndicator())
          : list.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text(
                      'Nenhum molde ainda 🌈\n\nToque em "Novo molde", escolha uma foto e vire pixel art!',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, height: 1.4),
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                  itemCount: list.length,
                  itemBuilder: (_, i) => _tile(list[i]),
                ),
    );
  }

  Widget _tile(PixelProject p) {
    final pct = p.total == 0 ? 0.0 : p.done.length / p.total;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => _open(WorkScreen(project: p)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 72,
                  height: 72,
                  child: CustomPaint(painter: BeadGridPainter(project: p)),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text('${p.done.length} de ${p.total} beads · ${(pct * 100).round()}%'),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(value: pct, minHeight: 8),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (c) => AlertDialog(
                      title: const Text('Apagar molde?'),
                      content: Text('"${p.name}" e o progresso dele serão apagados.'),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(c, false),
                            child: const Text('Cancelar')),
                        TextButton(
                            onPressed: () => Navigator.pop(c, true),
                            child: const Text('Apagar')),
                      ],
                    ),
                  );
                  if (ok == true) {
                    await ProjectStore.delete(p.id);
                    _reload();
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
