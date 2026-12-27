// =====================================================================
// Boîtier Halo : ESP32-C6 SuperMini + BM5602-60-1, vissé sous le bureau
// Copyright Djoko 2026. Licence CERN-OHL-W v2 : voir ../NOTICE.md et ../../LICENSES/CERN-OHL-W-2.0.txt.
// Source : https://github.com/Djoko-cli/benq-screenbar-halo-matter
//
// Modèle des quatre STL et du projet 3MF de ce dossier. Conception validée le 24/09/2026.
// CONCEPTION.md et verif_boitier.py, cités plus bas, sont des outils de travail non publiés.
// La gravure demande la police Liberation Sans.
//
// Repère : X = u, Y = v, Z = z, en mm.
//   u : vers la droite depuis le bord gauche du C6 (côté TX/RX) ;
//   v : depuis le bord du PCB côté USB (la prise sort vers v < 0) ;
//   z : depuis la face côté sol (z = 0) vers le bureau.
//   Vue de dessus d'OpenSCAD = côté bureau ; vue de dessous = côté sol.
//
// part = "fond" | "couvercle" | "jauge"                 orientés pour l'impression
//      | "diffuseur" | "gravure"                       options AMS, à charger avec le fond
//      | "fond_asm" | "couvercle_asm"                    repère d'assemblage (verif_boitier.py)
//      | "eclate" | "montage"                            aperçus seulement
// Exemple : openscad -D 'part="fond"' -o Back.stl halo-bridge-housing.scad
// Pièces : fond = Back.stl, couvercle = Front.stl, diffuseur = Diffuser.stl, gravure = Engravement.stl.
// =====================================================================

part = "eclate";
$fn = 64;

// ---------------- ESP32-C6 SuperMini (relevé du 24/09) ----------------
C6_L    = 26.22;   // A  longueur du PCB, sans l'USB              [mesuré]
C6_W    = 18.14;   // B  largeur du PCB                           [mesuré]
C6_T    = 1.28;    // L  épaisseur du PCB                         [mesuré]
USB_OVH = 1.54;    // C  dépassement de l'USB-C au-delà du bord   [mesuré]
USB_W   = 9.00;    // D  largeur de l'USB-C                       [mesuré]
USB_H   = 3.23;    // M  hauteur de l'USB-C au-dessus du PCB      [mesuré]
USB_LEN = 7.25;    //    longueur de l'USB-C                       [nominal, recherche]
USB_R   = 1.3;     //    rayon des coins de l'USB-C                [nominal]
BTN_V   = 8.93;    // E  bord USB -> centre des boutons           [v3 : mesuré 8,83 + 0,1 d'après le fond v2]
BOOT_U  = 4.40;    // F  bord gauche -> centre de BOOT            [v4.1 : mesuré 3,51 ; +0,45 (v2) +0,24 (v3) +0,1 (v4) +0,1 (v4.1)]
RST_U   = 13.21;   // G  bord gauche -> centre de RST             [v2 ; plus de trou : débrancher l'USB suffit]
BTN_H   = 1.40;    // N  sommet des poussoirs au-dessus du PCB    [mesuré]
WS_U    = 3.42;    //    centre de la WS2812 (voyant d'état), u   [mesuré le 24/09 ; photo : 3,1]
WS_V    = 15.0;    //    centre de la WS2812, v                   [mesuré le 24/09 ; photo : 15,1]
WS_H    = 0.9;     //    hauteur de la WS2812                      [nominal]
NEIGH_H = 1.35;    //    composant noir voisin, hauteur maximale   [nominal, SOT-23]
CHIP_U  = [3.46, 10.35];            // antenne céramique, étendue en u   [photo]
CHIP_V  = [C6_L - 2.60, C6_L - 0.4]; // J = 2,60 mesuré ; bord extérieur [photo]
CHIP_H  = 1.0;     //    hauteur de la céramique                   [nominal]
KEEP_V  = 22.3;    //    début de la zone sans cuivre              [photo du dos]
ROW_IN  = 1.39;    //    axe des rangées depuis les grands bords   [recherche]
PIN_V0  = 1.77;    //    1er trou (5V, TX) depuis le bord USB      [photo]
PITCH   = 2.54;

// ---------------- BM5602-60-1 (relevé du 24/09) ----------------
BM_L    = 17.15;   // P  antenne -> pastilles                     [mesuré]
BM_W    = 16.26;   // Q  largeur, le long des pastilles           [mesuré]
BM_ANT  = 5.42;    // R  bande d'antenne sans cuivre              [mesuré]
BM_T    = 1.24;    // T  épaisseur du PCB seul                    [mesuré]
BM_S    = 1.80;    // S  épaisseur totale, composants compris     [mesuré]
// v4 (choix de Djoko, 24/09) : face plate vers le couvercle, comme le C6 ; face composants
// vers le sol. Antenne vers l'extérieur et pastilles vers le C6 : VSS se retrouve côté USB.
// Composants relevés sur le plan Holtek (AN0560, vue côté composants, antenne en haut) et
// recoupés avec une photo du module. [a0, a1, x0, x1] : a depuis le bord pastilles, x depuis
// le grand bord côté VSS, qui est le bord côté USB une fois la carte posée.
BM_PARTS = [
    [8.27, 11.57,  2.11,  6.00],   // quartz
    [8.18, 10.23,  6.43,  8.52],   // C2, C6
    [5.32,  8.24,  1.24,  3.26],   // C3, C4, C7
    [3.50,  7.60,  4.55,  8.30],   // U1 (BC5602), pattes comprises
    [4.44,  8.50,  9.09, 11.15],   // C8, C11, C12, C1
    [5.56,  6.43, 11.25, 13.30],   // L2
    [6.66, 10.86, 12.38, 13.27],   // L1, C19
    [7.82,  8.69, 13.57, 15.59],   // C9
    [5.56,  6.43, 13.57, 15.59],   // C10
    [10.9, 11.90, 14.30, 15.70],   // petit composant noir près de l'antenne (photo)
    [0.00,  1.45,  2.60, 13.70]];  // pastilles : la soudure des fils peut traverser
