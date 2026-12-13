# Paladin Healer (Heil-Helfer) – Heilanzeige für Paladine in WoW: Forever

[![Discord](https://img.shields.io/badge/Discord-Forever--Addons-5865F2?logo=discord&logoColor=white)](https://discord.gg/uEaAeNwx8R)
[![CurseForge](https://img.shields.io/badge/CurseForge-Paladin%20Healer-F16436?logo=curseforge&logoColor=white)](https://www.curseforge.com/wow/addons/paladin-healer)

> 💬 **Hilfe, Bugs & Ideen:** Komm auf unseren Discord-Server **[Forever-Addons](https://discord.gg/uEaAeNwx8R)**. Im Spiel zeigt `/hh discord` den Link an.

Heile deine Gruppe mit einem Klick – und entferne Gift, Krankheiten und Bewegungseinschränkungen direkt daneben. Im Spiel heißt das Addon **Heil-Helfer** (englischer Client: *Heal Helper*).

---

## Funktionen

- **Lebens- und Manabalken** für dich und bis zu 4 Gruppenmitglieder, Namen in Klassenfarbe
- **Schlachtzug:** Raid-Frames für 10, 25 und 40 Spieler – automatisch oder fest eingestellt
- **Jede Raid-Gruppe einzeln verschiebbar**, dazu eine eigene **Tank-Gruppe** (Haupttanks und Tank-Rolle)
- **Eingehende Heilung** im Lebensbalken: hellgrün deine eigene, dunkler die anderer Heiler, dazu als grüne Zahl über dem Namen
- **Lebensanzeige** in Prozent, Zahlen oder beidem, Ressourcenbalken in Klassenfarbe
- **Heilen per Mausklick** mit frei belegbaren Maustasten (Links, Rechts, Mitte, mit Umschalt, Strg und Alt)
- **Warnung bei wenig Leben:** blinkender Streifen, Rahmen, große Warnung in der Bildschirmmitte und Warnton – Schwelle einstellbar
- **Aggro-Anzeige:** roter Rahmen um die Person mit Aggro
- **Reichweite:** Spieler außer Reichweite werden blass dargestellt
- **Läutern-Modul eingebaut:** Symbole neben jedem Balken für Gift, Krankheit (mit Reinigung des Glaubens auch Magie) und Bewegungseinschränkungen – per Klick entfernen
- **Eine gemeinsame Warnung**, sortiert nach Dringlichkeit: wenig Leben zuerst, dann Bannen
- **Flaches, modernes Design** – der Rahmen passt sich auch im Kampf an die Gruppengröße an
- **Zweispaltiges Menü** (`/hh`), auch unter Esc → Optionen → AddOns
- **Testmodus** zum Einrichten ohne Gruppe, auch als Fake-Schlachtzug (`/hh test 10/25/40`)
- **Deutsch und Englisch** – Zaubernamen passen sich automatisch der Spielsprache an

## Standard-Mausbelegung

| Taste | Zauber |
|---|---|
| Linksklick | Lichtblitz |
| Rechtsklick | Heiliges Licht |
| Mittelklick | Ziel wählen |
| Umschalt + Links | Segen des Schutzes |
| Umschalt + Rechts | Segen der Freiheit |
| Strg + Links | Handauflegung |
| Alt + Links | Läutern |

Alle Tasten lassen sich im Menü ändern – zur Auswahl stehen außerdem Heiliger Schock, Segen der Opferung, Reinigung des Glaubens, Göttliches Eingreifen oder „Nichts“.
**Bann-Symbole:** Linksklick wirkt Läutern bzw. Reinigung des Glaubens, Rechtsklick Segen der Freiheit.

## Installation

**CurseForge-App (empfohlen):** nach „Paladin Healer“ suchen, Spielversion *WoW Forever* wählen, installieren.

**Von Hand:**
1. Den Ordner **`HeilHelfer`** aus diesem Repository (oder aus der Zip-Datei von CurseForge) nach
   `World of Warcraft\_forever_\Interface\AddOns\` kopieren.
   Wichtig: Der Ordner muss genau `HeilHelfer` heißen – also nicht den ganzen Repository-Ordner kopieren.
2. In der Charakterauswahl unter **AddOns** „Heil-Helfer“ aktivieren.
3. Mit einem Paladin einloggen, `/hh test` eingeben, die Anzeige an die gewünschte Stelle ziehen und mit `/hh sperren` festmachen.

Für andere Klassen bleibt das Addon inaktiv. Einstellungen werden pro Charakter gespeichert.

## Befehle

| Befehl | Wirkung |
|---|---|
| `/hh` | Menü öffnen/schließen |
| `/hh test` | Testmodus an/aus |
| `/hh test 10` / `25` / `40` | Fake-Schlachtzug anzeigen, um die Gruppen zu platzieren |
| `/hh sperren` / `/hh entsperren` | Fenster festmachen / verschiebbar machen (`lock` / `unlock`) |
| `/hh groesse 1.2` | Größe ändern (0.5 bis 2) (`scale`) |
| `/hh heilung an` / `aus` | Eingehende Heilung ein-/ausschalten – die Zahl mit `/hh heilung zahl an` / `aus` |
| `/hh check` | Zeigt, ob das Spiel dem Addon die Lebenspunkte der Gruppe verrät |
| `/hh debuffs` | Zeigt, welche Debuffs auf dir erkannt werden |
| `/hh liste add Name` | Eigenen Bewegungs-Debuff hinzufügen (`list add`) |
| `/hh reset` | Fensterpositionen zurücksetzen |
| `/hh discord` | Link zu unserem Discord-Server |
| `/hh hilfe` | Alle Befehle im Chat (`help`) |

## Häufige Fragen

**Warum wird immer der höchste Rang gezaubert?**
Das Spiel erlaubt nicht, Klick-Zauber im Kampf zu ändern. Deshalb wird immer der höchste gelernte Rang gewirkt.

**Brauche ich zusätzlich Paladin Debuffer (Läutern-Helfer)?**
Nein – Paladin Healer enthält das Läutern-Modul bereits. Laufen beide gleichzeitig, können Warnungen doppelt erscheinen.

**Warum werden leere Symbole im Kampf nur abgedunkelt?**
Das Spiel verbietet im Kampf, klickbare Knöpfe ein- oder auszublenden. Sie werden deshalb abgedunkelt oder unsichtbar gemacht.

**Warum stehen Tanks doppelt da?**
Tanks erscheinen in der Tank-Gruppe und zusätzlich in ihrer normalen Gruppe, weil das Spiel nur nach Gruppe oder Rolle filtern kann.

**Ich habe einen Fehler gefunden.**
Bitte im Forum **#bug-reports** auf unserem [Discord](https://discord.gg/uEaAeNwx8R) melden – mit der Fehlermeldung (rot unter der Anzeige) und der Ausgabe von `/hh check` und `/hh debuffs`.

---

## English

Party and raid heal frames for Paladins in WoW: Forever: health and mana bars, incoming heals, click-to-heal with custom mouse bindings, low health warning, aggro and range display, raid frames for 10/25/40 with movable groups and a tank group – plus built-in Purify/Cleanse and Blessing of Freedom icons. Type `/hh` in game. Copy the **`HeilHelfer`** folder into `Interface\AddOns`. Help, bugs & ideas: **[Discord](https://discord.gg/uEaAeNwx8R)** (`/hh discord`).

## Projekt

| Datei | Inhalt |
|---|---|
| `HeilHelfer/HeilHelfer.toc` | Addon-Beschreibung für WoW |
| `HeilHelfer/HeilHelfer.lua` | Gruppenanzeige, Klick-Heilung, Warnungen, Menü, Befehle |
| `HeilHelfer/Raid.lua` | Schlachtzugs-Modul (8 Gruppen + Tank-Gruppe) |
| `HeilHelfer/Laeutern.lua` | Läutern-Modul (Gift, Krankheit, Magie, Bewegungseinschränkungen) |
| `CHANGELOG.md` | Änderungen je Version |

Autor: Goromier · Lizenz: MIT (siehe `LICENSE`)

Weitere Addons von uns: [Paladin Tank](https://github.com/Goromier/PaladinTank) (Schutz-Helfer) · [Paladin Tank Guide](https://github.com/Goromier/PaladinTankGuide) · [Paladin Seals](https://github.com/Goromier/PaladinSeals) (Siegel-Helfer) · [Paladin Debuffer](https://github.com/Goromier/PaladinDebuffer) · [BeuteBuch](https://github.com/Goromier/BeuteBuch)
