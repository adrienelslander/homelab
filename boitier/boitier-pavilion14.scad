// =====================================================================
//  Boîtier serveur pour HP Pavilion 14-ce0043nf : modèle paramétrique
//  Version 0.12 : 10 décembre 2026
//  Unités : mm. OpenSCAD 2021.01 ou plus récent (idéalement une version
//  de développement avec Manifold activé : rendu rapide et maillage propre).
//
//  Utilisation :
//   1. Ajuster les paramètres « À MESURER » (Fenêtre > Customizer).
//   2. Choisir la pièce avec `part`.
//   3. F6 (rendu), puis Fichier > Exporter > STL.
//   (fabriquer.py exporte et contrôle toutes les pièces.)
//
//  Repère : X = largeur (gauche → droite), Y = profondeur (avant → arrière),
//  Z = hauteur. Façade en Y = 0, connectique à l'arrière (Y max).
//
//  Circulation de l'air, pensée contre la poussière :
//   - UNE entrée : une grille dans le fond, juste sous la grille d'aspiration du
//     portable (le chemin le plus court), fermée par un filtre PETG clipsé dessous,
//     qui se retire en retournant la boîte. Façade entièrement lisse ;
//   - UNE sortie : le portable souffle l'air chaud vers l'ARRIÈRE, sur toute sa
//     hauteur. Un conduit étanche le prend là, longe l'arrière jusqu'à une chambre
//     dans le coin arrière gauche, qui le rejette par des lamelles inclinées vers
//     le HAUT (l'air chaud monte, loin de l'aspiration qui est sous la boîte).
//     Cloisons emboîtées dans le couvercle, arête PETG sous le bord arrière du
//     portable : l'air chaud ne peut aller nulle part ailleurs ;
//   - tout le reste est fermé : fond plein, dessus plein, ports arrière
//     bouchés par les prises elles-mêmes, câble secteur serré dans un bouchon.
//   Pas de ventilateur ajouté : c'est celui du portable qui fait circuler l'air.
//
//  Impression à l'Obilab (IUT) :
//   - PETG blanc sur la Bambu Lab H2D Pro (plateau 325 × 320) : fond et couvercle
//     en 2 moitiés de 220,5 × 317 mm chacun, filtre, pièce test ;
//   - TPU 95A sur l'A1 Mini (plateau 180 × 180) : pieds, cales, bouchon, attaches,
//     toutes de moins de 11 cm.
//
//  Historique : v0.2 → v0.10, versions précédentes non publiées.
//  v0.11 : aspiration par le fond + filtre clipsé, façade lisse, lamelles vers le haut.
//  v0.12 : filtre en PETG, cale du cadre en 8 cales courtes, arête PETG à la place de
//  la lèvre TPU, prises arrière écartées de 44 mm et vissées contre un mur aminci.
// =====================================================================

/* [Pièce à afficher] */
part = "assembly"; // [assembly, base, cover, base_left, base_right, cover_left, cover_right, filter, foot, frame_pad, guide_pad, charger_pad, mains_plug, cable_strap, test_panel]
explode = 25;      // écart du couvercle dans la vue d'ensemble

/* [Portable : À MESURER] */
pc = [330, 228, 20];       // largeur, profondeur, épaisseur fermé, patins compris (relevé)
pc_clr = 1.5;              // jeu autour du portable (comblé par les cales TPU des équerres)
front_clear = 9;           // espace devant le portable (place des éclisses de jonction)
standoff_h = 12;           // hauteur sous le portable (arrivée d'air de son ventilateur)
// patins du portable : oblongs, chacun dans l'axe coin → centre du portable (ils dessinent
// une croix). Longueur à confirmer au relevé (35 ou 45 mm) ; centre estimé sur la photo.
patin = [35, 10];          // longueur, largeur d'un patin (pilule)
patin_h = 2;               // épaisseur des patins (comprise dans pc[2]) : sert au joint sous le portable
patin_pocket = 1;          // profondeur des logements des patins dans les appuis
patin_d = 50;              // distance du coin du portable au centre du patin, le long de la diagonale
// grille d'aspiration sous le portable (relevé) : [début depuis la gauche, début depuis l'avant,
// largeur, profondeur]. Sert aux contrôles (rien ne doit la masquer) et au rendu.
intake = [60, 132, 210, 24];

/* [Maintien de l'écran] */
lid_gap = 8;       // espace entre le dessus du portable et le couvercle
rib_clear = 4;     // marge entre les nervures du couvercle et le capot, même chargé
pad_t = 3;         // épaisseur des cales TPU à ailettes (cadre presseur, chargeur)
pad_compress = 1;  // écrasement des cales au serrage : le portable est plaqué sur ses cales
frame_inset = 6;   // retrait du cadre presseur depuis les bords du capot
frame_w = 8;       // largeur du cadre presseur

/* [Air et poussière : À MESURER] */
left_clear = 47;            // espace côté gauche : prise USB + son câble (= fiche + courbure + 3)
right_clear = 47;           // espace côté droit : alimentation, RJ45, USB + leurs câbles
band_z0 = 5;                // bas des lamelles de sortie, au-dessus du fond intérieur
band_h = 26;                // hauteur de la zone des lamelles de sortie
louver_h = 2.4;             // hauteur d'une fente de lamelle
louver_pitch = 4.4;         // pas des lamelles
mesh_pitch = 2.0;           // tamis du filtre : pas 2 et brins de 0,8 = trous de 1,2 mm (1.6 = plus fin, moins d air)
mesh_rib = 0.8;

/* [Sortie d'air chaud : À MESURER] */
// Le portable souffle l'air chaud vers l'ARRIÈRE, sur toute sa hauteur, entre ses deux
// charnières. Cotes prises portable posé à plat, clavier vers soi, depuis son bord GAUCHE.
// Le conduit longe tout l'arrière vers la gauche et débouche dans une chambre fermée, dans
// le coin arrière gauche (derrière le portable : les prises des flancs sont toutes à
// l'arrière), qui rejette l'air par des lamelles sur le flanc gauche et sur le mur arrière.
// Le circuit est étanche : cloisons pleine hauteur emboîtées dans des rainures du
// couvercle, nervure derrière le portable, arête PETG sous son bord arrière.
exhaust_x0 = 62;            // début de la zone qui souffle l'air chaud (relevé : entre les charnières)
exhaust_w = 206;            // largeur de la zone qui souffle l'air chaud (330 - 2 × 62)
exhaust_z = [2, 20];        // bas et haut de la sortie (aperçu seulement : toute la hauteur du portable)
fan_out = 700;              // section de sortie du ventilateur du portable (estimée) : le débit
                            // est celui de son unique ventilateur, quelle que soit la largeur de la fente
duct_d = 17;                // profondeur du conduit derrière la charnière (section ≥ sortie du portable)
air_guides = true;          // congés de guidage dans les coudes du circuit d'air chaud
guide_r_chamber = 25;       // rayon du congé qui renvoie l'air de la chambre vers les lamelles

