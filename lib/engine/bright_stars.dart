// A compact bright-star catalogue for the sky map.
//
// RA is in degrees (0..360), Dec in degrees, magnitude is visual. The values
// are J2000 and rounded; a sky map needs recognisable constellations, not
// milli-arcsecond astrometry.

class BrightStar {
  const BrightStar(this.name, this.ra, this.dec, this.magnitude);

  final String name;
  final double ra;
  final double dec;
  final double magnitude;
}

const List<BrightStar> brightStars = <BrightStar>[
  BrightStar('Sirius', 101.287, -16.716, -1.46),
  BrightStar('Canopus', 95.988, -52.696, -0.74),
  BrightStar('Arcturus', 213.915, 19.182, -0.05),
  BrightStar('Vega', 279.234, 38.784, 0.03),
  BrightStar('Capella', 79.172, 45.998, 0.08),
  BrightStar('Rigel', 78.634, -8.202, 0.13),
  BrightStar('Procyon', 114.825, 5.225, 0.34),
  BrightStar('Betelgeuse', 88.793, 7.407, 0.42),
  BrightStar('Achernar', 24.429, -57.237, 0.46),
  BrightStar('Hadar', 210.956, -60.373, 0.61),
  BrightStar('Altair', 297.696, 8.868, 0.76),
  BrightStar('Acrux', 186.650, -63.099, 0.77),
  BrightStar('Aldebaran', 68.980, 16.509, 0.85),
  BrightStar('Antares', 247.352, -26.432, 0.96),
  BrightStar('Spica', 201.298, -11.161, 0.98),
  BrightStar('Pollux', 116.329, 28.026, 1.14),
  BrightStar('Fomalhaut', 344.413, -29.622, 1.16),
  BrightStar('Deneb', 310.358, 45.280, 1.25),
  BrightStar('Mimosa', 191.930, -59.689, 1.25),
  BrightStar('Regulus', 152.093, 11.967, 1.35),
  BrightStar('Adhara', 104.656, -28.972, 1.50),
  BrightStar('Castor', 113.650, 31.888, 1.58),
  BrightStar('Gacrux', 187.791, -57.113, 1.63),
  BrightStar('Shaula', 263.402, -37.104, 1.62),
  BrightStar('Bellatrix', 81.283, 6.350, 1.64),
  BrightStar('Elnath', 81.573, 28.608, 1.65),
  BrightStar('Miaplacidus', 138.300, -69.717, 1.67),
  BrightStar('Alnilam', 84.053, -1.202, 1.69),
  BrightStar('Alnair', 332.058, -46.961, 1.74),
  BrightStar('Alioth', 193.507, 55.960, 1.77),
  BrightStar('Dubhe', 165.932, 61.751, 1.79),
  BrightStar('Mirfak', 51.081, 49.861, 1.79),
  BrightStar('Wezen', 107.098, -26.393, 1.83),
  BrightStar('Sargas', 264.330, -42.998, 1.84),
  BrightStar('Kaus Australis', 276.043, -34.385, 1.85),
  BrightStar('Avior', 125.628, -59.510, 1.86),
  BrightStar('Alkaid', 206.885, 49.313, 1.86),
  BrightStar('Menkalinan', 89.882, 44.947, 1.90),
  BrightStar('Atria', 252.166, -69.028, 1.91),
  BrightStar('Alhena', 99.428, 16.399, 1.92),
  BrightStar('Peacock', 306.412, -56.735, 1.94),
  BrightStar('Polaris', 37.954, 89.264, 1.98),
  BrightStar('Alphard', 141.897, -8.659, 1.98),
  BrightStar('Hamal', 31.793, 23.462, 2.00),
  BrightStar('Diphda', 10.897, -17.987, 2.04),
  BrightStar('Nunki', 283.816, -26.297, 2.05),
  BrightStar('Menkent', 211.671, -36.370, 2.06),
  BrightStar('Alpheratz', 2.097, 29.090, 2.06),
  BrightStar('Kochab', 222.676, 74.156, 2.08),
  BrightStar('Rasalhague', 263.734, 12.560, 2.08),
  BrightStar('Saiph', 86.939, -9.670, 2.09),
  BrightStar('Denebola', 177.265, 14.572, 2.14),
  BrightStar('Algol', 47.042, 40.956, 2.12),
  BrightStar('Mizar', 200.981, 54.925, 2.23),
  BrightStar('Sadr', 305.557, 40.257, 2.23),
  BrightStar('Mintaka', 83.002, -0.299, 2.23),
  BrightStar('Enif', 326.046, 9.875, 2.38),
  BrightStar('Scheat', 345.944, 28.083, 2.42),
  BrightStar('Markab', 346.190, 15.205, 2.48),
];
