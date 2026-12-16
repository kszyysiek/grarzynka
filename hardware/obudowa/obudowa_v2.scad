// v2: styl "ramka + płyta + garb" (jak Raspberry_PI_7_Inch_Screen)
// Ekran OSOYOO 7" DSI, Pi 5 + Waveshare UPS HAT (E) 4x21700, 5 modułów radiowych.
// part: "preview" | "frame" | "plate" | "hump"
part = "preview";
explode = 0;        // rozsunięcie części w podglądzie
show_comp = true;
show_hump = true;   // ukryj garb, żeby zobaczyć wnętrze

$fn = 36;
// ---------- ekran ----------
dW = 192.96; dH = 110.76;
dT = 10 + 3.4;      // ekran z płytką (10) + dystans do płyty (3.4)
aaL = 19.56; aaT = 11.56; aaB = 13.56;
// ---------- ramka ----------
fw  = 5;            // ścianka ramki (śruby M2.5 od tyłu)
lip = 2;            // rant nachodzący na czarną ramkę szkła
lipT = 1.6;
fW = dW + 0.6 + 2*fw;  fH = dH + 0.6 + 2*fw;  fD = lipT + dT;
fr = 4;
// ---------- tył ekranu (wg rysunku OSOYOO, widok od tyłu: x od lewej, y od góry) ----------
disp_m3   = [[32.0,20.9],[158.3,20.9],[32.0,87.0],[158.3,87.0]];   // otwory M3 ekranu (rozstaw 126.3 x 66.1)
spacer_h  = 3.4;   // dystans między płytą a ekranem (śruby E1–E4)
disp_fpc  = [31, 42, 20, 110.76-42-40];  // okno A (zmierzone: 31..51 od lewej, 42 od góry, 40 od dołu)
disp_usb  = [56, 85.6, 18, 24];   // okno B USB (zmierzone: 56..74 od lewej)  // okno na port USB ekranu – od gniazda do dolnej krawędzi (miejsce na wtyczkę)
usb_notch = [56, 18, 7.6];       // wycięcie w dolnej ściance ramki: x od lewej (widok od tyłu), szer., głęb. od tyłu
rail_h    = 3;                   // kanał pod pakietem na taśmę i przewody
function dpos(x,y) = [fw+0.3+x, fw+0.3+dH-y];
// ---------- płyta ----------
pT = 3;
// ---------- garb ----------
hW = 172; hH = 88; hD = 64; hw = 2.2; hr = 8;
hX = (fW - hW)/2; hY = (fH - hH)/2;          // pozycja garbu na płycie
// wnętrze garbu (lokalne): x 0..hW-2hw, y 0..hH-2hw
// pakiet Pi5+UPS na boku: 88 (x) x 72 (y) x 56 (z)
st = [4, 6, 0]; stS = [88, 72, 56];
// anteny SMA
sma_top   = [[30,"2.4 Zigbee"],[95,"868 LoRa"],[150,"2.4 ESP32"]];   // x na górnej ściance
sma_right = [[68,"433 CC1101"],[22,"2.4 nRF24"]];                    // y na prawej ściance
sma_z = 34;

module rrect(w,h,d,r){ hull() for(x=[r,w-r]) for(y=[r,h-r]) translate([x,y,0]) cylinder(r=r,h=d); }
module rdome(w,h,d,r){ // prostopadłościan z zaokrąglonym dachem
  hull(){ for(x=[r,w-r]) for(y=[r,h-r]){ translate([x,y,0]) cylinder(r=r,h=d-r); translate([x,y,d-r]) sphere(r=r); } }
}
module hexgrid(w,h,d=10,s=6,g=1.6){
  dx = s+g; dy = (s+g)*0.866;
  intersection(){ cube([w,h,d]);
    for(j=[0:ceil(h/dy)]) for(i=[0:ceil(w/dx)]) translate([i*dx+(j%2)*dx/2, j*dy, 0]) rotate(30) cylinder(d=s/0.866,h=d,$fn=6); }
}

// ================= MOCOWANIA =================
// Płytki radiowe nie mają otworów -> dociski: słupek M2.5 przy każdym rogu + podkładka poszerzona M2.5 (Ø8, DIN 9021)
// [x, y, dł. X, szer. Y, wysokość spodu płytki nad płytą] (współrzędne wnętrza garbu)
plate_boards = [ [104, 10, 23, 60, 10],    // LoRa Wireless Stick (pionowo, piny w dół)
                 [133, 12, 28, 55, 10] ];  // ESP32-WROOM-32U DevKit (pionowo, piny w dół)
// płytki podwieszone pod dachem garbu: [x, y, dł. X, szer. Y, odstęp od dachu]
roof_boards  = [ [102,  8, 58, 20, 4],     // Sonoff ZBDongle-E (płytka bez obudowy)
                 [104, 32, 28, 15, 4],     // CC1101
                 [104, 54, 41, 16, 4] ];   // nRF24L01 PA+LNA
cp_off = 2.6;  cp_d = 5;  pcb = 1.6;
function corner_posts(b) = b[2] > b[3]
  ? [[b[0]-cp_off,b[1]],[b[0]-cp_off,b[1]+b[3]],[b[0]+b[2]+cp_off,b[1]],[b[0]+b[2]+cp_off,b[1]+b[3]]]
  : [[b[0],b[1]-cp_off],[b[0]+b[2],b[1]-cp_off],[b[0],b[1]+b[3]+cp_off],[b[0]+b[2],b[1]+b[3]+cp_off]];
