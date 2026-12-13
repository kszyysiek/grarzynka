// =====================================================================
//  Kotnik / izolatka dla malych rybek – zawieszana na szybie akwarium
//  Wymiary zewnetrzne: szer. 80 mm x wys. 100 mm (glebokosc ponizej)
//  Druk 3D: pudelko stoi na dnie (otwarta gora) – bez podpor.
//           Klipsy drukowane na plasko – bez podpor.
//  Materialy: PETG (najlepiej) lub PLA. NIE uzywac ABS/zywic.
// =====================================================================

/* [Wymiary pudelka] */
szerokosc   = 80;   // mm (X)
wysokosc    = 100;  // mm (Z)
glebokosc   = 60;   // mm (Y) – jak daleko wystaje od szyby
scianka     = 1.2;  // grubosc scianek (3 linie dyszy 0.4)
dno         = 1.2;  // grubosc dna

/* [Szczeliny na wode] */
szczelina   = 1.2;  // szerokosc szczeliny – 1.0-1.2 mm zatrzyma narybek
mostek      = 1.5;  // pelny pasek miedzy szczelinami
margines    = 6;    // pelny pas przy rogach i dnie
pas_gorny   = 10;   // pelny pas u gory (sztywnosc)
kierunek    = "poziome"; // [poziome, pionowe] – poziome drukuja sie duzo szybciej
dl_szczeliny = 12;  // dlugosc szczeliny poziomej
slupek      = 2.5;  // pelny slupek miedzy szczelinami poziomymi

/* [Przegrody wewnetrzne] */
przegrody   = 0;    // 0 = jedna komora, 1 = dwie komory, 2 = trzy...

/* [Klips na szybe] */
szyba       = 6;    // grubosc szyby akwarium (4-10 mm)
luz         = 0.5;  // luz na kazdym wcisku
podniesienie = 40;  // o ile hak na szybe jest WYZEJ niz gora pudelka (4 cm)
klips_gr    = 3.0;  // grubosc klipsa
klips_szer  = 50;   // szerokosc klipsa (5 cm)
noga_wew    = 18;   // noga wewnatrz pudelka
noga_srod   = 25;   // noga miedzy pudelkiem a szyba (ponizej gory pudelka)
noga_zew    = 25;   // noga na zewnatrz akwarium
ile_klipsow = 1;

/* [Co renderowac] */
czesc = "wszystko"; // [wszystko, pudelko, klips, montaz]

$fn = 32;
e = 0.01;

// ---------------------------------------------------------------------
// Pas pionowych szczelin w plaszczyznie XZ (wycinany w scianie)
module szczeliny_pas(dl, wys, gr) {
    krok = szczelina + mostek;
    n = floor((dl + mostek) / krok);
    start = (dl - (n * krok - mostek)) / 2;
    for (i = [0 : n - 1])
        translate([start + i * krok, -e, 0])
            cube([szczelina, gr + 2 * e, wys]);
}

// Poziome szczeliny (rzedy), ten sam interfejs co szczeliny_pas
module szczeliny_poz(dl, wys, gr) {
    krokz = szczelina + mostek;
    nz = floor((wys + mostek) / krokz);
    krokx = dl_szczeliny + slupek;
    nx = floor((dl + slupek) / krokx);
    dlx = (dl + slupek) / nx - slupek;      // rozciagniete na cala dlugosc
    for (j = [0 : nz - 1], i = [0 : nx - 1])
        translate([i * (dlx + slupek), -e, j * krokz])
            cube([dlx, gr + 2 * e, szczelina]);
}

module szczeliny(dl, wys, gr) {
    if (kierunek == "poziome") szczeliny_poz(dl, wys, gr);
    else szczeliny_pas(dl, wys, gr);
}

// Szczeliny w dnie (rownolegle do Y)
module szczeliny_dno(wx, wy) {
    krok = szczelina + mostek;
    n = floor((wx + mostek) / krok);
    start = (wx - (n * krok - mostek)) / 2;
    for (i = [0 : n - 1])
        translate([start + i * krok, 0, -e])
            cube([szczelina, wy, dno + 2 * e]);
}

