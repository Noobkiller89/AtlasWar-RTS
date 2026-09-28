#!/usr/bin/env python3
"""Genera documentación a partir de data/ (fuente de verdad):
  docs/generado/unidades_medieval.md, edificios_medieval.md, tecnologias_medieval.md,
  docs/generado/enfrentamientos_medieval.md (duelos a igual coste) y
  docs/generado/paso_del_vado.svg (mapa).
Uso: python3 tools/gen_docs.py
"""
import json
import math
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "docs" / "generado"
FAC = {"imperio": "Imperio del Sol", "estepa": "Orden de la Estepa", "liga": "Liga de Ciudades", "helios": "Compañía Helios"}
ABBR = {"comida": "C", "madera": "M", "piedra": "P", "oro": "O", "hierro": "H", "conocimiento": "Con"}
VALOR = {"comida": 1.0, "madera": 1.0, "piedra": 1.0, "oro": 1.3, "hierro": 1.5}


def load(p):
    return json.loads((ROOT / p).read_text())


def coste(c):
    return " ".join(f"{v}{ABBR[k]}" for k, v in c.items()) or "gratis"


def valor(c):
    return sum(VALOR.get(k, 1) * v for k, v in c.items())


def unidades_md(units):
    L = ["# Unidades de la era Medieval", "", "> GENERADO por `tools/gen_docs.py` desde `data/medieval/unidades.json`. No editar a mano.", "",
         "Coste: C comida, M madera, P piedra, O oro, H hierro. Velocidad en casillas/s; alcance y visión en casillas. Est. = estadio requerido.", ""]
    for f, nombre in FAC.items():
        L += [f"## {nombre}", "", "| Unidad | Rol | Clase | Coste | Tiempo | Pob | Vida | Ataque | Cad. | Def | Vel | Alc | Vis | Requiere |",
              "|---|---|---|---|---|---|---|---|---|---|---|---|---|---|"]
        us = [u for u in units if u["faccion"] == f]
        for u in us:
            atk = f'{u["ataque"]} {u["tipo"]}' if u["ataque"] else "—"
            req = u["req"].get("edificio") or u.get("construido_por", "")
            L.append(f'| **{u["nombre"]}**{" ★" if u.get("iconica") else ""} | {u["rol"]} | {u["clase"]} | {coste(u["coste"])} | {u["tiempo_s"]}s | {u["pob"]} | {u["vida"]} | {atk} | {u["cadencia_s"] or "—"} | {u["defensa"]} | {u["velocidad"]} | {u["alcance"] or "—"} | {u["vision"]} | {req} · Est. {u["req"]["estadio"]} |')
        L += ["", "| Unidad | Vence a | Teme a | Habilidad |", "|---|---|---|---|"]
        for u in us:
            h = u.get("habilidad")
            hab = f'**{h["nombre"]}** ({h["tipo"]}): {h["desc"]}' if h else "—"
            L.append(f'| {u["nombre"]} | {", ".join(u["vence"]) or "—"} | {", ".join(u["teme"]) or "—"} | {hab} |')
        L.append("")
    return "\n".join(L)


def edificios_md(data):
    L = ["# Edificios de la era Medieval", "", "> GENERADO por `tools/gen_docs.py` desde `data/medieval/edificios.json`. No editar a mano.", "",
         "Valores finales con los modificadores de construcción de cada facción. Radio = radio de control (territorio y visión).", ""]
    for f, nombre in FAC.items():
        L += [f"## {nombre}", "", "| Edificio | Categoría | Coste | Tiempo | Vida | Def | Tamaño | Radio | Nodo | Produce | Investiga |", "|---|---|---|---|---|---|---|---|---|---|---|"]
        es = [e for e in data["edificios"] if e["faccion"] == f]
        for e in es:
            c = coste(e["coste"]) + (" /casilla" if e.get("por_segmento") else "")
            L.append(f'| **{e["nombre"]}** | {e["categoria"]} | {c} | {e["tiempo_s"]}s | {e["vida"]} | {e["defensa"]} | {e["tam"][0]}×{e["tam"][1]} | {e["radio_control"]} | {e.get("nodo", "—")} | {", ".join(e["produce"]) or "—"} | {len(e["investiga"])} |')
        L += ["", "| Edificio | Función | Secciones (soporte → lo que sostiene) | Punto débil |", "|---|---|---|---|"]
        for e in es:
            secs = data["plantillas_secciones"][e["secciones"]]
            s = "; ".join(f'{x["id"]} {x["vida_pct"]}%' + (f' → {", ".join(x["sostiene"])}' if x["sostiene"] else "") for x in secs)
            L.append(f'| {e["nombre"]} | {e["funcion"]} | {s} | {e["punto_debil"] or "—"} |')
        L.append("")
    L += ["## Estructuras comunes", "", "| Estructura | Coste | Tiempo | Función |", "|---|---|---|---|"]
    for k, c in data["comunes"].items():
        if k.startswith("_"):
            continue
        L.append(f'| **{c["nombre"]}** | {coste(c["coste"])} | {c["tiempo_s"]}s | {c["funcion"]} |')
    return "\n".join(L) + "\n"