// Les deux pastilles de masse latérales (a 9,5 à 10,6, au ras des grands bords) sont plates
// et ne sont pas câblées : elles servent d'appui (v4.1).
BM_PART_M = 0.25;  //    marge autour de chaque composant          [réglage]
// Appuis du fond sous la face composants, entre les composants : [a0, a1, x0, x1]
BM_SUPPORTS = [
    [1.8, 3.2,  0.20, 16.06],      // S1 : bande entre pastilles et composants, toute la largeur
    [1.8, 10.2, 0.20,  0.95],      // S2 : grand bord côté USB, le long de C3, C4 et C7, jusqu'à sa pastille de masse
    [1.8, 4.6, 14.90, 16.06],      // S3 : grand bord opposé, jusqu'avant C10
    [8.95, 10.2, 13.60, 16.06]];   // S4 (v4.1) : grand bord opposé, après C9, sur la pastille de masse :
                                   //   sans lui, le centre de gravité sortait des appuis et la carte basculait
BM_CG_A = BM_L / 2;                //    centre de gravité du BM, depuis le bord pastilles  [estimé]

// ---------------- Câble et bureau (relevé du 24/09) ----------------
PLUG_W  = 10.45;   // U  surmoulure de la prise : largeur         [mesuré]
PLUG_T  = 6.14;    // V  surmoulure : épaisseur                   [mesuré]
PLUG_L  = 24.43;   // W  surmoulure : longueur jusqu'au câble     [mesuré]
CABLE_D = 3.5;     // X  diamètre du câble                        [mesuré]
DESK_T  = 18;      // Y  épaisseur du plateau                     [mesuré]

// ---------------- Réglages du boîtier ----------------
ECART   = 5.0;     // espace C6 <-> BM. SEUL levier si la radio se dégrade : augmenter.  [réglage]
WALL    = 1.8;     // parois (4 cordons)                           [réglage]
FLOOR   = 1.6;     // plancher                                     [réglage]
LID_T   = 1.6;     // plaque du couvercle                          [réglage]
CLR     = 0.3;     // jeu carte / paroi                            [réglage]
AIR     = 1.5;     // air minimal autour des antennes              [réglage, brief]
WIRE_H  = 1.8;     // réserve au-dessus des cartes (fils, soudures) [réglage]
RIB_GAP = 0.1;     // jeu des butées rigides du couvercle / cartes [réglage]
LOC_CLR = 0.1;     // jeu de calage du C6 dans le fond (butées)    [réglage]
R_OUT   = 2.0;     // rayon des angles extérieurs                  [réglage]
ENGR    = 0.6;     // profondeur des gravures                      [réglage]

// ---------------- Cotes dérivées ----------------
Z_USB  = FLOOR + CLR;          // face de l'USB-C tournée vers le sol (C6 retourné)
Z_C6   = Z_USB + USB_H;        // face composants du C6
Z_C6B  = Z_C6 + C6_T;          // dos du C6
Z_LID  = Z_C6B + WIRE_H;       // face intérieure du couvercle = haut des parois
H_TOT  = Z_LID + LID_T;
USB_U  = C6_W / 2;             // axe de l'USB-C
USB_Z  = Z_USB + USB_H / 2;    // axe de l'USB-C et du câble
BM_U0  = C6_W + ECART;         // bord pastilles du BM
BM_U1  = BM_U0 + BM_L;         // bout antenne du BM
BM_V0  = -CLR + AIR;           // 1,5 mm d'air jusqu'à la paroi USB
BM_V1  = BM_V0 + BM_W;
ANT_U0 = BM_U1 - BM_ANT;       // début de la bande d'antenne
U_IN0  = -CLR;       U_IN1 = BM_U1 + AIR;      // faces intérieures des parois
V_IN0  = -CLR;       V_IN1 = C6_L + AIR;
U0 = U_IN0 - WALL;   U1 = U_IN1 + WALL;        // contour extérieur
V0 = V_IN0 - WALL;   V1 = V_IN1 + WALL;
ROW_R  = C6_W - ROW_IN;        // rangée câblée : 5V GND 3V3 20 19 18 15 14 9 8
function pin_v(i) = PIN_V0 + i * PITCH;

