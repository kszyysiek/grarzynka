// Pudełko ESP32 (box-v2-flush od użytkownika) przerobione pod siatkę otworów płyty (Ø3, raster 12 mm).
// Oryginał: 2 otwory Ø3 w dnie co 30 mm (nie trafiają w raster 12). Tu: zaślepione i nowe co 24 mm.
src = "modele/esp32_box_v2_flush_oryginal.stl";
off = [68.1, 85.55, 0];          // przesunięcie oryginału do (0,0,0)
floor_t = 1.0;                   // grubość dna przy otworach
old = [[16.5, 13], [16.5, 43]];
new = [[16.55, 28.12-12], [16.55, 28.12+12]];   // raster 24 = 2 × 12 mm, symetrycznie do okna 6×6
$fn = 40;
difference(){
  union(){
    translate(off) import(src);
    for(p=old) translate([p[0], p[1], 0]) cylinder(d=3.6, h=floor_t);
  }
  for(p=new) translate([p[0], p[1], -1]) cylinder(d=3.2, h=floor_t+2);
}
