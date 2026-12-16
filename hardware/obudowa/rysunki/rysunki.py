"""Rysunki techniczne (2D, wymiary w mm) ramki i płyty – wartości liczone z parametrów obudowa_v2.scad."""
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, Rectangle, Circle
from matplotlib.backends.backend_pdf import PdfPages
import os

OUT = os.path.dirname(os.path.abspath(__file__))

# ---- parametry (jak w obudowa_v2.scad) ----
dW, dH = 192.96, 110.76
spacer = 3.4
fw, lip, lipT, dT = 5, 2, 1.6, round(10 + spacer, 2)
fW, fH, fD = dW + 0.6 + 2*fw, dH + 0.6 + 2*fw, round(lipT + dT, 2)
fr = 4
pT = 3
off = fw + 0.3                       # krawędź ekranu względem krawędzi ramki/płyty
def dpos(x, y): return (off + x, off + dH - y)   # rysunek ekranu (od lewej / od góry) -> płyta

frame_screws = [(fw/2+0.3, fH*0.25), (fw/2+0.3, fH*0.75), (fW-fw/2-0.3, fH*0.25), (fW-fw/2-0.3, fH*0.75)] + \
               [(fW*k, fw/2+0.3) for k in (0.2, 0.4, 0.6, 0.8)] + [(fW*k, fH-fw/2-0.3) for k in (0.2, 0.4, 0.6, 0.8)]
disp_m3 = [(32.0, 20.9), (158.3, 20.9), (32.0, 87.0), (158.3, 87.0)]
fpc = (31, 42, 20, 110.76-42-40)       # x od lewej, y od góry, szer., wys. (widok od tyłu)
usb = (56, 85.6, 18, 24)
usb_notch = (56, 18, 7.6)
hW, hH = 172, 88
hX, hY = (fW-hW)/2, (fH-hH)/2
ears = [(hX+x, hY+y) for x in (22, 86, 150) for y in (-4.5, hH+4.5)]
plate_cut = 130
dt_y = [22, 60, 98]
grid_d, grid_p, grid_margin, hw = 3, 12, 5, 2.2
def win_rect(w): c = dpos(w[0], w[1]+w[3]); return (c[0], c[1], w[2], w[3])
def in_rect(x, y, r, m): return r[0]-m < x < r[0]+r[2]+m and r[1]-m < y < r[1]+r[3]+m
def grid_holes():
    cx, cy = hX+hW/2, hY+hH/2
    x0, x1, y0, y1 = hX+hw+grid_margin, hX+hW-hw-grid_margin, hY+hw+grid_margin, hY+hH-hw-grid_margin
    out = []
    for i in range(-20, 21):
        for j in range(-20, 21):
            x, y = cx+i*grid_p, cy+j*grid_p
            if not (x0 < x < x1 and y0 < y < y1): continue
            if in_rect(x, y, win_rect(fpc), 2.5) or in_rect(x, y, win_rect(usb), 2.5): continue
            if min(((x-dpos(*h)[0])**2 + (y-dpos(*h)[1])**2)**0.5 for h in disp_m3) <= 7: continue
            if abs(x-plate_cut) <= 4: continue
            if plate_cut-2 < x < plate_cut+11 and min(abs(y-t) for t in dt_y) <= 9: continue
            out.append((x, y))
    return out

LW = 0.9
DIM = dict(color="#1f4fa0", lw=0.6)
TXT = dict(color="#1f4fa0", fontsize=7, ha="center", va="center",
           bbox=dict(fc="white", ec="none", pad=0.6))

def hdim(ax, x1, x2, y, ylevel, label=None):
    """wymiar poziomy między x1 a x2, liniami pomocniczymi od y do ylevel"""
    for x in (x1, x2):
        ax.plot([x, x], [y, ylevel + (1.5 if ylevel > y else -1.5)], **DIM)
    ax.annotate("", (x1, ylevel), (x2, ylevel), arrowprops=dict(arrowstyle="<|-|>", mutation_scale=7, **DIM))
    ax.text((x1+x2)/2, ylevel, label or f"{abs(x2-x1):.1f}", **TXT)

def vdim(ax, y1, y2, x, xlevel, label=None):
    for y in (y1, y2):
        ax.plot([x, xlevel + (1.5 if xlevel > x else -1.5)], [y, y], **DIM)
    ax.annotate("", (xlevel, y1), (xlevel, y2), arrowprops=dict(arrowstyle="<|-|>", mutation_scale=7, **DIM))
    ax.text(xlevel, (y1+y2)/2, label or f"{abs(y2-y1):.1f}", rotation=90, **TXT)

def rrect(ax, x, y, w, h, r=0, **kw):
    kw.setdefault("fc", "none"); kw.setdefault("ec", "black"); kw.setdefault("lw", LW)
    ax.add_patch(FancyBboxPatch((x+r, y+r), w-2*r, h-2*r, boxstyle=f"round,pad={r}", **kw))

def sheet(title, sub):
    fig = plt.figure(figsize=(16.54, 11.69))   # A3 poziomo
    fig.text(0.02, 0.965, title, fontsize=16, weight="bold")
    fig.text(0.02, 0.94, sub, fontsize=9, color="#444")
    fig.text(0.98, 0.015, "Wymiary w mm · tolerancja ±0.2 · obudowa_v2.scad", fontsize=8, ha="right", color="#666")
    return fig

def table(fig, rect, header, rows, title):
    ax = fig.add_axes(rect); ax.axis("off")
    ax.set_title(title, fontsize=10, loc="left", weight="bold")
    cw = [0.09, 0.1, 0.1, 0.71] if len(header) == 4 else [0.3, 0.1, 0.1, 0.1, 0.1, 0.3]
    t = ax.table(cellText=rows, colLabels=header, loc="upper left", cellLoc="center", colLoc="center", colWidths=cw)
    t.auto_set_font_size(False); t.set_fontsize(8); t.scale(1, 1.25)
    for (r, c), cell in t.get_celld().items():
        cell.set_linewidth(0.4)
        if r == 0: cell.set_facecolor("#e8eef8"); cell.set_text_props(weight="bold")
    return ax

def holes_rows(holes):
    return [[h[0], f"{h[1]:.1f}", f"{h[2]:.1f}", h[3]] for h in holes]