def tecnologias_md(data):
    L = ["# Árbol tecnológico de la era Medieval", "", "> GENERADO por `tools/gen_docs.py` desde `data/medieval/tecnologias.json`. No editar a mano.", ""]
    grupos = [("Comunes a todas las facciones", "todas")] + [(f"Exclusivas: {n}", f) for f, n in FAC.items()]
    for titulo, f in grupos:
        L += [f"## {titulo}", "", "| Tecnología | Edificio | Est. | Coste | Tiempo | Requiere | Efecto |", "|---|---|---|---|---|---|---|"]
        for t in data["tecnologias"]:
            if t["faccion"] == f:
                L.append(f'| **{t["nombre"]}** | {t["edificio"]} | {t["estadio"]} | {coste(t["coste"])} | {t["tiempo_s"]}s | {", ".join(t["req"]) or "—"} | {t["desc"]} |')
        L.append("")
    return "\n".join(L)


# ---------- Duelos a igual coste ----------
def mult(rules, u, v):
    return rules["matriz"][u["tipo"]][v["clase"]]


def duelo(rules, a, b, presupuesto=1000.0):
    """Combate de grupos de igual valor. Devuelve fracción de valor superviviente (+ gana A, - gana B)."""
    na = presupuesto / max(valor(a["coste"]), 1)
    nb = presupuesto / max(valor(b["coste"]), 1)
    def dps(x, y):
        if x["ataque"] == 0 or x.get("solo_ataca"):
            return 0.0
        defensa = 0 if rules.get("ignora_defensa", {}).get(x["tipo"]) else y["defensa"]
        d = max(1.0, x["ataque"] * mult(rules, x, y) - defensa)
        return d / x["cadencia_s"]
    da, db = dps(a, b), dps(b, a)
    ha, hb = na * a["vida"], nb * b["vida"]
    # Ventaja de alcance: el de más alcance dispara libre mientras el otro se acerca.
    ra, rb = max(a["alcance"], 0.8), max(b["alcance"], 0.8)
    if ra > rb and da > 0:
        t = (ra - rb) / b["velocidad"]
        hb -= min(na, 12) * da * t
    elif rb > ra and db > 0:
        t = (rb - ra) / a["velocidad"]
        ha -= min(nb, 12) * db * t
    dt = 0.1
    for _ in range(20000):
        if ha <= 0 or hb <= 0:
            break
        alive_a = math.ceil(max(ha, 0) / a["vida"])
        alive_b = math.ceil(max(hb, 0) / b["vida"])
        # En cuerpo a cuerpo solo pelea un frente limitado; los tiradores disparan todos.
        fa = alive_a if a["alcance"] > 1.5 else min(alive_a, 10)
        fb = alive_b if b["alcance"] > 1.5 else min(alive_b, 10)
        ha, hb = ha - fb * db * dt, hb - fa * da * dt
    if ha > 0 and hb <= 0:
        return ha / (na * a["vida"])
    if hb > 0 and ha <= 0:
        return -hb / (nb * b["vida"])
    return 0.0