function corner_pads(b) = [[b[0],b[1]],[b[0]+b[2]-3,b[1]],[b[0],b[1]+b[3]-3],[b[0]+b[2]-3,b[1]+b[3]-3]];
// opaski (pałąki) na pakiet Pi+UPS: [noga x0, noga x1, stopka x0, stopka x1] w układzie pakietu
straps = [[10,16, 2,10], [72,78, 78,86]];
strap_post_h = 10;
function strap_holes() = [ for(t=straps) for(y=[-2.9, stS[1]+2.8]) [st[0]+(t[2]+t[3])/2, st[1]+y] ];
// ucha garbu (śruby M3 od zewnątrz w wkładki w płycie)
plate_spacers = false;  // false = płyta płaska od spodu + luźne tulejki (tak jest wydrukowane)
ear_x = [22, 86, 150]; ear_l = 9; ear_w = 11; ear_z = plate_spacers ? 0 : 5; ear_t = 4;
function ear_pos() = [ for(x=ear_x) for(y=[-ear_l/2, hH+ear_l/2]) [x,y] ];

// ================= RAMKA =================
frame_screws = [[fw/2+0.3,fH*0.25],[fw/2+0.3,fH*0.75],[fW-fw/2-0.3,fH*0.25],[fW-fw/2-0.3,fH*0.75],
                [fW*0.2,fw/2+0.3],[fW*0.4,fw/2+0.3],[fW*0.6,fw/2+0.3],[fW*0.8,fw/2+0.3],
                [fW*0.2,fH-fw/2-0.3],[fW*0.4,fH-fw/2-0.3],[fW*0.6,fH-fw/2-0.3],[fW*0.8,fH-fw/2-0.3]];
module frame(){
  difference(){
    rrect(fW,fH,fD,fr);
    translate([fw,fw,lipT]) cube([dW+0.6,dH+0.6,fD]);                 // gniazdo ekranu
    translate([fw+lip,fw+lip,-1]) cube([dW+0.6-2*lip,dH+0.6-2*lip,lipT+2]); // okno
    for(p=frame_screws) translate([p[0],p[1],fD-10]) cylinder(d=2.2,h=11); // M2.5 pilot
  }
}

// ================= PŁYTA =================
plate_cut = 130;      // płyta: linia podziału druku + jaskółcze ogony
dt_y = [22, 60, 98];  // pozycje jaskółczych ogonów
// siatka otworów montażowych pod garbem (zamiast słupków)
grid_d = 3;              // średnica otworu
grid_p = 12;           // rozstaw
grid_checker = false;  // true = szachownica (co drugi otwór)
grid_margin = 5;       // odstęp od ścianek garbu
function in_rect(x,y,r,m) = x > r[0]-m && x < r[0]+r[2]+m && y > r[1]-m && y < r[1]+r[3]+m;
function win_rect(w) = let(c=dpos(w[0],w[1]+w[3])) [c[0],c[1],w[2],w[3]];
function grid_ok(x,y) =
     !in_rect(x,y,win_rect(disp_fpc),2.5) && !in_rect(x,y,win_rect(disp_usb),2.5)
  && min([for(h=disp_m3) let(c=dpos(h[0],h[1])) norm([x-c[0],y-c[1]])]) > 7
  && abs(x-plate_cut) > 4
  && min([for(t=dt_y) (x>plate_cut-2 && x<plate_cut+11) ? abs(y-t) : 99]) > 9;
function grid_holes() = let(cx=hX+hW/2, cy=hY+hH/2,
    x0=hX+hw+grid_margin, x1=hX+hW-hw-grid_margin, y0=hY+hw+grid_margin, y1=hY+hH-hw-grid_margin)
  [ for(i=[-20:20]) for(j=[-20:20])
      let(x=cx+i*grid_p, y=cy+j*grid_p)
      if(x>x0 && x<x1 && y>y0 && y<y1 && (!grid_checker || (i+j)%2==0) && grid_ok(x,y)) [x,y] ];

module plate(){
  difference(){
    union(){
      rrect(fW,fH,pT,fr);
      if(plate_spacers){
        // od strony ekranu: dystanse pod śruby ekranu E1–E4
        for(h=disp_m3) let(c=dpos(h[0],h[1])) translate([c[0],c[1],-spacer_h]) cylinder(d=7, h=spacer_h+0.01);
        // od strony ekranu: słupki pod wkładki M3 garbu
        for(e=ear_pos()) translate([hX+e[0], hY+e[1], -spacer_h]) cylinder(d=8, h=spacer_h+0.01);
      } else {
        // od strony garbu: słupki Ø8 h5 pod wkładki M3 garbu
        for(e=ear_pos()) translate([hX+e[0], hY+e[1], pT-0.01]) cylinder(d=8, h=ear_z+0.01);
      }
    }
    // wkładki M3 garbu
    if(plate_spacers) for(e=ear_pos()) translate([hX+e[0], hY+e[1], -spacer_h+1]) cylinder(d=4.2, h=spacer_h+pT);
    else for(e=ear_pos()) translate([hX+e[0], hY+e[1], pT+ear_z-5.5]) cylinder(d=4.2, h=6);
    // siatka otworów Ø3 / 12
    for(g=grid_holes()) translate([g[0],g[1],-1]) cylinder(d=grid_d, h=pT+2, $fn=24);
    // śruby do ramki (stożkowe M2.5)
    for(p=frame_screws) translate([p[0],p[1],-1]){ cylinder(d=2.8,h=pT+2); translate([0,0,pT-0.4]) cylinder(d1=2.8,d2=5.4,h=1.41); }
    // okno A (taśma)
    let(c=dpos(disp_fpc[0],disp_fpc[1]+disp_fpc[3])) translate([c[0],c[1],-1]) rrect(disp_fpc[2],disp_fpc[3],pT+2,2);
    // okno B (USB ekranu)
    let(c=dpos(disp_usb[0],disp_usb[1]+disp_usb[3])) translate([c[0],c[1],-1]) rrect(disp_usb[2],disp_usb[3],pT+2,2);
    // śruby M3 do ekranu (łeb stożkowy od strony garbu) + dystans 3.4 mm
    for(h=disp_m3) let(sh=plate_spacers?spacer_h:0, c=dpos(h[0],h[1])) translate([c[0],c[1],-sh-1]){ cylinder(d=3.4,h=sh+pT+2); translate([0,0,sh+pT+1-1.6]) cylinder(d1=3.4,d2=6.6,h=1.61); }
  }
}
echo(str("Siatka: ", len(grid_holes()), " otworów"));