/* [Chargeur : À MESURER] */
charger = [185, 45, 30];    // HP 65 W : longueur parties rigides des câbles comprises, largeur, hauteur (relevé)
charger_block = 105;        // longueur du bloc seul ; rigides : 50 côté secteur, 30 côté portable (relevé)
charger_gap = [1, 7.5];     // jeu devant / derrière le chargeur (derrière : place de l'éclisse de jonction)
// espace libre au bout du chargeur, APRÈS la partie rigide des câbles (déjà comptée dans
// les 185 mm) : [côté câble 19 V, qui file tout droit dans la cloison ; côté câble
// secteur, qui tourne à 90° vers l'arrière (rayon de courbure + diamètre du câble)]
charger_ends = [6, 28];
mains_d = 5;                // diamètre du câble secteur (relevé)
mains_h = 15;               // hauteur du câble secteur au-dessus du fond : centré sur le bloc (relevé)
rail_h = 8;                 // rails qui calent le chargeur

/* [Panneau arrière] */
// prises de la façade arrière, placées automatiquement juste à droite du compartiment
// du chargeur : [type (0 = rallonge USB vissée, 1 = keystone), profondeur occupée
// à l'intérieur (corps + fiche du câble + courbure), nom]
rear_ports_def = [
  [0, 40, "USB-A"], [0, 40, "USB-A"], [1, 62, "RJ45"]
];
port_pitch = 44;            // entraxe des prises arrière : chaque rallonge a ses 2 vis (oreilles ~40 mm de long)
usb_cut = [14, 7];          // découpe d'une rallonge USB-A encastrable (selon le modèle acheté)
usb_screw_dx = 30;          // entraxe des vis de la rallonge USB (0 = sans vis)
ks_cut = [14.8, 16.2];      // découpe d'un module keystone (largeur, hauteur)
ks_panel_t = 1.8;           // épaisseur de mur où clipse le keystone
usb_panel_t = 1.2;          // mur aminci où se visse la rallonge USB (posée de l'intérieur, oreilles contre le mur)
usb_ear = [42, 13];         // logement des oreilles de la rallonge, côté intérieur (longueur, hauteur)

/* [Prises du portable : À MESURER] */
// [côté (-1 gauche, 1 droite), centre depuis l'AVANT du portable, hauteur du centre
//  au-dessus du DESSOUS du portable, longueur rigide de la fiche branchée
//  (ce qui DÉPASSE du portable : fiche + manchon, jusqu'où le câble peut plier), nom]
//  Valeurs typiques en attendant le relevé : USB-A ~30, RJ45 avec manchon ~30, jack HP ~32.
//  Relevé : à droite, alimentation tout au fond et RJ45 1 cm devant ; à gauche, 2 USB
//  espacés de 5 mm, le plus en arrière à 5 mm du fond. Hauteurs et longueurs : typiques.
lp_ports = [
  [ 1, 218, 7, 32, "alimentation"],
  [ 1, 195, 7, 30, "RJ45"],
  [-1, 216, 7, 30, "USB-A gauche arrière"],
  [-1, 197, 7, 30, "USB-A gauche avant"]
];
bend_r = 12;                // rayon de courbure mini des câbles en sortie de fiche

/* [Boîtier] */
wall = 3;
floor_t = 2.4;
top_t = 3;
sock_h = 6;                 // douilles sous le couvercle où se vissent les vis venant du dessous
cb_h = 6;                   // profondeur du logement de tête de vis sous le fond
corner_r = 6;
screw_hole = 2.6;           // M3 auto-taraudeuse (4.0 pour un insert laiton)
foot_h = 12;                // pieds TPU : surélèvent le boîtier, ne glissent pas, amortissent
foot_d = 24;
foot_pin_d = 5;             // tige clipsée des pieds

/* [Impression] */
split = "halves";           // [none, halves] : halves = 2 moitiés
bed = [325, 320];           // Bambu Lab H2D Pro, une seule buse (Obilab)
split_offset = 0;           // déplacer la couture si besoin
tab_pitch = 45;             // entraxe des queues d'aronde
tab_clear = 0.2;            // jeu des queues d'aronde
flange_t = 5;               // demi-largeur des éclisses collées qui relient les moitiés
flange_d = 7;               // saillie des éclisses depuis le mur

/* [Hidden] */
$fn = 32;
eps = 0.01;
bay_w = 2 + charger_ends[0] + charger[0] + charger_ends[1];
bay_d = 2 + charger_gap[0] + charger[1] + charger_gap[1];
// le mur du fond du conduit sert aussi de mur avant au compartiment chargeur (un seul mur, pas deux collés)
rear_zone = duct_d + bay_d;
in_x = left_clear + 2*pc_clr + pc[0] + right_clear;
in_y = front_clear + pc[1] + pc_clr + rear_zone;
in_z = standoff_h + pc[2] + lid_gap;
out = [in_x + 2*wall, in_y + 2*wall, floor_t + in_z];
pc_o = [wall + left_clear + pc_clr, wall + front_clear, floor_t + standoff_h - patin_pocket];   // patins dans leurs logements
split_x = split != "none";
sx = split_x ? (out[0] - 8)/2 + split_offset : out[0] + 1000;
piece = [split_x ? max(sx + 8, out[0] - sx) : out[0], out[1]];

// --- circuit de l'air chaud
ex_c = pc_o[0] + exhaust_x0 + exhaust_w/2;          // centre de la zone qui souffle (repère boîtier)
y_l = pc_o[1] + pc[1] + pc_clr;                     // arrière de la zone du portable
duct_y1 = y_l + duct_d;                             // fond du conduit arrière (sa cloison suit)
ex_s = -1;                                          // air chaud évacué à gauche (seule disposition prévue)
cham_x1 = pc_o[0] - pc_clr;                         // chambre de sortie : de wall à cham_x1, derrière y_l
ch_y0 = y_l + 2;                                    // début de la chambre (après sa cloison avant)
dx0 = cham_x1;                                      // étendue du conduit arrière
dx1 = pc_o[0] + exhaust_x0 + exhaust_w + 2;
gap_y0 = y_l - pc_clr + 0.3;                        // fente entre l'arrière du portable et le conduit

// --- chargeur : derrière le conduit, côté sortie d'air ; les prises arrière sont à sa
//     droite, avec toute la profondeur
bay_s = ex_s;
bay_x0 = cham_x1 + 2;                               // juste à droite de la chambre de sortie
bay_x1 = bay_x0 + bay_w;
bay_y0 = wall + in_y - bay_d;
part_x = bay_s < 0 ? bay_x1 - 2 : bay_x0;           // cloison du bout intérieur (passage du 19 V)
ch_o = [bay_s < 0 ? bay_x0 + charger_ends[1] : bay_x0 + 2 + charger_ends[0],
        bay_y0 + 2 + charger_gap[0], floor_t];      // coin du chargeur
mains_x = bay_x0 + 9;                               // rayon de courbure du câble secteur : ~20 mm
mains_zc = floor_t + mains_h;
rp_x0 = part_x + 2 + 4 + usb_screw_dx/2 + 4;        // prises arrière : juste à droite du chargeur
function rp_list() = [for (i = [0 : len(rear_ports_def) - 1])
  let (r = rear_ports_def[i])
    [rp_x0 - bay_s * i * port_pitch, r[0], r[1], r[2]]];
