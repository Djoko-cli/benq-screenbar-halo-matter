**Français** · [English](README.md)

# BenQ ScreenBar Halo → Matter

Pilote une **BenQ ScreenBar Halo (1re génération)** depuis n'importe quelle app
domotique, en faisant passer un ESP32 pour sa télécommande 2,4 GHz.

L'ESP32 est un **nœud Matter** natif : pas de Homebridge, pas de broker MQTT.
Matter étant multi-admin, le même appareil peut être partagé entre plusieurs
écosystèmes à la fois — voir les réserves sur la certification plus bas.

## Ce qui est exposé

| Endpoint | Type Matter | Réglages |
|---|---|---|
| EP1 "Halo" | Color Temperature Light | marche/arret, luminosite, temperature 153-370 mireds |
| EP2 "Halo avant" | On/Off Light | lampe avant allumee (marche ET lampe avant) |
| EP3 "Halo arriere" | On/Off Light | lampe arriere allumee (marche ET lampe arriere) |
| ~~EP4 "Halo auto"~~ | On/Off Plug-in Unit | **desactive par defaut** (voir plus bas) : appui sur le bouton A (mode auto), revient seul a off apres 1 s (`matter impulsion <ms>`) ; un appui A sur la telecommande y fait la meme impulsion |

- Une trame radio ne porte qu'une valeur : les deux lampes partagent la
  luminosite et la temperature, d'ou un seul curseur de chaque sur EP1.
- Allumer EP1 retrouve la derniere selection de lampes, comme le bouton marche
  de la telecommande. Eteindre EP2 puis EP3 eteint la lampe.
- EP4, s'il est reactive, est ignore quand la lampe est eteinte, et quand il
  arrive avec un ordre marche ou lampe (commande de piece, tuile regroupee) :
  dans Apple Home, afficher les accessoires en tuiles separees.
- Les noms se donnent dans l'app. Les Kelvin (~6500 a ~2700 K) sont nominaux,
  non mesures.
- Dans `src/config.h` : `HALO1_SELECTORS_AS_LIGHTS 0` expose EP2 et EP3 en
  prises (un "eteins les lumieres" de piece n'y touche plus).
- Rien n'est emis vers la lampe au demarrage : le noeud reprend l'etat sauve,
  et seul un ordre (Matter ou `lampe ...`) fait emettre.

> **Passage a la 0.3.0 depuis EP1..EP4** (Halo, avant, arriere, auto) : flasher
> par-dessus le meme environnement (`pio run -e esp32c6thread -t upload` pour le
> noeud Thread d'Apple Home), sans `-t erase` ni `decommission` : l'appairage
> est garde, seul EP4 disparait.
>
> **Depuis l'ancienne disposition des endpoints** (alimentation, lumiere avant,
> halo arriere, capteur, mode auto) : il faut remettre le noeud en service.
> Retirer l'accessoire de chaque app, lancer `decommission` (ou appui de 8 s
> sur BOOT, puis relacher), puis l'ajouter a nouveau avec le code d'appairage
> (`matter`).

### EP4 "Halo auto" : desactive pour l'instant

Depuis la 0.3.0 (decision du 23/09), `HALO1_EXPOSE_AUTO` vaut 0 par defaut :
le bouton A n'est plus expose dans Matter. Le code reste, compile hors du
firmware : ni endpoint, ni miroir des A de la telecommande, ni reglage
d'impulsion (`matter impulsion` le dit, `matter` affiche « bouton A (EP4) :
desactive »). EP1 a EP3 gardent leurs numeros (EP4 etait cree en dernier).
Le bouton A reste accessible a la console : `lampe auto`.

Sur un noeud deja appaire, EP4 disparait de la liste des endpoints du noeud,
mais Apple Home gardait sa tuile « Halo auto », « Sans reponse », meme apres un
redemarrage du pont et du concentrateur (terrain du 06/10). Depuis la 0.4.1, le
pont publie l'attribut ConfigurationVersion de Basic Information (EP0, Matter
1.4) et le monte quand sa liste d'endpoints change (EP4 expose ou non, EP2 et
EP3 en lampes ou en prises), ainsi qu'au premier demarrage d'un firmware qui le
suit : un controleur qui la suit relit alors l'appareil. `matter` affiche la
version publiee (ligne `configuration`). Sur le terrain (06/10), la couche
ESP32 de la pile refuse de l'enregistrer (`pile REFUSE`) : un controleur peut
donc encore lire 1, et l'effet sur Apple Home n'est pas etabli. Ce qui a retire
la tuile : retirer le pont d'Apple Home, `decommission` (ou 8 s sur BOOT), puis
l'appairer de nouveau ; « Halo auto » n'est pas revenu. « Supprimer
l'accessoire » depuis la tuile retire tout le pont : a ne faire que pour cela.

Pour le **remettre**, ajouter `-DHALO1_EXPOSE_AUTO=1` aux `build_flags` de
l'environnement (par exemple `[env:esp32c6thread]` dans `platformio.ini`), ou
changer la valeur par defaut dans `src/config.h`, puis reflasher le meme
environnement (`pio run -e esp32c6thread -t upload`, sans effacement). EP4 revient
avec le meme numero, sa duree d'impulsion sauvee en NVS (`halo1/impulsion`) est
reprise, et l'app le montre comme un nouvel accessoire a ranger.