// Supports et nervures
C6_RAIL_V = [3.0, 21.0];        // rail gauche du C6 (rangée sans fil), hors LED et hors zone d'antenne
// Bord droit (rangée câblée) : les soudures des fils dépassent des deux côtés de la carte. Le
// fond n'appuie que sous les trous libres, et le couvercle aussi (v4.2 : le rail continu butait
// sur les soudures, la carte n'entrait plus).
C6_WIRED_PINS = [1, 2, 3, 4, 5, 7];  // GND, 3V3, IO20, IO19, IO18, IO14
SOLDER_R  = 1.0;                // rayon d'une soudure de fil, de chaque côté   [estimé sur photo : ~0,8]
SOLDER_H  = 1.0;                // soudure + bout de fil, côté composants        [estimé]
C6_PAD_HALF = 0.7;              // demi-longueur des plots d'appui du bord droit
C6_RIGHT_PADS = [[pin_v(0) - C6_PAD_HALF, pin_v(0) + C6_PAD_HALF],    // 5V
                 [pin_v(6) - C6_PAD_HALF, pin_v(6) + C6_PAD_HALF],    // IO15
                 [pin_v(8) - C6_PAD_HALF, pin_v(9) + C6_PAD_HALF]];   // IO9 et IO8, réunis
C6_LID_RIBS = [[0.5, 3.0], [21.0, 24.0]];   // butées rigides du couvercle, au dos : 5V ; IO9 et IO8
STOP_GAP  = 0.05;               // jeu aux butées du bout antenne
BM_SUP_U0 = BM_U0 + 1.5;        // dégage les soudures des pastilles
BM_SUP_U1 = ANT_U0 - AIR;       // s'arrête avant l'air de l'antenne

// Ressorts de plaquage du couvercle : poutre en pont entre deux piliers, seul le bossage
// central touche la carte et la pousse de « flexion » : les cartes sont plaquées sur leurs
// rails quelles que soient les tolérances d'impression.
SPR_PIL = 1.0;    // longueur des piliers
SPR_W   = 1.0;    // largeur de la poutre
SPR_CLR = 0.2;    // jeu poutre / carte hors du bossage
SPR_NUB = 1.2;    // longueur du bossage central
// [axe, coordonnée fixe, début, fin, dessus de la carte, épaisseur de poutre, flexion]
SPRINGS = [
    ["v", 0.7, 4.0, 18.0, Z_C6B, 0.6, 0.20],                                  // C6, bord gauche, sur le rail
    ["v", 9.0, 2.5, 17.5, Z_C6B, 0.6, 0.20],                                  // C6, milieu du dos, loin des fils
    ["v", BM_U0 + 2.5, BM_V0 + 1.1, BM_V1 - 1.1, Z_C6 + BM_T, 0.6, 0.20]];    // BM, face plate, au-dessus de l'appui S1
function spr_strain(s) = 12 * s[6] * s[5] / pow(s[3] - s[2] - 2 * SPR_PIL, 2);   // poutre encastrée, charge au centre
function spr_rect(s) = s[0] == "v" ? [[s[1] - SPR_W / 2, s[1] + SPR_W / 2], [s[2], s[3]]]
                                   : [[s[2], s[3]], [s[1] - SPR_W / 2, s[1] + SPR_W / 2]];
function overlap(a, b) = a[0][0] < b[0][1] && b[0][0] < a[0][1] && a[1][0] < b[1][1] && b[1][0] < a[1][1];
function within(a, b) = a[0][0] >= b[0][0] && a[0][1] <= b[0][1] && a[1][0] >= b[1][0] && a[1][1] <= b[1][1];
function nub_rect(s) = let (m = (s[2] + s[3]) / 2) s[0] == "v" ? [[s[1] - SPR_W / 2, s[1] + SPR_W / 2], [m - SPR_NUB / 2, m + SPR_NUB / 2]]
                                                             : [[m - SPR_NUB / 2, m + SPR_NUB / 2], [s[1] - SPR_W / 2, s[1] + SPR_W / 2]];

// Voyant (WS2812)
WS_WIN_IN  = 3.0;               // Ø du cône en haut du plancher
WS_WIN_OUT = 6.0;               // Ø du cône côté sol
WS_TUBE_T  = 0.6;               // paroi du tube
WS_TUBE_TOP = Z_C6 - 1.6;       // tube arrêté 1,6 sous le PCB (composant voisin ≤ 1,35)
DIFF_T     = 0.6;               // diffuseur (option AMS)

// Boutons
LBL_DU    = 2.8;                // décalage des lettres B et R à droite de leur trou
PIN_HOLE  = 1.5;                // trou d'épingle
GUIDE_OD  = 3.0;                // tube guide
GUIDE_TOP = Z_C6 - BTN_H - 0.5; // 0,5 sous le poussoir

// USB : lamage extérieur pour la surmoulure
POCKET_W = PLUG_W + 0.5;
POCKET_H = PLUG_T + 0.5;
POCKET_V = -USB_OVH + 0.2;      // fond du lamage, 0,2 au-delà de la face du connecteur

// Clips : pattes de clipsage du couvercle, crochets dans des rainures des parois
SNAP_T  = 0.8;                  // épaisseur fléchie (2 cordons)
SNAP_F  = 0.5;                  // chanfrein à la racine, contre la plaque
SNAP_Y  = 0.3;                  // cran
SNAP_Z0 = 2.8;                  // bas des pattes (1,2 au-dessus du plancher)
SNAP_L  = Z_LID - SNAP_F - (SNAP_Z0 + 0.5);   // bras de levier, du chanfrein au milieu du crochet
SNAP_PLAY = 0.0;                // jeu vertical du crochet dans sa rainure. v4 : 0 (0,19 avant), pour
                                // que les ressorts restent en pression boîtier clipsé, sans les vis