// ---- kratownica garbu (prototyp – mniej materiału) ----
lattice = true;       // ażurowe ścianki i dach
lat_p = 14;           // rozstaw oczek
lat_bar = 2.4;        // szerokość belki
lat_band = 7;         // pełny pas przy płycie
usb_lan = [hw+8, 50, 35, 19];   // [x od lewej (widok od tyłu), szer., z od płyty, wys.]
ups_win = [hw+st[0]+20, hw+st[1]+34.5, 50, 19];   // okno w dachu: x, y, szer., wys.
module lattice2d(p0, p1){   // romby 45° (drukują się bez podpór)
  a = lat_p/2 - lat_bar*0.7071;
  intersection(){
    translate(p0) square([p1[0]-p0[0], p1[1]-p0[1]]);
    for(i=[-1:ceil(p1[0]/lat_p)+1], j=[-1:ceil(p1[1]/lat_p)+1], o=[0,0.5])
      translate([(i+o)*lat_p, (j+o)*lat_p]) rotate(45) square(a*1.4142, center=true);
  }
}
module rrect_xz(w,t,h,r){ translate([0,t,0]) rotate([90,0,0]) linear_extrude(t) hull() for(x=[r,w-r], z=[r,h-r]) translate([x,z]) circle(r=r); }
module roof_keep(){   // pełne miejsca w dachu: słupki płytek i docisk pakietu
  translate([hw,hw]) for(b=roof_boards){ for(p=corner_posts(b)) translate(p) circle(d=cp_d+5); for(p=corner_pads(b)) translate(p-[1,1]) square(5); }
  translate([hw+st[0]+17, hw+st[1]+17]) square([56, 10]);
  translate([ups_win[0]-3, ups_win[1]-3]) square([ups_win[2]+6, ups_win[3]+6]);   // ramka okna UPS
}

// ================= GARB =================
module hump(){
  iW = hW-2*hw; iH = hH-2*hw;
  difference(){
    rdome(hW,hH,hD,hr);
    translate([hw,hw,-0.01]) rdome(iW,iH,hD-hw,hr-hw);
    if(lattice){
      // kratownica: ścianki dolna/górna (płaszczyzna XZ)
      for(y=[-1, hH-hw-1]) translate([0, y+hw+2, 0]) rotate([90,0,0])
        linear_extrude(hw+4) lattice2d([hr+2, lat_band], [hW-hr-2, hD-hr-2]);
      // ścianki lewa/prawa (płaszczyzna YZ)
      for(x=[-1, hW-hw-1]) translate([x, 0, 0]) rotate([90,0,90])
        linear_extrude(hw+2) lattice2d([hr+2, lat_band], [hH-hr-2, hD-hr-2]);
      // dach
      translate([0,0,hD-hw-1]) linear_extrude(hw+2) difference(){
        lattice2d([hr+2, hr+2], [hW-hr-2, hH-hr-2]);
        roof_keep();
      }
    } else {
      translate([-1, hw+st[1]+48, hw+3]) rrect(hw+2+20, 22, 51, 2);
      translate([hw+st[0]+8, hw+st[1]+54, hD-hw-12]) hexgrid(72, 20, 20);
    }
    // USB + LAN: górna ścianka, prawy górny róg patrząc na ekran (= lewy w widoku od tyłu)
    translate([usb_lan[0], hH-hw-1, usb_lan[2]]) rrect_xz(usb_lan[1], hw+2, usb_lan[3], 3);
    // dach: okno na porty UPS (USB-C ładowanie, włącznik)
    translate([ups_win[0], ups_win[1], hD-hw-1]) rrect(ups_win[2], ups_win[3], hw+12, 2);
  }
  // ucha do przykręcenia od zewnątrz (M3 w wkładki w płycie), z klinem pod druk
  for(e=ear_pos()) translate([e[0], e[1], 0]) {
    sgn = e[1] < 0 ? -1 : 1;
    difference(){
      union(){
        // ucho pełne od płyty (z=0) – stoi na płycie, słupek G wchodzi w kieszeń od spodu
        translate([-ear_w/2, -ear_l/2 - (sgn>0 ? 1.5 : 0), 0]) cube([ear_w, ear_l+1.5, ear_z+ear_t]);
        // klin
        translate([-ear_w/2, sgn<0 ? ear_l/2+1.5 : -ear_l/2-1.5, ear_z+ear_t-0.01]) rotate([0,90,0])
          linear_extrude(ear_w) polygon(sgn<0 ? [[0,0],[0,-ear_l],[-ear_l,0]] : [[0,0],[0,ear_l],[-ear_l,0]]);
      }
      translate([0,0,-1]) cylinder(d=3.4, h=40);
      if(ear_z>0) translate([0,0,-0.01]) cylinder(d=8.6, h=ear_z+0.3);   // kieszeń na słupek G
      translate([0,0,ear_z+ear_t]) cylinder(d=6.5, h=40);   // miejsce na łeb
    }
  }
  // płytki podwieszone pod dachem: słupki M2.5 + podkładki
  translate([hw,hw,0]) for(b=roof_boards){
    top = hD-hw;
    for(p=corner_posts(b)) translate([p[0],p[1],top-b[4]-pcb]) difference(){
      cylinder(d=cp_d, h=b[4]+pcb+0.5); translate([0,0,-1]) cylinder(d=2.2,h=8); }
    for(p=corner_pads(b)) translate([p[0],p[1],top-b[4]]) cube([3,3,b[4]+0.5]);
  }
  // docisk pakietu od dachu
  translate([hw+st[0]+20, hw+st[1]+20, rail_h+stS[2]+0.5]) cube([50,4,hD-hw-rail_h-stS[2]]);
}