# =============================== PŁYTA ===============================
def plate_sheet():
    fig = sheet("PŁYTA TYLNA", f"Widok od strony garbu (od tyłu). Grubość {pT} mm. Punkt 0,0 = lewy dolny róg. "
                f"Spód płaski. Pod E1–E4 luźne tulejki Ø7×{spacer}. Słupki G od strony garbu. Drukować spodem do stołu.")
    ax = fig.add_axes([0.04, 0.12, 0.6, 0.78]); ax.set_aspect("equal"); ax.axis("off")
    ax.set_xlim(-30, fW+15); ax.set_ylim(-35, fH+25)
    rrect(ax, 0, 0, fW, fH, fr, lw=1.3)
    # kontur ekranu (pomocniczo)
    ax.add_patch(Rectangle((off, off), dW, dH, fc="none", ec="#999", lw=0.6, ls=(0, (4, 3))))
    ax.text(off+3, off+dH-4, "obrys ekranu (pod płytą)", fontsize=7, color="#888")
    # obrys garbu (pomocniczo)
    ax.add_patch(Rectangle((hX, hY), hW, hH, fc="none", ec="#c77", lw=0.6, ls=(0, (2, 2))))
    ax.text(hX+2, hY+2, "obrys garbu", fontsize=7, color="#c77")
    # linia podziału
    ax.plot([plate_cut, plate_cut], [-3, fH+3], color="#2a2", lw=0.8, ls="-.")
    ax.text(plate_cut, fH+6, f"podział druku X={plate_cut}", fontsize=7, color="#2a2", ha="center")
    # okna
    holes = []
    for name, (x, y, w, h), lab in (("A", fpc, "okno taśmy DSI"), ("B", usb, "okno USB ekranu")):
        px, py = dpos(x, y+h)
        rrect(ax, px, py, w, h, 2, fc="#dfe9f7", lw=1.1)
        ax.text(px+w/2, py+h/2, f"{name}\n{w:g}×{h:g}", fontsize=7, ha="center", va="center")
        holes.append((name, px, py, f"{lab} {w:g}×{h:g} (lewy dolny róg), R2"))
    hdim(ax, *(lambda p: (p[0], p[0]+fpc[2]))(dpos(fpc[0], fpc[1])), dpos(0, fpc[1])[1], dpos(0, fpc[1])[1]+6)
    vdim(ax, dpos(0, fpc[1]+fpc[3])[1], dpos(0, fpc[1])[1], dpos(fpc[0]+fpc[2], 0)[0], dpos(fpc[0]+fpc[2], 0)[0]+6)
    hdim(ax, dpos(usb[0], 0)[0], dpos(usb[0]+usb[2], 0)[0], dpos(0, usb[1])[1], dpos(0, usb[1])[1]+6)
    # otwory
    for i, (x, y) in enumerate(frame_screws):
        ax.add_patch(Circle((x, y), 1.4, fc="white", ec="black", lw=LW)); ax.add_patch(Circle((x, y), 2.7, fc="none", ec="black", lw=0.4))
        holes.append((f"R{i+1}", x, y, "Ø2.8 stożek Ø5.4 – M2.5 do ramki"))
    for i, (sx, sy) in enumerate(disp_m3):
        x, y = dpos(sx, sy)
        ax.add_patch(Circle((x, y), 1.7, fc="white", ec="black", lw=LW)); ax.add_patch(Circle((x, y), 3.3, fc="none", ec="black", lw=0.4))
        holes.append((f"E{i+1}", x, y, f"Ø3.4 stożek Ø6.6 + luźna tulejka Ø7×{spacer} – M3 do ekranu"))
    for i, (x, y) in enumerate(ears):
        ax.add_patch(Circle((x, y), 4, fc="#f3e3e3", ec="#a55", lw=0.6)); ax.add_patch(Circle((x, y), 2.1, fc="white", ec="black", lw=LW))
        holes.append((f"G{i+1}", x, y, "słupek Ø8 h5 od strony garbu, otwór Ø4.2 – wkładka M3"))
    for n, x, y, _ in holes:
        if n[0] in "REG": ax.text(x+2.8, y+2.8, n, fontsize=6.5, color="#a00")
    # siatka
    gh = grid_holes()
    for x, y in gh: ax.add_patch(Circle((x, y), grid_d/2, fc="#fff7d6", ec="#806000", lw=0.5))
    cx, cy = hX+hW/2, hY+hH/2
    ax.plot([cx], [cy], marker="+", color="#806000", ms=8)
    hdim(ax, cx, cx+grid_p, cy, cy-7, f"{grid_p}")
    vdim(ax, cy, cy+grid_p, cx+grid_p, cx+grid_p+5, f"{grid_p}")
    holes.append(("S", cx, cy, f"siatka {len(gh)}× Ø{grid_d} co {grid_p} (od tego punktu, środek garbu)"))
    # wymiary gabarytowe
    hdim(ax, 0, fW, 0, -14, f"{fW:.2f}")
    vdim(ax, 0, fH, 0, -14, f"{fH:.2f}")
    hdim(ax, 0, off, fH, fH+10, f"{off:.1f}")
    # rozstaw otworów ekranu
    e1, e2, e3 = dpos(*disp_m3[2]), dpos(*disp_m3[3]), dpos(*disp_m3[0])
    hdim(ax, e1[0], e2[0], e1[1], e1[1]-22, f"{e2[0]-e1[0]:.1f}")
    vdim(ax, e1[1], e3[1], e2[0], e2[0]+18, f"{e3[1]-e1[1]:.1f}")
    table(fig, [0.66, 0.12, 0.32, 0.78], ["", "X", "Y", "opis"], holes_rows(holes), "Tabela otworów (od lewego dolnego rogu)")
    return fig

