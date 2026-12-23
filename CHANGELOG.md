# Paladin Healer (Heil-Helfer) – Changelog

## 1.4.15
- **Neu: Lautstärke-Regler für den Warnton** (Wunsch von Michael). Im Menü (`/hh`) unter „Warnton“ von 10 bis 100 % in 10er-Schritten. Beim Loslassen hörst du den Ton zur Probe. Der Regler gilt für alle Warntöne des Addons.
- Bei 100 % bleibt alles wie bisher. Darunter kommt beim Läutern ein eigener Ton: Das Spiel spielt diesen Ton im Kampf selbst ab und kann den Originalton dabei nicht leiser machen. Die anderen Warntöne behalten ihren Klang und werden nur leiser.
- Änderst du den Regler im Kampf, gilt der neue Wert für das Läutern erst nach dem Kampf.

## 1.4.14
- **Behoben: Kein Warnton beim Läutern im Kampf** (gemeldet von Michael). Die Warnzeile war da, der Ton blieb stumm. Ursache: Der Ton hing an einem Skript auf der Anzeige des Spiels, und solche Skripte lehnt WoW Forever ab. Jetzt nutzt das Addon den Weg, den das Spiel dafür vorsieht: Es meldet schon vor dem Kampf an, bei welchen Debuffs der Ton kommen soll, und das Spiel spielt ihn dann selbst, höchstens alle 3 Sekunden je Debuff und Person.
- Angemeldet werden die Gifte, Krankheiten und Magie-Debuffs aus den Spieldaten und alle, die das Addon selbst schon gesehen hat. Fehlt einer in den Spieldaten, erscheint nur die Warnzeile ohne Ton.
- Der Ton gilt für dich und deine Gruppe, im Schlachtzug für deine eigene Gruppe. Kommt jemand erst mitten im Kampf dazu, gibt es für diese Person bis zum Kampfende keinen Ton.
- **Behoben: Alle Segen-Symbole leuchteten mitten im Kampf auf, obwohl die Segen aktiv waren** (gemeldet von Michael). Das Addon hielt „keine Buffs lesbar“ für „kein Segen da“, wenn das Spiel die Buffs schon kurz vor dem Kampf verschwieg oder jemand zu weit weg war. Jetzt zählt „fehlt“ nur, wenn die Buffs gerade wirklich lesbar sind. Sonst bleibt der letzte sichere Stand stehen.
- Erneuerst du einen Segen im Kampf, merkt sich das Addon das und meldet ihn nicht mehr als abgelaufen.
- `/hh container` zeigt jetzt, wie viele Töne angemeldet sind.

## 1.4.13
- **Behoben: Keine Warnung „LÄUTERN: Name“ im Kampf** (gemeldet von Michael, mit Video). Außerhalb des Kampfes kam die Warnung bei Gift, im Kampf nicht – obwohl das Läutern-Symbol das Gift zeigte. Ursache: WoW Forever verschweigt dem Addon im Kampf fast alle Debuffs. Auch die Abfrage nach dem Namen (seit 1.4.11) liefert nur Debuffs, die das Spiel nie geheim hält; das Gift der Giftigen Seuchenfledermaus gehört nicht dazu.
- Jetzt zeigt das Spiel die Warnzeile selbst: Für dich und party1–4 (im Schlachtzug deine eigene Gruppe) liegt an der Warnung ein Aura-Container. Text und Debuff-Symbol (Rahmen in der Farbe der Art) erscheinen nur, wenn das Spiel einen bannbaren Debuff meldet. Kennt das Addon den Debuff selbst, bleibt die normale Warnzeile – nichts doppelt.
- Warnton auch für diese Zeilen (höchstens alle 3 Sekunden, kein Doppel-Ton).
- Es gelten die Schalter für Warnung, Warnton, Gift/Krankheit/Magie sowie „Mich selbst anzeigen“ und „Gruppenmitglieder anzeigen“.
- `/hh container` zeigt zusätzlich die Kampf-Warnzeilen und wie oft das Spiel eine gezeigt hat.
- Grenze: Zusätze wie „(zu weit weg)“ oder „(Abklingzeit)“ und rote Boss-Debuffs gibt es bei diesen Zeilen nicht, weil das Addon den Debuff dabei nicht kennt.