module pudelko() {
    hz = wysokosc - margines - pas_gorny;      // wysokosc pasa szczelin
    difference() {
        cube([szerokosc, glebokosc, wysokosc]);
        // wnetrze
        translate([scianka, scianka, dno])
            cube([szerokosc - 2 * scianka, glebokosc - 2 * scianka, wysokosc]);

        // przod (y = 0)
        translate([margines, 0, margines])
            szczeliny(szerokosc - 2 * margines, hz, scianka);
        // bok lewy (x = 0)
        translate([0, glebokosc - margines, margines]) rotate([0, 0, -90])
            szczeliny(glebokosc - 2 * margines, hz, scianka);
        // bok prawy
        translate([szerokosc - scianka, glebokosc - margines, margines]) rotate([0, 0, -90])
            szczeliny(glebokosc - 2 * margines, hz, scianka);
        // dno
        translate([margines, margines, 0])
            szczeliny_dno(szerokosc - 2 * margines, glebokosc - 2 * margines);
        // tyl (y = glebokosc) – tez paskowany dookola
        translate([margines, glebokosc - scianka, margines])
            szczeliny(szerokosc - 2 * margines, hz, scianka);
    }
    // przegrody (tez z szczelinami)
    if (przegrody > 0) {
        komora = (szerokosc - 2 * scianka - przegrody * scianka) / (przegrody + 1);
        for (k = [1 : przegrody]) {
            x0 = scianka + k * komora + (k - 1) * scianka;
            difference() {
                translate([x0, scianka - e, dno - e])
                    cube([scianka, glebokosc - 2 * scianka + 2 * e, wysokosc - dno + e]);
                translate([x0, glebokosc - margines, margines]) rotate([0, 0, -90])
                    szczeliny(glebokosc - 2 * margines, hz, scianka);
            }
        }
    }
}

// Klips schodkowy: na dole hak na tylna scianke pudelka,
// 4 cm wyzej hak na szybe. Profil w XY, wyciagniety w Z – druk na plasko.
//  v = 0 -> gora pudelka,  v = podniesienie -> gorna krawedz szyby
module klips() {
    g1 = scianka + luz;          // szczelina na scianke pudelka
    g2 = szyba + luz;            // szczelina na szybe
    uM = klips_gr + g1;          // poczatek nogi srodkowej
    uZ = uM + klips_gr + g2;     // poczatek nogi zewnetrznej
    h  = podniesienie;
    linear_extrude(klips_szer) {
        // mostek nad scianka pudelka
        square([uM + e, klips_gr]);
        // noga wewnatrz pudelka
        translate([0, -noga_wew]) square([klips_gr, noga_wew + e]);
        // noga srodkowa: od dolu (przy pudelku) az nad szybe
        translate([uM, -noga_srod]) square([klips_gr, noga_srod + h + klips_gr]);
        // mostek nad szyba
        translate([uM, h]) square([uZ + klips_gr - uM, klips_gr]);
        // noga zewnetrzna
        translate([uZ, h - noga_zew]) square([klips_gr, noga_zew + e]);
        // male zgrubienia na koncach nog (lepiej trzyma)
        translate([klips_gr, -noga_wew + 3]) circle(r = 0.6);
        translate([uZ, h - noga_zew + 3]) circle(r = 0.6);
    }
}

module montaz() {
    color("SteelBlue") pudelko();
    y0 = glebokosc - scianka - luz / 2 - klips_gr;
    for (x = [(szerokosc - klips_szer) / 2])
        color("Orange") translate([x, y0, wysokosc]) rotate([90, 0, 90]) klips();
    // szyba akwarium (tylko podglad)
    color("LightCyan", 0.35)
        translate([-30, glebokosc + klips_gr + luz, wysokosc + podniesienie - 160])
            cube([szerokosc + 60, szyba, 160]);
}

if (czesc == "pudelko") pudelko();
else if (czesc == "montaz") montaz();
else if (czesc == "klips") klips();
else {
    pudelko();
    for (i = [0 : ile_klipsow - 1])
        translate([szerokosc + 15, i * 45, 0])
            klips();
}