def enfrentamientos_md(units, rules):
    mil = [u for u in units if u["rol"] in ("infanteria", "distancia", "caballeria") and u["ataque"] > 0]
    L = ["# Enfrentamientos a igual coste (era Medieval)", "",
         "> GENERADO por `tools/gen_docs.py`. Modelo simplificado: grupos del mismo valor en recursos, sin formaciones, flancos, moral ni micro. Sirve para detectar desequilibrios gruesos, no para equilibrar al detalle.", "",
         "Celda = resultado de la fila contra la columna: **+62** gana la fila y conserva el 62% de su valor; **−40** pierde y el rival conserva el 40%.", ""]
    # Comprobación del triángulo con los arquetipos de cada facción.
    L += ["## Triángulo de counters por facción", "", "Infantería de asta > caballería > tiradores > infantería de asta.", "", "| Facción | Asta vs caballería | Caballería vs tiradores | Tiradores vs asta |", "|---|---|---|---|"]
    fallos = []
    for f, nombre in FAC.items():
        fu = [u for u in mil if u["faccion"] == f]
        asta = [u for u in fu if u["tipo"] == "asta"]
        cab = [u for u in fu if u["rol"] == "caballeria"]
        tir = [u for u in fu if u["rol"] == "distancia" and u["clase"] != "montada" and u["tipo"] == "perforante"]
        cells = []
        for grupo_a, grupo_b in ((asta, cab), (cab, tir), (tir, asta)):
            rs = [(a["nombre"], b["nombre"], duelo(rules, a, b)) for a in grupo_a for b in grupo_b]
            gana = sum(1 for r in rs if r[2] > 0)
            cells.append(f"{gana}/{len(rs)}")
            fallos += [r for r in rs if r[2] <= 0]
        L.append(f"| {nombre} | {' | '.join(cells)} |")
    # Ballesteros: antiblindaje, fuera del triángulo. Deben ganar a la infantería y caballería pesadas.
    L += ["", "## Ballesteros (antiblindaje)", "", "Fuera del triángulo: caros y lentos, pierden contra asta barata y caballería ligera, pero deben ganar a lo pesado.", "",
          "| Ballestero | Rival pesado | Resultado |", "|---|---|---|"]
    for f in FAC:
        fu = [u for u in mil if u["faccion"] == f]
        for bal in [u for u in fu if u["tipo"] == "perforante_pesado"]:
            for riv in [u for u in mil if u["clase"] == "pesada" or (u["clase"] == "montada" and u["vida"] >= 130)]:
                if riv["faccion"] == f:
                    continue
                r = duelo(rules, bal, riv)
                if r <= 0:
                    fallos.append((bal["nombre"], riv["nombre"], r))
                L.append(f'| {bal["nombre"]} | {riv["nombre"]} | {r*100:+.0f} |')
    L += ["", f"Duelos esperados que no se cumplen: **{len(fallos)}**", ""]
    for a, b, r in fallos:
        L.append(f"- {a} contra {b}: {r*100:+.0f}")
    # Matriz del prototipo: Imperio contra Estepa.
    ia = [u for u in mil if u["faccion"] == "imperio"]
    eb = [u for u in mil if u["faccion"] == "estepa"]
    L += ["", "## Prototipo: Imperio del Sol (filas) contra Orden de la Estepa (columnas)", "",
          "| | " + " | ".join(u["nombre"] for u in eb) + " |", "|---|" + "---|" * len(eb)]
    for a in ia:
        L.append(f'| **{a["nombre"]}** | ' + " | ".join(f"{duelo(rules, a, b)*100:+.0f}" for b in eb) + " |")
    return "\n".join(L) + "\n", fallos


# ---------- Mapa SVG ----------
COLORES = {"llano": "#8a9a4b", "colina": "#a8a060", "agua": "#3d6f9c", "bosque": "#3f5f2a", "vado": "#6f9cc0",
           "camino": "#c2a36b", "barro": "#6e5a3a", "puente": "#9a948a", "isla": "#8a9a4b"}


