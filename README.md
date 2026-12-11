<h1 align="center">Homelab</h1>

<p align="center"><b>Un ancien ordinateur portable transformé en serveur auto-hébergé : sécurisé, optimisé, mesuré, et bientôt rangé dans un boîtier conçu et imprimé en 3D.</b></p>

<p align="center">
  <img src="https://img.shields.io/badge/statut-en%20production-C48A5C?style=flat-square" alt="En production"/>
  <img src="https://img.shields.io/badge/Ubuntu-Server-2C2D31?style=flat-square&logo=ubuntu" alt="Ubuntu"/>
  <img src="https://img.shields.io/badge/nginx-2C2D31?style=flat-square&logo=nginx" alt="nginx"/>
  <img src="https://img.shields.io/badge/Docker-2C2D31?style=flat-square&logo=docker" alt="Docker"/>
  <img src="https://img.shields.io/badge/OpenSCAD-2C2D31?style=flat-square&logo=openscad" alt="OpenSCAD"/>
</p>

---

## Le projet

Toutes mes applications tournent sur ce serveur : [Cosy Diary](https://github.com/adrienelslander/cosydiary), [Atrium](https://github.com/adrienelslander/atrium), le déploiement continu d'un projet client, et des serveurs de jeu.
La machine est un HP Pavilion 14 (i5-8250U, 8 Go de RAM, SSD et disque de 1 To), branchée en Ethernet, sans écran ni batterie.

Ce dépôt rassemble la configuration système que j'applique, les mesures qui ont guidé mes choix, et le boîtier imprimé en 3D en cours de fabrication.

## Sécurisation

Chaque étape a été appliquée avec un test de validation et une procédure de retour arrière.

| Élément | Ce qui est en place | Fichier |
|---|---|---|
| Pare-feu | UFW : seuls les ports réellement utilisés restent ouverts | |
| SSH | Clés uniquement, pas de root, un seul utilisateur autorisé, 3 essais maximum, pas de redirection X11 ni d'agent | [`config/ssh`](config/ssh) |
| Clés de déploiement | Clés CI/CD limitées avec l'option `restrict` : commandes et rsync, mais ni tunnel ni terminal | |
| Fail2ban | SSH, robots qui scannent nginx, requêtes malformées, et bannissement d'une semaine des récidivistes | [`config/fail2ban`](config/fail2ban) |
| nginx | Toute requête sur l'IP nue ou sur un domaine inconnu est coupée, sans même répondre au TLS | [`config/nginx`](config/nginx) |
| Noyau | Durcissement réseau et noyau, BPF restreint, protocoles réseau inutilisés désactivés (après audit Lynis) | [`config/sysctl`](config/sysctl), [`config/modprobe`](config/modprobe) |
| Disponibilité | Chien de garde matériel Intel et redémarrage automatique après un plantage du noyau | [`config/systemd`](config/systemd) |

## Performances

- Contrôle de congestion TCP **BBR** et file `fq` pour les sites et les serveurs de jeu.
- **zram** : swap compressé en mémoire (zstd), prioritaire sur le disque.
- nginx en **HTTP/2** avec compression gzip.
- Journaux systemd et Docker plafonnés pour ne pas remplir le disque.

## Mesurer avant d'agir

Le script [`mesures/bench.sh`](mesures/bench.sh) charge le processeur à 100 % et relève la température, la fréquence et le nombre de bridages.

| Mesure (5 min à 100 %) | Fréquence moyenne | Température moyenne | Bridages |
|---|---|---|---|
| État initial | 2,22 GHz (max 3,4) | 96,9 °C | 4 497 |
| Carte graphique coupée | 2,03 GHz, en dents de scie | 90,3 °C | |

Conclusion : la chaleur passe mal du processeur au radiateur. La carte graphique reste active (la couper dégrade la ventilation), et le changement de pâte thermique devient la priorité.

## Le boîtier imprimé en 3D

<!-- Ajouter ici une capture du rendu 3D : boitier/rendu.png -->

- Modèle **paramétrique OpenSCAD** : toutes les pièces sont générées à partir des cotes du portable, avec des contrôles dans la console.
- Script Python ([`boitier/fabriquer.py`](boitier/fabriquer.py)) qui exporte les STL et vérifie chaque pièce : posée à plat, imprimable sans support, et qui tient sur le plateau.
- **Circuit d'air** pensé de bout en bout : air frais aspiré par un filtre sous la boîte, air chaud repris par un conduit étanche et rejeté à l'arrière.
- 433 × 317 × 57 mm, PETG et TPU, aucune vis visible. Impression au fablab.

## Stack

Ubuntu Server · UFW · OpenSSH · Fail2ban · nginx · Docker · PM2 · systemd · Lynis · OpenSCAD · Python (trimesh, shapely)

---

<p align="center">Conçu et réalisé par <a href="https://github.com/adrienelslander">Adrien Elslander</a></p>