# =============================== RAMKA ===============================
def frame_sheet():
    fig = sheet("RAMKA EKRANU", f"Widok od tyłu (strona płyty). Wysokość {fD} mm. Ramka pełna, bez wycięcia USB. Punkt 0,0 = lewy dolny róg.")
    ax = fig.add_axes([0.03, 0.30, 0.6, 0.62]); ax.set_aspect("equal"); ax.axis("off")
    ax.set_xlim(-30, fW+15); ax.set_ylim(-30, fH+22)
    rrect(ax, 0, 0, fW, fH, fr, lw=1.3)
    ax.add_patch(Rectangle((fw, fw), dW+0.6, dH+0.6, fc="#f2f2f2", ec="black", lw=LW))
    ax.add_patch(Rectangle((fw+lip, fw+lip), dW+0.6-2*lip, dH+0.6-2*lip, fc="white", ec="black", lw=LW, ls="--"))
    ax.text(fW/2, fH/2+6, "okno (przód)", ha="center", fontsize=8, color="#666")
    ax.text(fW/2, fH/2-2, f"{dW+0.6-2*lip:.2f} × {dH+0.6-2*lip:.2f}", ha="center", fontsize=8, color="#666")
    ax.text(fw+3, fw+dH-4, f"gniazdo ekranu {dW+0.6:.2f} × {dH+0.6:.2f}, głęb. {dT}", fontsize=7)
    ax.text(fW/2, -8, "ścianki pełne – bez wycięć", fontsize=7.5, ha="center", color="#a00")
    # linia podziału
    ax.plot([fW/2, fW/2], [-3, fH+3], color="#2a2", lw=0.8, ls="-.")
    ax.text(fW/2, fH+5, f"podział druku X={fW/2:.2f} (kołki Ø2 w ściankach)", fontsize=7, color="#2a2", ha="center")
    holes = []
    for i, (x, y) in enumerate(frame_screws):
        ax.add_patch(Circle((x, y), 1.1, fc="white", ec="black", lw=LW))
        ax.text(x+2, y+2, f"R{i+1}", fontsize=6.5, color="#a00")
        holes.append((f"R{i+1}", x, y, "Ø2.2 głęb. 10 – wkręt M2.5"))
    hdim(ax, 0, fW, 0, -26, f"{fW:.2f}")
    vdim(ax, 0, fH, 0, -14, f"{fH:.2f}")
    hdim(ax, 0, fw, fH, fH+12, f"{fw}")
    hdim(ax, fw, fw+lip, fH-fw, fH+12, f"{lip}")
    # przekrój dolnej ścianki
    ax2 = fig.add_axes([0.05, 0.05, 0.55, 0.22]); ax2.set_aspect("equal"); ax2.axis("off")
    ax2.set_title("Przekrój A-A (dolna ścianka, przód na dole)", fontsize=9, loc="left")
    ax2.set_xlim(-12, 40); ax2.set_ylim(-6, fD+6)
    ax2.add_patch(Rectangle((0, 0), fw, fD, fc="#ddd", ec="black", lw=LW))
    ax2.add_patch(Rectangle((fw, 0), lip, lipT, fc="#ddd", ec="black", lw=LW))
    ax2.add_patch(Rectangle((fw, lipT), 25, 10, fc="none", ec="#888", lw=0.6, ls="--"))
    ax2.text(fw+13, lipT+5, "szkło/panel ekranu", fontsize=7, color="#888", ha="center")
    vdim(ax2, 0, fD, 0, -5, f"{fD}")
    vdim(ax2, 0, lipT, fw+lip, fw+lip+4, f"{lipT}")
    hdim(ax2, 0, fw, fD, fD+3, f"{fw}")
    table(fig, [0.66, 0.30, 0.32, 0.62], ["", "X", "Y", "opis"], holes_rows(holes), "Otwory w tylnej krawędzi ramki")
    return fig

# =============================== RAMKA – BOKI ===============================
def frame_side_sheet():
    dispT = round(dT - spacer, 2)
    fig = sheet("RAMKA – WIDOKI Z BOKU", f"Wysokość boku {fD} mm = rant {lipT} + ekran {dispT} + dystanse {spacer}. Ścianki pełne, bez wycięć.")
    # widok z dołu (długi bok)
    ax = fig.add_axes([0.04, 0.62, 0.92, 0.26]); ax.set_aspect("equal"); ax.axis("off")
    ax.set_title("Widok A – dolny / górny bok (przód ramki na dole)", fontsize=9, loc="left")
    ax.set_xlim(-25, fW+15); ax.set_ylim(-22, fD+14)
    ax.add_patch(Rectangle((0, 0), fW, fD, fc="#eee", ec="black", lw=1.2))
    ax.plot([fW/2, fW/2], [-3, fD+3], color="#2a2", lw=0.8, ls="-.")
    ax.text(fW/2, fD+6, "podział druku", fontsize=7, color="#2a2", ha="center")
    hdim(ax, 0, fW, 0, -14, f"{fW:.2f}")
    vdim(ax, 0, fD, 0, -12, f"{fD}")
    # widok z boku (krótki bok)
    ax = fig.add_axes([0.04, 0.30, 0.40, 0.28]); ax.set_aspect("equal"); ax.axis("off")
    ax.set_title("Widok B – lewy / prawy bok", fontsize=9, loc="left")
    ax.set_xlim(-25, fH+12); ax.set_ylim(-22, fD+12)
    ax.add_patch(Rectangle((0, 0), fH, fD, fc="#eee", ec="black", lw=1.2))
    hdim(ax, 0, fH, 0, -14, f"{fH:.2f}")
    vdim(ax, 0, fD, 0, -12, f"{fD}")
    # przekrój powiększony – układ warstw
    ax = fig.add_axes([0.50, 0.05, 0.46, 0.53]); ax.set_aspect("equal"); ax.axis("off")
    ax.set_title("Przekrój C-C – co siedzi w ramce (powiększony, przód na dole)", fontsize=9, loc="left")
    ax.set_xlim(-14, 42); ax.set_ylim(-5, fD+pT+8)
    ax.add_patch(Rectangle((0, 0), fw, fD, fc="#ccc", ec="black", lw=LW, hatch="//"))
    ax.add_patch(Rectangle((fw, 0), lip, lipT, fc="#ccc", ec="black", lw=LW, hatch="//"))
    ax.text(fw/2, fD/2, "ramka", rotation=90, fontsize=7, ha="center", va="center")
    ax.add_patch(Rectangle((fw+0.3, lipT), 34, dispT, fc="#dfe9f7", ec="#1f4fa0", lw=0.8))
    ax.text(fw+18, lipT+dispT/2, f"ekran {dispT} mm\n(z płytką)", fontsize=7, ha="center", va="center")
    ax.add_patch(Rectangle((fw+14, lipT+dispT), 7, 4, fc="#ffe9b3", ec="black", lw=0.8))
    ax.text(fw+28, lipT+dispT+2, f"dystans {spacer}", fontsize=7, ha="left", va="center")
    ax.add_patch(Rectangle((0, fD), fw+36, pT, fc="#d7ecd7", ec="black", lw=0.8))
    ax.text(fw+18, fD+pT/2, f"płyta {pT}", fontsize=7, ha="center", va="center")
    vdim(ax, 0, lipT, -1, -4, f"{lipT}")
    vdim(ax, lipT, lipT+dispT, -1, -4, f"{dispT}")
    vdim(ax, lipT+dispT, fD, -1, -4, f"{spacer}")
    vdim(ax, 0, fD, -1, -10, f"{fD}")
    vdim(ax, fD, fD+pT, fw+36, fw+39, f"{pT}")
    hdim(ax, 0, fw, fD+pT, fD+pT+4, f"{fw}")
    hdim(ax, fw, fw+lip, 0, -3, f"{lip}")
    return fig