function rear_room(x) = out[1] - wall - ((x > dx0 - 12 && x < dx1 + 12) ? duct_y1 + 2 : y_l);

port_z = floor_t + in_z/2;
band_z = floor_t + band_z0;
left_mid = (wall + pc_o[0] - pc_clr)/2;                     // milieu de la zone câbles gauche
right_mid = (pc_o[0] + pc[0] + pc_clr + out[0] - wall)/2;   // milieu de la zone câbles droite
lip_h = 3; lip_w = 2; lip_c = 0.4;
grid_h = lid_gap - rib_clear;                               // nervures sous le couvercle
frame_h = out[2] - (pc_o[2] + pc[2]) - pad_t + pad_compress;   // la cale TPU est écrasée de pad_compress
charger_press_h = out[2] - (floor_t + charger[2]) - pad_t + pad_compress;
boss_d = 9;
seam_keepout = 12;
boss_cand = [
  [wall + 4, wall + 4], [out[0] - wall - 4, wall + 4],
  [out[0]/2 - 40, wall + 4], [out[0]/2 + 40, wall + 4],   // mordent dans le mur (tangentes = maillage non fermé)
  [wall + 4, out[1] - wall - 4], [out[0] - wall - 4, out[1] - wall - 4],
  [out[0]/2 - 40, out[1] - wall - 4], [out[0]/2 + 40, out[1] - wall - 4],
  [wall + 4, (wall + y_l)/2],
  [ex_s < 0 ? out[0] - wall - 4 : wall + 4, out[1]/2 + 30]
];
// pas de vis au milieu du compartiment chargeur (elle gênerait le bloc) ; les coins restent
boss_pts = [for (p = boss_cand)
  if (!(p[1] > bay_y0 && p[0] > bay_x0 + 10 && p[0] < bay_x1 - 10)) p];
foot_pts = [[20, 20], [out[0] - 20, 20], [20, out[1] - 20], [out[0] - 20, out[1] - 20]];
gallery_y = pc_o[1] + pc[1] - 7;                           // galerie de câbles sous l'arrière du portable (entre appuis et jupe)
anchor_list = [                       // [position, angle] : ancrages pour les attaches TPU
  [[pc_o[0] + 50, gallery_y], 0], [[200, gallery_y], 0], [[pc_o[0] + 250, gallery_y], 0],
  [[left_mid, pc_o[1] + 20], 90], [[right_mid, pc_o[1] + 20], 90],
  [[left_mid, pc_o[1] + 120], 90]
];
diag_a = atan2(pc[1], pc[0]);                              // angle de la diagonale du portable
// [x, y, angle] du centre de chaque patin (repère boîtier), axe pointé vers le centre du portable
function standoff_pts() = [for (sx_ = [-1, 1], sy_ = [-1, 1])
  let (a = atan2(-sy_ * sin(diag_a), -sx_ * cos(diag_a)))
    [pc_o[0] + pc[0]/2 + sx_ * (pc[0]/2 - patin_d * cos(diag_a)),
     pc_o[1] + pc[1]/2 + sy_ * (pc[1]/2 - patin_d * sin(diag_a)), a]];

assert(in_z >= charger[2] + 2, "Chargeur trop haut : augmenter lid_gap ou standoff_h");
assert(front_clear >= flange_d + 2, "front_clear trop petit pour les éclisses de façade");
assert(wall >= ks_panel_t + 0.4, "Mur trop fin pour le module keystone");
assert(band_z + band_h < out[2] - lip_h - 3, "Bandeaux trop hauts : ils touchent le couvercle");
echo(str("Boîtier (sans couvercle ni pieds) : ", out[0], " × ", out[1], " × ", out[2], " mm"));
echo(str("Hauteur totale avec couvercle et pieds : ", out[2] + top_t + foot_h, " mm"));
echo(str("Plus grand morceau à imprimer : ", piece[0], " × ", piece[1], " mm"));
fits = (max(piece) <= max(bed) - 8 && min(piece) <= min(bed) - 8);
echo(fits ? "Les morceaux tiennent sur le plateau (au moins 4 mm de marge par côté)."
          : "ATTENTION : un morceau dépasse du plateau.");
echo("Air chaud : conduit arrière étanche vers la chambre du coin arrière gauche (lamelles flanc + arrière).");
echo(str("Surface d'entrée d'air (grille du fond) : ~", round(gr_open), " mm² ; à travers le tamis : ~",
         round(gr_open * pow((mesh_pitch - mesh_rib)/mesh_pitch, 2)), " mm²"));
echo(str("Surface de sortie d'air (lamelles) : ~",
         round(louver_len * floor((band_h - louver_h)/louver_pitch + 1) * louver_h), " mm² ; section du conduit arrière : ~",
         round(duct_d * (in_z - 1)), " mm²"));
ex_area = min(exhaust_w * (exhaust_z[1] - exhaust_z[0]), fan_out);
echo(duct_d * (in_z - 1) >= 0.85 * ex_area
     ? str("Conduit arrière : section ", round(duct_d * (in_z - 1)), " mm² pour une sortie de ~", ex_area, " mm² : OK")
     : str("ATTENTION : conduit arrière trop étroit (", round(duct_d * (in_z - 1)), " mm² pour une sortie de ~", ex_area, " mm²) : augmenter duct_d"));
in_x0 = pc_o[0] + intake[0]; in_x1 = in_x0 + intake[2];
in_y0 = pc_o[1] + intake[1]; in_y1 = in_y0 + intake[3];
blocks = [for (p = standoff_pts()) if (p[0] > in_x0 - 28 && p[0] < in_x1 + 28 && p[1] > in_y0 - 28 && p[1] < in_y1 + 28) p];
echo(len(blocks) == 0 && gallery_y > in_y1 + 10 ? "Grille d'aspiration : dégagée (appuis et câbles à l'écart)."
                                                 : "ATTENTION : un appui ou la galerie de câbles passe sous la grille d'aspiration");