// ================= OPASKA PAKIETU (drukuj 2 szt.) =================
module strap(i=0){
  t = straps[i]; topz = rail_h+stS[2]+0.2; th = 1.8;
  difference(){
    union(){
      translate([t[0], -2.2, topz]) cube([t[1]-t[0], stS[1]+4.4, th]);            // belka
      for(y=[-2.2, stS[1]+0.2]) translate([t[0], y, strap_post_h]) cube([t[1]-t[0], 2, topz+th-strap_post_h]); // nogi
      for(b=[[-5.4,-0.2],[stS[1]+0.2,stS[1]+5.4]])                                  // stopki
        translate([min(t[0],t[2]), b[0], strap_post_h]) cube([max(t[1],t[3])-min(t[0],t[2]), b[1]-b[0], 3]);
    }
    for(y=[-2.9, stS[1]+2.8]) translate([(t[2]+t[3])/2, y, strap_post_h-1]) cylinder(d=2.8,h=5);
  }
}

// ================= ELEKTRONIKA (podgląd) =================
module electronics(){
  // ekran
  color([0.06,0.06,0.07]) translate([fw+0.3,fw+0.3,lipT]) cube([dW,dH,10]);
  color([0.25,0.5,0.9]) translate([fw+0.3+aaL,fw+0.3+aaB,lipT-0.2]) cube([dW-2*aaL,dH-aaT-aaB,0.4]);
  color([0.15,0.15,0.15]) translate([fw+40,fw+20,lipT+10]) cube([110,70,3]);
  // pakiet (lokalnie w garbie)
  translate([hX+hw, hY+hw, fD+pT+explode]) {
    translate(st+[0,0,rail_h]){
      color([0.12,0.12,0.12]) cube([88,44,56]);
      for(i=[0,1]) for(j=[0,1]) color([0.85,0.3,0.1]) translate([9,11+i*22,12+j*22]) rotate([0,90,0]) cylinder(d=21,h=70);
      color([0.1,0.3,0.7]) translate([0,44,0]) cube([88,1.6,56]);
      color([0.7,0.7,0.7]) translate([30,45.6,44]) cube([15,7,12]);
      color([0.1,0.55,0.25]) translate([1,54,0]) cube([85,1.6,56]);
      color([0.6,0.6,0.62]) translate([1,55.6,2]) cube([21,16,52]);
      color([0.3,0.3,0.32]) translate([30,55.6,12]) cube([40,9,30]);
    }
    // opaski
    color([0.95,0.6,0.1]) for(i=[0,1]) translate(st) strap(i);
    // radia na płycie
    cols = [[0.1,0.1,0.1],[0.15,0.15,0.2]];
    for(i=[0:len(plate_boards)-1]) let(b=plate_boards[i]) {
      color(cols[i]) translate([b[0],b[1],b[4]]) cube([b[2],b[3],pcb+6]);
      color([0.8,0.8,0.8]) for(p=corner_posts(b)) translate([p[0],p[1],b[4]+pcb]) cylinder(d=8,h=0.8);
    }
    // radia pod dachem
    rcols = [[0.1,0.55,0.2],[0.1,0.35,0.6],[0.1,0.1,0.1]];
    for(i=[0:len(roof_boards)-1]) let(b=roof_boards[i]) {
      color(rcols[i]) translate([b[0],b[1],hD-hw-b[4]-pcb-4]) cube([b[2],b[3],pcb+4]);
    }
  }
  // anteny
  translate([hX, hY, fD+pT+2*explode]) {
    for(s=sma_top) translate([hw+s[0], hH, sma_z]) rotate([-90,0,0]) { color("gold") cylinder(d=6.3,h=8); color([0.1,0.1,0.1]) translate([0,0,8]) cylinder(d=9,h=s[1]=="868 LoRa"?95:75); }
    for(s=sma_right) translate([hW, hw+s[0], sma_z]) rotate([0,90,0]) { color("gold") cylinder(d=6.3,h=8); color([0.1,0.1,0.1]) translate([0,0,8]) cylinder(d=s[1]=="433 CC1101"?10:9,h=s[1]=="433 CC1101"?100:75); }
  }
}