GROOVE_TOP = SNAP_Z0 + 1.0 - 0.09 + SNAP_PLAY;   // rampe haute du crochet au nu de la paroi (y = -0,01)
// [côté, centre le long de la paroi, largeur] ; V0 = paroi USB, V1 = paroi opposée, U1 = paroi droite
TABS = [["V0", (C6_W + BM_U0 - 0.7) / 2, 3.4], ["V1", BM_U0 + 6, 6.0], ["V1", 14.5, 3.4], ["U1", 23.5, 6.0]];

// Vis et oreilles
SCREW_HEAD = 7.0;  SCREW_HOLE = 3.9;  CSK_D = 7.4;  EAR_R = 5.5;
SCREW_L  = 16;     // vis à bois Ø3,5 × 16 tête fraisée (longueur hors tout)
BORE_D   = 7.6;    // alésage d'accès au tournevis, par dessous
Z_SEAT   = 5.5;    // haut de l'alésage = face plate de la tête de vis
// Quatre oreilles superposées deux à deux (fond + couvercle), sur les deux petits côtés, en
// diagonale : chaque côté a une antenne dans une moitié (gauche : céramique côté fond ;
// droite : BM côté USB), la vis va dans l'autre. Une vis traverse les deux pièces.
// Chaque oreille reste entièrement le long de son côté (rien dans le vide) ; à droite, elle
// sort de 9 mm pour que la tête de vis reste à plus de 10 mm de l'antenne du BM.
EARS = [[U0 - 5.0, 8.0], [U1 + 9.0, V1 - EAR_R]];   // centres des vis (u, v)

// ---------------- Garde-fous (CONCEPTION.md §9) ----------------
function rect_dist(a, b) =
    let(du = max(a[0][0] - b[0][1], b[0][0] - a[0][1], 0),
        dv = max(a[1][0] - b[1][1], b[1][0] - a[1][1], 0)) sqrt(du * du + dv * dv);
function strain(t, y, l) = 1.5 * t * y / (l * l);
ANT_BM = [[ANT_U0, BM_U1], [BM_V0, BM_V1]];
function bm_rect(r, m = 0) = [[BM_U0 + r[0] - m, BM_U0 + r[1] + m], [BM_V0 + r[2] - m, BM_V0 + r[3] + m]];   // face composants en bas : v = BM_V0 + x
function clip_bm(r) = [[max(r[0][0], BM_U0), min(r[0][1], BM_U1)], [max(r[1][0], BM_V0), min(r[1][1], BM_V1)]];   // marge rognée au bord de la carte
BM_PART_RECTS = [for (p = BM_PARTS) clip_bm(bm_rect(p, BM_PART_M))];
BM_SUP_RECTS  = [for (s = BM_SUPPORTS) bm_rect(s)];
ANT_C6 = [CHIP_U, CHIP_V];
D_ANT  = rect_dist(ANT_BM, ANT_C6);

assert(D_ANT >= 25, str("1. Antennes à ", D_ANT, " mm bord à bord : il en faut 25. Augmenter ECART."));
for (e = EARS) {
    p = [[e[0], e[0]], [e[1], e[1]]];
    assert(rect_dist(p, ANT_BM) - SCREW_HEAD / 2 >= 10, str("2. Vis ", e, " à moins de 10 mm de l'antenne du BM"));
    assert(rect_dist(p, ANT_C6) - SCREW_HEAD / 2 >= 10, str("2. Vis ", e, " à moins de 10 mm de la céramique"));
}
assert(U_IN1 - BM_U1 >= AIR && BM_V0 - V_IN0 >= AIR, "3. Moins de 1,5 mm d'air entre l'antenne du BM et une paroi");
assert(Z_C6 - FLOOR >= AIR && Z_LID - (Z_C6 + BM_T) >= AIR, "3. Moins de 1,5 mm d'air sous ou sur l'antenne du BM");
assert(BM_SUP_U1 <= ANT_U0 - AIR, "3. Rail ou nervure du BM dans l'air de l'antenne");
for (t = TABS) assert(t[0] == "V0" ? t[1] + t[2] / 2 <= ANT_U0 - AIR : t[1] - t[2] / 2 >= (t[0] == "V1" ? 0 : BM_V1 + AIR),
                      str("3. Clip ", t, " dans l'air de l'antenne du BM"));
assert(C6_RAIL_V[1] <= KEEP_V - 1 && 1.2 <= ROW_IN && C6_W - 1.24 >= ROW_R, "4. Support dans la zone d'antenne du C6");
assert(WALL >= 1.6, "5. Paroi de moins de 1,6 mm devant les antennes");
for (s = SPRINGS) assert(spr_strain(s) <= 0.02, str("14. Ressort ", s, " à ", 100 * spr_strain(s), " % : PLA > 2 %"));
for (s = BM_SUP_RECTS, p = BM_PART_RECTS) assert(!overlap(s, p), str("15. Appui ", s, " sous un composant du BM ", p));
for (w = C6_WIRED_PINS, p = concat(C6_RIGHT_PADS, C6_LID_RIBS))
    assert(pin_v(w) + SOLDER_R <= p[0] || pin_v(w) - SOLDER_R >= p[1],
           str("19. Appui ", p, " du bord droit du C6 sur la soudure du trou ", w, " (v ", pin_v(w), ")"));