// prises du portable : la fiche et la courbure du câble tiennent-elles sur le côté ?
for (p = lp_ports) {
  room = p[0] < 0 ? left_clear : right_clear;
  need = p[3] + bend_r + 3;
  echo(need <= room ? str("Prise ", p[4], " : OK (", need, " mm sur ", room, ")")
                    : str("ATTENTION : prise ", p[4], " : il faut ", need, " mm, il n'y en a que ", room,
                          " → augmenter ", p[0] < 0 ? "left_clear" : "right_clear", " ou prendre une fiche coudée"));
  if (p[1] < guide_L + 6 || p[1] > pc[1] - guide_Lr - 6)
    echo(str("ATTENTION : prise ", p[4], " trop près d'un coin : l'équerre la gêne"));
  if (p[0] < 0 && pc_o[1] + p[1] + 9 > gap_y0)
    echo(str("ATTENTION : prise ", p[4], " contre la cloison de la chambre de sortie"));
}
// façade arrière : profondeur des prises, couture, vis de coin
for (r = rp_list()) {
  echo(r[2] <= rear_room(r[0]) - 1 ? str("Port arrière ", r[3], " : OK (", r[2], " mm de profondeur sur ", rear_room(r[0]) - 1, ")")
                                   : str("ATTENTION : port arrière ", r[3], " trop profond à cet endroit"));
  if (split_x && abs(r[0] - sx) < seam_keepout + 15) echo(str("ATTENTION : port arrière ", r[3], " sur la couture"));
  // demi-largeur réelle de la prise (rallonge USB vissée ou keystone) contre la vis de coin
  hw = r[1] == 0 ? usb_screw_dx/2 + 4 : ks_cut[0]/2 + 3;
  if (r[0] - hw < wall + 4 + boss_d/2 + 2 || r[0] + hw > out[0] - wall - 4 - boss_d/2 - 2)
    echo(str("ATTENTION : port arrière ", r[3], " trop près d'un coin"));
}
if (abs(part_x + 1 - sx) < 8)
  echo("ATTENTION : la cloison du chargeur tombe sur la couture, changer charger_ends ou split_offset");
echo(str("Maintien du portable : cale TPU du cadre écrasée de ", pc_o[2] + pc[2] - (out[2] - frame_h - pad_t),
         " mm, nervure arrière ", 0.5, " mm sous le dessus du capot ; boîte retournable"));
echo(str("Vis du couvercle : M3 × ", floor((out[2] + top_t - 1.5 - cb_h)/5)*5, " mm, posées par dessous"));

// --------------------------------------------------------------- outils

module rbox(s, r) {
  hull() for (x = [r, s[0] - r], y = [r, s[1] - r])
    translate([x, y, 0]) cylinder(r = r, h = s[2]);
}

// coque extérieure, arête basse chanfreinée (masque le bourrelet de première couche)
module outer_shell() {
  hull() {
    translate([0.6, 0.6, 0]) rbox([out[0] - 1.2, out[1] - 1.2, 1], corner_r - 0.6);
    translate([0, 0, 0.6]) rbox([out[0], out[1], out[2] - 0.6], corner_r);
  }
}

// ------------------------------------------------- cloisons intérieures

// emprise 2D des cloisons pleine hauteur : circuit d'air chaud et compartiment chargeur
module tall_walls2d(g = 0) {
  // cloison avant de la chambre de sortie, prolongée derrière le portable jusqu'au début de
  // sa sortie d'air : ferme la fente derrière la charnière gauche et le jeu le long du flanc
  translate([wall - 1 - g, gap_y0 - g]) square([pc_o[0] + exhaust_x0 - 1 - (wall - 1) + 2*g, y_l + 2 - gap_y0 + 2*g]);
  // cloison entre la chambre et le compartiment du chargeur
  translate([cham_x1 - g, duct_y1 - g]) square([2 + 2*g, out[1] - wall + 1 - duct_y1 + 2*g]);
  // conduit arrière : cloison du fond (avant du compartiment chargeur) et cloison du bout
  translate([cham_x1 - g, duct_y1 - g]) square([dx1 + 2 - cham_x1 + 2*g, 2 + 2*g]);
  translate([dx1 - g, gap_y0 - g]) square([2 + 2*g, duct_y1 + 2 - gap_y0 + 2*g]);
  air_guides2d(g);
  // cloison du bout du compartiment du chargeur (passage du 19 V)
  translate([part_x - g, bay_y0 - g]) square([2 + 2*g, wall + in_y - bay_y0 + 1 + 2*g]);
}

// congé concave dans un coin : c = coin, d = directions vers l'espace libre, r = rayon
module fillet2d(c, d, r, g = 0) {
  o = [c[0] + d[0]*r, c[1] + d[1]*r];
  offset(delta = g) polygon(concat([c], [for (a = [0 : 6 : 90]) [o[0] - d[0]*r*cos(a), o[1] - d[1]*r*sin(a)]]));
}

// guides d'air chaud : un ventilateur de portable pousse peu, chaque coude vif lui coûte.
// Deux congés pleine hauteur arrondissent les virages : bout du conduit, entrée de la chambre.
module air_guides2d(g = 0) if (air_guides) {
  fillet2d([dx1, duct_y1], [-1, -1], duct_d, g);            // bout du conduit : l'air part vers la gauche
  fillet2d([wall, ch_y0], [1, 1], duct_d, g);               // entrée de la chambre : virage vers l'arrière
}

// appuis oblongs sous les patins, avec un logement de 1 mm qui les empêche de glisser
module pill(l, w, h) { hull() for (s = [-1, 1]) translate([s*(l - w)/2, 0, 0]) cylinder(d = w, h = h); }
module standoffs() {
  for (p = standoff_pts()) translate([p[0], p[1], floor_t - eps]) rotate(p[2]) difference() {
    pill(patin[0] + 16, patin[1] + 5, standoff_h + eps);
    translate([0, 0, standoff_h - patin_pocket]) pill(patin[0] + 11, patin[1] + 1, 2);   // accepte 35 à 45 mm
  }
}

// équerre de coin : garde le châssis et le capot alignés (cales TPU clipsées dessus)
guide_g = 2.5; guide_L = 18;
guide_Lr = 4;    // équerres arrière : jambe le long du flanc réduite (prises du portable au fond)
guide_hgt = standoff_h + pc[2] - 2;
module guide(p, sx_, sy_) {
  g = guide_g; L = guide_L; Ly = sy_ > 0 ? guide_Lr : guide_L;
  translate([p[0], p[1], floor_t - eps]) {
    translate([sx_ < 0 ? -g : 0, sy_ < 0 ? -g : -Ly, 0]) cube([g, Ly + g, guide_hgt]);
    translate([sx_ < 0 ? -g : -L, sy_ < 0 ? -g : 0, 0]) cube([L + g, g, guide_hgt]);
  }
}
module guides() {
  x0 = pc_o[0] - pc_clr; x1 = pc_o[0] + pc[0] + pc_clr;
  y0 = pc_o[1] - pc_clr; y1 = pc_o[1] + pc[1] + pc_clr;
  guide([x0, y0], -1, -1); guide([x1, y0], 1, -1);
  guide([x0, y1], -1, 1);  guide([x1, y1], 1, 1);
}

// colonnes de vis : la vis entre PAR DESSOUS et se visse dans le couvercle
module bosses() {
  for (p = boss_pts) translate([p[0], p[1], floor_t - eps])
    cylinder(d = boss_d, h = in_z - sock_h + eps);
}
module boss_holes() {
  for (p = boss_pts) translate([p[0], p[1], -1]) {
    cylinder(d = 3.4, h = out[2] + 2);
    cylinder(d = 6.5, h = cb_h + 1);   // logement de la tête, sous le fond
    translate([0, 0, cb_h + 1 - eps]) cylinder(d1 = 6.5, d2 = 3.4, h = 1.55);   // plafond à 45° : sans support
  }
}