def rasterizar(mapa):
    w, h = mapa["ancho"], mapa["alto"]
    ter = [["llano"] * w for _ in range(h)]
    alt = [[1] * w for _ in range(h)]
    for c in mapa["capas"]:
        t = c["tipo"]
        segs = []
        if "puntos" in c:
            half = c.get("ancho", 1) / 2
            segs = [(c["puntos"][i], c["puntos"][i + 1], half) for i in range(len(c["puntos"]) - 1)]
        else:
            segs = [(c["centro"], c["centro"], c["radio"])]
        for (ax, ay), (bx, by), r in segs:
            for cy in range(max(0, int(min(ay, by) - r) - 1), min(h, int(max(ay, by) + r) + 2)):
                for cx in range(max(0, int(min(ax, bx) - r) - 1), min(w, int(max(ax, bx) + r) + 2)):
                    px, py = cx + 0.5, cy + 0.5
                    dx, dy = bx - ax, by - ay
                    l2 = dx * dx + dy * dy
                    tt = 0 if l2 == 0 else max(0, min(1, ((px - ax) * dx + (py - ay) * dy) / l2))
                    qx, qy = ax + dx * tt, ay + dy * tt
                    if (px - qx) ** 2 + (py - qy) ** 2 <= r * r:
                        if t == "colina":
                            alt[cy][cx] = c.get("nivel", 2)
                        elif t == "rio":
                            ter[cy][cx], alt[cy][cx] = "agua", 0
                        elif t == "vado":
                            ter[cy][cx], alt[cy][cx] = t, 0
                        elif t in ("puente", "isla"):
                            ter[cy][cx], alt[cy][cx] = t, 1
                        else:
                            ter[cy][cx] = t
    return ter, alt