### Identite du noeud

Le cluster Basic Information (EP0) porte l'identite du produit, posee a chaque
demarrage avant `Matter.begin()` (valeurs dans `src/config.h`, macros
`MATTER_*`, surchargeables par `-D`) :

| Attribut | Valeur |
|---|---|
| VendorName | `Djoko-CLI` |
| ProductName | `Pont ScreenBar Halo` |
| NodeLabel | `Halo` (reecrit a chaque demarrage : un nom pose par un controleur dans cet attribut est remplace) |
| SerialNumber | `HALO1-` + l'adresse MAC d'usine en 12 chiffres hexa, unique par carte |
| HardwareVersion / HardwareVersionString | `1` / `ESP32-C6 SuperMini + BM5602` |
| SoftwareVersionString | `0.4.1-<commit>` (« Programme interne » dans Apple Home) |

- Le VID et le PID ne changent pas (`0xFFF1` / `0x8000`, certificat de test),
  ni le discriminateur et le code d'appairage : pas de remise en service. Une
  app peut mettre un moment a relire ces valeurs.
- `SoftwareVersionString` est la version du descripteur d'application
  (`esp_app_desc`), que `src/app_desc.c` remplace : sans lui, c'etait le commit
  du lib-builder d'Arduino (`6671d0b`). `FW_VERSION` se regle dans
  `platformio.ini` (`build_src_flags`) ; le commit vient de `tools/git_rev.py`,
  suivi de `-dirty` si un fichier suivi etait modifie a la compilation, ou si
  un fichier non suivi trainait dans `src/`, `include/` ou `lib/`.
- `matter` affiche ces valeurs telles que la pile les rapporte (lignes
  `identite` et `versions`), sauf le NodeLabel (valeur demandee, non relue),
  et signale toute valeur refusee. Le demarrage affiche
  `firmware 0.4.1-<commit>` et alerte si le descripteur lu dans l'image flashee
  differe. Sans carte, la meme version (`App version`) se lit avec :
  `pio pkg exec -p tool-esptoolpy -- esptool.py --chip esp32c6 image-info .pio/build/<env>/firmware.bin`.

## App compagnon (macOS)