// éclisses qui relient les deux moitiés au niveau des murs avant et arrière (collées)
module wall_flanges() {
  fh = in_z - 5;
  if (split_x) for (y = [wall - 0.2, out[1] - wall - flange_d + 0.2])
    translate([sx - flange_t, y, floor_t - eps]) cube([2*flange_t, flange_d, fh]);
}

// rails bas de part et d'autre du chargeur : il ne peut plus glisser
module charger_rails() {
  x0 = ch_o[0] + 10; x1 = ch_o[0] + charger[0] - 10;
  translate([x0, ch_o[1] - 2.5, floor_t - eps]) cube([x1 - x0, 2, rail_h + eps]);
  // butées sur le mur arrière (l'éclisse de jonction en fait aussi office)
  bd = out[1] - wall - (ch_o[1] + charger[1] + 0.5);
  for (x = [ch_o[0] + 30, ch_o[0] + 100, ch_o[0] + 170]) if (abs(x - sx) > flange_t + 6)
    translate([x - 3, out[1] - wall - bd, floor_t - eps]) cube([6, bd + 0.2, 20]);
}

// arceau d'ancrage posé sur le fond (aucun trou) : l'attache TPU passe dessous
module anchor(p, a) {
  translate([p[0], p[1], floor_t - eps]) rotate(a) {
    for (s = [-1, 1]) translate([s*5.5 - 1.5, -2, 0]) cube([3, 4, 7]);
    translate([-7, -2, 5]) cube([14, 4, 2]);
  }
}

// ------------------------------------------------------- ouvertures

// façade arrière : 2 rallonges USB-A encastrables, keystone RJ45
module rear_ports() {
  yb = out[1] - wall - 1;
  for (r = rp_list()) if (r[1] == 0) translate([r[0], yb, port_z]) {
    translate([-usb_cut[0]/2, 0, -usb_cut[1]/2]) cube([usb_cut[0], wall + 2, usb_cut[1]]);
    if (usb_screw_dx > 0) for (s = [-1, 1])
      translate([s*usb_screw_dx/2, 0, 0]) rotate([-90, 0, 0]) cylinder(d = 3.2, h = wall + 2);
    // mur aminci : la fiche USB doit entrer à fond dans la prise posée derrière le mur
    // (plafond à 45° : imprimable sans support)
    hull() {
      translate([-usb_ear[0]/2, 0, -usb_ear[1]/2]) cube([usb_ear[0], 1, usb_ear[1] + (wall - usb_panel_t)]);
      translate([-usb_ear[0]/2, 0, -usb_ear[1]/2]) cube([usb_ear[0], 1 + wall - usb_panel_t, usb_ear[1]]);
    }
  }
  for (r = rp_list()) if (r[1] == 1) translate([r[0], yb, port_z]) {
    translate([-ks_cut[0]/2, 0, -ks_cut[1]/2]) cube([ks_cut[0], wall + 2, ks_cut[1]]);
    // mur aminci autour du keystone pour que son clip accroche
    translate([-(ks_cut[0] + 8)/2, 0, -(ks_cut[1] + 8)/2])
      cube([ks_cut[0] + 8, 1 + wall - ks_panel_t, ks_cut[1] + 8]);
  }
}

// encoche du câble secteur, ouverte vers le haut : on y pose le câble sans démonter
// sa prise, puis le bouchon TPU vient par dessus et le couvercle le plaque
module mains_notch() {
  translate([mains_x - mains_d/2, out[1] - wall - 1, mains_zc]) cube([mains_d, wall + 2, out[2]]);
  translate([mains_x, out[1] - wall - 1, mains_zc]) rotate([-90, 0, 0]) cylinder(d = mains_d, h = wall + 2);
}

// fentes de lamelles inclinées à 45° vers le HAUT (l'air chaud part en montant, loin de
// l'aspiration sous la boîte), sur les deux murs extérieurs de la chambre : arrière du
// flanc gauche et mur arrière. La chambre est fermée : rien n'y entre vers le portable.
lv_y = [ch_y0 + 4, out[1] - wall - 4 - boss_d/2 - 2];      // flanc gauche
lv_x = [wall + 4 + boss_d/2 + 2, cham_x1 - 4];             // mur arrière
louver_len = (lv_y[1] - lv_y[0]) + (lv_x[1] - lv_x[0]);
module exhaust_louvers() {
  n = floor((band_h - louver_h)/louver_pitch) + 1;
  for (i = [0 : n - 1]) {
    translate([0, lv_y[0], band_z + i*louver_pitch + wall/2])
      multmatrix([[1, 0, 0, 0], [0, 1, 0, 0], [-1, 0, 1, 0], [0, 0, 0, 1]])
        translate([-1, 0, 0]) cube([wall + 2, lv_y[1] - lv_y[0], louver_h]);
    translate([lv_x[0], out[1], band_z + i*louver_pitch + wall/2])
      multmatrix([[1, 0, 0, 0], [0, 1, 0, 0], [0, 1, 1, 0], [0, 0, 0, 1]])
        translate([0, -wall - 1, 0]) cube([lv_x[1] - lv_x[0], wall + 2, louver_h]);
  }
}

// arête d'étanchéité de la jupe (PETG, imprimée avec le fond) : elle monte jusqu'à
// seal_gap sous le dessous du portable. Plus de lèvre TPU (trop longue pour l'A1 Mini).
seal_gap = 0.5;             // jeu laissé sous le portable (à vérifier : dessous plat près du bord arrière ?)
seal_w = 1.6;
lip_y = pc_o[1] + pc[1] - 2;
lip_x0 = pc_o[0] + 1; lip_len = dx1 - pc_o[0] - 2.6;
seal_top = pc_o[2] + patin_h - seal_gap;   // dessous du capot = haut des patins

// ------------------------------------------- aspiration par le fond
// fentes dans le fond, sous la grille d'aspiration du portable ; zone pleine sur la
// couture (queues d'aronde). Le filtre PETG se clipse dessous par 4 clips fendus (rien à acheter).
gr_x = [in_x0 - 14, in_x1 + 14];
gr_y = [in_y0 - 22, in_y1 + 18];
gr_slot = 3; gr_pitch = 5;
gr_seam = [sx - 5, sx + 13];
gr_xs = [for (x = [gr_x[0] : gr_pitch : gr_x[1] - gr_slot]) if (x + gr_slot < gr_seam[0] || x > gr_seam[1]) x];
gr_open = len(gr_xs) * ((gr_y[1] - gr_y[0] - gr_slot) * gr_slot + PI*gr_slot*gr_slot/4);
fl_m = [13, 12];                                    // débord du filtre autour de la grille (place des clips)
fl_o = [gr_x[0] - fl_m[0], gr_y[0] - fl_m[1]];
fl_s = [gr_x[1] - gr_x[0] + 2*fl_m[0], gr_y[1] - gr_y[0] + 2*fl_m[1]];
clip_d = 3.6; clip_slot = 1.2; clip_bump = 0.25;    // clip fendu : 2 branches de 1,2 mm qui fléchissent
clip_hole = 3.8;                                     // trou du fond (le clip y entre en serrant ses branches)
clip_e = 6.5;                                        // axe des clips depuis les bords du filtre
clip_pts = [for (x = [fl_o[0] + clip_e, fl_o[0] + fl_s[0] - clip_e], y = [fl_o[1] + clip_e, fl_o[1] + fl_s[1] - clip_e]) [x, y]];
module floor_grille() {
  for (x = gr_xs) hull() for (y = [gr_y[0] + gr_slot/2, gr_y[1] - gr_slot/2])
    translate([x + gr_slot/2, y, -1]) cylinder(d = gr_slot, h = floor_t + 2, $fn = 16);
  for (p = clip_pts) translate([p[0], p[1], -1]) cylinder(d = clip_hole, h = floor_t + 2, $fn = 32);   // trous des clips du filtre
}