def mapa_svg(mapa):
    S = 6
    w, h = mapa["ancho"], mapa["alto"]
    ter, alt = rasterizar(mapa)
    out = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w*S+230} {h*S}" width="{w*S+230}" height="{h*S}" font-family="sans-serif" font-size="11">',
           f'<rect width="{w*S+230}" height="{h*S}" fill="#1c1a17"/>']
    for y in range(h):
        for x in range(w):
            t = ter[y][x]
            col = COLORES["colina"] if (t == "llano" and alt[y][x] == 2) else COLORES[t]
            out.append(f'<rect x="{x*S}" y="{y*S}" width="{S}" height="{S}" fill="{col}"/>')
    for g in range(0, w + 1, 16):
        out.append(f'<line x1="{g*S}" y1="0" x2="{g*S}" y2="{h*S}" stroke="#000" stroke-opacity="0.15"/>')
        out.append(f'<line x1="0" y1="{g*S}" x2="{w*S}" y2="{g*S}" stroke="#000" stroke-opacity="0.15"/>')
        out.append(f'<text x="{g*S+2}" y="10" fill="#fff" fill-opacity="0.6" font-size="9">{g}</text>')
        if g:
            out.append(f'<text x="2" y="{g*S-2}" fill="#fff" fill-opacity="0.6" font-size="9">{g}</text>')
    for z in mapa["zonas_expansion"]:
        x, y = z["pos"]
        out.append(f'<circle cx="{x*S}" cy="{y*S}" r="{z["radio"]*S}" fill="none" stroke="#fff" stroke-dasharray="6 4" stroke-width="2"/>')
        out.append(f'<text x="{x*S}" y="{(y-z["radio"])*S-4}" fill="#fff" text-anchor="middle" font-weight="bold">{z["nombre"]}</text>')
    icon = {"mina_oro": ("#f2c230", "O"), "mina_hierro": ("#8f99a3", "H"), "cantera": ("#d0ccc4", "P"), "bayas": ("#c0406a", "B"), "caza": ("#b07040", "C")}
    for r in mapa["recursos"]:
        x, y = r["pos"]
        col, letter = icon[r["tipo"]]
        out.append(f'<circle cx="{x*S}" cy="{y*S}" r="8" fill="{col}" stroke="#000"/><text x="{x*S}" y="{y*S+4}" text-anchor="middle" font-size="10" font-weight="bold">{letter}</text>')
    for n in mapa["neutrales"]:
        if n["tipo"] == "puente":
            continue
        x, y = n["pos"]
        out.append(f'<rect x="{x*S-7}" y="{y*S-7}" width="14" height="14" fill="#e8e0d0" stroke="#000" transform="rotate(45 {x*S} {y*S})"/>')
        out.append(f'<text x="{x*S+10}" y="{y*S-8}" fill="#fff">{n["nombre"]}</text>')
    for s in mapa["sendas_emboscada"]:
        (ax, ay), (bx, by) = s["entrada"], s["salida"]
        cx, cy = (ax + bx) / 2 - (8 if ax < 64 else -8), (ay + by) / 2 - (8 if ax < 64 else -8)
        out.append(f'<path d="M{ax*S},{ay*S} Q{cx*S-60*(1 if ax<64 else -1)},{cy*S-60*(1 if ax<64 else -1)} {bx*S},{by*S}" fill="none" stroke="#ff5a5a" stroke-width="3" stroke-dasharray="8 6"/>')
        out.append(f'<text x="{ax*S+8}" y="{ay*S+14}" fill="#ff8a8a">{s["nombre"]}</text>')
    for p in mapa["inicio"]:
        x, y = p["cg"]
        col = "#d9a21b" if p["jugador"] == 0 else "#b5382e"
        out.append(f'<rect x="{(x-2.5)*S}" y="{(y-2.5)*S}" width="{5*S}" height="{5*S}" fill="{col}" stroke="#000" stroke-width="2"/>')
        out.append(f'<text x="{x*S}" y="{(y+5)*S}" fill="#fff" text-anchor="middle" font-weight="bold">J{p["jugador"]+1} ({x},{y})</text>')
    lx = w * S + 12
    ley = [("llano", "Llano (nivel 1)"), ("colina", "Colina (nivel 2)"), ("bosque", "Bosque"), ("barro", "Barro"), ("camino", "Camino"),
           ("agua", "Río (intransitable)"), ("vado", "Vado"), ("puente", "Puente destructible")]
    out.append(f'<text x="{lx}" y="20" fill="#fff" font-size="14" font-weight="bold">{mapa["nombre"]} {w}×{h}</text>')
    for i, (k, t) in enumerate(ley):
        out.append(f'<rect x="{lx}" y="{36+i*20}" width="14" height="14" fill="{COLORES[k]}"/><text x="{lx+20}" y="{47+i*20}" fill="#fff">{t}</text>')
    y0 = 36 + len(ley) * 20 + 10
    for i, (k, (col, letter)) in enumerate(icon.items()):
        out.append(f'<circle cx="{lx+7}" cy="{y0+i*20+7}" r="7" fill="{col}"/><text x="{lx+20}" y="{y0+i*20+11}" fill="#fff">{letter}: {k.replace("_", " ")}</text>')
    y1 = y0 + len(icon) * 20 + 10
    out += [f'<rect x="{lx}" y="{y1}" width="12" height="12" fill="#e8e0d0" transform="rotate(45 {lx+6} {y1+6})"/><text x="{lx+20}" y="{y1+11}" fill="#fff">Estructura neutral</text>',
            f'<line x1="{lx}" y1="{y1+30}" x2="{lx+14}" y2="{y1+30}" stroke="#ff5a5a" stroke-width="3" stroke-dasharray="4 3"/><text x="{lx+20}" y="{y1+34}" fill="#fff">Senda de emboscada</text>',
            f'<circle cx="{lx+7}" cy="{y1+52}" r="7" fill="none" stroke="#fff" stroke-dasharray="3 2"/><text x="{lx+20}" y="{y1+56}" fill="#fff">Zona de expansión</text>']
    out.append("</svg>")
    return "\n".join(out)


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    units = load("data/medieval/unidades.json")["unidades"]
    rules = load("data/reglas/combate.json")
    (OUT / "unidades_medieval.md").write_text(unidades_md(units))
    (OUT / "edificios_medieval.md").write_text(edificios_md(load("data/medieval/edificios.json")))
    (OUT / "tecnologias_medieval.md").write_text(tecnologias_md(load("data/medieval/tecnologias.json")))
    md, fallos = enfrentamientos_md(units, rules)
    (OUT / "enfrentamientos_medieval.md").write_text(md)
    (OUT / "paso_del_vado.svg").write_text(mapa_svg(load("data/mapas/paso_del_vado.json")))
    print("Generado en", OUT, f"· duelos del triángulo que fallan: {len(fallos)}")
    for a, b, r in fallos:
        print(f"  {a} vs {b}: {r*100:+.0f}")


if __name__ == "__main__":
    main()
