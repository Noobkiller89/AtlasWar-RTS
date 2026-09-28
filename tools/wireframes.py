#!/usr/bin/env python3
"""Genera los wireframes de la UI táctil (SVG, pantalla 20:9 a 1200x540 = móvil de 2400x1080 al 50%).
Uso: python3 tools/wireframes.py  →  docs/generado/wf_construccion.svg, docs/generado/wf_combate.svg
Escala: 1 dp ≈ 1.35 px aquí (un icono de 64 dp ≈ 86 px)."""
from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / "docs" / "generado"
W, H = 1200, 540
BG = "#2f3a22"
INK = "#f3ead8"
PANEL = "#1c1a17"
ACC = "#d9a21b"
DP = 1.35


def rect(x, y, w, h, fill=PANEL, stroke="#6b6358", r=6, op=0.92, extra=""):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="{fill}" fill-opacity="{op}" stroke="{stroke}" {extra}/>'


def text(x, y, s, size=13, fill=INK, anchor="start", weight="normal"):
    return f'<text x="{x}" y="{y}" font-size="{size}" fill="{fill}" text-anchor="{anchor}" font-weight="{weight}">{s}</text>'


def note(x, y, n, s):
    return (f'<circle cx="{x}" cy="{y}" r="11" fill="#e0484f"/>' + text(x, y + 4, str(n), 12, "#fff", "middle", "bold")
            + (text(x + 16, y + 4, s, 11, "#ffd0d0") if s else ""))


def base_map():
    o = [f'<rect width="{W}" height="{H}" fill="{BG}"/>']
    # terreno esquemático
    o.append('<path d="M0,120 C300,160 500,260 1200,300 L1200,340 C500,300 300,200 0,160 Z" fill="#3d6f9c" opacity="0.8"/>')
    o.append('<path d="M560,210 L640,250" stroke="#9a948a" stroke-width="18"/>')
    for x, y in [(180, 330), (260, 360), (900, 120), (980, 90)]:
        o.append(f'<circle cx="{x}" cy="{y}" r="28" fill="#3f5f2a"/>')
    return o


def top_bar():
    o = [rect(0, 0, W, 38, r=0)]
    res = [("C", "1240"), ("M", "860"), ("P", "310"), ("O", "455"), ("H", "120"), ("Con", "85")]
    x = 10
    for k, v in res:
        o.append(rect(x, 6, 78, 26, fill="#2a2621", r=13))
        o.append(text(x + 10, 24, k, 12, ACC, weight="bold") + text(x + 70, 24, v, 13, INK, "end"))
        x += 84
    o.append(rect(x + 4, 6, 76, 26, fill="#2a2621", r=13) + text(x + 42, 24, "👥 54/120", 12, INK, "middle"))
    o.append(rect(W / 2 + 10, 2, 90, 34, fill="#3a3328", stroke=ACC, r=8) + text(W / 2 + 55, 25, "⏸ PAUSA", 14, ACC, "middle", "bold"))
    o.append(text(W / 2 + 112, 25, "12:34", 14))
    o.append(rect(W - 170, 6, 120, 26, fill="#4a2020", stroke="#e0484f", r=13) + text(W - 110, 24, "⚠ 2 alertas", 12, "#ffd0d0", "middle"))
    o.append(rect(W - 42, 4, 34, 30, r=6) + text(W - 25, 25, "≡", 18, INK, "middle"))
    return o


def minimap():
    o = [rect(8, 336, 150, 150, fill="#26301c", r=4)]
    o.append('<path d="M8,380 C80,390 120,430 158,440" stroke="#3d6f9c" stroke-width="5" fill="none"/>')
    o.append(f'<rect x="20" y="460" width="10" height="10" fill="{ACC}"/><rect x="138" y="346" width="10" height="10" fill="#b5382e"/>')
    o.append(f'<rect x="40" y="410" width="46" height="30" fill="none" stroke="#fff"/>')
    labels = ["Pol", "Rec", "Cli", "Ten", "Cul"]
    for i, l in enumerate(labels):
        o.append(rect(8 + i * 30, 492, 28, 22, fill="#3a3328" if i != 2 else "#556b3a", r=4) + text(22 + i * 30, 507, l, 10, INK, "middle"))
    return o