// ================= PODZIAŁ NA 2 CZĘŚCI (mniejszy stół) =================
frame_cut = fW/2;     // ramka: cięcie na środku + kołki ustalające
pin_d = 2.0;          // otwór na kołek z filamentu 1.75 mm (lub pręt 2 mm)
clr = 0.15;           // luz na połączeniu
module dt_region(extra=0){   // obszar lewej części płyty
  translate([-1,-1,-10]) cube([plate_cut+1+extra, fH+2, 60]);
  for(y=dt_y) translate([plate_cut,y,-10]) linear_extrude(60)
    offset(delta=extra) polygon([[-1,-4],[0,-4],[8,-6.5],[8,6.5],[0,4],[-1,4]]);
}
module frame_pins(){
  for(y=[fw/2+0.3, fH-fw/2-0.3]) translate([frame_cut-8, y, fD/2+lipT/2]) rotate([0,90,0]) cylinder(d=pin_d+0.2, h=16);
}
module frame_L(){ difference(){ intersection(){ frame(); translate([-1,-1,-1]) cube([frame_cut+1, fH+2, 50]); } frame_pins(); } }
module frame_R(){ translate([-frame_cut,0,0]) difference(){ intersection(){ frame(); translate([frame_cut,-1,-1]) cube([fW, fH+2, 50]); } frame_pins(); } }
module plate_L(){ intersection(){ plate(); dt_region(-clr/2); } }
module plate_R(){ translate([-plate_cut,0,0]) difference(){ plate(); dt_region(clr/2); } }


// ================= KOSZYK NA CAŁĄ RAMKĘ + TYLNY DEKIEL =================
// Ścianka ażurowa po obwodzie płyty (fW × fH), przykręcana śrubami R1–R12 przez płytę do ramki.
// Dekiel płaski na całą powierzchnię, przykręcany na końcu do słupków u góry ścianki.
cH = 64;              // wysokość ścianki nad płytą
ci = 5.8;             // koszyk cofnięty od krawędzi płyty – stare śruby R1–R12 zostają na zewnątrz
g_pos = [ for(e=ear_pos()) [hX+e[0], hY+e[1]] ];   // tulejki G (wkładki M3) na płycie
g_use = [ for(g=g_pos) if(!(g[0]>150 && g[1]>fH/2)) g ];   // bez prawej górnej (pod pakietem Pi)
cw = 2.2;             // grubość ścianki
c_band_b = 8;         // pełny pas na dole
c_band_t = 7;         // pełny pas u góry
c_boss_d = 7.5; c_boss_h = 6; g_foot_h = ear_z+4;     // stopki pod śruby R (M2.5 ~16 mm przez stopkę+płytę do ramki)
lid_post_d = 8; lid_post_h = 10; // słupki pod dekiel (pilot Ø2.2 – wkręt M2.5)
lid_posts = [ for(x=[ci+5, fW/2-9, fW/2+20, fW-ci-5]) for(y=[ci+5, fH-ci-5]) if(!(x==fW-ci-5 && y==fH-ci-5)) [x,y] ];   // bez prawego górnego – tam otwór USB/LAN Pi
lid_t = 2.6; lid_border = 9;
lid_txt = "KOSMENDA"; lid_txt_box = [20, fH/2-11, 92, 22]; lid_txt_h = 0.8;   // tabliczka z napisem (lewa połowa dekla)
lid_cut = 130; lid_dt_y = [22, 55, 104];
// ================= v4: UKŁAD WNĘTRZA (widok od tyłu: x od lewej, y od dołu) =================
// Ściany pełne (powietrze: siatka Ø3 w płycie od spodu + krata w deklu). Na ścianach mocowania płytek i otwory.
// ściany: 0=dolna(y=0) 1=górna(y=fH) 2=lewa(x=0) 3=prawa(x=fW);  u = współrzędna wzdłuż ściany (x dla 0/1, y dla 2/3)
c_solid = true;
// pakiet Pi+UPS stoi na boku (płytki pionowo), Pi od strony górnej ściany, USB/LAN Pi w prawą ścianę
stk = [106, 37, 0]; stkS = [88, 72, 56];            // ZAŁOŻENIE ze zdjęć – do sprawdzenia linijką
// prowadnice (wsuwane od góry) na płytki bez otworów: [ściana, u początku płytki, dł. płytki, z spodu, wys., nazwa]
off_w = 10; slot_w = 2.0; slot_d = 1.6; rl_cl = 0.3;
wall_boards = [ [0,  84, 58, 14, 20, "Sonoff ZBDongle-E"],
                [0, 144, 41, 14, 16, "nRF24L01 PA+LNA"],
                [2,  46, 28, 20, 15, "CC1101 433"] ];
// ESP32 DevKit (38 pin, bez pudełka) na dolnej ścianie, wsuwany od góry; elementy do ściany, piny do środka
// [u początku (strona USB), dł., z spodu, wys.]  luz większy, bo klony mają 54–56 × 27–29 mm
esp_dk = [12, 55, 14, 28]; esp_cl = 0.8; esp_sd = 2.4;
esp_off = 16;   // odstęp płytki od ściany – ok. 12 mm powietrza za elementami (chłodzenie)
// LilyGO T3 na górnej ścianie: płytka 64.5×27, 2 otwory Ø2 na końcu bez USB, USB w lewą ścianę
lily = [20, 13, 12];                 // u początku (strona USB), z spodu, odsunięcie od ściany
lily_holes = [ [lily[0]+64.47-2.56, lily[1]+29-3.41], [lily[0]+64.47-2.56, lily[1]+29-25.56] ];
// otwory w ścianach: [ściana, u0, z0, szer., wys.]
c_ports = [ [3, stk[1]+53, 4, 21.6, 54] ];      // USB + LAN Pi (prawa ściana); boczne USB ESP32/LilyGO usunięte
// okno w deklu nad gniazdami UPS (USB-C ładowanie, 5V OUT, włącznik) – patrzą w górę
lid_win = [116, 76, 50, 20];
// Pi stoi na boku płytką do górnej ściany -> przykręcane przez górną ścianę (rozstaw otworów Pi 58 × 49)
// u = x otworu, z = wysokość nad płytą. Pi: x stk+1..stk+86, USB/LAN po prawej, spód płytki na z = pi_z0
pi_z0 = 0;
pi_wall = [ for(dx=[3.5, 61.5]) for(dz=[3.5, 52.5]) [stk[0]+1+dx, pi_z0+dz] ];
pi_boss_l = (fH-ci-cw) - (stk[1]+54+1.6);   // od ściany do płytki Pi (tulejka opiera się o płytkę)