// filtre : cadre PETG + tamis à mailles de 1,2 mm, imprimé à plat (tamis sur le plateau).
// 4 clips fendus dans les coins traversent le fond et s'accrochent dessus ; une languette à
// l'avant pour le tirer.
// Nettoyage : aspirateur ou eau.
fl_t = 3; fl_b = 6; fl_corner = 12;
module filter() {
  difference() {
    cube([fl_s[0], fl_s[1], fl_t]);
    translate([fl_b, fl_b, -1]) cube([fl_s[0] - 2*fl_b, fl_s[1] - 2*fl_b, fl_t + 2]);
  }
  for (x = [0, fl_s[0] - fl_corner], y = [0, fl_s[1] - fl_corner]) translate([x, y, 0]) cube([fl_corner, fl_corner, fl_t]);
  translate([fl_s[0]/2 - 15, -8, 0]) cube([30, 8 + eps, 1.6]);    // languette
  // tamis : brins dans un sens, puis dans l'autre par dessus
  translate([fl_b - 0.5, fl_b - 0.5, 0]) {
    for (x = [0 : mesh_pitch : fl_s[0] - 2*fl_b + 1 - mesh_rib])
      translate([x, 0, 0]) cube([mesh_rib, fl_s[1] - 2*fl_b + 1, 0.6]);
    for (y = [0 : mesh_pitch : fl_s[1] - 2*fl_b + 1 - mesh_rib])
      translate([0, y, 0.6 - eps]) cube([fl_s[0] - 2*fl_b + 1, mesh_rib, 0.6 + eps]);
  }
  // clips : tige fendue sur l'épaisseur du fond, puis bourrelet à 45° (sans support) et pointe
  for (p = clip_pts) translate([p[0] - fl_o[0], p[1] - fl_o[1], fl_t - eps]) difference() {
    union() {
      cylinder(d = clip_d, h = floor_t + 0.1 + eps, $fn = 32);
      translate([0, 0, floor_t + 0.1]) cylinder(d1 = clip_d, d2 = clip_hole + 2*clip_bump, h = 0.6, $fn = 32);
      translate([0, 0, floor_t + 0.7 - eps]) cylinder(d1 = clip_hole + 2*clip_bump, d2 = clip_d - 1, h = 1.4, $fn = 32);
    }
    translate([-clip_slot/2, -clip_d, -0.6]) cube([clip_slot, 2*clip_d, floor_t + 4]);   // fente : les branches se resserrent
  }
}

// ------------------------------------------------------------------ base

module base_body() {
  difference() {
    union() {
      difference() {
        outer_shell();
        translate([wall, wall, floor_t]) rbox([in_x, in_y, in_z + 1], max(0.5, corner_r - wall));
      }
      translate([0, 0, floor_t - eps]) linear_extrude(in_z - 0.5 + eps) tall_walls2d(0);
      // jupe sous le bord arrière du portable, sur toute la largeur du conduit : avec son
      // arête, l'air chaud ne peut pas repasser sous le portable vers l'aspiration
      translate([pc_o[0] - 2, pc_o[1] + pc[1] - 3, floor_t - eps])
        cube([dx1 - pc_o[0] + 2, y_l - (pc_o[1] + pc[1] - 3), standoff_h - 1 + eps]);
      // arête d'étanchéité sur la jupe
      translate([lip_x0, lip_y - seal_w/2, floor_t + standoff_h - 1 - eps]) cube([lip_len, seal_w, seal_top - (floor_t + standoff_h - 1) + eps]);
      standoffs();
      guides();
      bosses();
      wall_flanges();
      charger_rails();
      for (a = anchor_list) anchor(a[0], a[1]);
    }
    // passage du câble 19 V dans la cloison du bout, dans l'axe de sa partie rigide
    translate([part_x - 1, ch_o[1] + charger[1]/2 - 10, floor_t + rail_h]) cube([4, 20, out[2]]);
    exhaust_louvers();
    floor_grille();
    rear_ports();
    mains_notch();
    boss_holes();
    // ligne de couture assumée : rainure verticale en façade et à l'arrière
    if (split_x) for (y = [-eps, out[1] - 0.8 + eps])
      translate([sx - 0.6, y, -1]) cube([1.2, 0.8, out[2] + 2]);
    // trous des pieds TPU (clipsés, sans vis)
    for (p = foot_pts) translate([p[0], p[1], -1]) cylinder(d = foot_pin_d + 0.2, h = floor_t + 2);
  }
}

// -------------------------------------------------------------- couvercle
// repère d'assemblage : face inférieure du plateau en z = 0

// intérieur du boîtier (coins arrondis comme l'intérieur du fond), rétréci de o
module inner2d(o) {
  r = max(0.3, corner_r - wall - o);
  translate([wall + o + r, wall + o + r]) offset(r = r) square([in_x - 2*o - 2*r, in_y - 2*o - 2*r]);
}
module lip2d() { difference() { inner2d(lip_c); inner2d(lip_c + lip_w); } }