for (r = BM_SUP_RECTS) assert(r[0][1] <= BM_SUP_U1 + 0.001, str("3. Appui ", r, " du BM dans l'air de l'antenne"));
function edge_reach(far) = max([for (s = BM_SUPPORTS) if (far ? s[3] >= BM_W - 1.0 : s[2] <= 1.0) s[1]]);
assert(edge_reach(false) >= BM_CG_A + 1 && edge_reach(true) >= BM_CG_A + 1,
    str("18. Le BM basculerait : appuis jusqu'à ", edge_reach(false), " et ", edge_reach(true), " mm, il faut dépasser ", BM_CG_A + 1, " sur chaque grand bord"));
assert(SNAP_PLAY + 0.08 <= min([for (s = SPRINGS) s[6]]) / 2, "16. Jeu des crans trop grand : clipsé sans vis, les ressorts ne plaqueraient plus");
for (s = SPRINGS) if (s[4] == Z_C6 + BM_T) assert(len([for (r = BM_SUP_RECTS) if (within(nub_rect(s), r)) 1]) > 0,
    str("17. Bossage du ressort ", s, " hors des appuis du BM : la carte fléchirait"));
for (e = EARS) assert(e[1] - EAR_R >= V0 && e[1] + EAR_R <= V1, str("13. Oreille ", e, " en partie hors du contour du boîtier"));
assert(Z_SEAT + SCREW_L - H_TOT >= 10 && Z_SEAT + SCREW_L - H_TOT <= DESK_T - 2,
       str("11. Vis de ", SCREW_L, " : ", Z_SEAT + SCREW_L - H_TOT, " mm dans le bois (voulu 10 à ", DESK_T - 2, ")"));
assert(strain(SNAP_T, SNAP_Y, SNAP_L) <= 0.02, str("6. Clips à ", 100 * strain(SNAP_T, SNAP_Y, SNAP_L), " % : PLA > 2 %"));
assert(POCKET_V > -USB_OVH + 0.1 && POCKET_V > V0, "7. Le lamage ne laisse pas la prise s'enfoncer à fond");
assert(abs((Z_C6 - BTN_H) - GUIDE_TOP - 0.5) <= 0.1, "8. Tube guide mal arrêté sous le poussoir");
assert(WS_TUBE_TOP <= Z_C6 - NEIGH_H - 0.1, "9. Tube du voyant trop haut : il toucherait le composant voisin");
assert(norm([BOOT_U + LBL_DU - WS_U, BTN_V - WS_V]) >= WS_WIN_OUT / 2 + 2, "12. La lettre R tombe sur la fenêtre du voyant");

echo(VERIF = [
    ["D_ANT", D_ANT], ["ANT_BM", ANT_BM], ["ANT_C6", ANT_C6], ["AIR", AIR],
    ["U_IN", [U_IN0, U_IN1]], ["V_IN", [V_IN0, V_IN1]], ["Z", [FLOOR, Z_USB, Z_C6, Z_C6B, Z_LID, H_TOT]],
    ["C6", [C6_W, C6_L]], ["BM", [[BM_U0, BM_U1], [BM_V0, BM_V1]]], ["BM_T", BM_T], ["CHIP_H", CHIP_H],
    ["KEEP", [ROW_IN, ROW_R, KEEP_V]], ["USB", [USB_U, USB_Z, USB_W, USB_H, USB_OVH, USB_R]],
    ["PLUG", [PLUG_W, PLUG_T, PLUG_L]], ["POCKET_V", POCKET_V],
    ["BTN", [[BOOT_U, BTN_V]]], ["BTN_TOP", Z_C6 - BTN_H], ["GUIDE", [PIN_HOLE, GUIDE_OD, GUIDE_TOP]],
    ["WS", [WS_U, WS_V, Z_C6 - WS_H]], ["WS_WIN", [WS_WIN_IN, WS_WIN_OUT, WS_TUBE_T, WS_TUBE_TOP]],
    ["EARS", EARS], ["SCREW_HEAD", SCREW_HEAD], ["SPRINGS", SPRINGS], ["SPR", [SPR_W, SPR_CLR, SPR_NUB, SPR_PIL]], ["LOC_CLR", LOC_CLR], ["C6_WIRED", [for (i = C6_WIRED_PINS) pin_v(i)]], ["SOLDER", [SOLDER_R, SOLDER_H]], ["BM_PARTS", BM_PART_RECTS], ["BM_SUP", BM_SUP_RECTS], ["BM_COMP_H", BM_S - BM_T], ["EAR", [EAR_R, SCREW_HOLE, BORE_D, Z_SEAT]]]);

// ---------------- Outils ----------------
module rbox(u0, u1, v0, v1, z0, z1, r = R_OUT)
    translate([0, 0, z0]) linear_extrude(z1 - z0)
        offset(r = r) offset(delta = -r) translate([u0, v0]) square([u1 - u0, v1 - v0]);