## 1.4.12
- **Neu: Tooltip zeigt, was gebannt wird** (Vorschlag von Michael). Fährt man mit der Maus über das Läutern-Symbol (Läutern bzw. Reinigung des Glaubens), steht im Tooltip jetzt:
  - der Zauber, der gewirkt wird,
  - „Zu bannen:“ mit der Art in Farbe – Gift (grün), Krankheit (braun) oder Magie (blau),
  - der Name des Debuffs,
  - das Ziel (in Klassenfarbe),
  - „+1 weiterer bannbarer Debuff“, wenn mehr als einer drauf ist.
- Im Kampf, wenn WoW Forever dem Addon den Debuff verschweigt und nur der Aura-Container ihn zeigt, fragt der Tooltip das Spiel direkt nach dem ersten bannbaren Debuff und zeigt dessen Spiel-Tooltip (Name, Beschreibung, Art oben rechts).
- Ein offener Tooltip aktualisiert sich, wenn sich der Debuff ändert.
- Gilt für Gruppenanzeige und Raid-Kacheln. Der Tooltip lässt sich wie bisher im Menü unter „Tooltip beim Drüberfahren“ abschalten.

## 1.4.11
- **Behoben: Bannbare Debuffs im Kampf.** WoW Forever lässt Addons im Kampf keine Debuffs mehr lesen („Auras cannot be accessed when secret“), auch nicht über die Kennnummern. Der Fix aus 1.4.9 konnte darum im Kampf nicht greifen. Jetzt zeigt das Spiel die bannbaren Debuffs selbst an: Auf jedem Läutern-Symbol (Gruppe und Raid) liegt ein Aura-Container des Spiels mit Debuff-Symbol, Restzeit und farbigem Rahmen je Art (Gift grün, Krankheit braun, Magie blau). Ein Klick bannt wie gewohnt. Die Schalter für Gift, Krankheit und Magie im Menü gelten auch hier.
- Zusätzlich merkt sich das Addon jeden bannbaren Debuff, den es außerhalb des Kampfes gesehen hat, und fragt im Kampf gezielt nach seinem Namen. Bei diesen Debuffs kommen auch Warnung und Warnton im Kampf. `/hh debuffs` zeigt die gemerkten Debuffs.
- Bewegungs-Debuffs (Segen der Freiheit): Die Abfrage nach Namen läuft jetzt auch im Kampf.
- Neu: `/hh container` zeigt, ob die Aura-Container bereit sind.

## 1.4.10
- **Behoben: Eigene Gifte, Krankheiten und Magie aus der Liste wurden nicht als bannbar erkannt.** `/hh liste add` war bisher nur für Bewegungs-Debuffs (Segen der Freiheit) gedacht. Ein Gift wie Giftstachel landete dort und wurde nie als Gift angezeigt. Jetzt kann man den Typ dazuschreiben: `/hh liste add Giftstachel gift` (auch `krankheit` oder `magie`, Name oder Zauber-ID). Ohne Typ bleibt es wie bisher ein Bewegungs-Eintrag. Die Liste zeigt typisierte Einträge als „Name [Gift]“.
- Hinweis: Im Kampf hält WoW Forever Namen geheim. Ein Eintrag über den Namen greift sicher, wenn das Addon den Debuff einmal lesbar gesehen hat (z. B. außerhalb des Kampfes); mit der Zauber-ID greift er immer, sobald die ID lesbar ist.

