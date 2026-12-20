import 'package:flutter/material.dart';

class BeadColor {
  const BeadColor(this.name, this.r, this.g, this.b);

  final String name;
  final int r;
  final int g;
  final int b;

  Color get color => Color.fromARGB(255, r, g, b);

  Color get onColor => (0.299 * r + 0.587 * g + 0.114 * b) < 140
      ? Colors.white
      : Colors.black87;
}

const List<BeadColor> beadPalette = [
  BeadColor('Rosa pink', 240, 50, 110),
  BeadColor('Creme', 245, 215, 160),
  BeadColor('Pêssego', 240, 180, 130),
  BeadColor('Marrom claro', 190, 120, 85),
  BeadColor('Marrom escuro', 100, 55, 35),
  BeadColor('Branco', 250, 250, 250),
  BeadColor('Cinza claro', 160, 160, 160),
  BeadColor('Cinza escuro', 85, 85, 85),
  BeadColor('Preto', 25, 25, 25),
  BeadColor('Laranja', 245, 130, 30),
  BeadColor('Laranja claro', 250, 165, 60),
  BeadColor('Amarelo', 250, 225, 40),
  BeadColor('Verde', 50, 170, 80),
  BeadColor('Verde limão', 130, 200, 50),
  BeadColor('Azul', 30, 150, 200),
  BeadColor('Azul claro', 60, 200, 225),
  BeadColor('Lilás', 180, 150, 220),
  BeadColor('Roxo', 60, 30, 90),
  BeadColor('Vermelho', 235, 40, 40),
];
