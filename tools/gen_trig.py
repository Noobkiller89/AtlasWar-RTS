#!/usr/bin/env python3
"""Genera sim/trig_tables.gd: tablas trigonométricas enteras para la simulación determinista.

Ángulos en unidades de 4096 por vuelta. Valores escalados a 1024 (= 1.0).
Las tablas se generan una vez y se versionan: así todos los dispositivos usan
exactamente los mismos enteros, sin depender de la libm de cada plataforma.
"""
import math
from pathlib import Path

SIN_Q = [round(math.sin(i * 2 * math.pi / 4096) * 1024) for i in range(1025)]
# ATAN_T[t] = ángulo (0..512) cuya tangente es t/1024, para t en 0..1024.
ATAN_T = [round(math.atan(t / 1024) * 4096 / (2 * math.pi)) for t in range(1025)]


def fmt(values):
    rows = [", ".join(str(v) for v in values[i:i + 32]) for i in range(0, len(values), 32)]
    return "[\n\t" + ",\n\t".join(rows) + "\n]"


out = Path(__file__).resolve().parent.parent / "sim" / "trig_tables.gd"
out.write_text(
    "extends RefCounted\n"
    "## GENERADO por tools/gen_trig.py. No editar a mano.\n\n"
    f"const SIN_Q: PackedInt32Array = {fmt(SIN_Q)}\n\n"
    f"const ATAN_T: PackedInt32Array = {fmt(ATAN_T)}\n"
)
print("escrito", out)