// Repère local d'une paroi : face intérieure en y = 0, intérieur en y < 0, x le long de la paroi.
module on_wall(side, c) {
    if (side == "V1") translate([c, V_IN1, 0]) children();
    else if (side == "V0") translate([c, V_IN0, 0]) rotate([0, 0, 180]) children();
    else if (side == "U1") translate([U_IN1, c, 0]) rotate([0, 0, -90]) children();
}

// ---------------- Cartes (pour la vue éclatée et les contrôles) ----------------
module c6_board() {
    color("indigo") translate([0, 0, Z_C6]) cube([C6_W, C6_L, C6_T]);
    color("silver") translate([USB_U - USB_W / 2, -USB_OVH, Z_USB]) cube([USB_W, USB_LEN, USB_H]);
    color("red") translate([CHIP_U[0], CHIP_V[0], Z_C6 - CHIP_H]) cube([CHIP_U[1] - CHIP_U[0], CHIP_V[1] - CHIP_V[0], CHIP_H]);
    color("white") translate([WS_U - 1, WS_V - 1, Z_C6 - WS_H]) cube([2, 2, WS_H]);
    for (u = [BOOT_U, RST_U]) color("gainsboro") translate([u - 1.5, BTN_V - 1.2, Z_C6 - BTN_H]) cube([3, 2.4, BTN_H]);
}
module bm_board() {
    color("darkgreen") translate([BM_U0, BM_V0, Z_C6]) cube([ANT_U0 - BM_U0, BM_W, BM_T]);
    color("red") translate([ANT_U0, BM_V0, Z_C6]) cube([BM_ANT, BM_W, BM_T]);
    for (p = BM_PARTS) let (r = bm_rect(p))                                   // composants, côté sol (v4)
        color("black") translate([r[0][0], r[1][0], Z_C6 - (BM_S - BM_T)]) cube([r[0][1] - r[0][0], r[1][1] - r[1][0], BM_S - BM_T]);
}

// ---------------- Fond ----------------
module c6_supports() {
    translate([U_IN0, C6_RAIL_V[0], FLOOR - 0.01])                      // rail gauche, sous la rangée sans fil
        cube([1.0 - U_IN0, C6_RAIL_V[1] - C6_RAIL_V[0], Z_C6 - FLOOR + 0.01]);
    for (p = C6_RIGHT_PADS)                                             // bord droit : plots sous les trous libres (v4.2)
        translate([C6_W - 1.0, p[0], FLOOR - 0.01]) cube([1.0, p[1] - p[0], Z_C6 - FLOOR + 0.01]);
    for (uu = [[U_IN0, 1.2], [C6_W - 1.24, C6_W]])                      // butées du bout antenne
        translate([uu[0], C6_L + STOP_GAP, FLOOR - 0.01]) cube([uu[1] - uu[0], V_IN1 - C6_L - STOP_GAP + 0.01, Z_C6B - FLOOR + 0.01]);
}
module c6_locators() {   // calage du C6 à LOC_CLR près : plus de pivot autour de la prise USB-C
    zt = Z_C6B - FLOOR + 0.01;
    translate([C6_W + LOC_CLR, 21.0, FLOOR - 0.01]) cube([0.8, 4.5, zt]);                       // bord droit, bout antenne
    translate([U_IN0 - 0.01, 20.0, FLOOR - 0.01]) cube([-U_IN0 - LOC_CLR + 0.01, 5.5, zt]);     // bord gauche, bout antenne
    for (uu = [[0, 3.4], [C6_W - 3.4, C6_W]])                                                   // paroi USB, hors du connecteur
        translate([uu[0], V_IN0 - 0.01, FLOOR - 0.01]) cube([uu[1] - uu[0], -V_IN0 - LOC_CLR + 0.01, zt]);
}
module bm_supports() {
    for (r = BM_SUP_RECTS)                                              // appuis entre les composants (v4)
        translate([r[0][0], r[1][0], FLOOR - 0.01]) cube([r[0][1] - r[0][0], r[1][1] - r[1][0], Z_C6 - FLOOR + 0.01]);
    for (v = [BM_V0, BM_V1 - 1.3])                                      // butées côté pastilles, aux coins
        translate([BM_U0 - 0.7, v, FLOOR - 0.01]) cube([0.6, 1.3, Z_C6 + BM_T - FLOOR + 0.01]);
    for (u = [BM_SUP_U0, BM_SUP_U1 - 1.5]) {                            // butées latérales
        translate([u, BM_V0 - 0.7, FLOOR - 0.01]) cube([1.5, 0.6, Z_C6 + BM_T - FLOOR + 0.01]);
        translate([u, BM_V1 + 0.1, FLOOR - 0.01]) cube([1.5, 0.6, Z_C6 + BM_T - FLOOR + 0.01]);
    }
}
module usb_cut() {
    translate([USB_U, V0 - 1, USB_Z]) rotate([-90, 0, 0])               // ouverture : connecteur + 0,3
        linear_extrude(V_IN0 - V0 + 2) offset(r = USB_R + 0.15) offset(delta = -USB_R)
            square([USB_W, USB_H], center = true);
    translate([USB_U - POCKET_W / 2, V0 - 1, -1])                        // lamage, ouvert vers le bas
        cube([POCKET_W, POCKET_V - V0 + 1, USB_Z + POCKET_H / 2 + 1]);
}
module snap_grooves() for (t = TABS) on_wall(t[0], t[1])            // haut de rainure au ras de la rampe du crochet : jeu SNAP_PLAY
    translate([-t[2] / 2 - 0.5, -0.01, SNAP_Z0 - 0.1]) cube([t[2] + 1, SNAP_Y + 0.06, GROOVE_TOP - (SNAP_Z0 - 0.1)]);