## 1.4.9
- **Behoben: Krankheiten (und andere bannbare Debuffs) bei Gruppenmitgliedern im Kampf wurden nicht angezeigt.** Liefert das Spiel im Kampf über die normale Abfrage nichts, fragt das Addon jetzt zusätzlich die Liste der bannbaren Debuffs über ihre Kennnummern ab. Diese Liste hält WoW Forever nicht geheim. Neu: `/hh debuffs party1` (bis `party4`) prüft ein Gruppenmitglied.
- **Neu fest eingebaut** (gemeldet von Spielern): Blutblütengift (Zauber-ID 14110, Gift) und Wucherwurzeln der Blutblütenfalle (Zauber-ID 11922, Magie, bewegungsunfähig) aus Un'Goro.

## 1.4.8
- **Neu: Eingehende Heilung** (Vorschlag aus den CurseForge-Kommentaren). Wie bei den Blizzard-Raidframes zeigt der Lebensbalken, wie viel Heilung unterwegs ist: hellgrün deine eigene, dunkler die der anderen Heiler. In der Gruppenanzeige und in den Raid-Kacheln, auch wenn das Spiel die Werte im Kampf geheim hält. Zusätzlich steht die Heilung als grüne Zahl (z. B. +1250) hervorgehoben über dem Namen, in Gruppe und Raid-Kacheln, bei jeder Größe und Breite. Abschaltbar im Menü unter „Anzeige“ oder mit `/hh heilung an|aus` bzw. `/hh heilung zahl an|aus`; Diagnose mit `/hh heilung test`. Nach dem Wirken steht 1 Sekunde lang die tatsächlich geheilte Menge in Grün auf dem Rahmen (kritisch mit „!“). Eine Schätzung als Zahl gibt es bewusst nicht.
- **Behoben: Warnungen fehlten manchmal.** Im Schlachtzug wurden Warnungen für die eigene Gruppe doppelt erzeugt (Gruppenzeile und Raid-Kachel) und haben so andere Spieler aus der Warnung (max. 3 Zeilen) verdrängt.
- **Behoben: Keine Warnung bei wenig Leben, wenn das Spiel die Lebenspunkte geheim hält** (WoW Forever im Kampf). Der gelbe Streifen blinkt jetzt trotzdem, und die Warnung erscheint (in der Gruppe für alle, im Schlachtzug für Tanks und dich). Ohne Warnton, weil das Addon den Wert dann nicht kennt.
- **Behoben: Debuff-Anzeige im Schlachtzug fror manchmal ein.** Ein Fehler in einer einzigen Kachel hat alle Kacheln danach angehalten.
- **Behoben:** Nach Gruppenwechseln stand bis zu 1 Sekunde der Debuff der vorigen Person auf einer Raid-Kachel.
- **Behoben:** Neue Debuffs werden schon beim Auftauchen über ihre Aura-Kennnummer eingeordnet (vorher wurde dabei nie etwas gefunden). So bleiben sie erkannt, wenn das Spiel sie danach im Kampf geheim hält.
- **Behoben:** Ein Lesefehler ließ den alten Debuff-Stand stehen. Jetzt wird neu gelesen; `/hh debuffs` zeigt den letzten Fehler.

## 1.4.7
- **Neu: Lebensanzeige in Zahlen.** Wählbar im Menü unter „Lebensanzeige“ oder mit `/hh leben prozent|zahlen|beides`: Prozent (72%), Zahlen (3245 / 4512) oder beides. Der Name hat Vorrang; passt der Text nicht, wird automatisch eine kürzere Form gezeigt.
- **Neu: Ressourcenbalken für alle Klassen.** Dicker (9 px) und in passender Farbe: Mana (blau), Wut (rot), Energie (gelb), Fokus (orange). Mana steht in Prozent im Balken, Wut/Energie als Wert. Auch die Raid-Kacheln zeigen die passende Ressource.
- **Behoben: Segen und Aura im Kampf.** WoW Forever liefert Buffs im (Boss-)Kampf oft nicht oder nur teilweise. Statt „fehlt“ bleibt jetzt der letzte bekannte Stand stehen (Segen bis zur gemerkten Restzeit), nach dem Kampf wird neu gelesen.
- **Behoben: Prozentanzeige**, wenn das Spiel den Wert geheim hält (Gruppe und Raid).
- **Symbol-Gedächtnis:** Einmal erkannte Debuffs werden zusätzlich an ihrem Symbol wiedererkannt, wenn das Spiel im Kampf Name und ID geheim hält.
- Diagnose: `/hh leben test`; `/hh debuffs` zeigt jetzt auch Symbol und Kampfstatus.

