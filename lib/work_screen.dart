import 'package:flutter/material.dart';

import 'bead_painter.dart';
import 'models.dart';
import 'palette.dart';

class WorkScreen extends StatefulWidget {
  const WorkScreen({super.key, required this.project});

  final PixelProject project;

  @override
  State<WorkScreen> createState() => _WorkScreenState();
}

class _WorkScreenState extends State<WorkScreen> {
  late final PixelProject p = widget.project;

  int _mode = 0;
  int? _highlight;
  bool _numbers = true;

  void _toggle(int i) {
    setState(() {
      if (!p.done.remove(i)) p.done.add(i);
    });
    ProjectStore.save(p);
  }

  Future<void> _reset() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Zerar progresso?'),
        content: const Text('Todas as beads voltam a ficar como "não colocadas".'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Cancelar')),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Zerar')),
        ],
      ),
    );
    if (ok == true) {
      setState(p.done.clear);
      ProjectStore.save(p);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pct = p.total == 0 ? 0.0 : p.done.length / p.total;
    return Scaffold(
      appBar: AppBar(
        title: Text(p.name),
        actions: [
          IconButton(
            tooltip: 'Zerar progresso',
            icon: const Icon(Icons.restart_alt_rounded),
            onPressed: _reset,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${p.done.length} / ${p.total} beads',
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    Text('${(pct * 100).round()}%'),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(value: pct, minHeight: 8),
                ),
                const SizedBox(height: 10),
                SegmentedButton<int>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                        value: 0,
                        icon: Icon(Icons.palette_rounded),
                        label: Text('Cores')),
                    ButtonSegment(
                        value: 1,
                        icon: Icon(Icons.grid_on_rounded),
                        label: Text('Grade')),
                  ],
                  selected: {_mode},
                  onSelectionChanged: (s) => setState(() => _mode = s.first),
                ),
              ],
            ),
          ),
          Expanded(child: _mode == 0 ? _legend() : _grid()),
        ],
      ),
    );
  }

  Widget _legend() {
    final used = p.usedColors;
    final symbols = p.symbols;
    final counts = p.counts;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SizedBox(
            height: 230,
            child: AspectRatio(
              aspectRatio: 1,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: CustomPaint(
                    painter: BeadGridPainter(project: p, highlight: _highlight),
                  ),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: Text(
            _highlight == null
                ? 'Toque numa cor para ver onde ela fica no mapa'
                : 'Mostrando: ${beadPalette[_highlight!].name}',
            style: const TextStyle(color: Colors.black54),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            itemCount: used.length,
            itemBuilder: (_, k) {
              final ci = used[k];
              final bead = beadPalette[ci];
              final left = p.remaining(ci);
              return ListTile(
                selected: _highlight == ci,
                selectedTileColor: const Color(0xFFFFE0EC),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                leading: CircleAvatar(
                  backgroundColor: bead.color,
                  child: Text('${symbols[ci]}',
                      style: TextStyle(
                          color: bead.onColor, fontWeight: FontWeight.w800)),
                ),
                title: Text(bead.name,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('${counts[ci]} no total · faltam $left'),
                trailing: left == 0
                    ? const Icon(Icons.check_circle_rounded,
                        color: Colors.green)
                    : const Icon(Icons.visibility_outlined),
                onTap: () => setState(
                    () => _highlight = _highlight == ci ? null : ci),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: FilledButton.icon(
            onPressed: () => setState(() => _mode = 1),
            icon: const Icon(Icons.grid_on_rounded),
            label: const Text('Abrir grade e começar'),
          ),
        ),
      ],
    );
  }

  Widget _grid() {
    final used = p.usedColors;
    final symbols = p.symbols;
    return Column(
      children: [
        SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: const Text('Todas'),
                  selected: _highlight == null,
                  onSelected: (_) => setState(() => _highlight = null),
                ),
              ),
              for (final ci in used)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    selected: _highlight == ci,
                    avatar: CircleAvatar(
                      backgroundColor: beadPalette[ci].color,
                      child: Text('${symbols[ci]}',
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: beadPalette[ci].onColor)),
                    ),
                    label: Text('${p.remaining(ci)}'),
                    onSelected: (_) => setState(
                        () => _highlight = _highlight == ci ? null : ci),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: Card(
            margin: const EdgeInsets.symmetric(horizontal: 8),
            clipBehavior: Clip.antiAlias,
            child: InteractiveViewer(
              minScale: 1,
              maxScale: 12,
              child: Center(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: LayoutBuilder(
                    builder: (_, c) {
                      final size = c.biggest;
                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapUp: (d) {
                          final i = BeadGridPainter.cellAt(
                              d.localPosition, size, p.size, true);
                          if (i != null) _toggle(i);
                        },
                        child: CustomPaint(
                          size: size,
                          painter: BeadGridPainter(
                            project: p,
                            highlight: _highlight,
                            showNumbers: _numbers,
                            labels: true,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
        SwitchListTile(
          dense: true,
          title: const Text('Mostrar números nas beads'),
          value: _numbers,
          onChanged: (v) => setState(() => _numbers = v),
        ),
        const Padding(
          padding: EdgeInsets.only(bottom: 8),
          child: Text(
            'Pinça para zoom · toque numa bead para marcar / desmarcar',
            style: TextStyle(color: Colors.black54, fontSize: 12),
          ),
        ),
      ],
    );
  }
}