def wf_construccion():
    o = base_map() + top_bar() + minimap()
    # territorio
    o.append('<circle cx="330" cy="330" r="190" fill="#8cff8c" fill-opacity="0.07" stroke="#8cff8c" stroke-dasharray="8 6"/>')
    o.append(text(200, 150, "Territorio propio (verde): se puede construir", 12, "#bff5bf"))
    # edificios existentes
    o.append(rect(250, 290, 70, 70, fill="#7a6a4a", stroke="#000", r=2) + text(285, 330, "CG", 14, "#fff", "middle", "bold"))
    o.append(rect(340, 250, 42, 42, fill="#7a6a4a", stroke="#000", r=2))
    # fantasma
    o.append(rect(420, 300, 56, 56, fill="#6cff6c", stroke="#2c9a2c", r=2, op=0.45, extra='stroke-dasharray="5 3"'))
    for i in range(5):
        o.append(f'<line x1="{412+i*18}" y1="292" x2="{412+i*18}" y2="364" stroke="#6cff6c" stroke-opacity="0.35"/>')
        o.append(f'<line x1="412" y1="{292+i*18}" x2="484" y2="{292+i*18}" stroke="#6cff6c" stroke-opacity="0.35"/>')
    o.append(text(448, 386, "Cuartel (fantasma)", 12, "#bff5bf", "middle"))
    o.append('<circle cx="448" cy="345" r="22" fill="#ffffff" fill-opacity="0.2" stroke="#fff"/>' + text(448, 350, "☝", 18, "#fff", "middle"))
    o.append(rect(492, 296, 34, 30, r=15) + text(509, 316, "⟳", 16, INK, "middle"))
    o.append(rect(492, 332, 34, 30, r=15, fill="#4a2020") + text(509, 352, "✕", 14, "#ffd0d0", "middle"))
    # barra inferior (sidebar)
    by = 400
    o.append(rect(166, by, W - 174, 132, r=10))
    o.append(rect(W / 2 - 30, by - 10, 60, 14, r=7) + text(W / 2, by + 1, "▾", 12, INK, "middle"))
    tabs = ["Edificios", "Unidades", "Defensas", "Investigación"]
    for i, t in enumerate(tabs):
        on = i == 0
        o.append(rect(176 + i * 150, by + 8, 142, 34, fill="#3a3328" if on else "#26221d", stroke=ACC if on else "#6b6358", r=8) + text(247 + i * 150, by + 30, t, 14, ACC if on else INK, "middle", "bold" if on else "normal"))
    # cola de obras
    o.append(text(790, by + 22, "Obras:", 12, "#b8ad9a"))
    for i, (n, p) in enumerate([("Almacén", 0.7), ("Torre", 0.25)]):
        x = 836 + i * 170
        o.append(rect(x, by + 10, 160, 28, fill="#2a2621", r=6) + f'<rect x="{x}" y="{by+34}" width="{160*p}" height="4" fill="{ACC}"/>' + text(x + 8, by + 29, f"{n} {int(p*100)}%", 12))
    icons = [("Cuartel General", "350M 250P"), ("Almacén", "150M"), ("Campo", "60M"), ("Cuartel", "175M"), ("Establo", "200M 25O"), ("Taller", "225M 50H"), ("Forja", "150M 75P"), ("Archivo", "175M 125P"), ("Fortaleza", "🔒 Est. II")]
    s = int(64 * DP)
    for i, (n, c) in enumerate(icons):
        x = 176 + i * (s + 6)
        if x + s > W - 12:
            break
        sel = n == "Cuartel"
        lock = "🔒" in c
        o.append(rect(x, by + 48, s, s - 12, fill="#3a3328" if sel else "#2a2621", stroke=ACC if sel else "#6b6358", r=8, op=0.5 if lock else 0.92))
        o.append(text(x + s / 2, by + 78, n, 11, INK, "middle", "bold") + text(x + s / 2, by + 98, c, 10, "#b8ad9a", "middle"))
    # notas
    o += [note(190, 382, 1, "Pestañas (1 toque)"), note(448, 282, 3, "Fantasma sigue al dedo → soltar = colocar"),
          note(530, 310, 2, "Girar / cancelar"), note(836, 390, 4, "Obras en curso (andamios)"), note(W / 2 + 40, by - 3, 5, "Plegar barra")]
    o.append(text(10, H - 6, "Wireframe 1 · Modo construcción (1200×540 = 2400×1080 al 50%). Iconos 64 dp. Regla: icono + arrastrar/soltar = 2 gestos.", 11, "#b8ad9a"))
    return o