# =============================== GARB ===============================
hD, hwl, hr = 64, 2.2, 8
st0, st1 = 4, 6
sma_top = [(30, "Zigbee 2.4"), (95, "LoRa 868"), (150, "ESP32 2.4")]
sma_right = [(68, "CC1101 433"), (22, "nRF24 2.4")]
sma_z = 34
def hump_sheet():
    fig = sheet("GARB (TYŁ) – KRATOWNICA", f"Zewn. {hW} × {hH} × {hD} mm, ścianka {hwl}, naroża R{hr}. Ścianki i dach ażurowe: romby 45°, rozstaw 14, belka 2.4, "
                "pełny pas 7 mm przy płycie. Anteny w środku – bez otworów SMA. Drukować dachem do stołu (v2_hump_print.stl).")
    ups = (hwl+st0+20, hwl+st1+34.5, 50, 19)
    ul = (hwl+8, 50, 35, 19)
    def lat(ax, x0, y0, x1, y1):
        ax.add_patch(Rectangle((x0, y0), x1-x0, y1-y0, fc="none", ec="#888", lw=0.5, hatch="xx"))
    ax = fig.add_axes([0.03, 0.40, 0.55, 0.50]); ax.set_aspect("equal"); ax.axis("off")
    ax.set_title("Widok z góry (dach) – widok od tyłu urządzenia", fontsize=9, loc="left")
    ax.set_xlim(-28, hW+20); ax.set_ylim(-28, hH+22)
    rrect(ax, 0, 0, hW, hH, hr, lw=1.3)
    lat(ax, hr+2, hr+2, hW-hr-2, hH-hr-2)
    rrect(ax, ups[0], ups[1], ups[2], ups[3], 2, fc="#dfe9f7")
    ax.text(ups[0]+ups[2]/2, ups[1]+ups[3]/2, "okno USB 50×19", fontsize=7, ha="center", va="center")
    hdim(ax, 0, ups[0], ups[1], ups[1]-8, f"{ups[0]:.1f}")
    hdim(ax, ups[0], ups[0]+ups[2], ups[1], ups[1]-8, f"{ups[2]}")
    vdim(ax, 0, ups[1], ups[0]+ups[2], ups[0]+ups[2]+8, f"{ups[1]:.1f}")
    vdim(ax, ups[1], ups[1]+ups[3], ups[0]+ups[2], ups[0]+ups[2]+8, f"{ups[3]}")
    ax.add_patch(Rectangle((ul[0], hH-hwl), ul[1], hwl, fc="#c33", ec="#c33"))
    ax.text(ul[0]+ul[1]/2, hH-7, "USB + LAN (w ściance górnej)", fontsize=7, ha="center", color="#c33", bbox=dict(fc="white", ec="none", pad=0.5))
    rows = []
    for i, (x, y) in enumerate([(x, y) for x in (22, 86, 150) for y in (-4.5, hH+4.5)]):
        ax.add_patch(Rectangle((x-5.5, y-4.5), 11, 9, fc="#f4e3c3", ec="black", lw=LW))
        ax.add_patch(Circle((x, y), 1.7, fc="white", ec="black", lw=LW))
        ax.text(x+6.5, y, f"U{i+1}", fontsize=6.5, color="#a00", va="center")
        rows.append([f"U{i+1}", f"{x:.1f}", f"{y:.1f}", "ucho 11×9, h9 od płyty, kieszeń Ø8.6×5.3 na słupek G, Ø3.4 – M3"])
    hdim(ax, 0, hW, -9, -20, f"{hW}")
    vdim(ax, 0, hH, 0, -16, f"{hH}")
    hdim(ax, 0, 22, -9, -14, "22"); hdim(ax, 22, 86, -9, -14, "64"); hdim(ax, 86, 150, -9, -14, "64")
    # ścianka górna – widok od PRZODU urządzenia (jak patrzysz na ekran): X odwrócone
    ax = fig.add_axes([0.03, 0.06, 0.55, 0.30]); ax.set_aspect("equal"); ax.axis("off")
    ax.set_title("Ścianka górna – patrząc na ekran (USB + LAN z prawej)", fontsize=9, loc="left")
    ax.set_xlim(-28, hW+20); ax.set_ylim(-22, hD+14)
    rrect(ax, 0, 0, hW, hD, 0, lw=1.3)
    lat(ax, hr+2, 7, hW-hr-2, hD-hr-2)
    ox = hW - ul[0] - ul[1]
    rrect(ax, ox, ul[2], ul[1], ul[3], 3, fc="#fde2e2", ec="#c33")
    ax.text(ox+ul[1]/2, ul[2]+ul[3]/2, "USB ×4 + LAN", fontsize=8, ha="center", va="center", color="#c33")
    hdim(ax, ox, ox+ul[1], ul[2]+ul[3], ul[2]+ul[3]+7, f"{ul[1]}")
    hdim(ax, ox+ul[1], hW, 0, -8, f"{ul[0]:.1f}")
    vdim(ax, 0, ul[2], ox, ox-6, f"{ul[2]}")
    vdim(ax, ul[2], ul[2]+ul[3], ox, ox-12, f"{ul[3]}")
    vdim(ax, 0, 7, 0, -6, "7")
    vdim(ax, 0, hD, 0, -14, f"{hD}")
    hdim(ax, 0, hW, 0, -16, f"{hW}")
    for ttl, pos in (("Lewa ścianka (od tyłu)", 0.60), ("Prawa ścianka (od tyłu)", 0.80)):
        ax = fig.add_axes([pos, 0.40, 0.18, 0.45]); ax.set_aspect("equal"); ax.axis("off")
        ax.set_title(ttl + " – pełna krata", fontsize=9, loc="left")
        ax.set_xlim(-22, hH+8); ax.set_ylim(-20, hD+10)
        rrect(ax, 0, 0, hH, hD, 0, lw=1.3); lat(ax, hr+2, 7, hH-hr-2, hD-hr-2)
        hdim(ax, 0, hH, 0, -8, f"{hH}"); vdim(ax, 0, hD, 0, -8, f"{hD}")
    rows += [["P", "Ø2.2", "", "słupki M2.5 pod dachem: Zigbee, CC1101, nRF24 (pełne pola w kracie)"]]
    table(fig, [0.62, 0.05, 0.35, 0.30], ["", "X", "Y", "opis"], rows, "Ucha i otwory")
    return fig