// chicanes : le haut de chaque cloison du circuit chaud (et du chargeur) s'engage de 2,5 mm
// entre deux nervures du couvercle : plus aucun jour par où l'air chaud passerait
module labyrinth() {
  translate([0, 0, -3]) linear_extrude(3 + eps) intersection() {
    inner2d(lip_c + 0.2);
    difference() { tall_walls2d(2.0); tall_walls2d(0.4); }
  }
}
module cover_body() { cover_main(); labyrinth(); }
module cover_main() {
  rib_h = out[2] - (pc_o[2] + pc[2] - 0.5);   // descend 0,5 mm sous le dessus du capot
  fi = frame_inset + frame_w;
  difference() {
    union() {
      // dessus plein, arête supérieure chanfreinée de 1 mm
      hull() {
        rbox([out[0], out[1], top_t - 1], corner_r);
        translate([1, 1, 0]) rbox([out[0] - 2, out[1] - 2, top_t], corner_r - 1);
      }
      // nervures en grille : le dessus ne fléchit pas quand on pose quelque chose
      translate([0, 0, -grid_h]) linear_extrude(grid_h + eps) intersection() {
        translate([wall + lip_c + lip_w, wall + lip_c + lip_w])
          square([in_x - 2*(lip_c + lip_w), in_y - 2*(lip_c + lip_w)]);
        union() {
          for (x = [wall + 40 : 50 : out[0] - wall - 20]) translate([x - 1, 0]) square([2, out[1]]);
          for (y = [wall + 40 : 50 : out[1] - wall - 20]) translate([0, y - 1]) square([out[0], 2]);
        }
      }
      // douilles où se vissent les vis venant du dessous
      // (rognées au ras de l'intérieur : les douilles des vis de coin ne touchent pas les murs du fond)
      intersection() {
        for (p = boss_pts) translate([p[0], p[1], -sock_h]) cylinder(d = boss_d, h = sock_h + eps);
        translate([0, 0, -sock_h - 1]) linear_extrude(sock_h + 2) inner2d(lip_c);
      }
      // cadre presseur : appuie sur le pourtour du capot (via la cale TPU), jamais au centre
      translate([0, 0, -frame_h]) linear_extrude(frame_h + eps) difference() {
        translate([pc_o[0] + frame_inset, pc_o[1] + frame_inset])
          square([pc[0] - 2*frame_inset, pc[1] - 2*frame_inset]);
        translate([pc_o[0] + fi, pc_o[1] + fi]) square([pc[0] - 2*fi, pc[1] - 2*fi]);
      }
      // lèvre de centrage qui rentre dans les murs (ferme aussi le joint contre la poussière)
      translate([0, 0, -lip_h]) linear_extrude(lip_h + eps) difference() {
        lip2d();
        for (p = boss_pts) translate(p) circle(d = boss_d + 1);
        tall_walls2d(0.4);
      }
      // nervure qui ferme le haut du circuit d'air chaud, juste derrière le portable :
      // l'air chaud ne peut pas passer par-dessus le capot
      translate([0, 0, -rib_h]) linear_extrude(rib_h + eps) difference() {
        translate([pc_o[0] - 3, gap_y0]) square([dx1 - pc_o[0] + 3, 1.4]);
        tall_walls2d(0.4);
      }
      // nervures qui plaquent le chargeur (via les cales TPU)
      if (charger_press_h > 0)
        for (x = [ch_o[0] + charger[0]*0.3, ch_o[0] + charger[0]*0.7])
          translate([x - 15, ch_o[1] + charger[1]/2 - 1.5, -charger_press_h])
            cube([30, 3, charger_press_h + eps]);
    }
    // avant-trous borgnes des vis (0,8 mm de peau sur le dessus : rien de visible)
    for (p = boss_pts) translate([p[0], p[1], -sock_h - 1]) cylinder(d = screw_hole, h = sock_h + 1 + top_t - 0.8);
    // trous des tétons de la cale du cadre
    for (p = frame_pins) translate([p[0], p[1], -frame_h - 1]) cylinder(d = seg_hole, h = seg_pin_h + 1.4, $fn = 20);
    // les nervures s'arrêtent avant les cloisons pleine hauteur, sur toute leur hauteur
    // (une découpe partielle laisserait des morceaux flottants à l'impression)
    translate([0, 0, -rib_h - 1]) linear_extrude(rib_h + 1) tall_walls2d(0.6);
    // ligne de couture assumée sur le dessus
    if (split_x) translate([sx - 0.6, -1, top_t - 0.8]) cube([1.2, out[1] + 2, 1]);
  }
}

// couvercle retourné pour l'impression (face visible sur le plateau)
module cover_print() {
  translate([0, out[1], top_t]) rotate([180, 0, 0]) children();
}

// ------------------------------------------------------- pièces en TPU

// pied : face d'appui sur le plateau, tige à ergot qui se clipse dans le fond
module foot() {
  cylinder(d1 = foot_d - 1, d2 = foot_d, h = 0.5);
  translate([0, 0, 0.5]) cylinder(d1 = foot_d, d2 = foot_d - 3, h = foot_h - 0.5);
  translate([0, 0, foot_h - eps]) cylinder(d = foot_pin_d, h = floor_t + eps);
  translate([0, 0, foot_h + floor_t - eps]) cylinder(d1 = foot_pin_d, d2 = foot_pin_d + 1.2, h = 0.6);   // 45° : sans support
  translate([0, 0, foot_h + floor_t + 0.6 - eps]) cylinder(d1 = foot_pin_d + 1.2, d2 = foot_pin_d - 1, h = 2);
}

// cale à ailettes : semelle de 0,8 mm + ailettes fines qui s'écrasent au serrage
// (remplace la mousse : élastique, ne se tasse pas, ne colle pas)
module pad_strip(l, w) {
  cube([l, w, 0.8]);
  n = max(2, floor((w - 0.8)/2.6) + 1);
  for (i = [0 : n - 1]) translate([0, i*(w - 0.8)/(n - 1), 0.8 - eps]) cube([l, 0.8, pad_t - 0.8 + eps]);
}

// cales du cadre presseur : 8 cales courtes (34 mm, comme celles du chargeur), aux 4 coins
// et au milieu des grands côtés, imprimées ailettes sur le plateau ; deux tétons par cale
// s'enfoncent dans le cadre du couvercle (tenue sans colle). Le capot est rigide : 8 appuis suffisent.
seg_pin_d = 2.6; seg_pin_h = 2.2; seg_pin_e = 8; seg_hole = 2.4;
seg_l = 34;
frame_L = pc[0] - 2*frame_inset; frame_W = pc[1] - 2*frame_inset;
// [x, y, sens] dans le repère du cadre (coin avant gauche) ; sens 0 = le long de X
frame_segs = concat(
  [for (x = [2, (frame_L - seg_l)/2, frame_L - seg_l - 2], y = [0, frame_W - frame_w]) [x, y, 0]],
  [for (x = [0, frame_L - frame_w]) [x, (frame_W - seg_l)/2, 1]]);
frame_pins = [for (g = frame_segs, e = [seg_pin_e, seg_l - seg_pin_e])
  g[2] == 0 ? [pc_o[0] + frame_inset + g[0] + e, pc_o[1] + frame_inset + g[1] + frame_w/2]
            : [pc_o[0] + frame_inset + g[0] + frame_w/2, pc_o[1] + frame_inset + g[1] + e]];
module frame_pad() {
  for (i = [0 : 2]) translate([0, i*(frame_w - 0.8)/2, 0]) cube([seg_l, 0.8, pad_t - 0.8]);
  translate([0, 0, pad_t - 0.8 - eps]) cube([seg_l, frame_w, 0.8 + eps]);
  for (x = [seg_pin_e, seg_l - seg_pin_e]) translate([x, frame_w/2, pad_t - eps]) cylinder(d = seg_pin_d, h = seg_pin_h, $fn = 20);
}

// cale d'équerre : capuchon en U qui s'enfile sur une branche d'équerre, sur toute
// sa hauteur, et comble le jeu avec le portable : le châssis ET l'écran sont tenus
// (6 exemplaires : les branches latérales des équerres arrière sont trop courtes)
module guide_pad() {
  inner = guide_g + 0.15;
  front = pc_clr + 0.2;           // côté portable : 0,2 mm de serrage
  hgt = guide_hgt - 1;
  linear_extrude(14) difference() {
    square([front + inner + 0.8, hgt + 1.2]);
    translate([front, -1]) square([inner, hgt + 1]);
  }
}