module wbox(w,u0,u1,n0,n1,z0,z1){
  if(w==0) translate([u0, ci+cw+n0, z0]) cube([u1-u0, n1-n0, z1-z0]);
  if(w==1) translate([u0, fH-ci-cw-n1, z0]) cube([u1-u0, n1-n0, z1-z0]);
  if(w==2) translate([ci+cw+n0, u0, z0]) cube([n1-n0, u1-u0, z1-z0]);
  if(w==3) translate([fW-ci-cw-n1, u0, z0]) cube([n1-n0, u1-u0, z1-z0]);
}
module wcyl(w,u,z,n0,n1,d){   // walec prostopadły do ściany, z klinem 45° pod spodem (druk bez podpór)
  hull(){
    wbox_c(w,u,z,n0,n1,d);
    wbox(w, u-0.3, u+0.3, n0, n1, z-d/2-d/2, z-d/2-d/2+0.3);
  }
}
module wbox_c(w,u,z,n0,n1,d){
  if(w==0) translate([u, ci+cw+n0, z]) rotate([-90,0,0]) cylinder(d=d, h=n1-n0);
  if(w==1) translate([u, fH-ci-cw-n0, z]) rotate([90,0,0]) cylinder(d=d, h=n1-n0);
  if(w==2) translate([ci+cw+n0, u, z]) rotate([0,90,0]) cylinder(d=d, h=n1-n0);
  if(w==3) translate([fW-ci-cw-n0, u, z]) rotate([0,-90,0]) cylinder(d=d, h=n1-n0);
}
module wport(w,u0,z0,wd,ht){
  r=2; n0=-cw-1; n1=1;
  hull() for(du=[r,wd-r], dz=[r,ht-r]) wbox_c(w,u0+du,z0+dz,n0,n1,2*r);
}
module rails(b){   // 2 słupki z rowkiem 2 mm, od płyty do góry (płytkę wsuwa się od góry)
  w=b[0]; a=b[1]; L=b[2]; zb=b[3];
  difference(){
    union(){ wbox(w, a-4-rl_cl, a+slot_d, -0.5, off_w+2, 0, cH-0.5);
             wbox(w, a+L-slot_d, a+L+4+rl_cl, -0.5, off_w+2, 0, cH-0.5); }
    wbox(w, a-rl_cl, a+slot_d+1, off_w-slot_w/2, off_w+slot_w/2, zb, cH+1);
    wbox(w, a+L-slot_d-1, a+L+rl_cl, off_w-slot_w/2, off_w+slot_w/2, zb, cH+1);
    // przód: tylko wąski ząb 1 mm, żeby nie zahaczać o złącza płytki
    wbox(w, a-rl_cl+1, a+slot_d+1, off_w+slot_w/2-0.01, off_w+3, zb, cH+1);
    wbox(w, a+L-slot_d-1, a+L+rl_cl-1, off_w+slot_w/2-0.01, off_w+3, zb, cH+1);
  }
}
module esp_rails(){   // prowadnice ESP32: ząb od środka na całej wysokości, od ściany tylko dolne 4 mm (USB i moduł przechodzą)
  w=0; a=esp_dk[0]; L=esp_dk[1]; zb=esp_dk[2]; H=esp_dk[3];
  difference(){
    union(){ wbox(w, a-4-esp_cl, a+esp_sd, -0.5, esp_off+2, 0, cH-0.5);
             wbox(w, a+L-esp_sd, a+L+4+esp_cl, -0.5, esp_off+2, 0, cH-0.5); }
    for(e=[[a-esp_cl, a+esp_sd+1], [a+L-esp_sd-1, a+L+esp_cl]]) {
      wbox(w, e[0], e[1], esp_off-slot_w/2, esp_off+slot_w/2, zb, cH+1);          // rowek
      wbox(w, e[0], e[1], 1.5, esp_off-slot_w/2+0.01, zb+4, cH+1);             // miejsce na elementy od strony ściany
    }
    wbox(w, a-4-esp_cl-1, a+0.5, 1.5, esp_off+3, zb+H/2-7, zb+H/2+7);           // przejście na wtyk USB
  }
}
module wall_mounts(){
  for(b=wall_boards) rails(b);
  esp_rails();
  for(h=lily_holes) wcyl(1, h[0], h[1], -0.5, lily[2], 6);
  for(h=pi_wall) hull(){   // tulejki pod śruby Pi (z klinem do dołu – druk bez podpór)
    wbox_c(1, h[0], h[1], -0.5, pi_boss_l, 7);
    wbox(1, h[0]-0.3, h[0]+0.3, -0.5, pi_boss_l, max(0, h[1]-7), max(0, h[1]-7)+0.3);
  }
  // podpórka LilyGO pod końcem z USB (płytka opiera się dolną krawędzią)
  difference(){
    wbox(1, lily[0]+4, lily[0]+10, -0.5, lily[2]+3, 0, lily[1]+3);
    wbox(1, lily[0]+3, lily[0]+11, lily[2]-0.2, lily[2]+1.9, lily[1], lily[1]+4);
  }
}
module wall_mount_holes(){
  for(h=lily_holes) wbox_c(1, h[0], h[1], -1.2, lily[2]+1, 1.7);
  for(h=pi_wall) { wbox_c(1, h[0], h[1], -cw-1, pi_boss_l+1, 2.9);      // przelot M2.5 do dystansu Pi
                   wbox_c(1, h[0], h[1], -cw-1, -cw+1.2, 5.6); }         // gniazdo łba od zewnątrz
}
module wall_2d(len, ports){   // kratka ściany w płaszczyźnie (wzdłuż, z)
  difference(){
    lattice2d([fr+2, c_band_b], [len-fr-2, cH-c_band_t]);
    // pełne pola przy słupkach dekla i przy podziale druku
    for(px=ports) translate([px-8, cH-lid_post_h-c_band_t-10]) square([16, 40]);
  }
}
module cage_ring(){
  posts_x = [7, fW/2-9, fW/2+9, fW-7];
  difference(){
    union(){
      difference(){
        translate([ci, ci, 0]) rrect(fW-2*ci, fH-2*ci, cH, fr);
        translate([ci+cw, ci+cw, -1]) rrect(fW-2*ci-2*cw, fH-2*ci-2*cw, cH+2, max(fr-cw, 0.5));
      }
      // stopki od środka na tulejkach G (M3 we wkładki w płycie)
      for(g=g_use) let(lo = g[1] < fH/2)
        translate([g[0]-6, lo ? ci+0.5 : g[1]-6, 0]) cube([12, lo ? g[1]+6-ci-0.5 : fH-ci-0.5-(g[1]-6), g_foot_h]);
      // słupki pod dekiel (z klinem 45° pod spodem – bez podpór)
      for(p=lid_posts) translate([p[0], p[1], cH-lid_post_h]) {
        cylinder(d=lid_post_d, h=lid_post_h);
        translate([0,0,-lid_post_d/2]) cylinder(d1=0.5, d2=lid_post_d, h=lid_post_d/2);
      }
      wall_mounts();
      for(p=lid_posts) hull(){   // łącznik słupka ze ścianką
        translate([p[0], p[1], cH-lid_post_h]) cylinder(d=4, h=lid_post_h);
        translate([p[0], p[1] < fH/2 ? ci+0.5 : fH-ci-1.5, cH-lid_post_h-4]) cube([4, 1, lid_post_h+4], center=false);
      }
    }
    // kratka (tylko gdy ściany ażurowe)
    if(!c_solid) for(y=[-1, fH-cw-1]) translate([0, y+cw+2, 0]) rotate([90,0,0]) linear_extrude(cw+4) wall_2d(fW, posts_x);
    if(!c_solid) for(x=[-1, fW-cw-1]) translate([x, 0, 0]) rotate([90,0,90]) linear_extrude(cw+2) wall_2d(fH, [fH/2]);
    // otwory na porty
    for(o=c_ports) wport(o[0], o[1], o[2], o[3], o[4]);
    // kratka w górnej ścianie między mocowaniami Pi – na wentylator Pi
    translate([0, fH-ci+1, 0]) rotate([90,0,0]) linear_extrude(cw+2)
      lattice2d([pi_wall[0][0]+6, pi_wall[0][1]+6], [pi_wall[3][0]-6, pi_wall[3][1]-6]);
    wall_mount_holes();
    // stopki G: kieszeń na tulejkę Ø8 h5 od spodu + przelot M3
    for(g=g_use) translate([g[0], g[1], -1]) { cylinder(d=8.8, h=ear_z+0.4+1); cylinder(d=3.4, h=g_foot_h+2); }
    // piloty pod wkręty dekla
    for(p=lid_posts) translate([p[0], p[1], cH-lid_post_h+0.5]) cylinder(d=2.2, h=lid_post_h);
  }
}
module cage_L(){ intersection(){ cage_ring(); translate([-1,-1,-1]) cube([fW/2+1, fH+2, cH+2]); } }
module cage_R(){ translate([-fW/2,0,0]) intersection(){ cage_ring(); translate([fW/2,-1,-1]) cube([fW/2+1, fH+2, cH+2]); } }