# =============================== KOSZYK + DEKIEL ===============================
cH, cw, lid_t, lid_border, lid_cut = 64, 2.2, 2.6, 9, 130
lid_posts = [(x, y) for x in (7, fW/2-9, fW/2+9, fW-7) for y in (7, fH-7)]
c_port = (hX+10.2, 35, 50, 19)   # górna ściana: x od lewej (od tyłu), z, szer., wys. – jak w garbie
lid_win = (round(hX+2.2+4+20, 2), round(hY+2.2+6+34.5, 2), 50, 19)   # okno w deklu: włącznik + USB-C UPS (jak okno w dachu garbu)
def cage_sheet():
    fig = sheet("KOSZYK NA CAŁĄ RAMKĘ + TYLNY DEKIEL",
                f"Ścianka ażurowa {fW:.2f} × {fH:.2f} × {cH} mm, grubość {cw}, przykręcana śrubami R1–R12 (M2.5 ×16) przez płytę do ramki. "
                f"Dekiel {lid_t} mm przykręcany na końcu 8 wkrętami M2.5. Koszyk i dekiel drukowane w 2 częściach.")
    def lat(ax, x0, y0, x1, y1):
        ax.add_patch(Rectangle((x0, y0), x1-x0, y1-y0, fc="none", ec="#999", lw=0.5, hatch="xx"))
    # widok z góry koszyka
    ax = fig.add_axes([0.03, 0.47, 0.46, 0.44]); ax.set_aspect("equal"); ax.axis("off")
    ax.set_title("Koszyk – widok od tyłu (bez dekla)", fontsize=9, loc="left")
    ax.set_xlim(-25, fW+12); ax.set_ylim(-28, fH+16)
    rrect(ax, 0, 0, fW, fH, fr, lw=1.3); rrect(ax, cw, cw, fW-2*cw, fH-2*cw, fr-cw, lw=0.6)
    for i, (x, y) in enumerate(frame_screws):
        ax.add_patch(Circle((x, y), 3.75, fc="#f4e3c3", ec="black", lw=LW)); ax.add_patch(Circle((x, y), 1.4, fc="white", ec="black", lw=0.6))
        ax.text(x+4, y+3, f"R{i+1}", fontsize=6, color="#a00")
    for x, y in lid_posts:
        ax.add_patch(Circle((x, y), 4, fc="#d7ecd7", ec="black", lw=LW)); ax.add_patch(Circle((x, y), 1.1, fc="white", ec="black", lw=0.6))
    ax.plot([fW/2]*2, [-3, fH+3], color="#2a2", lw=0.8, ls="-.")
    ax.text(fW/2, fH+6, f"podział druku X={fW/2:.2f}", fontsize=7, color="#2a2", ha="center")
    ax.add_patch(Rectangle((c_port[0], fH-cw), c_port[2], cw, fc="#c33", ec="#c33"))
    hdim(ax, 0, fW, 0, -20, f"{fW:.2f}"); vdim(ax, 0, fH, 0, -14, f"{fH:.2f}")
    hdim(ax, 0, 7, 0, -10, "7"); hdim(ax, fW/2-9, fW/2+9, fH, fH+10, "18")
    ax.text(fW/2, fH/2+4, "żółte: stopki Ø7.5 h6 pod śruby R (łeb od góry, Ø5.2)", fontsize=7, ha="center")
    ax.text(fW/2, fH/2-4, "zielone: słupki Ø8 h10 pod dekiel, pilot Ø2.2", fontsize=7, ha="center")
    # dekiel
    ax = fig.add_axes([0.51, 0.47, 0.46, 0.44]); ax.set_aspect("equal"); ax.axis("off")
    ax.set_title(f"Tylny dekiel – grubość {lid_t}, krata 14/2.4, pełna ramka {lid_border}", fontsize=9, loc="left")
    ax.set_xlim(-25, fW+12); ax.set_ylim(-28, fH+16)
    rrect(ax, 0, 0, fW, fH, fr, lw=1.3)
    lat(ax, lid_border, lid_border, lid_cut-12, fH-lid_border); lat(ax, lid_cut+14, lid_border, fW-lid_border, fH-lid_border)
    for x, y in lid_posts:
        ax.add_patch(Circle((x, y), 1.4, fc="white", ec="black", lw=LW))
    for y in (22, 60, 98):
        ax.add_patch(plt.Polygon([(lid_cut, y-4), (lid_cut+8, y-6.5), (lid_cut+8, y+6.5), (lid_cut, y+4)], fc="#cde", ec="black", lw=0.6))
    ax.plot([lid_cut]*2, [-3, fH+3], color="#2a2", lw=0.8, ls="-.")
    ax.text(lid_cut, fH+6, f"podział X={lid_cut} + 3 jaskółki", fontsize=7, color="#2a2", ha="center")
    hdim(ax, 0, fW, 0, -20, f"{fW:.2f}"); vdim(ax, 0, fH, 0, -14, f"{fH:.2f}")
    ax.text(fW/2, -10, "otwory Ø2.8 + stożek Ø5.4 (M2.5 wpuszczany)", fontsize=7, ha="center")
    wx, wy, ww, wh = lid_win
    ax.add_patch(Rectangle((wx-3, wy-3), ww+6, wh+6, fc="#ddd", ec="black", lw=0.6))
    rrect(ax, wx, wy, ww, wh, 2, fc="#fde2e2", ec="#c33")
    ax.text(wx+ww/2, wy+wh/2, "włącznik + USB-C UPS", fontsize=6.5, ha="center", va="center", color="#c33")
    hdim(ax, 0, wx, wy, wy-6, f"{wx:.2f}"); hdim(ax, wx, wx+ww, wy+wh, wy+wh+5, f"{ww}")
    vdim(ax, 0, wy, wx+ww, wx+ww+6, f"{wy:.2f}"); vdim(ax, wy, wy+wh, wx+ww, wx+ww+12, f"{wh}")
    # ściana górna
    ax = fig.add_axes([0.03, 0.05, 0.60, 0.36]); ax.set_aspect("equal"); ax.axis("off")
    ax.set_title("Ściana górna – patrząc na ekran (okno USB+LAN Pi)", fontsize=9, loc="left")
    ax.set_xlim(-25, fW+15); ax.set_ylim(-24, cH+12)
    rrect(ax, 0, 0, fW, cH, 0, lw=1.3); lat(ax, fr+2, 8, fW-fr-2, cH-7)
    ox = fW - c_port[0] - c_port[2]
    rrect(ax, ox, c_port[1], c_port[2], c_port[3], 3, fc="#fde2e2", ec="#c33")
    ax.text(ox+c_port[2]/2, c_port[1]+c_port[3]/2, "USB + LAN", fontsize=8, ha="center", va="center", color="#c33")
    hdim(ax, ox+c_port[2], fW, 0, -8, f"{fW-ox-c_port[2]:.1f}"); hdim(ax, ox, ox+c_port[2], cH, cH+7, f"{c_port[2]}")
    vdim(ax, 0, c_port[1], ox, ox-6, f"{c_port[1]}"); vdim(ax, c_port[1], c_port[1]+c_port[3], ox, ox-12, f"{c_port[3]}")
    vdim(ax, 0, 8, 0, -6, "8"); vdim(ax, cH-7, cH, 0, -6, "7"); vdim(ax, 0, cH, 0, -14, f"{cH}")
    hdim(ax, 0, fW, 0, -18, f"{fW:.2f}")
    fig.text(0.66, 0.36, "Montaż:", fontsize=10, weight="bold")
    fig.text(0.66, 0.12, "1. Ekran w ramce, płyta na ramce.\n2. Elektronika na płycie (siatka Ø3).\n3. Koszyk (2 części) na płytę,\n    12× M2.5 ×16 przez stopki i płytę do ramki\n    (zamiast krótkich wkrętów płyty).\n4. Ogniwa, kable, test.\n5. Na koniec dekiel: 8× M2.5 ×8\n    w słupki koszyka.\n\nDruk: koszyk dnem do stołu, dekiel płasko.\nBez podpór.", fontsize=8.5, va="bottom")
    return fig

