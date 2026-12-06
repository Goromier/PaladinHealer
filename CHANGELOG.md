# Paladin Healer (Heil-Helfer) – Changelog

## 1.4.5
- **Neu: Fenster „Was ist neu“.** Erscheint nach einem Update beim Einloggen und zeigt die Neuerungen. „Schließen“ blendet es bis zum nächsten Login aus, „Nicht mehr anzeigen“ bis zum nächsten Update. Jederzeit wieder öffnen mit `/hh neu` (englisch `/hh new`).

## 1.4.4
- **Neu: Mehr Zauber für die Maus-Belegung:** Erlösung, alle Segen (Macht, Weisheit, Könige, Rettung, Licht, Refugium) und ihre großen Segen, dazu „Assistieren“ und „Spieler-Menü öffnen“. Mit dem Mausrad blättert man schneller durch die Liste.
- **Neu: Klick auf Tote wirkt Erlösung.** Ist ein Spieler tot, belebt derselbe Klick ihn wieder, ohne ihn vorher anzuwählen (auch in den Raid-Kacheln). Abschaltbar im Menü unter „Wiederbeleben“.
- **Neu: Sprache wählbar** (Automatisch / Deutsch / English) im Menü oder mit `/hh lang en`. Damit lässt sich das Addon auch im deutschen Client komplett auf Englisch nutzen.
- Englischer Name im Addon jetzt einheitlich „Paladin Healer“.
- **Behoben:** Nach einem Raid-Test aus dem Menü kam man nicht zur normalen Gruppenanzeige zurück. Der Knopf „Testmodus aus“ beendet jetzt auch den Raid-Test.
- **Neu: Knopf „Nächsten Toten wiederbeleben“.** Erscheint außerhalb des Kampfes, sobald jemand aus Gruppe oder Schlachtzug tot ist, und zielt automatisch auf den nächsten Toten in Reichweite. Verschiebbar, eigene Taste unter Tastaturbelegung → Heil-Helfer.

## 1.4.3
- **Behoben:** Gift, Krankheit und Magie wurden nicht erkannt, wenn WoW Forever die Debuff-Art auf Deutsch meldet (z. B. *Giftspucke*). Die Art wird jetzt auf Deutsch und Englisch erkannt.
- **Behoben:** Die Ersatz-Abfrage „Was kann ich bannen?“ übersieht deutsche Debuff-Arten nicht mehr.

## 1.4.2
- **Neu: Discord-Server.** `/hh discord` zeigt den Link zu unserem Discord (Hilfe, Bugs & Ideen) zum Kopieren an – funktioniert auch auf anderen Klassen.
- Discord-Knopf im Menü (`/hh`) und auf der Seite unter Esc → Optionen → AddOns.
- Nach einem Update erscheint einmalig ein kurzer Hinweis auf den Discord im Chat.

## 1.4.1
- Läutern-Modul: Debuffs, deren Art beim ersten Lesen noch nicht erkannt wurde, werden nach 2 Sekunden erneut geprüft (vorher blieben sie bis zum Neuladen unerkannt).
- Läutern-Modul: bannbare Debuffs werden zusätzlich über den Filter des Spiels gesucht, wenn die normale Liste nichts liefert.
- Schlachtzug: Debuff-Änderungen an dir selbst werden auch in der Raid-Ansicht sofort erkannt.

## 1.4
- Raid-Frames für 10/25/40 Spieler (automatisch oder feste Ansicht).
- Raid-Gruppen einzeln verschiebbar, eigene Tank-Gruppe.
- Fake-Schlachtzug zum Testen (`/hh test 10/25/40`).

## 1.3
- Erste Veröffentlichung auf CurseForge: Heilanzeige, Heilen per Mausklick, Warnung bei wenig Leben, Aggro- und Reichweitenanzeige, eingebautes Läutern-Modul, modernes Design.