def wf_combate():
    o = base_map() + top_bar() + minimap()
    # unidades seleccionadas y orden
    for i in range(8):
        x, y = 360 + (i % 4) * 16, 360 + (i // 4) * 16
        o.append(f'<circle cx="{x}" cy="{y}" r="6" fill="{ACC}" stroke="#fff" stroke-width="2"/>')
    for i in range(6):
        x, y = 820 + (i % 3) * 16, 180 + (i // 3) * 16
        o.append(f'<circle cx="{x}" cy="{y}" r="6" fill="#b5382e"/>')
    o.append('<path d="M400,360 C520,300 640,240 790,200" stroke="#fff" stroke-width="3" fill="none" stroke-dasharray="10 6" marker-end="url(#a)"/>')
    o.append('<defs><marker id="a" markerWidth="10" markerHeight="10" refX="6" refY="3" orient="auto"><path d="M0,0 L6,3 L0,6 Z" fill="#fff"/></marker></defs>')
    o.append(text(560, 262, "Arrastrar desde la selección → mover; soltar sobre enemigo → atacar", 12, "#fff"))
    # alerta desplegada
    o.append(rect(W - 330, 44, 322, 58, fill="#4a2020", stroke="#e0484f") + text(W - 318, 64, "⚠ Recolectores atacados · Robledal (×3)", 12, "#ffd0d0") + text(W - 318, 86, "Tocar = ir allí · 1 alerta agrupada, no 3", 11, "#e8b0b0"))
    # barra plegada con pestañas
    by = 488
    o.append(rect(166, by, 460, 44, r=10))
    for i, t in enumerate(["Edificios", "Unidades", "Defensas", "Investigación"]):
        o.append(rect(174 + i * 112, by + 6, 106, 32, fill="#26221d", r=8) + text(227 + i * 112, by + 27, t, 12, INK, "middle"))
    # panel de selección
    o.append(rect(166, 412, 460, 70, r=10))
    groups = [("Lancero", 6), ("Arquero", 2)]
    for i, (n, c) in enumerate(groups):
        x = 176 + i * 110
        o.append(rect(x, 420, 102, 54, fill="#3a3328", stroke=ACC, r=8) + text(x + 51, 444, n, 12, INK, "middle", "bold") + text(x + 51, 464, f"×{c}  ▮▮▮▮▯", 11, "#9fd49f", "middle"))
    o.append(rect(400, 420, 104, 54, fill="#26221d", r=8) + text(452, 443, "Postura", 11, "#b8ad9a", "middle") + text(452, 463, "Agresiva", 12, INK, "middle", "bold"))
    o.append(rect(512, 420, 104, 54, fill="#26221d", r=8) + text(564, 443, "Moral", 11, "#b8ad9a", "middle") + text(564, 463, "82 ▰▰▰▰▱", 12, "#9fd49f", "middle"))
    # formación + habilidades
    s = int(64 * DP)
    o.append(rect(W - 3 * (s + 8) - 110, H - s - 12, 100, s, fill="#3a3328", stroke=ACC, r=10) + text(W - 3 * (s + 8) - 60, H - s + 22, "Formación", 11, "#b8ad9a", "middle") + text(W - 3 * (s + 8) - 60, H - s + 46, "▭ Línea", 15, INK, "middle", "bold") + text(W - 3 * (s + 8) - 60, H - s + 66, "→ Cuadrado", 10, "#b8ad9a", "middle"))
    for i, (n, sub) in enumerate([("Testudo", "8 s"), ("Carga", "listo"), ("Retirada", "")]):
        x = W - (3 - i) * (s + 8)
        o.append(rect(x, H - s - 12, s, s, fill="#2a2621", stroke="#9fd49f" if i == 1 else "#6b6358", r=s / 2) + text(x + s / 2, H - s / 2 - 8, n, 12, INK, "middle", "bold") + text(x + s / 2, H - s / 2 + 12, sub, 10, "#b8ad9a", "middle"))
    o += [note(176, 404, 1, "Grupos: tocar = subseleccionar"), note(W - 3 * (s + 8) - 60, H - s - 22, 2, "Cicla formaciones"), note(W - 2 * (s + 8), H - s - 22, 3, "Máx. 3 habilidades"),
          note(W - 330, 112, 4, "Alertas jerárquicas"), note(W / 2 + 55, 50, 5, "Pausa táctica"), note(30, 326, 6, "Capas del minimapa")]
    o.append(text(10, H - 6, "Wireframe 2 · Modo combate. Barra de construcción plegada a pestañas; panel de selección, formación y 3 habilidades abajo a la derecha.", 11, "#b8ad9a"))
    return o


def svg(parts):
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}" font-family="sans-serif">' + "".join(parts) + "</svg>"


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / "wf_construccion.svg").write_text(svg(wf_construccion()))
    (OUT / "wf_combate.svg").write_text(svg(wf_combate()))
    print("wireframes generados")