module lid(){
  difference(){
    translate([ci, ci, 0]) rrect(fW-2*ci, fH-2*ci, lid_t, fr);
    translate([0,0,-1]) linear_extrude(lid_t+2) difference(){
      lattice2d([ci+lid_border, ci+lid_border], [fW-ci-lid_border, fH-ci-lid_border]);
      for(p=lid_posts) translate(p) circle(d=12);
      translate([lid_cut-12, 0]) square([26, fH]);     // pełny pas przy podziale (jaskółki)
      translate([lid_win[0]-3, lid_win[1]-3]) square([lid_win[2]+6, lid_win[3]+6]);   // pełna ramka okna
      translate([lid_txt_box[0], lid_txt_box[1]]) square([lid_txt_box[2], lid_txt_box[3]]);   // pełna tabliczka pod napis
    }
    translate([lid_win[0], lid_win[1], -1]) rrect(lid_win[2], lid_win[3], lid_t+2, 2);
    for(p=lid_posts) translate([p[0], p[1], -1]) { cylinder(d=2.8, h=lid_t+2); translate([0,0,lid_t+1-1.4]) cylinder(d1=2.8, d2=5.4, h=1.41); }
  }
  // napis wypukły na zewnętrznej stronie dekla
  translate([lid_txt_box[0]+lid_txt_box[2]/2, lid_txt_box[1]+lid_txt_box[3]/2, lid_t-0.01])
    linear_extrude(lid_txt_h+0.01) resize([lid_txt_box[2]-10, 0], auto=true)
      text(lid_txt, size=12, font="Liberation Sans:style=Bold", halign="center", valign="center");
}
module lid_dt(extra=0){
  translate([-1,-1,-10]) cube([lid_cut+1+extra, fH+2, 30]);
  for(y=lid_dt_y) translate([lid_cut,y,-10]) linear_extrude(30)
    offset(delta=extra) polygon([[-1,-4],[0,-4],[8,-6.5],[8,6.5],[0,4],[-1,4]]);
}
module lid_L(){ intersection(){ lid(); lid_dt(-clr/2); } }
module lid_R(){ translate([-lid_cut,0,0]) difference(){ lid(); lid_dt(clr/2); } }