# =============================== EKRAN – DO SPRAWDZENIA ===============================
def display_sheet():
    fig = sheet("EKRAN OSOYOO 7\" – WYMIARY DO SPRAWDZENIA",
                "Widok od tyłu. Wymiary od LEWEJ i od GÓRNEJ krawędzi szkła. Odczytane ze zdjęcia rysunku – zmierz i popraw w tabeli.")
    ax = fig.add_axes([0.04, 0.10, 0.6, 0.8]); ax.set_aspect("equal"); ax.axis("off")
    ax.set_xlim(-30, dW+20); ax.set_ylim(-25, dH+25)
    ax.add_patch(Rectangle((0, 0), dW, dH, fc="#f7f7f7", ec="black", lw=1.3))
    T = lambda x, y: (x, dH - y)       # od góry -> układ rysunku
    rows = []
    for i, (x, y) in enumerate(disp_m3):
        p = T(x, y); ax.add_patch(Circle(p, 1.5, fc="white", ec="black", lw=LW)); ax.text(p[0]+2.5, p[1]+2.5, f"E{i+1}", fontsize=7, color="#a00")
        rows.append([f"E{i+1} otwór M3", f"{x:.1f}", f"{y:.1f}", "", "", "______"])
    for name, (x, y, w, h) in (("A taśma (nowe)", fpc), ("B gniazdo USB", usb)):
        p = T(x, y+h); ax.add_patch(Rectangle(p, w, h, fc="#dfe9f7", ec="black", lw=LW))
        ax.text(p[0]+w/2, p[1]+h/2, name.split()[0], fontsize=9, ha="center", va="center")
        rows.append([name, f"{x:.1f}", f"{y:.1f}", f"{w:g}", f"{h:.2f}", "✓ zmierzone"])
    e = [T(*disp_m3[0]), T(*disp_m3[1]), T(*disp_m3[2])]
    hdim(ax, 0, e[0][0], dH, dH+8, f"{disp_m3[0][0]:.1f}")
    hdim(ax, e[0][0], e[1][0], dH, dH+8, f"{disp_m3[1][0]-disp_m3[0][0]:.1f}")
    vdim(ax, e[0][1], dH, dW, dW+8, f"{disp_m3[0][1]:.1f}")
    vdim(ax, e[2][1], e[0][1], dW, dW+8, f"{disp_m3[2][1]-disp_m3[0][1]:.1f}")
    hdim(ax, 0, fpc[0], T(0, fpc[1])[1], T(0, fpc[1])[1]+5, f"{fpc[0]}")
    hdim(ax, 0, usb[0], T(0, usb[1])[1], T(0, usb[1])[1]+5, f"{usb[0]}")
    hdim(ax, 0, dW, 0, -12, f"{dW}")
    vdim(ax, 0, dH, 0, -12, f"{dH}")
    table(fig, [0.66, 0.10, 0.32, 0.8], ["element", "X", "Y", "szer.", "wys.", "zmierzone"], rows,
          "Do sprawdzenia suwmiarką")
    return fig