// cales du chargeur, sous les nervures du couvercle (2 exemplaires)
module charger_pad() { pad_strip(34, 8); }

// bouchon du câble secteur. Repère local : X en travers, Y de la face extérieure
// (0) vers l'intérieur, Z depuis l'axe du câble. Le couvercle l'appuie sur le
// câble (serré de 0,5 mm) ; côté intérieur, il s'évase à 45° (plus large que
// l'encoche) : il ne peut pas être arraché, et s'imprime sans support.
plug_H = out[2] - mains_zc + 0.3;
plug_c = plug_H - lip_h - 0.6;   // l'évasement s'arrête sous la lèvre du couvercle
module mains_plug_local() {
  difference() {
    union() {
      translate([-(mains_d/2 - 0.1), 0, 0]) cube([mains_d - 0.2, wall, plug_H]);
      hull() {
        translate([-(mains_d/2 - 0.1), wall - eps, 0]) cube([mains_d - 0.2, eps, plug_c]);
        translate([-(mains_d/2 + 3), wall + 3 - eps, 0]) cube([mains_d + 6, eps, plug_c]);
      }
    }
    translate([0, -1, 0]) rotate([-90, 0, 0]) cylinder(d = mains_d - 1, h = wall + 5);
  }
}
// imprimé face extérieure sur le plateau : l'évasement monte à 45°
module mains_plug() { rotate([90, 0, 0]) mains_plug_local(); }

// attache réutilisable : passe sous un arceau, fait le tour des câbles,
// le champignon se clipse dans un des trous
module cable_strap() {
  difference() {
    hull() { translate([3.5, 3.5, 0]) cylinder(d = 7, h = 1.2); translate([106.5, 3.5, 0]) cylinder(d = 7, h = 1.2); }
    for (x = [30 : 6 : 104]) translate([x, 3.5, -1]) cylinder(d = 3.2, h = 3.2);
  }
  translate([5, 3.5, 1.2 - eps]) {
    cylinder(d = 3, h = 2.4 + eps);
    translate([0, 0, 2.4 - eps]) cylinder(d1 = 3, d2 = 4.6, h = 0.8);   // 45° : sans support
    translate([0, 0, 3.2 - eps]) cylinder(d1 = 4.6, d2 = 3, h = 1.6);
  }
}

// ------------------------------------------------- découpe en 2 moitiés

function tab_list(a0, a1, lo, hi) = [for (v = [a0 : tab_pitch : a1]) if (v > lo && v < hi) v];
module dovetail2d(c) {
  offset(delta = c) polygon([[-1, -4], [8, -6], [8, 6], [-1, 4]]);
}
// o = côté de la face extérieure (-1 : dessous du fond, +1 : dessus du couvercle) :
// le jeu de la mortaise ne déborde que de ce côté, jamais sous les nervures intérieures
module tabs_x(z0, t, c, o = -1) {
  for (y = tab_list(wall + 20, out[1] - wall - 20, wall + 15, out[1] - wall - 15))
    translate([sx, y, z0 - (c > 0 && o < 0 ? 0.5 : 0)]) linear_extrude(t + (c > 0 ? 0.5 : 0)) dovetail2d(c);
}
module hbox(side) {
  x0 = side == 0 ? -100 : sx; x1 = side == 0 ? sx : out[0] + 100;
  translate([x0, -100, -100]) cube([x1 - x0, out[1] + 200, 300]);
}
// la moitié gauche porte les queues d'aronde, la droite les mortaises
module half(side, z0, t, o = -1) {
  difference() {
    union() {
      intersection() { children(); hbox(side); }
      if (side == 0) intersection() { children(); tabs_x(z0, t, 0); }
    }
    if (side == 1) tabs_x(z0, t, tab_clear, o);
    // couvercle : rien au-dessus des mortaises (elles s'ouvrent sur la couture : une nervure
    // posée dessus partirait dans le vide à l'impression)
    if (side == 1 && o > 0) tabs_x(-60, 120, tab_clear, o);
  }
}

// --------------------------------------- pièce de test du panneau arrière
// morceau du mur arrière avec les 3 ports : à faire imprimer avant le fond droit
// pour valider les découpes avec les rallonges et le keystone achetés

module test_panel() {
  x0 = min([for (r = rp_list()) r[0]]) - usb_screw_dx/2 - 10;
  x1 = max([for (r = rp_list()) r[0]]) + ks_cut[0]/2 + 10;
  intersection() {
    base_body();
    translate([x0, out[1] - 15, -1]) cube([x1 - x0, 16, out[2] + 2]);
  }
}

// ------------------------------------------------------- vue d'ensemble

module ghosts() {
  %translate(pc_o) cube(pc);
  %translate(ch_o) cube(charger);
  // zone de la charnière qui souffle l'air chaud
  %translate([pc_o[0] + exhaust_x0, pc_o[1] + pc[1] - 1, pc_o[2] + exhaust_z[0]])
    cube([exhaust_w, 1 + pc_clr, exhaust_z[1] - exhaust_z[0]]);
  // fiches branchées sur les flancs du portable (partie rigide + courbure du câble)
  for (p = lp_ports) {
    x = p[0] < 0 ? pc_o[0] - p[3] - bend_r : pc_o[0] + pc[0];
    %translate([x, pc_o[1] + p[1] - 6, pc_o[2] + p[2] - 5]) cube([p[3] + bend_r, 12, 10]);
  }
  // prises de la façade arrière, côté intérieur
  for (r = rp_list()) %translate([r[0] - 8, out[1] - wall - r[2], port_z - 8]) cube([16, r[2], 16]);
}

module assembly() {
  color("#2e3034") base_body();
  ghosts();
  color("#3a3d42") translate([0, 0, out[2] + explode]) cover_body();
  color("#e6e6e1") translate([fl_o[0], fl_o[1], -fl_t]) filter();
  color("#1b1c1e") {
    for (p = foot_pts) translate([p[0], p[1], -foot_h]) foot();
    translate([mains_x, out[1], mains_zc]) mirror([0, 1, 0]) mains_plug_local();
  }
}

// ------------------------------------------------------------- sortie

if (part == "assembly") assembly();
else if (part == "base") base_body();
else if (part == "cover") cover_print() cover_body();
else if (part == "base_left") half(0, 0, floor_t) base_body();
else if (part == "base_right") half(1, 0, floor_t) base_body();
else if (part == "cover_left") cover_print() half(0, 0, top_t, 1) cover_body();
else if (part == "cover_right") cover_print() half(1, 0, top_t, 1) cover_body();
else if (part == "filter") filter();
else if (part == "foot") foot();
else if (part == "frame_pad") frame_pad();
else if (part == "guide_pad") guide_pad();
else if (part == "charger_pad") charger_pad();
else if (part == "mains_plug") mains_plug();
else if (part == "cable_strap") cable_strap();
else if (part == "test_panel") test_panel();