module layout_parts(){   // bryły elektroniki do podglądu układu (z = od wierzchu płyty)
  color([0.15,0.15,0.15]) translate(stk) cube([stkS[0], 44, stkS[2]]);                 // koszyk ogniw
  color([0.1,0.3,0.7]) translate(stk+[0,44,0]) cube([stkS[0], 1.6, stkS[2]]);            // UPS
  color([0.1,0.55,0.25]) translate(stk+[1,54,0]) cube([85, 1.6, 56]);                    // Pi
  color([0.7,0.7,0.72]) translate(stk+[85,55.6,2]) cube([4, 16, 52]);                    // USB/LAN Pi
  color([0.9,0.9,0.9]) translate([lid_win[0]+4, stk[1]+45.6, 50]) cube([40, 7, 6]);      // gniazda UPS
  color([0.1,0.1,0.12]) wbox(0, esp_dk[0], esp_dk[0]+esp_dk[1], esp_off-0.8, esp_off+0.8, esp_dk[2], esp_dk[2]+esp_dk[3]);   // ESP32 DevKit
  color([0.75,0.75,0.78]) wbox(0, esp_dk[0]+esp_dk[1]-19, esp_dk[0]+esp_dk[1], esp_off-0.8-3.2, esp_off-0.8, esp_dk[2]+5, esp_dk[2]+23);   // moduł WROOM-32U
  color([0.85,0.85,0.85]) wbox(0, esp_dk[0]-1, esp_dk[0]+6, esp_off-0.8-3.2, esp_off-0.8, esp_dk[2]+esp_dk[3]/2-4, esp_dk[2]+esp_dk[3]/2+4);   // USB
  color([0.9,0.75,0.2]) for(z=[esp_dk[2]+1.3, esp_dk[2]+esp_dk[3]-1.3]) wbox(0, esp_dk[0]+3, esp_dk[0]+esp_dk[1]-3, esp_off+0.8, esp_off+8.8, z-1.2, z+1.2);   // piny
  color([0.1,0.1,0.1]) translate([lily[0], fH-ci-cw-lily[2]-1.6, lily[1]]) cube([64.47, 1.6, 27]);       // LilyGO
  color([0.9,0.9,0.95]) translate([lily[0]+10, fH-ci-cw-lily[2]-1.6-4, lily[1]+6]) cube([33, 4, 19]);   // OLED
  for(b=wall_boards) color([0.1,0.45,0.2]) wbox(b[0], b[1], b[1]+b[2], off_w-0.8, off_w+0.8, b[3], b[3]+b[4]);
}
if(part=="frame") frame();
else if(part=="frame_L") frame_L();
else if(part=="frame_R") frame_R();
else if(part=="plate_L") plate_L();
else if(part=="plate_R") plate_R();
else if(part=="strap") strap(0);
else if(part=="tulejki") for(i=[0:3],j=[0:1]) translate([i*12,j*12,0]) difference(){ cylinder(d=7,h=spacer_h,$fn=48); translate([0,0,-1]) cylinder(d=3.4,h=spacer_h+2,$fn=32); }
else if(part=="plate") plate();
else if(part=="hump") hump();
else if(part=="cage") cage_ring();
else if(part=="cage_L") cage_L();
else if(part=="cage_R") cage_R();
else if(part=="lid") lid();
else if(part=="lid_L") lid_L();
else if(part=="lid_R") lid_R();
else if(part=="full") { frame(); translate([0,0,fD]) plate(); translate([0,0,fD+pT]) { cage_ring(); layout_parts(); translate([0,0,cH+30]) lid(); } }
else if(part=="layout") { color([0.35,0.45,0.2]) translate([0,0,-pT]) plate(); color([0.95,0.6,0.62]) cage_ring(); layout_parts(); }
else if(part=="cage_preview") { color([0.35,0.45,0.2]) plate(); color([0.95,0.5,0.55]) translate([0,0,pT]) cage_ring(); color([0.8,0.8,0.85,0.8]) translate([0,0,pT+cH+15]) lid(); }
else if(part=="hump_print") translate([0,hH,hD]) rotate([180,0,0]) hump();   // dachem do stołu
else rotate([90,0,0]) {
  color([0.93,0.93,0.91]) frame();
  color([0.88,0.88,0.86]) translate([0,0,fD+explode]) plate();
  if(show_hump) color([0.95,0.95,0.93]) translate([hX,hY,fD+pT+2*explode]) hump();
  if(show_comp) electronics();
}
echo(str("Części: ramka L ", frame_cut, " / P ", fW-frame_cut, " ; płyta L ", plate_cut+8, " / P ", fW-plate_cut, " (x ", fH, ")"));
echo(str("Ramka: ", fW, " x ", fH, " x ", fD, " | z płytą: ", fD+pT, " | z garbem: ", fD+pT+hD));