# =============================== UKŁAD WNĘTRZA v4 ===============================
ci = 5.8
stk, stkS = (106, 37), (88, 72, 56)
g_use = [(hX+22, hY-4.5), (hX+86, hY-4.5), (hX+150, hY-4.5), (hX+22, hY+hH+4.5), (hX+86, hY+hH+4.5)]
off_w = 10
wall_boards = [(0, 84, 58, 14, 20, "Sonoff ZBDongle-E"), (0, 144, 41, 14, 16, "nRF24 PA+LNA"), (2, 46, 28, 20, 15, "CC1101")]
esp_dk = (12, 55, 14, 28); esp_off = 16; lily = (20, 13, 12)
v4_ports = [(3, stk[1]+53, 4, 21.6, 54, "USB+LAN Pi"), (2, 14.5, 21, 14, 14, "USB ESP32"), (2, 91, 25, 14, 16, "USB LilyGO")]
v4_lid_win = (116, 76, 50, 20)
def layout_sheet():
    fig = sheet("UKŁAD WNĘTRZA – pełne boki, mocowania na ścianach (v4)",
                "Widok od tyłu (bez dekla), z = wysokość nad płytą. Powietrze: siatka Ø3 w płycie (od spodu) + krata w deklu. "
                "Płytki bez otworów wsuwane od góry w prowadnice (rowek 2 mm, 10 mm od ściany).")
    ax = fig.add_axes([0.03, 0.40, 0.55, 0.52]); ax.set_aspect("equal"); ax.axis("off")
    ax.set_title("Widok z góry (od tyłu)", fontsize=9, loc="left")
    ax.set_xlim(-25, fW+15); ax.set_ylim(-25, fH+12)
    rrect(ax, 0, 0, fW, fH, fr, lw=0.6, ls=":"); rrect(ax, ci, ci, fW-2*ci, fH-2*ci, fr, lw=1.3); rrect(ax, ci+cw, ci+cw, fW-2*ci-2*cw, fH-2*ci-2*cw, fr-cw, lw=0.6)
    for x, y in frame_screws: ax.add_patch(Circle((x, y), 1.4, fc="white", ec="#888", lw=0.5))
    for x, y in g_use: ax.add_patch(Rectangle((x-6, y-6), 12, 12, fc="#f6d1d4", ec="black", lw=0.5)); ax.add_patch(Circle((x, y), 1.7, fc="white", ec="black", lw=0.5))
    ax.text(fW/2, -8, f"koszyk {fW-2*ci:.2f} × {fH-2*ci:.2f} (cofnięty {ci} od krawędzi płyty) – śruby R1–R12 płyty zostają na zewnątrz", fontsize=6.5, ha="center")
    ax.add_patch(Rectangle(stk, stkS[0], stkS[1], fc="#ddd", ec="black", lw=0.8))
    ax.text(stk[0]+stkS[0]/2, stk[1]+22, "Pi 5 + UPS HAT (E)\nstoi na boku 88×72×56\n(pozycja ZE ZDJĘĆ – sprawdź)", fontsize=7, ha="center", va="center")
    ax.add_patch(Rectangle((stk[0]+1, stk[1]+54), 85, 1.6, fc="#2a8a4a", ec="none"))
    ax.add_patch(Rectangle((v4_lid_win[0], v4_lid_win[1]), v4_lid_win[2], v4_lid_win[3], fc="none", ec="#c33", ls="--", lw=0.9))
    ax.text(v4_lid_win[0]+v4_lid_win[2]/2, v4_lid_win[1]+v4_lid_win[3]+2, "okno w deklu: USB-C + włącznik UPS", fontsize=6, color="#c33", ha="center")
    ax.add_patch(Rectangle((esp_dk[0], ci+cw+esp_off-0.8), esp_dk[1], 1.6, fc="black"))
    ax.add_patch(Rectangle((esp_dk[0]+3, ci+cw+esp_off+0.8), esp_dk[1]-6, 8, fc="#f5e3a8", ec="none"))
    ax.text(esp_dk[0]+esp_dk[1]/2, ci+cw+esp_off+11, "ESP32 DevKit (piny do środka)", fontsize=6.5, ha="center")
    vdim(ax, ci+cw, ci+cw+esp_off, esp_dk[0]+esp_dk[1], esp_dk[0]+esp_dk[1]+4, f"{esp_off}")
    ax.add_patch(Rectangle((lily[0], fH-ci-cw-lily[2]-1.6), 64.47, 1.6, fc="black"))
    ax.text(lily[0]+32, fH-ci-cw-lily[2]-6, "LilyGO T3 (2 śruby M2)", fontsize=6.5, ha="center")
    for w, a, L, zb, H, n in wall_boards:
        if w == 0: ax.add_patch(Rectangle((a, ci+cw+off_w-0.8), L, 1.6, fc="#2a8a4a")); ax.text(a+L/2, ci+cw+off_w+3, n, fontsize=6, ha="center")
        if w == 2: ax.add_patch(Rectangle((ci+cw+off_w-0.8, a), 1.6, L, fc="#2a8a4a")); ax.text(ci+cw+off_w+3, a+L/2, n, fontsize=6, va="center", rotation=90)
    for w, u, z, wd, ht, n in v4_ports:
        if w == 2: ax.add_patch(Rectangle((ci-1, u), cw+2, wd, fc="#c33"))
        if w == 3: ax.add_patch(Rectangle((fW-ci-cw-1, u), cw+2, wd, fc="#c33"))
    hdim(ax, 0, fW, 0, -18, f"{fW:.2f}"); vdim(ax, 0, fH, 0, -16, f"{fH:.2f}")
    hdim(ax, 0, stk[0], stk[1], stk[1]-6, f"{stk[0]}"); vdim(ax, 0, stk[1], stk[0]+stkS[0], stk[0]+stkS[0]+5, f"{stk[1]}")
    # rozwinięte ściany
    def wall(rect, w, title, L):
        ax = fig.add_axes(rect); ax.set_aspect("equal"); ax.axis("off"); ax.set_title(title, fontsize=8.5, loc="left")
        ax.set_xlim(-12, L+8); ax.set_ylim(-12, cH+8); rrect(ax, 0, 0, L, cH, 0, lw=1.1)
        for wb in wall_boards:
            if wb[0] == w:
                _, a, Lb, zb, H, n = wb
                for x0 in (a-4.3, a+Lb-1.6): ax.add_patch(Rectangle((x0, 0), 5.9, cH-0.5, fc="#f6d1d4", ec="black", lw=0.4))
                ax.add_patch(Rectangle((a, zb), Lb, H, fc="#bfe3c8", ec="#2a8a4a", lw=0.8)); ax.text(a+Lb/2, zb+H/2, f"{n}\n{Lb}×{H}", fontsize=6, ha="center", va="center")
                hdim(ax, 0, a, zb, zb-4, f"{a}") if a < 120 else None
        for pw, u, z, wd, ht, n in v4_ports:
            if pw == w:
                rrect(ax, u, z, wd, ht, 2, fc="#fde2e2", ec="#c33"); ax.text(u+wd/2, z+ht+2, n, fontsize=6, color="#c33", ha="center")
                hdim(ax, 0, u, 0, -6, f"{u:.1f}"); hdim(ax, u, u+wd, z, z-3, f"{wd}"); vdim(ax, 0, z, u+wd, u+wd+3, f"{z}"); vdim(ax, z, z+ht, u+wd, u+wd+7, f"{ht}")
        if w == 0:
            a, L, zb, H = esp_dk
            for x0 in (a-4.8, a+L-2.4): ax.add_patch(Rectangle((x0, 0), 7.2, cH-0.5, fc="#f6d1d4", ec="black", lw=0.4))
            ax.add_patch(Rectangle((a, zb), L, H, fc="#c9d6f2", ec="black", lw=0.8))
            ax.text(a+L/2, zb+H/2, f"ESP32 DevKit {L}×{H}\nwsuwany, 16 mm od ściany", fontsize=6, ha="center", va="center")
        if w == 1:
            ax.add_patch(Rectangle((lily[0], lily[1]), 64.47, 27, fc="#ccc", ec="black", lw=0.6))
            for z in (lily[1]+29-3.41, lily[1]+29-25.56): ax.add_patch(Circle((lily[0]+64.47-2.56, z), 3, fc="#f6d1d4", ec="black", lw=0.5))
            ax.text(lily[0]+30, lily[1]+13, "LilyGO T3 64.5×27\n2 tulejki Ø6 ×12, M2", fontsize=6, ha="center", va="center")
            px = [stk[0]+1+3.5, stk[0]+1+61.5]; pz = [3.5, 52.5]
            ax.add_patch(Rectangle((stk[0]+1, 0), 85, 56, fc="#d8efd8", ec="#2a8a4a", lw=0.6, ls="--"))
            kx0, kx1, kz0, kz1 = px[0]+6, px[1]-6, pz[0]+6, pz[1]-6
            ax.add_patch(Rectangle((kx0, kz0), kx1-kx0, kz1-kz0, fc="#fff3c4", ec="#b8860b", lw=0.8, hatch="xx"))
            ax.text((kx0+kx1)/2, (kz0+kz1)/2, f"KRATKA wentylator\n{kx1-kx0:.0f}×{kz1-kz0:.0f}", fontsize=6, ha="center", va="center", bbox=dict(fc="white", ec="none", pad=1))
            ax.text(stk[0]+43, -9, "Pi (za ścianą): 4× M2.5 od zewnątrz przez tulejki Ø7", fontsize=6, ha="center", va="center")
            for x in px:
                for z in pz: ax.add_patch(Circle((x, z), 3.5, fc="#f6d1d4", ec="black", lw=0.5)); ax.add_patch(Circle((x, z), 1.45, fc="white", ec="black", lw=0.5))
            hdim(ax, 0, px[0], 60, 62, f"{px[0]}"); hdim(ax, px[0], px[1], 60, 62, "58"); vdim(ax, pz[0], pz[1], px[1], px[1]+6, "49"); vdim(ax, 0, pz[0], px[1], px[1]+12, "3.5")
        vdim(ax, 0, cH, 0, -6, f"{cH}")
    wall([0.60, 0.70, 0.38, 0.22], 0, "Ściana dolna (y=0) – od środka, u = x", fW)
    wall([0.60, 0.46, 0.38, 0.22], 1, "Ściana górna (y=fH) – od środka, u = x", fW)
    wall([0.03, 0.06, 0.30, 0.30], 2, "Ściana lewa (x=0) – u = y", fH)
    wall([0.34, 0.06, 0.30, 0.30], 3, "Ściana prawa (x=fW) – u = y", fH)
    fig.text(0.67, 0.08, "Do sprawdzenia przed drukiem:\n"
             "1. Pakiet Pi+UPS: x 106..194, y 37..109 (ze zdjęć).\n   Pi od strony górnej ściany, USB/LAN w prawą.\n"
             "2. Wymiary płytek w prowadnicach:\n   Sonoff 58×20, nRF24 41×16, CC1101 28×15\n   (luz 0.3 mm na stronę); ESP32 54–56 × 28\n   (luz 0.8 mm, 16 mm od ściany – chłodzenie).\n"
             "3. Gniazda UPS pod oknem w deklu.\n4. Otwory Pi w górnej ścianie: x 110.5 / 168.5,\n   z 3.5 / 52.5 nad płytą (rozstaw 58×49).\n   Kratka na wentylator Pi: x 116.5–162.5, z 9.5–46.5.\n\n"
             "Koszyk: 5× M3×12 od środka w tulejki G (wkładki).\nStare śruby R1–R12 płyty bez zmian.\nWkręty: LilyGO 2× M2×6, Pi 4× M2.5×25 przez ścianę.\nDekiel 7× M2.5×8.", fontsize=8, va="bottom")
    return fig

figs = [("6_uklad_wnetrza", layout_sheet()), ("1_ramka", frame_sheet()), ("1b_ramka_boki", frame_side_sheet()), ("2_plyta", plate_sheet()), ("4_garb", hump_sheet()), ("5_koszyk", cage_sheet()), ("3_ekran_do_sprawdzenia", display_sheet())]
with PdfPages(os.path.join(OUT, "rysunki.pdf")) as pdf:
    for name, f in figs:
        f.savefig(os.path.join(OUT, f"{name}.png"), dpi=130)
        pdf.savefig(f)
print("ok")