## 1.4.6
- **Neu: Aura-Anzeige neben deinem Namen** (links im eigenen Lebensbalken). Zeigt deine aktive Paladin-Aura und leuchtet, wenn keine aktiv ist (z. B. nach dem Wiederbeleben). Linksklick wirkt die gewählte Aura, Rechtsklick wählt eine andere; gemerkt wird die zuletzt gewirkte. Ist die Aura schon an, passiert beim Klick nichts. Abschaltbar unter „Segen & Aura“.
- **Neu: Segen-Anzeige** (Vorschlag aus den CurseForge-Kommentaren). Pro Person ein Symbol rechts neben Läutern/Freiheit, das leuchtet, wenn der passende Segen fehlt oder in unter einer Minute ausläuft. Linksklick wirkt den Segen, Umschalt+Linksklick den großen Segen, Rechtsklick wählt einen anderen. Gemerkt wird pro Spieler der zuletzt von dir gewirkte Segen, sonst ein passender nach Klasse. Abschaltbar im Menü unter „Segen“. Im Kampf, wenn WoW Forever die Buffs geheim hält, bleibt das Symbol neutral.
- **Bessere Erkennung von Fesseln und Verlangsamungen:** neue Erkennungswörter auf Deutsch und Englisch (z. B. „eingefroren“, „festgehalten“, „frozen in place“, „ensnared“). „Verlangsamt“/„slowed“ zählt nur, wenn es nicht um Angriffs- oder Zaubertempo geht – Donnerknall & Co. bekommen kein Freiheit-Symbol mehr.
- **Erkannte Debuffs bleiben erkannt:** Das Addon merkt sich jeden Debuff über seine Kennnummer. Hält WoW Forever Name oder Art danach geheim (z. B. im Kampf), bleibt die Anzeige trotzdem bestehen.
- **Eigene Liste mit Zauber-IDs:** `/hh liste add 12345` funktioniert jetzt auch mit IDs – unabhängig von der Spielsprache. Die Liste zeigt den Namen aus dem Spiel dazu.
- **Boss-Debuffs zuerst:** In der großen Warnung stehen Debuffs von Bossen ganz oben und in Rot.
- **Proc-Leuchtrahmen:** Symbole, die du jetzt bannen kannst, leuchten wie Zauber-Procs auf der Aktionsleiste (abschaltbar).
- **Warnton je Art:** eigener Ton für Bannen, Freiheit und Heilen (abschaltbar).
- **Zuverlässigere Reichweite:** Verrät das Spiel die Zauber-Reichweite nicht, wird die Gruppen-Reichweite gefragt.
- **Liste teilen:** `/hh liste export` zeigt die eigene Liste als eine Zeile zum Kopieren, `/hh liste import` fügt so eine Zeile ein – auch als Knöpfe im Menü.
- **Debuff-Änderungen direkt auswerten:** Neue Debuffs werden schon beim Auftauchen eingeordnet und gemerkt (Idee aus WeakAuras).
- **Neu fest eingebaut:** „Fest Frieren“ (gemeldet im Discord-Kanal #debuff-liste).
- Fenster „Was ist neu“ mit Hinweis auf geheime Debuff-Werte, `/hh liste add Name` und den Discord-Kanal #debuff-liste.
- Hilfe (`/hh hilfe`) nennt jetzt auch `/hh lang`.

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