module nail_notch() translate([5, V1 - 1.0, Z_LID - 1.5]) cube([8, 2, 2]);

// Face côté sol : voyant, boutons, gravures
module ws_tube() {
    translate([WS_U, WS_V, FLOOR - 0.01]) cylinder(d = WS_WIN_IN + 2 * WS_TUBE_T, h = WS_TUBE_TOP - FLOOR + 0.01);
    // pont plein jusqu'au rail gauche : pas de contact tangent (maillage non étanche) ni de fente fine
    translate([U_IN0, WS_V - 0.8, FLOOR - 0.01]) cube([WS_U - U_IN0, 1.6, WS_TUBE_TOP - FLOOR + 0.01]);
}
module ws_window() {
    translate([WS_U, WS_V, -0.01]) cylinder(d1 = WS_WIN_OUT, d2 = WS_WIN_IN, h = FLOOR + 0.02);
    translate([WS_U, WS_V, FLOOR - 0.01]) cylinder(d = WS_WIN_IN, h = WS_TUBE_TOP - FLOOR + 1);
}
module button_guides() for (u = [BOOT_U])      // un seul trou : BOOT, marqué R (réinitialiser l'appairage)
    translate([u, BTN_V, FLOOR - 0.01]) cylinder(d = GUIDE_OD, h = GUIDE_TOP - FLOOR + 0.01);