[Halo Compagnon](apps/macos/README.fr.md) supervise le pont par l'USB ou par le
réseau Thread : consigne et état cru de la lampe, module radio, Thread et
Matter, trames décodées en direct, graphiques, commandes et console. Elle
s'installe depuis un `.dmg` des [versions publiées](https://github.com/Djoko-cli/benq-screenbar-halo-matter/releases)
de Halo Compagnon (`compagnon-vX.Y.Z`), puis se met à jour seule
([Installer](apps/macos/README.fr.md#installer)). Captures en mode démo (sans
matériel) :

<p>
  <img src="docs/images/compagnon-tableau-fr.png" alt="Halo Compagnon : tableau de bord" width="49%">
  <img src="docs/images/compagnon-graphiques-fr.png" alt="Halo Compagnon : graphiques" width="49%">
</p>

## Matériel

| Élément | Rôle | Prix indicatif |
|---|---|---|
| **ESP32-C6 SuperMini** | MCU + radio Thread + Matter | ~5 € |
| **Module RF Holtek BM5602-60-1** | transceiver 2,4 GHz | ~3–4 $ |

### Pourquoi l'ESP32-C6

Le pont rejoint Maison en **Matter sur Thread** (cible `esp32c6thread`). Il lui
faut une radio 802.15.4 : parmi les cartes essayées, seul le C6 en a une. Le C3,
le S3 et l'ESP32 classique n'ont que le Wi-Fi. Leurs cibles compilent encore, en
Matter sur Wi-Fi, mais le pont ne s'en sert pas et elles ne sont plus testées.

| Cible | Réseau Matter | Mise en service | Taille firmware |
|---|---|---|---|
| **ESP32-C6 SuperMini** (`esp32c6thread`) ✅ | Thread | BLE | 2,50 Mo |
| ESP32-C3, ESP32-S3 | Wi-Fi seulement | BLE | 1,79 / 1,97 Mo |
| ESP32 classique | Wi-Fi seulement | IP : identifiants à donner avant (`wifi <ssid> <mdp>`), la pile Bluetooth ne rentre pas | 1,81 Mo |

Taille C6 relevée le 24/09 (2 616 992 octets). Les autres cibles n'ont pas été
recompilées depuis : leurs chiffres sont plus anciens.

### Pourquoi le BM5602 et pas un CC2500 ou un nRF24L01+

Le BenQ émet en **GFSK à 125 kbps**, avec un format de trame Enhanced
ShockBurst : préambule, adresse de 4 octets, PCF de 9 bits, CRC, et surtout
**auto-ACK matériel** — la lampe ne répond *que* dans le slot ACK.

| Puce | 125 kbps | Sync word 32 bits arbitraire | Auto-ACK ESB |
|---|---|---|---|
| nRF24L01+ / BK2425 | ❌ 250 k / 1 M / 2 M seulement | ✅ | ✅ |
| CC2500 | ✅ | ❌ le mode 32 bits répète le mot de 16 bits | ❌ à faire en logiciel |
| **BC5602 / BM5602-60-1** | ✅ 125 / 250 / 500 k | ✅ | ✅ |

Le nRF24 est éliminé d'office : il ne descend pas à 125 kbps. Le CC2500 y
arrive, mais il faudrait réimplémenter en logiciel le CRC nRF24 (calculé sur
adresse + PCF + payload, pas celui du CC2500), contourner la limite du sync
word, et produire l'ACK dans une fenêtre d'environ 130 µs. Faisable sur le
papier, très douloureux en pratique.

Le BC5602 est **exactement la puce qui se trouve dans la lampe et dans la
télécommande** (confirmé par les dossiers FCC et par un teardown du PCB). Tout
le protocole est géré en matériel.

### Où l'acheter

Le module est la principale friction du projet — ce n'est pas un composant de
grande distribution.

- [Best Modules Corp](https://www.bestmodulescorp.com/en/bm5602-60-1.html) —
  filiale de Holtek, ~3,10–4,28 $
- [Sourcengine](https://www.sourcengine.com/part-info/BM5602-60-1-145144816391)
- Distributeurs Holtek officiels
- [Fiche produit Holtek](https://www.holtek.com/page/vg/BM5602-60-1)

Prends-en deux : à ~4 $ pièce, ça évite de se demander si le module est mort
quand quelque chose ne marche pas.

## Câblage

Voir [docs/WIRING.md](docs/WIRING.fr.md). En résumé, sur ESP32-C6 SuperMini
(la cible par défaut) :

| BM5602 | C6 SuperMini |
|---|---|
| `VDD` / `VSS` | 3V3 / GND |
| `SCK` | IO18 |
| `GIO2` | IO19 (MISO) |
| `SDIO` | IO20 (MOSI) |
| `CSN` | IO14 |

> `GIO2` sert de MISO : le firmware bascule le module en SPI 4 fils à l'init.
> Le module n'a aucun marquage, et l'ordre de ses pastilles s'inverse selon la
> face regardée : voir
> [docs/WIRING.md](docs/WIRING.fr.md#brochage-du-module-bm5602-60-1).

Dans le boîtier, le C6 est posé à l'envers (vu de dos) et le BM5602 face plate
visible, tourné d'un quart de tour, antenne à l'opposé du C6 :

<p align="center">
  <img src="docs/images/cablage-boitier-fr.svg" alt="Câblage du pont Halo dans son boîtier : six fils entre le C6 SuperMini vu de dos et le BM5602 face plate" width="680">
</p>

## Boîtier

Un boîtier imprimé en 3D tient les deux cartes, leurs antennes aux deux bouts
(25 mm entre elles), et se visse sous le bureau par deux vis à bois
Ø3,5 × 16 mm à tête fraisée. Le voyant WS2812 se voit à travers une fenêtre
diffusante, et l'USB-C reste accessible.

<p align="center">
  <img src="docs/images/boitier-cablage.jpg" alt="Les deux cartes câblées dans le fond du boîtier" width="24%">
  <img src="docs/images/boitier-face.jpg" alt="Face gravée Halo, avec la fenêtre du voyant" width="24%">
  <img src="docs/images/boitier-usb.jpg" alt="Boîtier fermé, côté USB-C" width="24%">
  <img src="docs/images/boitier-pose.jpg" alt="Boîtier vissé sous le bureau" width="24%">
</p>
<p align="center">
  <img src="docs/images/boitier-rendu-face.png" alt="Rendu : face gravée" width="24%">
  <img src="docs/images/boitier-rendu-couvercle.png" alt="Rendu : couvercle, pattes et ressorts" width="24%">
  <img src="docs/images/boitier-rendu-eclate.png" alt="Rendu éclaté : 25,3 mm entre les antennes" width="24%">
  <img src="docs/images/boitier-rendu-montage.png" alt="Rendu : les deux cartes dans le fond" width="24%">
</p>

Les fichiers sont dans [hardware/boitier](hardware/boitier) :

| Fichier | Pièce |
|---|---|
| `halo-bridge-housing.scad` | source OpenSCAD des quatre pièces, pour les modifier |
| `halo-bridge-housing.3mf` | projet Bambu Studio : les quatre pièces, déjà placées |
| `Back.stl` | fond (70,7 × 31,6 × 8,2 mm) : la face visible, gravée « Halo » |
| `Front.stl` | couvercle (70,7 × 31,6 × 7,0 mm) : contre le bureau, clipsé ; ses ressorts plaquent les cartes |
| `Diffuser.stl` | disque blanc de la fenêtre du voyant (option AMS) |
| `Engravement.stl` | remplissage de « Halo », du R et des repères d'antenne (option AMS) |

**Impression** : PLA noir, couches de 0,2 mm, 4 parois, 15 % de remplissage,
sans supports. Avec un AMS, attribue la gravure et le diffuseur à un PLA blanc,
sans les déplacer. **Sans AMS, supprime-les avant de trancher** : imprimés en
noir, ils boucheraient la gravure et la fenêtre du voyant.

**Montage** : le C6 composants vers le fond, USB-C dans son ouverture ; le
BM5602 face plate en haut, antenne vers la paroi opposée (schéma ci-dessus).
Le couvercle se clipse, puis les deux vis traversent l'ensemble.

## Compilation

```bash
pio run -t upload -t monitor
```

La cible par défaut est `esp32c6thread` (Matter sur Thread), celle du pont. Les
autres se sélectionnent avec `-e` : `esp32c6supermini` (Matter sur Wi-Fi),
`esp32c3`, `esp32s3`, `esp32dev`.

> Ne flashe pas un build Wi-Fi sur un nœud appairé en Thread : l'appairage
> reste en NVS, mais le nœud devient injoignable jusqu'au retour du build
> Thread.

Si la carte boucle au démarrage juste après le flash, c'est la mémoire flash du
clone qui n'aime pas le mode QIO : ajoute `board_build.flash_mode = dio` dans
l'environnement.

Deux contraintes de build, toutes deux déjà réglées dans `platformio.ini` :

- **La plateforme est le fork [pioarduino](https://github.com/pioarduino/platform-espressif32).**
  La bibliothèque Matter est livrée avec le core Arduino-ESP32 3.x (rien à
  installer via `lib_deps`), or la plateforme officielle de PlatformIO est
  restée au core 2.0.x qui n'a pas Matter du tout.
- **Partitions `huge_app.csv`** (3 Mo APP). La pile Matter pèse à elle seule
  ~1,4 Mo. Conséquence assumée : **pas d'OTA** sur une flash de 4 Mo.
  `min_spiffs.csv` laisserait la place à l'OTA mais ne tient que sur C3 et
  ESP32 classique, avec ~150 Ko de marge — ça déborde sur S3 et C6.

## Mise en service

### 1. Verifier le lien avec la lampe

Le firmware connait deja l'adresse de lien de la lampe : `63 FD F0 4F` sur
l'air, soit `4FF0FD63` dans l'ordre d'ecriture du BM5602, canal 5 (2405 MHz),
125 kbps. `lampe adresse` l'affiche. Rien a chercher.

Dans le moniteur serie, ecoute la telecommande pendant que tu la manipules
(30 s par defaut) :

```
ecoute 4FF0FD63 5
```

Chaque geste doit afficher des trames decodees au CRC juste (`C4 xx` a la
molette, par exemple). Puis `lampe` montre l'etat du pilote : consigne, etat
cru, champs a livrer, lien et radio. Une premiere commande, `lampe on` ou
`lampe lum A0`, doit finir sur une ligne `ok ... accuses`.

L'adresse de lien depend de la telecommande (elle vient de l'appairage BenQ).
Pour une autre paire lampe/telecommande, `lampe adresse XXXXXXXX` (ordre
d'ecriture) l'enregistre en NVS. Comment elle a ete trouvee :
[docs/PROTOCOL.md](docs/PROTOCOL.fr.md).

### 2. Appairer le nœud Matter

Le code d'appairage est affiché au démarrage, et `matter` le rappelle :

```
code manuel : 34970112332
```

Un contrôleur Matter est nécessaire — HomePod, Apple TV, Google Nest,
Echo, ou le module *Matter Server* de Home Assistant.

Un appui de 8 s sur le bouton **BOOT**, relâché ensuite, ou la commande
`decommission`, retire toutes les fabriques pour ré-appairer de zéro (voir
« 4. Bouton BOOT »).

### 3. LED d'etat

Le voyant du produit est la LED RGB (WS2812) de la carte, sur IO8, dans les
builds `esp32c6thread` et `esp32c6supermini`. Intensite basse, puisqu'elle vit
sous le bureau : 24/255 au plus par canal, 8/255 pour la lueur blanche.

| LED | Signification |
|---|---|
| bleu clignotant (2 Hz) | pas encore mis en service : ajouter l'accessoire depuis l'app |
| orange lent (1 s allumee, 1 s eteinte) | mis en service, mais reseau absent (Thread perdu ; Wi-Fi pour `esp32c6supermini`) |
| eteinte, breve lueur blanche toutes les 10 s | tout va bien (signe de vie) ; une lueur aussi au retour du reseau |
| rouge fixe | module radio en panne : relances automatiques sans effet (voir plus bas), ou module perdu ; dure jusqu'a la guerison |
| eclat vert (150 ms) | une consigne vient d'etre livree a la lampe (accusee) |
| rouge, 3 clignements | lampe injoignable : le pilote abandonne la consigne (aussi quand le module radio est perdu ou en panne) |
| arc-en-ciel | « Identifier » demande depuis Apple Home (cluster Identify), pendant toute l'identification |
| rouge, noir, violet, noir, vite | bouton BOOT tenu 8 s : relacher pour desappairer, puis desappairage en cours jusqu'au redemarrage (voir « 4. Bouton BOOT ») |
| eclat blanc (150 ms) | bouton BOOT, appui court relache : redemarrage |

Priorite : arc-en-ciel > bouton BOOT > rouge x3 > rouge fixe > vert > etat du
reseau (les noirs des trois clignements restent visibles sur le rouge fixe).
Au banc, `led test` joue chaque motif a tour de role (21 s ; le bouton passe
par-dessus) et `led` dit le motif en
cours et l'etat du module radio. Si le
vert et le rouge sont inverses, la WS2812 de la carte n'est pas en GRB :
`-DSTATUS_RGB_ORDER=LED_COLOR_ORDER_RGB` dans `platformio.ini`.

La petite LED d'IO15 reste en entree, donc eteinte quelle que soit sa
polarite : un seul voyant. En entree, elle ne gene pas non plus GDO2 du CC2500,
qui arrive sur IO15 quand la carte de capture est branchee. Le build diagnostic
ne fait que mettre la WS2812 au noir au demarrage : elle garde sa derniere
couleur a travers un reset ou un flash, et le bleu d'un build produit resterait
allume sur le banc. Parmi les autres cibles, seule `esp32dev` fait clignoter sa
LED simple (IO2) avec les memes motifs, sans la lueur ; sur les DevKit C3 et S3,
`PIN_STATUS_LED` (IO8, IO48) est la broche de leur WS2812, non declaree : pas de
voyant visible.

**Relance automatique du module radio.** Le 24/09, une pointe de pied a
coulisse metallique posee sur le quartz du BM5602 l'a bloque ~70 min : tous
les envois en delai (186 de suite a la fin), l'ecoute sourde (aucune trame a
la fin, apres ~96 000 trames au CRC faux depuis le demarrage), alors que sa
configuration se relisait juste ; seul `rfinit` l'a gueri. Le pilote relance
donc seul le module (`halo.begin()`, ~300 ms, jusqu'a ~0,5 s si le quartz ou
la calibration ne repondent pas) sur trois symptomes de puce : 3 envois de
suite sans TX_DS ni MAX_RT (delai de 30 ms) ; en ecoute, au moins 100 trames
en 10 s dont au moins 90 % au CRC faux (la molette de la telecommande en donne
~9 par seconde, au CRC juste) ; ou une ecoute sourde, au moins 1000
rearmements en moins de 10 s sur une puce qui ne reste pas en reception
(l'incident en donnait ~450 par seconde, vus en ~2-3 s ; d'ordinaire estime a
bien moins d'un par seconde, deduit des totaux, a confirmer par « hors RX »
dans `lampe stats`). Une lampe debranchee (MAX_RT, silence) ne fait jamais
relancer. Une relance au plus par minute ; apres 3 relances de suite sans
guerison (un accuse, une fenetre d'ecoute surtout au CRC juste, ou, apres une
relance pour surdite, 10 s d'ecoute ou la puce reste en reception sans envoi
en delai),
si le symptome revient, le module est **EN PANNE** : rouge fixe, un essai
toutes les 10 min. Chaque relance ecrit des lignes `[lampe] BM5602 : ...` sur
la console (jamais bloquantes : perdues si le tampon serie est plein) ; `lampe`
montre l'etat et la derniere relance, `lampe stats` les relances par cause et
les dernieres, datees. Detail et seuils :
[docs/PLAN-PILOTE-HALO1.md](docs/PLAN-PILOTE-HALO1.fr.md), C.5.

### 4. Bouton BOOT

Dans le boitier imprime, seul **BOOT** (IO9, marque B) reste accessible : pas
de RST. Il sert donc a redemarrer et a desappairer. Tout se decide **au
relachement** :

| Appui | LED pendant l'appui | Au relachement |
|---|---|---|
| moins de 2 s | rien de special | eclat blanc (150 ms), puis **redemarrage** (etat de la lampe sauve d'abord, comme `reboot`) |
| de 2 a 8 s | rien de special | **annule** : rien ne se passe (garde-fou contre une erreur) |
| 8 s ou plus | rouge, noir, violet, noir, vite (100 ms chacun) des 8 s : « relache pour desappairer » | **desappairage** : retrait de toutes les fabriques Matter (l'accessoire sort d'Apple Home), puis redemarrage ; la LED garde le rouge/violet jusqu'au redemarrage |

IO9 est une broche de strapping : **tenue basse au moment d'un reset, elle
fait demarrer le C6 en mode telechargement**, ou il reste inerte jusqu'a une
coupure d'alimentation. Le firmware n'agit donc jamais bouton enfonce : il
attend le relachement (anti-rebond de 30 ms), puis 100 ms de releves hauts sans
interruption, et relit encore la broche 100 ms juste avant l'action (rappuye
et tenu a ce moment, l'action est abandonnee). Enfin, **tout** redemarrage
logiciel (bouton, `reboot`, `decommission`, et la fin du desappairage, que la
pile Matter declenche elle-meme un moment apres) attend la broche relue haute
50 ms de suite : BOOT tenu pendant un redemarrage le retarde jusqu'au
relachement, sans limite (un bouton coince bloque la carte, qui repart des
qu'on le relache, au lieu de la laisser en mode telechargement). D'autres
garde-fous :
- un bouton deja enfonce au demarrage est ignore jusqu'a son relachement ;
- un nouvel appui pendant l'attente d'une action l'abandonne : il compte seul ;
- pendant le desappairage, le bouton est inerte (un redemarrage en plein
  effacement laisserait Matter a moitie retire) ; si la carte tourne encore
  10 s apres, elle redemarre d'elle-meme ;
- si `loop()` a ete bloquee plus de 100 ms pendant l'appui ou a l'un de ses
  fronts (outil de banc, relance du module radio), la duree est incertaine :
  l'appui est ignore (sauf un appui long deja arme, certain) ;
- chaque decision est annoncee sur la console, `[bouton] ...` (message `log`,
  `src` `bouton`, en mode `json log 1`, hors plafond des logs).

Build diagnostic (sans Matter ni LED) : l'appui court redemarre ; l'appui long
ne fait que l'expliquer sur la console. Logique pure, testee sur l'hote :
`src/boot_button.*`.

### Certification : ce qui marche et ce qui demande une étape en plus

Le firmware utilise les **certificats de test du SDK Matter** :
`VID 0xFFF1`, `PID 0x8000`. C'est le mode de développement normal, mais chaque
écosystème le traite différemment :

| Écosystème | Comportement |
|---|---|
| **Home Assistant** | accepte directement (Matter Server) |
| **Apple Home** | ajoute l'accessoire en affichant un avertissement « accessoire non certifié », qu'il suffit de confirmer |
| **Google Home** | refuse, sauf à créer un projet dans la [Google Home Developer Console](https://developers.home.google.com/matter/get-started) déclarant le même couple VID/PID de test |
| **Alexa** | non vérifié |

Faire disparaître complètement l'avertissement demanderait un VID attribué par
la CSA et une certification — hors de portée d'un projet perso.

## Commandes série

`help` liste tout.

| Commande | Effet |
|---|---|
| `info` | materiel, configuration radio, etat du pilote |
| `matter` | etat Matter, code d'appairage, identite du noeud et versions, compteurs du pont, demandes Identify |
| `matter impulsion [300..15000]` | duree de l'impulsion d'EP4 en ms, gardee en NVS (EP4 reactive seulement ; sinon un message le dit) |
| `matter reprise` | (Thread) relance tout de suite la reprise des abonnements sauves d'Apple Home |
| `matter reprise auto [0\|1]` | (Thread) relance seule apres un redemarrage : Thread + SRP prets depuis 10 s, pas avant 50 s (plus le plancher sauve), pour chaque abonne sauve sans abonnement actif ; session CASE d'abord (un echec ne coute rien a la pile), reprise ensuite ; puis 30 s, 60 s, 5 min apres chaque echec, et un coup d'oeil toutes les 5 min tant qu'un abonnement est actif (NVS) |
| `matter med [0\|1\|2]` | (Thread) type au prochain demarrage : 0 routeur, 1 MED des l'init (sans nouvelle attache), 2 MED apres `Matter.begin()` (ancien) (NVS) |
| `matter maxint [0\|10..3600]` | (Thread) plafond de l'intervalle max des abonnements neufs, 20 s par defaut, 0 = celui du controleur (NVS). Ne vaut qu'a partir du prochain abonnement neuf d'Apple : un abonnement repris garde son intervalle sauve |
| `lampe` | pilote Halo 1 : consigne, etat cru, champs a livrer, lien, radio |
| `lampe on` / `lampe off` | allumer / eteindre, memes regles que Matter |
| `lampe avant on\|off` / `lampe arriere on\|off` | une lampe (comme EP2 / EP3) |
| `lampe mode avant\|arriere\|deux` | lampes allumees (et allumage) |
| `lampe lum 4C..FE` / `lampe niveau 1..254` | luminosite brute (hexa) / niveau Matter |
| `lampe temp 0..100` / `lampe mired 153..370` | temperature : 0 froid, 100 chaud / en mireds |
| `lampe auto` | bouton A (refuse lampe eteinte) |
| `lampe sync` | renvoie tout ce qui est connu |
| `lampe trace 0\|1` / `lampe stats` | journal par evenement / compteurs, dont les relances automatiques du module par cause |
| `lampe adresse [8 hexa]` | adresse de la lampe (ordre d'ecriture), en NVS |
| `lampe help` | toutes les commandes `lampe` (reglages et banc) |
| `led` | LED d'etat : motif en cours, couleur affichee, etat du module radio |
| `led test` / `led stop` | joue chaque motif de la LED a tour de role (21 s), sans bloquer / l'arrete |
| `ecoute 4FF0FD63 5 [ms]` | ecoute passive de la telecommande, sans jamais accuser |
| `txack <adr> <canal> <charge> [n] [ms]` | banc : emission au format standard, accuse automatique, verdict par essai |
| `regs` | dump des registres du BC5602 |
| `rfinit` | re-teste le module apres correction du cablage, sans reflasher |
| `wifi <ssid> <mdp>` | identifiants Wi-Fi (ESP32 classique uniquement) |
| `decommission` | retire toutes les fabriques Matter |
| `reboot` | sauve l'etat de la lampe, puis redemarre |

`help` liste aussi les outils de banc et de retro-ingenierie : `prxack`,
sondes de la puce, du spectre et de GIO3, module CC2500. `addr` et `chan` ne
reglent que ces outils ; le pilote a sa propre adresse (`lampe adresse`).

Une ligne de plus de 127 caracteres est refusee (`Ligne refusee (trop_long)`),
au lieu d'etre tronquee puis executee ; Ctrl-U vide la ligne en cours.

### Mode machine (app compagnon, depuis la 0.4.0)

L'app de supervision (macOS d'abord) parle a la carte par le meme port USB,
ou par le reseau Thread (UDP, section 10), avec le protocole de
[docs/PROTOCOLE-JSON.md](docs/PROTOCOLE-JSON.fr.md) : elle
envoie les commandes de la console prefixees de `id=<n> `, la carte repond par
des lignes machine (octet RS 0x1E + un objet JSON compact + LF, 1024 octets au
plus), melees au texte habituel. Sans `json 1` et sans `id=`, la console
humaine est inchangee.

| Commande | Effet |
|---|---|
| `json` | etat de la session, en texte |
| `json 1 [bail 0\|10..600]` | mode machine : echo, invite et `Serial.flush()` coupes ; `hello`, `config` puis l'instantane complet ; bail de 30 s par defaut, renouvele par toute ligne recue (`json ping`) ; `bail 0` au banc : jusqu'a `json 0` |
| `json 0` | retour au mode humain (message `fin`, puis l'invite) ; par le reseau, rend aussi la place de la session (rev 4) |
| `json etat` / `json hello` | instantane (`etat`, `compteurs`, `reseau`) / `hello` et `config`, une fois, meme en mode humain |
| `json periode\|compteurs\|reseau <ms>` | periodes des `etat` (0 ou 200..60000, 1000 par defaut), `compteurs` (idem), `reseau` (0 ou 1000..60000, 5000) ; `hb` toutes les 2 s si les `etat` sont coupes ou lents |
| `json trames 0\|1` / `json log 0\|1` | evenements `rx` et `tx` (oui par defaut) / annonces `[lampe]` et `[matter]` en messages `log` au lieu du texte |

- Avec `id=`, toute ligne recoit une `reponse` ; les commandes `lampe` d'etat
  (`on`, `off`, `avant`, `arriere`, `mode`, `lum`, `niveau`, `temp`, `mired`,
  `auto`, `sync`) deviennent asynchrones : `reponse` tout de suite (code
  `accepte`, `differe` ou `ok`), puis `livraison` quand le pilote a fini. Les
  autres commandes gardent leur texte, entre `reponse debut` et `reponse fin`.
- La carte n'attend jamais l'app : une ligne qui ne tient pas dans le tampon
  d'emission est perdue et comptee (`etat.sante.sys.json_perdus`), et `n`
  saute. Seule exception, sans bloquer la boucle : une `reponse` differee
  (apres l'instantane de `json 1`, `json etat`, `json hello`, ou la `fin`
  d'une commande dont le texte a rempli le tampon, comme `help`) attend en
  file la place d'une ligne entiere. Au plus 20 lignes par seconde de l'hote
  (`cadence`).
- Rien n'est persiste : chaque demarrage repart en mode humain. `json cle`
  regle la cle du transport reseau (section 10.4), par l'USB seulement.
- Au banc, `python3 tools/json_check.py <capture>` verifie une capture brute
  du port (tramage, types, champs obligatoires, tailles, trous de `n`) ; un
  champ inconnu de la v1 n'est qu'un avertissement (`--strict` : une erreur).

## Protocole du Halo 1

Le protocole est etabli, et verifie par emission sur la lampe : trame BC5602
standard (adresse de 4 octets, PCF de 9 bits, CRC-16 materiel), charge de deux
octets (drapeaux marche / lampes / selecteur, puis valeur), accuse vide. On ne
peut donc pas lire l'etat de la lampe : le pilote suit celui qu'il lui envoie
et ce qu'il entend de la telecommande. Detail, preuves et questions encore
ouvertes : [docs/PROTOCOL.md](docs/PROTOCOL.fr.md) (bloc d'en-tete, puis les
sections Halo 1 a la fin).

## Structure

```
platformio.ini            4 cibles ESP32, plateforme pioarduino, partitions huge_app
src/config.h              broches, reglages du pilote Halo 1, identite Matter
src/fw_version.h          version du firmware (FW_VERSION + revision git)
src/app_desc.c            descripteur d'application : version rapportee par Matter
src/bc5602.{h,cpp}        pilote bas niveau du transceiver
src/cc2500.{h,cpp}        pilote minimal du CC2500 : ecoute brute (commandes cc*)
src/swd.{h,cpp}           SWD en bit-banging (commande swd)
src/halo.{h,cpp}          demarrage du module (aussi relance du pilote), outils de banc
src/halo1_proto.{h,cpp}   protocole Halo 1 pur : trames, CRC, planification
src/halo1_map.{h,cpp}     correspondances Matter <-> lampe, regles d'intention
src/halo1_radio.{h,cpp}   sequences BC5602 prouvees, reconfiguration non bloquante
src/halo1_watch.{h,cpp}   quand relancer le module sur symptome de puce (logique pure, testee sur l'hote)
src/halo1_lamp.{h,cpp}    pilote : consigne, rafales accusees, suivi de la telecommande
src/cli_lampe.cpp         commandes 'lampe ...'
src/matter_bridge.{h,cpp} endpoints Matter, boite d'intentions, reflet de la consigne, Identify
src/matter_resume.h       calendrier de relance des abonnements Matter (pont Thread)
src/halo1_events.h        evenements du pilote en donnees simples (trames, paquets, relances, module)
src/json_out.{h,cpp}      protocole JSON : ecrivain de lignes machine, messages, file (pur, teste sur l'hote)
src/json_mode.{h,cpp}     mode machine : session, commandes 'json', etat periodique, evenements, livraisons
src/h1_proto.{h,cpp}      enveloppe H1 du transport reseau : sessions, MAC, rejeu (pur, teste sur l'hote)
src/h1_crypto.cpp         HMAC-SHA256 et SHA-256 (mbedTLS)
src/net_udp.{h,cpp}       transport reseau : UDP sur Thread, port 5480, cle en NVS
src/status_led.{h,cpp}    LED d'etat : motifs et priorites (logique pure, testee sur l'hote)
src/boot_button.{h,cpp}   bouton BOOT : appui court = redemarrage, 8 s = desappairage (logique pure, testee sur l'hote)
src/net.{h,cpp}           Wi-Fi pour les cibles sans commissioning BLE
src/cli.{h,cpp}           console série de rétro-ingénierie
src/main.cpp              assemblage
docs/PROTOCOL.md          protocole radio, connu / à confirmer, méthodes de capture
docs/PROTOCOLE-JSON.md    protocole JSON entre la carte et l'app compagnon (mode machine)
docs/WIRING.md            câblage et pièges matériels
docs/AUDIT-2026-09-23.md  audit du format de trame et des bogues, avec leur statut
docs/PLAN-PILOTE-HALO1.md plan du pilote Halo 1, etapes et resultats du banc
docs/BRIEF-BOITIER.md     brief du boitier imprime 3D
docs/PISTES-FUTURES.md    idees hors du perimetre actuel
docs/ETUDE-THREAD-COMPAGNON.md  etude du transport reseau et de l'app compagnon
apps/macos/               app compagnon macOS (SwiftUI) : USB et reseau Thread
hardware/boitier/         boîtier imprimé en 3D : source OpenSCAD, projet 3MF et 4 pièces STL
tools/test_halo1.sh       tests hote du protocole Halo 1, de la surveillance du module, de la LED d'etat, du bouton BOOT et du protocole JSON, sans carte
tools/json_check.py       verifie des lignes machine capturees (et les exemples de docs/PROTOCOLE-JSON.md)
tools/git_rev.py          revision git pour FW_GIT_REV (drapeau dynamique de PlatformIO)
tools/halo_udp.py         client de banc du transport reseau (cle, session, refus)
tools/macos/thread-route/ assistant systeme macOS qui garde la route Thread (bug du noyau)
```

## Crédits

Le protocole du Halo 2 a été rétro-conçu par
[kuzmin-no](https://github.com/kuzmin-no/BenQ_ScreenBar_HALO_2_HA_integration)
(MicroPython, Raspberry Pi Pico W, sortie MQTT). Ce projet est parti d'un
portage C++ de ce travail, pour ESP32 avec Matter natif ; le Halo 1 s'est
révélé parler un autre protocole (charge de deux octets, accusé vide), et la
couche Halo 2 a été retirée une fois le pilote Halo 1 validé.

L'identification du BC5602 dans le Halo 1 revient à `hertzg` et le teardown du
PCB à `b4shful`, sur le
[fil Home Assistant](https://community.home-assistant.io/t/benq-screenbar-support/490864).

Halo Compagnon embarque [Sparkle](https://sparkle-project.org) 2.10.0 (les
mises à jour automatiques), sous licence MIT ; le texte de la licence est livré
dans le `.dmg`, à côté de l'app (`Sparkle-LICENSE.txt`).

## Licence

| Quoi | Licence |
|---|---|
| Tout ce qui n'est pas cité ci-dessous | [MIT](LICENSE) |
| Boîtier et câblage : `hardware/`, `docs/WIRING.md`, `docs/WIRING.fr.md`, `docs/images/cablage-boitier-*.svg` | [CERN-OHL-W-2.0](LICENSES/CERN-OHL-W-2.0.txt), voir [hardware/NOTICE.md](hardware/NOTICE.md) |
| Pilote radio : `src/bc5602.h`, `src/bc5602.cpp` | [MIT](LICENSE), porté depuis le projet de [kuzmin-no](https://github.com/kuzmin-no/BenQ_ScreenBar_HALO_2_HA_integration) (MIT), voir [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md) |
| Code tiers | Voir [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md) |

MIT : chacun peut utiliser, modifier et vendre le code, à condition de garder la mention d'auteur et de
licence. CERN-OHL-W : chacun peut fabriquer et vendre l'objet, à condition de donner à l'acheteur les plans
ou leur adresse, et de publier les modifications des plans. Le nom et le logo du projet n'en font pas partie.
