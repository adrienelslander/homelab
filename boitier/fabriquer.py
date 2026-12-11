#!/usr/bin/env python3
"""Exporte toutes les pièces du boîtier (OpenSCAD), puis contrôle chaque maillage :
fermé, d'un seul tenant, posé à plat, dans le plateau (H2D Pro pour le PETG, A1 Mini pour le TPU), et surtout
imprimable SANS SUPPORT (surplombs > 45° et longueur réelle des ponts).

Usage : python fabriquer.py   (écrit stl/ et controle.json)
"""
import json, math, os, re, subprocess, sys
from pathlib import Path
import numpy as np
import trimesh
from shapely.geometry import Polygon, LineString, Point
from shapely.ops import unary_union

ICI = Path(__file__).resolve().parent
SCAD = ICI / "boitier-pavilion14.scad"
OPENSCAD = Path(os.environ.get("OPENSCAD", "openscad"))
STL = ICI / "stl"
PLATEAU = (325.0, 320.0, 325.0)   # H2D Pro, buse gauche (profil Bambu Studio) : PETG
PLATEAU_TPU = (180.0, 180.0, 180.0)   # A1 Mini : le TPU ne passe que sur elle
MARGE = 3.0                       # marge mini au bord du plateau

# nom OpenSCAD, nom de fichier, matière, quantité
PIECES = [
    ("base_left",   "fond-gauche",       "PETG", 1),
    ("base_right",  "fond-droit",        "PETG", 1),
    ("cover_left",  "couvercle-gauche",  "PETG", 1),
    ("cover_right", "couvercle-droit",   "PETG", 1),
    ("filter",      "filtre-dessous",    "PETG", 1),
    ("test_panel",  "piece-test-arriere", "PETG", 1),
    ("foot",        "pied",              "TPU",  4),
    ("frame_pad",   "cale-cadre",        "TPU",  8),
    ("guide_pad",   "cale-equerre",      "TPU",  6),
    ("charger_pad", "cale-chargeur",     "TPU",  2),
    ("mains_plug",  "bouchon-secteur",   "TPU",  1),
    ("cable_strap", "attache-cable",     "TPU",  6),
]

PONT_MAX = {"PETG": 40.0, "TPU": 15.0}   # longueur de pont acceptée (mm)
ANGLE_MAX = 45.0                        # surplomb accepté depuis la verticale


def exporter(nom):
    out = STL / f"{nom}.stl"
    r = subprocess.run([str(OPENSCAD), "--backend=Manifold", "-o", str(out), "-D", f'part="{nom}"', str(SCAD)],
                       capture_output=True, text=True, timeout=1800)
    log = r.stdout + r.stderr
    problemes = [l for l in log.splitlines() if re.search(r"WARNING|ERROR|ATTENTION|assert", l)]
    if r.returncode != 0 or not out.exists():
        problemes.append(f"OpenSCAD a échoué (code {r.returncode})")
    echos = [l[7:-1] for l in log.splitlines() if l.startswith('ECHO: "')]
    return out, problemes, echos


def ponts(m, faces_idx):
    """Longueur réelle des ponts : pour chaque zone horizontale tournée vers le bas, on
    cherche, sous elle, la matière sur laquelle elle s'appuie de part et d'autre."""
    res = []
    if len(faces_idx) == 0:
        return res
    sous = m.submesh([faces_idx], append=True)
    for comp in sous.split(only_watertight=False):
        z = float(comp.vertices[:, 2].mean())
        poly = unary_union([Polygon(t[:, :2]).buffer(0.01) for t in comp.triangles if Polygon(t[:, :2]).area > 1e-9])
        if poly.is_empty or poly.area < 0.5:
            continue
        sec = m.section(plane_origin=[0, 0, z - 0.2], plane_normal=[0, 0, 1])
        if sec is None:
            continue
        p2, _ = sec.to_2D(to_2D=np.eye(4))
        mat = unary_union([pg.buffer(0) for pg in p2.polygons_full]) if len(p2.polygons_full) else None
        if mat is None or mat.is_empty:
            continue
        minx, miny, maxx, maxy = poly.bounds
        pas = max(0.8, min(maxx - minx, maxy - miny) / 12, math.sqrt(poly.area) / 25)
        pire, ou = 0.0, None
        for x in np.arange(minx + pas / 2, maxx, pas):
            for y in np.arange(miny + pas / 2, maxy, pas):
                p = Point(x, y)
                if not poly.contains(p) or mat.distance(p) <= 1.2:   # appuyé (porte-à-faux ≤ 1,2 mm)
                    continue
                meilleur = math.inf
                for a in (0, 45, 90, 135):
                    d = np.array([math.cos(math.radians(a)), math.sin(math.radians(a))])
                    cotes = []
                    for sgn in (1, -1):
                        ligne = LineString([(x, y), (x + sgn * 500 * d[0], y + sgn * 500 * d[1])])
                        inter = ligne.intersection(mat)
                        cotes.append(p.distance(inter) if not inter.is_empty else math.inf)
                    meilleur = min(meilleur, cotes[0] + cotes[1])
                if meilleur > pire:
                    pire, ou = meilleur, (round(x, 1), round(y, 1))
        if pire > 0:
            res.append({"z": round(z, 2), "pont_mm": round(pire, 1) if pire < 1e6 else "sans appui",
                        "ou": ou, "surface_mm2": round(poly.area, 1)})
    return res