module button_holes() for (u = [BOOT_U]) {
    translate([u, BTN_V, -0.01]) cylinder(d = PIN_HOLE, h = GUIDE_TOP + 1);
    translate([u, BTN_V, -0.01]) cylinder(d1 = PIN_HOLE + 1.2, d2 = PIN_HOLE, h = 0.6);   // chanfrein d'entrée
}
// Texte gravé sous le plancher, lisible vu du sol avec l'USB en haut (d'où le miroir en v).
module engraved_text(s, size, at) translate([at[0], at[1], -0.01]) mirror([0, 1, 0]) linear_extrude(ENGR + 0.01)
    text(s, size = size, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
module antenna_mark(at) translate([at[0], at[1], -0.01]) linear_extrude(ENGR + 0.01) {
    circle(d = 1.2);
    intersection() {
        union() for (r = [2.1, 3.3]) difference() { circle(r = r + 0.35); circle(r = r - 0.35); }
        union() for (s = [-1, 1]) polygon([[0, 0], [s * 5, 3.2], [s * 5, -3.2]]);
    }
}
module engravings() {
    engraved_text("Halo", 5.5, [(BM_U0 + U_IN1) / 2, (BM_V1 + V_IN1) / 2 + 0.3]);
    engraved_text("R", 2.6, [BOOT_U + LBL_DU, BTN_V]);   // R = réinitialiser l'appairage (BOOT 5 s), à droite du trou vu du sol
    antenna_mark([(ANT_U0 + BM_U1) / 2, (BM_V0 + BM_V1) / 2]);
    antenna_mark([(CHIP_U[0] + CHIP_U[1]) / 2, (CHIP_V[0] + CHIP_V[1]) / 2]);
}

module fond_body() {
    difference() {
        union() {
            difference() {
                rbox(U0, U1, V0, V1, 0, Z_LID);
                rbox(U_IN0, U_IN1, V_IN0, V_IN1, FLOOR, Z_LID + 1, r = 0.5);
            }
            c6_supports();
            c6_locators();
            bm_supports();
            ear_shape(EARS[0], -1, 0, Z_LID);
            ear_shape(EARS[1], 1, 0, Z_LID);
            ws_tube();
            button_guides();
        }
        usb_cut();
        snap_grooves();
        nail_notch();
        ws_window();
        button_holes();
        engravings();
        ear_holes();
    }
}
module diffuseur() intersection() {      // bas du cône de la fenêtre, exactement : il s'emboîte dans le fond
    ws_window();
    translate([WS_U - WS_WIN_OUT, WS_V - WS_WIN_OUT, 0]) cube([2 * WS_WIN_OUT, 2 * WS_WIN_OUT, DIFF_T]);
}

// ---------------- Couvercle ----------------
module ear_shape(e, side, z0, z1) hull() {   // side = -1 : côté gauche, +1 : côté droit
    translate([e[0], e[1], z0]) cylinder(r = EAR_R, h = z1 - z0);
    translate([side < 0 ? U0 : U1 - 1, e[1] - EAR_R, z0]) cube([1, 2 * EAR_R, z1 - z0]);
}
module ear_holes() for (e = EARS) {
    translate([e[0], e[1], -0.01]) cylinder(d = SCREW_HOLE, h = H_TOT + 0.02);             // passage de la vis
    translate([e[0], e[1], -0.01]) cylinder(d = BORE_D, h = Z_SEAT + 0.01);                // accès du tournevis
    translate([e[0], e[1], Z_SEAT - 0.001]) cylinder(d1 = CSK_D, d2 = SCREW_HOLE, h = (CSK_D - SCREW_HOLE) / 2);   // fraisage 90°
}
module lid_ribs() {        // butées rigides du bord droit du C6 (trous 5V, 9 et 8, sans fil)
    z0 = Z_C6B + RIB_GAP;
    for (vv = C6_LID_RIBS)
        translate([C6_W - 0.95, vv[0], z0]) cube([0.9, vv[1] - vv[0], Z_LID - z0 + 0.01]);
}
module spr_box(ax, c, p0, p1, z0, z1)
    if (ax == "v") translate([c - SPR_W / 2, p0, z0]) cube([SPR_W, p1 - p0, z1 - z0]);
    else translate([p0, c - SPR_W / 2, z0]) cube([p1 - p0, SPR_W, z1 - z0]);
module spring(s) {         // ressort de plaquage (repère d'assemblage, pointe vers le bas)
    zb = s[4] + SPR_CLR;   // dessous de la poutre
    m = (s[2] + s[3]) / 2;
    spr_box(s[0], s[1], s[2], s[2] + SPR_PIL, zb, Z_LID + 0.01);                  // pilier
    spr_box(s[0], s[1], s[3] - SPR_PIL, s[3], zb, Z_LID + 0.01);                  // pilier
    spr_box(s[0], s[1], s[2], s[3], zb, zb + s[5]);                               // poutre en pont
    spr_box(s[0], s[1], m - SPR_NUB / 2, m + SPR_NUB / 2, s[4] - s[6], zb + 0.01);  // bossage central
}
module snap_tab(w) {      // patte de clipsage, dans le repère local d'une paroi (on_wall)
    translate([-w / 2, -0.1 - SNAP_T, SNAP_Z0]) cube([w, SNAP_T, Z_LID - SNAP_Z0 + 0.01]);
    hull() {                                                              // chanfrein à la racine, côté intérieur
        translate([-w / 2, -0.1 - SNAP_T - 0.001, Z_LID - SNAP_F]) cube([w, 0.001, SNAP_F + 0.01]);
        translate([-w / 2, -0.1 - SNAP_T - SNAP_F, Z_LID - 0.001]) cube([w, SNAP_F, 0.011]);
    }
    hull() {                                                              // crochet : rampes à 45°
        translate([-w / 2, -0.1 - 0.001, SNAP_Z0]) cube([w, 0.001, 1.0]);
        translate([-w / 2, -0.1 + SNAP_Y - 0.001, SNAP_Z0 + 0.3]) cube([w, 0.001, 0.4]);
    }
}
module couvercle_body() {
    difference() {
        union() {
            rbox(U0, U1, V0, V1, Z_LID, H_TOT);
            ear_shape(EARS[0], -1, Z_LID, H_TOT);
            ear_shape(EARS[1], 1, Z_LID, H_TOT);
            lid_ribs();
            for (s = SPRINGS) spring(s);
            for (t = TABS) on_wall(t[0], t[1]) snap_tab(t[2]);
        }
        ear_holes();
    }
}

// ---------------- Pièces ----------------
JAUGE_Z = Z_C6B + 0.1;
module print_couvercle() translate([0, 0, H_TOT]) rotate([180, 0, 0]) couvercle_body();   // face bureau sur le plateau

if (part == "fond" || part == "fond_asm") fond_body();
else if (part == "jauge") intersection() { fond_body(); translate([U0 - 20, V0 - 20, -1]) cube([U1 - U0 + 40, V1 - V0 + 40, JAUGE_Z + 1]); }   // tours comprises
else if (part == "diffuseur") diffuseur();
else if (part == "gravure") intersection() { engravings(); translate([U0, V0, 0]) cube([U1 - U0, V1 - V0, ENGR]); }   // posée à z = 0
else if (part == "couvercle") print_couvercle();
else if (part == "couvercle_asm") couvercle_body();
else if (part == "montage") {        // cartes posées dans leur logement, couvercle retiré
    color("dimgray") fond_body();
    c6_board();
    bm_board();
}
else if (part == "eclate") {
    color("dimgray") fond_body();
    color("white") diffuseur();
    translate([0, 0, 10]) {
        c6_board();
        bm_board();
        // la céramique est sous le C6 : on la projette sur son dos pour la voir
        color("red", 0.7) translate([CHIP_U[0], CHIP_V[0], Z_C6B]) cube([CHIP_U[1] - CHIP_U[0], CHIP_V[1] - CHIP_V[0], 0.05]);
        // écart des antennes, bord à bord, et sa valeur
        color("crimson") hull() {
            translate([ANT_U0, BM_V1, Z_C6B + 0.4]) sphere(d = 0.9);
            translate([CHIP_U[1], CHIP_V[0], Z_C6B + 0.4]) sphere(d = 0.9);
        }
        color("crimson") translate([(ANT_U0 + CHIP_U[1]) / 2 + 1.5, (BM_V1 + CHIP_V[0]) / 2 + 2, Z_C6B + 0.4])
            linear_extrude(0.4) text(str(floor(D_ANT), ",", round((D_ANT - floor(D_ANT)) * 10), " mm"),
                                     size = 2.6, font = "Liberation Sans:style=Bold", valign = "center");
    }
    color("slategray", 0.9) translate([0, 44, 20]) couvercle_body();   // reculé pour ne pas cacher les cartes
}