def controler(chemin, matiere):
    m = trimesh.load(chemin)
    rap = {"faces": int(len(m.faces))}
    rap["ferme"] = bool(m.is_watertight)
    rap["orientation_coherente"] = bool(m.is_winding_consistent)
    rap["volume_cm3"] = round(m.volume / 1000, 2)
    corps = m.split(only_watertight=False)
    rap["morceaux"] = len(corps)
    b = m.bounds
    dims = b[1] - b[0]
    rap["dimensions_mm"] = [round(float(v), 1) for v in dims]
    rap["pose_a_plat"] = bool(abs(b[0][2]) < 0.01)
    lx, ly = sorted(dims[:2], reverse=True)
    pl = PLATEAU_TPU if matiere == "TPU" else PLATEAU
    rap["plateau"] = "A1 Mini" if matiere == "TPU" else "H2D Pro"
    rap["tient_sur_plateau"] = bool(lx <= pl[0] - 2 * MARGE and ly <= pl[1] - 2 * MARGE and dims[2] <= pl[2])
    # surface de contact avec le plateau
    bas = [i for i, f in enumerate(m.faces) if m.face_normals[i][2] < -0.999 and m.vertices[f][:, 2].max() < 0.01]
    rap["contact_plateau_cm2"] = round(float(m.area_faces[bas].sum()) / 100, 1)
    # surplombs : faces tournées vers le bas, hors plateau
    nz = m.face_normals[:, 2]
    zmin = m.vertices[m.faces][:, :, 2].min(axis=1)
    hors_plateau = zmin > 0.05
    lim = -math.sin(math.radians(ANGLE_MAX)) - 0.02
    horiz = np.where((nz < -0.985) & hors_plateau)[0]
    pentes = np.where((nz < lim) & (nz >= -0.985) & hors_plateau)[0]
    # pentes > 45° : regroupées ; les petites (trous horizontaux, chanfreins) sont sans conséquence
    groupes = []
    if len(pentes):
        sub = m.submesh([pentes], append=True)
        for c in sub.split(only_watertight=False):
            e = c.bounds[1] - c.bounds[0]
            # partie à plus de 60° : un dessous de petit cylindre (bossage, trou) reste fin
            r60 = np.where(c.face_normals[:, 2] < -math.sin(math.radians(60)))[0]
            if len(r60):
                e6 = c.vertices[c.faces[r60]].reshape(-1, 3)
                e6 = e6.max(axis=0) - e6.min(axis=0)
                raide_large, raide_mm2 = float(min(e6[0], e6[1])), float(c.area_faces[r60].sum())
            else:
                raide_large, raide_mm2 = 0.0, 0.0
            groupes.append({"raide_large_mm": round(raide_large, 2), "raide_mm2": round(raide_mm2, 1),"surface_mm2": round(float(c.area), 1), "etendue_mm": round(float(max(e[0], e[1])), 1),
                            "z": round(float(c.bounds[0][2]), 1),
                            "angle_max": round(math.degrees(math.acos(max(-1, min(1, -float(c.face_normals[:, 2].min()))))), 0)})
    rap["pentes_raides"] = [g for g in groupes if g["raide_large_mm"] > 1.5 and g["raide_mm2"] > 4]
    rap["pentes_petites"] = len(groupes) - len(rap["pentes_raides"])
    rap["ponts"] = ponts(m, horiz)
    lim_pont = PONT_MAX[matiere]
    rap["ponts_trop_longs"] = [p for p in rap["ponts"] if p["pont_mm"] == "sans appui" or p["pont_mm"] > lim_pont]
    rap["pont_le_plus_long"] = max([p["pont_mm"] for p in rap["ponts"] if p["pont_mm"] != "sans appui"], default=0)
    rap["ok"] = (rap["ferme"] and rap["orientation_coherente"] and rap["morceaux"] == 1 and rap["pose_a_plat"]
                 and rap["tient_sur_plateau"] and not rap["ponts_trop_longs"] and not rap["pentes_raides"])
    return rap


def main():
    STL.mkdir(exist_ok=True)
    seules = set(sys.argv[1:])
    rapport, echos_modele = {}, None
    for nom, fichier, matiere, qte in PIECES:
        if seules and nom not in seules:
            continue
        print(f"→ {nom} …", flush=True)
        chemin, problemes, echos = exporter(nom)
        if echos_modele is None:
            echos_modele = echos
        cible = STL / f"{fichier}.stl"
        if chemin.exists():
            chemin.replace(cible)
        r = {"fichier": cible.name, "matiere": matiere, "quantite": qte, "openscad": problemes or "aucun avertissement"}
        if cible.exists():
            r.update(controler(cible, matiere))
        r["ok"] = bool(r.get("ok")) and not problemes
        rapport[nom] = r
        etat = "OK" if r["ok"] else "À CORRIGER"
        print(f"   {etat} · {r.get('dimensions_mm')} mm · {r.get('volume_cm3')} cm³ · pont max {r.get('pont_le_plus_long')} mm"
              f" · pentes raides {len(r.get('pentes_raides', []))}", flush=True)
        if not r["ok"]:
            for k in ("openscad", "ferme", "morceaux", "pose_a_plat", "tient_sur_plateau", "ponts_trop_longs", "pentes_raides"):
                print(f"      {k}: {r.get(k)}")
    if seules and (ICI / "controle.json").exists():   # contrôle partiel : on complète le rapport existant
        ancien = json.loads((ICI / "controle.json").read_text())
        ancien["pieces"].update(rapport); rapport = ancien["pieces"]; echos_modele = echos_modele or ancien.get("modele")
    (ICI / "controle.json").write_text(json.dumps({"modele": echos_modele, "pieces": rapport}, ensure_ascii=False, indent=1))
    print("Tout est OK" if all(r["ok"] for r in rapport.values()) else "Des pièces sont à corriger")


if __name__ == "__main__":
    main()
