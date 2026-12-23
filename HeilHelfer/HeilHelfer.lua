-- Heil-Helfer fuer WoW Forever – von Goromier
-- Gruppen-Heilanzeige fuer Paladine: Lebens- und Manabalken fuer dich und
-- deine Gruppe, Heilen per Mausklick (frei belegbar), Warnung bei wenig Leben,
-- Aggro- und Reichweiten-Anzeige. Dazu das Läutern-Modul (aus dem Läutern-Helfer):
-- Gift, Krankheit, Magie und Bewegungseinschränkungen per Klick entfernen.
-- Befehl im Spiel: /hh

local ADDON, ns = ...
local HH = CreateFrame("Frame", "HeilHelferCore")

local VERSION = "1.4.15"
ns.TonPfad = "Interface\\AddOns\\HeilHelfer\\Sounds\\"  -- fuer Bannton.lua
local DISCORD = "https://discord.gg/uEaAeNwx8R"

-- Tastaturbelegung (Bindings.xml): naechsten Toten wiederbeleben
BINDING_HEADER_HEILHELFER = "Heil-Helfer"
_G["BINDING_NAME_CLICK HeilHelferResButton:LeftButton"] =
  (GetLocale and GetLocale() == "deDE") and "Nächsten Toten wiederbeleben" or "Resurrect next dead player"

------------------------------------------------------------
-- Sprache
------------------------------------------------------------
local IS_DE = (GetLocale and GetLocale() == "deDE")

local T_DE = {
  DRAG = "Heil-Helfer – hier ziehen  (/hh)", DRAGWARN = "Heil-Warnung – hier ziehen",
  ME = "Ich", PARTY = "Gruppe %d", DEAD = "TOT", OFFLINE = "OFFLINE", GHOST = "GEIST",
  W_HEAL = "HEILEN: %s  %d%%", FAR = "  (zu weit)",
  NOT_LEARNED = "nicht gelernt",
  AFTERCOMBAT = "Wird nach dem Kampf übernommen.",
  LOADED = "geladen. Tippe /hh für das Menü.",
  OPT_TITLE = "Heil-Helfer – Einstellungen",
  SEC_SHOW = "Anzeige", SEC_ALERT = "Warnung", SEC_BIND = "Maus-Belegung (Klick = nächster, Rechtsklick = vorheriger)",
  O_locked = "Fenster sperren",
  O_showSelf = "Mich selbst anzeigen",
  O_showParty = "Gruppenmitglieder anzeigen",
  O_classColor = "Balken in Klassenfarbe (sonst grün bis rot nach Leben)",
  O_showMana = "Ressourcenbalken anzeigen (Mana, Wut, Energie)",
  O_incHeals = "Eingehende Heilung anzeigen (hell: deine, dunkler: andere Heiler)",
  O_incText = "Eingehende Heilung zusätzlich als Zahl (+1250)",
  INC_ON = "Eingehende Heilung: an.", INC_OFF = "Eingehende Heilung: aus.",
  O_manaPct = "Mana in Prozent, Wut/Energie als Wert anzeigen",
  O_showFrame = "Rahmen um die Anzeige",
  O_showTitle = "Titelleiste anzeigen (beim Entsperren immer sichtbar)",
  O_showAggro = "Aggro anzeigen (roter Rahmen)",
  O_rangeFade = "Zu weit Entfernte blass anzeigen",
  O_tooltip = "Tooltip beim Drüberfahren",
  O_warn = "Große Warnung bei wenig Leben",
  O_sound = "Warnton bei neuer Warnung",
  O_procGlow = "Leuchtrahmen wie bei Zauber-Procs, wenn du jetzt bannen kannst",
  O_soundByType = "Eigener Warnton je Art (Bannen, Freiheit, Heilen)",
  EXPORT_POPUP = "Deine Liste zum Kopieren (Strg+C), z. B. für Discord #debuff-liste:",
  IMPORT_POPUP = "Liste einfügen (Strg+V) und Enter drücken:",
  IMPORTED = "%d Einträge übernommen.", BTN_EXPORT = "Exportieren", BTN_IMPORT = "Importieren",
  SCALE = "Größe:", WIDTH = "Breite:", THRESH = "Warnen unter:",
  TEST_ON = "Testmodus an", TEST_OFF = "Testmodus aus", RESET = "Positionen zurücksetzen",
  OPENMENU = "Heil-Helfer-Menü öffnen",
  TEST_MSG_ON = "Testmodus an – Beispielwerte werden angezeigt. Endet automatisch im Kampf.",
  TEST_MSG_OFF = "Testmodus aus.",
  ONLY_PALADIN = "Nur für Paladine aktiv.",
  W_DISP = "LÄUTERN: %s", W_MOVE = "FREIHEIT: %s", CD = "  (Abklingzeit)",
  SEC_RAID = "Schlachtzug", RAIDMODE = "Anzeige-Modus:", O_raidTanks = "Eigene Tank-Gruppe (Haupttanks und Tank-Rolle)",
  RM_auto = "Automatisch", RM_party = "Nur Gruppe (5)", RM_10 = "Raid 10", RM_25 = "Raid 25", RM_40 = "Raid 40",
  RAIDTEST = "Raid-Test", RAIDTEST_ON = "Fake-Schlachtzug mit %d Spielern – Gruppen am Griff einzeln verschieben. Endet automatisch im Kampf.",
  SEC_LH = "Läutern-Modul",
  O_lhEnabled = "Läutern-Modul aktiv (Symbole neben den Balken)",
  O_poison = "Gift (Läutern)", O_disease = "Krankheit (Läutern)",
  O_magic = "Magie (nur mit Reinigung des Glaubens)",
  O_useCleanse = "Reinigung des Glaubens benutzen, sobald gelernt",
  O_move = "Bewegungseinschränkungen (Segen der Freiheit)",
  O_hideEmpty = "Leere Symbole ganz ausblenden",
  SEC_LIST = "Eigene Debuffs (Name genau wie im Spiel oder Zauber-ID; bannbare mit Art: Name gift/krankheit/magie)", ADD = "Hinzufügen", CLEAR = "Liste leeren", EMPTYLIST = "(keine eigenen Einträge)",
  LH_BOTH = "Der Läutern-Helfer ist zusätzlich aktiv – Warnungen können doppelt erscheinen. Du kannst das Läutern-Modul im Menü abschalten oder den Läutern-Helfer deaktivieren.",
  LANG = "Sprache:", LANG_auto = "Automatisch (wie das Spiel)", LANG_de = "Deutsch", LANG_en = "English",
  HPTEXT = "Lebensanzeige:", HPTEXT_pct = "Prozent (72%)", HPTEXT_num = "Zahlen (3245 / 4512)", HPTEXT_both = "Zahlen und Prozent",
  HPTEXT_SET = "Lebensanzeige: %s",
  LANG_RELOAD = "Sprache wird nach /reload übernommen.",
  SEC_RES = "Wiederbeleben",
  O_autoRes = "Klick auf Tote wirkt Erlösung (ohne Ziel wählen)",
  O_resButton = "Knopf „Nächsten Toten wiederbeleben“ (außerhalb des Kampfes)",
  RES_BTN = "Wiederbeleben: %s", RES_DRAG = "Wiederbeleben – hier ziehen", RES_NONE = "Keiner tot",
  RES_TIP = "Klick wirkt Erlösung auf den nächsten toten Mitspieler.\nTaste dafür: Esc > Optionen > Tastaturbelegung > Heil-Helfer.",
  O_auraEnabled = "Aura-Anzeige neben deinem Namen (leuchtet, wenn keine Aura aktiv ist)",
  AURA_TITLE = "Aura", AURA_NONE = "Keine Aura aktiv", AURA_ACTIVE = "Aktiv: %s", AURA_CHOICE = "Gewählt: %s",
  AURA_L = "Linksklick: %s wirken", AURA_R = "Rechtsklick: andere Aura wählen", AURA_SET = "Aura: %s",
  SEC_BLESS = "Segen & Aura", O_blessEnabled = "Segen-Anzeige (leuchtet bei fehlendem oder auslaufendem Segen)",
  BLESS_MISSING = "Fehlt", BLESS_LEFT = "Noch %s", BLESS_OTHER = "  (von einem anderen Paladin)", BLESS_UNKNOWN = "Im Kampf nicht lesbar",
  BLESS_L = "Linksklick: %s", BLESS_SL = "Umschalt + Linksklick: %s", BLESS_R = "Rechtsklick: anderen Segen wählen",
  BLESS_SET = "Segen für %s: %s", BLESS_AUTO = "Gemerkt wird der Segen, den du zuletzt auf diese Person gewirkt hast.",
  DISCORD_BTN = "Discord: Hilfe, Bugs & Ideen",
  DISCORD_MSG = "Hilfe, Bugs & Ideen auf Discord: ",
  DISCORD_NOTICE = "Hilfe, Bugs & Ideen auf unserem Discord: %s  (/hh discord)",
  DISCORD_POPUP = "Discord-Server |cff4fb3ffForever-Addons|r\nHilfe, Bugs & Ideen\n\nLink mit Strg+C kopieren und im Browser öffnen:",
  WN_TITLE = "Was ist neu im Heil-Helfer?", WN_CLOSE = "Schließen", WN_NEVER = "Nicht mehr anzeigen",
  WN_HINT = "Jederzeit wieder öffnen mit /hh neu",
  VOLUME = "Lautstärke Warnton:",
  VOLUME_TIP = "Loslassen spielt den Ton zur Probe. Bei 100 % kommt der Originalton des Spiels. Darunter bekommt das Läutern einen eigenen Ton, weil das Spiel den Originalton dort nicht leiser abspielen kann. Im Kampf geändert, gilt der neue Wert für das Läutern erst nach dem Kampf.",
  WN_TEXT = "|cffffd100Neu in 1.4.15: Lautstärke-Regler für den Warnton|r\n"
    .. "Im Menü (/hh) unter „Warnton“ stellst du die Lautstärke von 10 bis 100 % ein. Unter 100 % kommt beim Läutern ein eigener Ton, weil das Spiel den Originalton dort nicht leiser abspielen kann.\n\n"
    .. "|cffffd100Behoben in 1.4.14: Warnton und Segen-Anzeige im Kampf|r\n"
    .. "Der Warnton beim Läutern blieb im Kampf stumm. Jetzt spielt das Spiel den Ton selbst: Das Addon meldet dafür schon vor dem Kampf alle bekannten Gifte, Krankheiten und Magie-Debuffs an.\n"
    .. "Die Segen-Symbole leuchten nicht mehr alle auf, wenn das Spiel dem Addon die Buffs gerade verschweigt. Dann bleibt der letzte sichere Stand stehen.\n\n"
    .. "|cffffd100Behoben in 1.4.13: Bann-Warnung im Kampf|r\n"
    .. "Im Kampf kam bei Gift, Krankheit oder Magie oft keine Warnung „LÄUTERN: Name“, obwohl das Läutern-Symbol den Debuff zeigte. WoW Forever verschweigt dem Addon im Kampf fast alle Debuffs. Jetzt blendet das Spiel die Warnzeile selbst ein (mit Debuff-Symbol), für dich und deine Gruppe – auch im Schlachtzug für deine eigene Gruppe. Warnton inklusive.\n\n"
    .. "|cffffd100Neu in 1.4.12: Tooltip zeigt, was gebannt wird|r\n"
    .. "Fährst du mit der Maus über das Läutern-Symbol, steht im Tooltip jetzt der Name des Debuffs, seine Art in Farbe (Gift grün, Krankheit braun, Magie blau), das Ziel und ob es noch mehr zu bannen gibt.\n\n"
    .. "|cffffd100Neu in 1.4.11: Bannbare Debuffs im Kampf|r\n"
    .. "WoW Forever lässt Addons im Kampf keine Debuffs mehr lesen. Jetzt zeigt das Spiel sie selbst auf dem Läutern-Symbol an: Debuff-Symbol mit Restzeit und farbigem Rahmen (Gift grün, Krankheit braun, Magie blau). Ein Klick bannt wie gewohnt. Debuffs, die das Addon außerhalb des Kampfes gesehen hat, erkennt es im Kampf zusätzlich am Namen – dann kommen auch Warnung und Warnton.\n\n"
    .. "|cffffd100Neu in 1.4.10: Eigene Gifte, Krankheiten und Magie|r\n"
    .. "Die eigene Liste kannte bisher nur Bewegungs-Debuffs. Jetzt kannst du auch die Art angeben: /hh liste add Giftstachel gift (oder krankheit, magie, auch mit Zauber-ID). Der Debuff bekommt dann das Läutern-Symbol. Tipp: einmal außerhalb des Kampfes sehen lassen, dann erkennt das Addon ihn im Kampf auch an seinem Symbol.\n\n"
    .. "|cffffd100Neu in 1.4.9: Krankheiten im Kampf|r\n"
    .. "Krankheiten und andere bannbare Debuffs bei Gruppenmitgliedern werden jetzt auch im Kampf angezeigt. Fehlt trotzdem etwas, zeigt /hh debuffs party1 (bis party4), was das Spiel meldet.\n\n"
    .. "|cffffd100Neu in 1.4.8: Eingehende Heilung|r\n"
    .. "Wie bei den Blizzard-Raidframes siehst du jetzt im Lebensbalken, wie viel Heilung unterwegs ist: hellgrün deine eigene, dunkler die der anderen Heiler. In der Gruppe und in den Raid-Kacheln. Zusätzlich steht die Heilung als grüne Zahl (+1250) gut sichtbar über dem Namen, bei jeder Größe und Breite. Beides abschaltbar im Menü unter „Anzeige“.\n\n"
    .. "|cffffd100Behoben: Warnungen fehlten manchmal|r\n"
    .. "Im Schlachtzug kamen Warnungen für deine eigene Gruppe doppelt und haben dadurch andere Spieler aus der Liste (max. 3) verdrängt. Hält das Spiel im Kampf die Lebenspunkte geheim, blinkt der Rahmen jetzt trotzdem und die Warnung erscheint (ohne Warnton, den kann das Spiel dann nicht auslösen).\n\n"
    .. "|cffffd100Behoben: Debuffs fehlten manchmal|r\n"
    .. "Ein Fehler in einer einzigen Raid-Kachel hat alle Kacheln danach eingefroren. Nach Gruppenwechseln wurden Debuffs bis zu 1 Sekunde bei der falschen Person gezeigt. Neue Debuffs werden jetzt schon beim Auftauchen sicher eingeordnet, bevor das Spiel sie im Kampf geheim hält.\n\n"
    .. "|cffffd100Neue Debuffs|r\n"
    .. "Fest eingebaut: Blutblütengift (Gift) und Wucherwurzeln der Blutblütenfalle (Magie, bewegungsunfähig) aus Un'Goro.\n\n"
    .. "|cffffd100Fehler gefunden?|r\n"
    .. "Melde ihn auf unserem Discord (/hh discord) oder auf CurseForge in den Kommentaren. Am besten mit der Ausgabe von /hh debuffs.",
}
local T_EN = {
  DRAG = "Paladin Healer – drag here  (/hh)", DRAGWARN = "Heal warning – drag here",
  ME = "Me", PARTY = "Party %d", DEAD = "DEAD", OFFLINE = "OFFLINE", GHOST = "GHOST",
  W_HEAL = "HEAL: %s  %d%%", FAR = "  (out of range)",
  NOT_LEARNED = "not learned",
  AFTERCOMBAT = "Will be applied after combat.",
  LOADED = "loaded. Type /hh for the menu.",
  OPT_TITLE = "Paladin Healer – Settings",
  SEC_SHOW = "Display", SEC_ALERT = "Warning", SEC_BIND = "Mouse bindings (click = next, right-click = previous)",
  O_locked = "Lock frames",
  O_showSelf = "Show myself",
  O_showParty = "Show party members",
  O_classColor = "Bars in class color (otherwise green to red by health)",
  O_showMana = "Show power bars (mana, rage, energy)",
  O_incHeals = "Show incoming heals (light: yours, darker: other healers)",
  O_incText = "Also show incoming heals as a number (+1250)",
  INC_ON = "Incoming heals: on.", INC_OFF = "Incoming heals: off.",
  O_manaPct = "Show mana percent and rage/energy value",
  O_showFrame = "Frame around the display",
  O_showTitle = "Show title bar (always visible while unlocked)",
  O_showAggro = "Show aggro (red border)",
  O_rangeFade = "Fade players out of range",
  O_tooltip = "Tooltip on mouseover",
  O_warn = "Big warning on low health",
  O_sound = "Sound on new warning",
  O_procGlow = "Proc-style glow when you can dispel right now",
  O_soundByType = "Different warning sound per type (dispel, Freedom, healing)",
  EXPORT_POPUP = "Your list to copy (Ctrl+C), e.g. for Discord #debuff-liste:",
  IMPORT_POPUP = "Paste a list (Ctrl+V) and press Enter:",
  IMPORTED = "%d entries imported.", BTN_EXPORT = "Export", BTN_IMPORT = "Import",
  SCALE = "Size:", WIDTH = "Width:", THRESH = "Warn below:",
  TEST_ON = "Test mode on", TEST_OFF = "Test mode off", RESET = "Reset positions",
  OPENMENU = "Open Paladin Healer menu",
  TEST_MSG_ON = "Test mode on – sample values are shown. Ends automatically in combat.",
  TEST_MSG_OFF = "Test mode off.",
  ONLY_PALADIN = "Only active for Paladins.",
  W_DISP = "PURIFY: %s", W_MOVE = "FREEDOM: %s", CD = "  (cooldown)",
  SEC_RAID = "Raid", RAIDMODE = "Display mode:", O_raidTanks = "Separate tank group (main tanks and tank role)",
  RM_auto = "Automatic", RM_party = "Party only (5)", RM_10 = "Raid 10", RM_25 = "Raid 25", RM_40 = "Raid 40",
  RAIDTEST = "Raid test", RAIDTEST_ON = "Fake raid with %d players – drag each group by its handle. Ends automatically in combat.",
  SEC_LH = "Purify module",
  O_lhEnabled = "Purify module active (icons next to the bars)",
  O_poison = "Poison (Purify)", O_disease = "Disease (Purify)",
  O_magic = "Magic (Cleanse only)",
  O_useCleanse = "Use Cleanse once learned",
  O_move = "Movement impairing effects (Blessing of Freedom)",
  O_hideEmpty = "Hide empty icons completely",
  SEC_LIST = "Custom debuffs (exact in-game name or spell ID; dispellable with type: Name poison/disease/magic)", ADD = "Add", CLEAR = "Clear list", EMPTYLIST = "(no custom entries)",
  LH_BOTH = "Paladin Debuffer is also active – warnings may appear twice. You can turn off the Purify module in the menu or disable Paladin Debuffer.",
  LANG = "Language:", LANG_auto = "Automatic (game language)", LANG_de = "Deutsch", LANG_en = "English",
  HPTEXT = "Health text:", HPTEXT_pct = "Percent (72%)", HPTEXT_num = "Numbers (3245 / 4512)", HPTEXT_both = "Numbers and percent",
  HPTEXT_SET = "Health text: %s",
  LANG_RELOAD = "Language will change after /reload.",
  SEC_RES = "Resurrection",
  O_autoRes = "Clicking a dead player casts Redemption (no targeting)",
  O_resButton = "Button \"Resurrect next dead player\" (out of combat)",
  RES_BTN = "Resurrect: %s", RES_DRAG = "Resurrect – drag here", RES_NONE = "Nobody dead",
  RES_TIP = "Click casts Redemption on the next dead group member.\nKey binding: Esc > Options > Key Bindings > Paladin Healer.",
  O_auraEnabled = "Aura icon next to your name (lights up when no aura is active)",
  AURA_TITLE = "Aura", AURA_NONE = "No aura active", AURA_ACTIVE = "Active: %s", AURA_CHOICE = "Chosen: %s",
  AURA_L = "Left-click: cast %s", AURA_R = "Right-click: choose another aura", AURA_SET = "Aura: %s",
  SEC_BLESS = "Blessings & Aura", O_blessEnabled = "Blessing tracker (lights up when a blessing is missing or expiring)",
  BLESS_MISSING = "Missing", BLESS_LEFT = "%s left", BLESS_OTHER = "  (from another Paladin)", BLESS_UNKNOWN = "Not readable in combat",
  BLESS_L = "Left-click: %s", BLESS_SL = "Shift + left-click: %s", BLESS_R = "Right-click: choose another blessing",
  BLESS_SET = "Blessing for %s: %s", BLESS_AUTO = "It remembers the blessing you last cast on this player.",
  DISCORD_BTN = "Discord: help, bugs & ideas",
  DISCORD_MSG = "Help, bugs & ideas on Discord: ",
  DISCORD_NOTICE = "Help, bugs & ideas on our Discord: %s  (/hh discord)",
  DISCORD_POPUP = "Discord server |cff4fb3ffForever-Addons|r\nHelp, bugs & ideas\n\nCopy the link with Ctrl+C and open it in your browser:",
  WN_TITLE = "What's new in Paladin Healer?", WN_CLOSE = "Close", WN_NEVER = "Don't show again",
  WN_HINT = "Open it again anytime with /hh new",
  VOLUME = "Warning volume:",
  VOLUME_TIP = "Release to hear a preview. At 100 % you get the original game sound. Below that, dispel warnings use the addon's own sound, because the game cannot play the original one more quietly there. If changed in combat, dispel warnings use the new value after combat.",
  WN_TEXT = "|cffffd100New in 1.4.15: volume slider for the warning sound|r\n"
    .. "Set the volume from 10 to 100 % in the menu (/hh), below the warning sound option. Below 100 %, dispel warnings use the addon's own sound, because the game cannot play the original one more quietly there.\n\n"
    .. "|cffffd100Fixed in 1.4.14: warning sound and blessing icons in combat|r\n"
    .. "The dispel warning sound stayed silent in combat. Now the game plays it: before combat, the addon registers all known poisons, diseases and magic debuffs.\n"
    .. "The blessing icons no longer all light up while the game hides buffs from the addon. The last reliable state is kept instead.\n\n"
    .. "|cffffd100Fixed in 1.4.13: dispel warning in combat|r\n"
    .. "In combat the \"PURIFY: name\" warning was often missing for poison, disease or magic, even though the Purify icon showed the debuff. WoW Forever hides almost all debuffs from addons in combat. Now the game itself shows the warning line (with the debuff icon) for you and your party – in raids for your own group. Sound included.\n\n"
    .. "|cffffd100New in 1.4.12: tooltip shows what gets dispelled|r\n"
    .. "Hover over the Purify icon: the tooltip now shows the debuff name, its type in color (poison green, disease brown, magic blue), the target and whether there is more to dispel.\n\n"
    .. "|cffffd100New in 1.4.11: dispellable debuffs in combat|r\n"
    .. "WoW Forever no longer lets addons read debuffs in combat. Now the game itself shows them on the Purify icon: debuff icon with remaining time and a colored border (poison green, disease brown, magic blue). Clicking dispels as usual. Debuffs the addon has seen out of combat are also recognized by name in combat, so warnings and sounds work for them too.\n\n"
    .. "|cffffd100New in 1.4.10: custom poisons, diseases and magic|r\n"
    .. "The custom list only knew movement debuffs so far. Now you can add the type: /hh list add Name poison (or disease, magic, also with a spell ID). The debuff then gets the Purify icon. Tip: let it show once out of combat, then the addon also recognizes it by its icon in combat.\n\n"
    .. "|cffffd100New in 1.4.9: diseases in combat|r\n"
    .. "Diseases and other dispellable debuffs of party members now also show in combat. If something is still missing, /hh debuffs party1 (to party4) shows what the game reports.\n\n"
    .. "|cffffd100New in 1.4.8: Incoming heals|r\n"
    .. "Just like the Blizzard raid frames, the health bar now shows heals on the way: light green for yours, darker for other healers. In the party frames and the raid tiles. The amount is also shown as a green number (+1250) on top of the name, at any size and width. Both can be turned off in the menu under \"Display\".\n\n"
    .. "|cffffd100Fixed: warnings sometimes missing|r\n"
    .. "In raids, warnings for your own group showed up twice and pushed other players out of the list (max. 3). When the game hides health values in combat, the border still flashes and the warning still appears (without sound, the game can't trigger it then).\n\n"
    .. "|cffffd100Fixed: debuffs sometimes missing|r\n"
    .. "An error in a single raid tile froze all tiles after it. After group changes, debuffs could show on the wrong person for up to a second. New debuffs are now classified the moment they appear, before the game hides them in combat.\n\n"
    .. "|cffffd100New debuffs|r\n"
    .. "Built in: Bloodpetal Poison (poison) and the Bloodpetal Trapper's Entangling Roots (magic, rooted) from Un'Goro.\n\n"
    .. "|cffffd100Found a bug?|r\n"
    .. "Report it on our Discord (/hh discord) or in the CurseForge comments. Ideally include the output of /hh debuffs.",
}

-- NEU 1.4.4: Sprache waehlbar (Auto / Deutsch / English). Wird beim Login
-- angewendet; so laesst sich das Addon auch im deutschen Client auf Englisch nutzen.
local CLIENT_DE = IS_DE
local FORCED = false -- Sprache weicht vom Spiel-Client ab
local T = {}
local function ApplyLanguage(lang)
  if lang == "de" then IS_DE = true elseif lang == "en" then IS_DE = false else IS_DE = CLIENT_DE end
  FORCED = (IS_DE ~= CLIENT_DE)
  for key in pairs(T) do T[key] = nil end
  for key, v in pairs(IS_DE and T_DE or T_EN) do T[key] = v end
  if ns.LH and ns.LH.SetLanguage then ns.LH.SetLanguage(IS_DE, FORCED) end
end
ApplyLanguage("auto")

------------------------------------------------------------
-- Was ein Klick tun kann
------------------------------------------------------------
local ACTIONS = {
  { key = "none",    de = "Nichts",                 en = "Nothing" },
  { key = "target",  de = "Ziel wählen",            en = "Target" },
  { key = "flash",   id = 19750, de = "Lichtblitz",             en = "Flash of Light" },
  { key = "holy",    id = 635,   de = "Heiliges Licht",         en = "Holy Light" },
  { key = "shock",   id = 20473, de = "Heiliger Schock",        en = "Holy Shock" },
  { key = "loh",     id = 633,   de = "Handauflegung",          en = "Lay on Hands" },
  { key = "bop",     id = 1022,  de = "Segen des Schutzes",     en = "Blessing of Protection" },
  { key = "freedom", id = 1044,  de = "Segen der Freiheit",     en = "Blessing of Freedom" },
  { key = "sac",     id = 6940,  de = "Segen der Opferung",     en = "Blessing of Sacrifice" },
  { key = "purify",  id = 1152,  de = "Läutern",                en = "Purify" },
  { key = "cleanse", id = 4987,  de = "Reinigung des Glaubens", en = "Cleanse" },
  { key = "di",      id = 19752, de = "Göttliches Eingreifen",  en = "Divine Intervention" },
  -- NEU 1.4.4: mehr Auswahl
  { key = "redemption", id = 7328, de = "Erlösung",               en = "Redemption" },
  { key = "might",   id = 19740, de = "Segen der Macht",        en = "Blessing of Might" },
  { key = "wisdom",  id = 19742, de = "Segen der Weisheit",     en = "Blessing of Wisdom" },
  { key = "kings",   id = 20217, de = "Segen der Könige",       en = "Blessing of Kings" },
  { key = "salv",    id = 1038,  de = "Segen der Rettung",      en = "Blessing of Salvation" },
  { key = "light",   id = 19977, de = "Segen des Lichts",       en = "Blessing of Light" },
  { key = "sanct",   id = 20911, de = "Segen des Refugiums",    en = "Blessing of Sanctuary" },
  { key = "gmight",  id = 25782, de = "Großer Segen der Macht",     en = "Greater Blessing of Might" },
  { key = "gwisdom", id = 25894, de = "Großer Segen der Weisheit",  en = "Greater Blessing of Wisdom" },
  { key = "gkings",  id = 25898, de = "Großer Segen der Könige",    en = "Greater Blessing of Kings" },
  { key = "gsalv",   id = 25895, de = "Großer Segen der Rettung",   en = "Greater Blessing of Salvation" },
  { key = "glight",  id = 25890, de = "Großer Segen des Lichts",    en = "Greater Blessing of Light" },
  { key = "gsanct",  id = 25899, de = "Großer Segen des Refugiums", en = "Greater Blessing of Sanctuary" },
  { key = "assist",  de = "Assistieren (sein Ziel übernehmen)", en = "Assist (take their target)" },
  { key = "menu",    de = "Spieler-Menü öffnen",    en = "Open unit menu" },
}
local ACTION_BY_KEY = {}
for i, a in ipairs(ACTIONS) do a.index = i; ACTION_BY_KEY[a.key] = a end

-- Maustasten mit Zusatztasten
local SLOTS = {
  { key = "L",  mod = "",       btn = "1", de = "Linksklick",        en = "Left-click",    def = "flash" },
  { key = "R",  mod = "",       btn = "2", de = "Rechtsklick",       en = "Right-click",   def = "holy" },
  { key = "M",  mod = "",       btn = "3", de = "Mittelklick",       en = "Middle-click",  def = "target" },
  { key = "SL", mod = "shift-", btn = "1", de = "Umschalt + Links",  en = "Shift + Left",  def = "bop" },
  { key = "SR", mod = "shift-", btn = "2", de = "Umschalt + Rechts", en = "Shift + Right", def = "freedom" },
  { key = "CL", mod = "ctrl-",  btn = "1", de = "Strg + Links",      en = "Ctrl + Left",   def = "loh" },
  { key = "AL", mod = "alt-",   btn = "1", de = "Alt + Links",       en = "Alt + Left",    def = "purify" },
}

------------------------------------------------------------
-- Einstellungen
------------------------------------------------------------
local DEFAULTS = {
  scale = 1.0, width = 200, locked = false,
  showSelf = true, showParty = true, classColor = true, showMana = true, manaPct = true, hpText = "pct",
  showAggro = true, rangeFade = true, tooltip = true,
  warn = true, sound = true, volume = 100, threshold = 35, soundByType = true, procGlow = true,
  showFrame = true, showTitle = true, raidMode = "auto", raidTanks = true,
  autoRes = true, resButton = true, lang = "auto", blessEnabled = true, auraEnabled = true, incHeals = true, incText = true,
  lhEnabled = true, poison = true, disease = true, magic = true, useCleanse = true, move = true, hideEmpty = false,
}

local ROW_H = 40
local HP_H = 24
local TITLE_H = 20
local PADDING = 8
local FLAT = "Interface\\Buttons\\WHITE8X8"     -- flache Textur fuer modernes Design
local ACCENT = { 0.35, 0.65, 1.0 }                  -- Akzentfarbe (hellblau)
local UNITS = { "player", "party1", "party2", "party3", "party4" }

------------------------------------------------------------
-- Kleine Helfer (sicher fuer alte/neue Schnittstellen und "geheime" Werte)
------------------------------------------------------------
local unpack = unpack or table.unpack
local function pack(...) return { n = select("#", ...), ... } end
local function try(f, ...)
  if type(f) ~= "function" then return nil end
  local r = pack(pcall(f, ...))
  if r[1] then return unpack(r, 2, r.n) end
  return nil
end

local CS = C_Spell or {}

local isSecret = (type(issecretvalue) == "function") and issecretvalue or function() return false end
local function plain(v)
  if v == nil then return nil end
  local ok, s = pcall(isSecret, v)
  if ok and s then return nil end
  return v
end

local function Print(msg)
  DEFAULT_CHAT_FRAME:AddMessage("|cff4fb3ffHeil-Helfer:|r " .. msg)
end

------------------------------------------------------------
-- Discord-Server (Hilfe, Bugs & Ideen)
------------------------------------------------------------
StaticPopupDialogs["HEILHELFER_DISCORD"] = {
  text = T.DISCORD_POPUP,
  button1 = CLOSE or "OK",
  hasEditBox = true,
  editBoxWidth = 260,
  OnShow = function(self)
    local eb = self.editBox or self.EditBox
    if eb then
      eb:SetText(DISCORD)
      eb:HighlightText()
      eb:SetFocus()
    end
  end,
  EditBoxOnTextChanged = function(self, userInput)
    if userInput then
      self:SetText(DISCORD)
      self:HighlightText()
    end
  end,
  EditBoxOnEnterPressed = function(self) self:GetParent():Hide() end,
  EditBoxOnEscapePressed = function(self) self:GetParent():Hide() end,
  timeout = 0,
  whileDead = true,
  hideOnEscape = true,
  preferredIndex = 3,
}

local function ShowDiscord()
  Print(T.DISCORD_MSG .. "|cff7289da" .. DISCORD .. "|r")
  StaticPopup_Show("HEILHELFER_DISCORD")
end

-- Einmaliger Hinweis im Chat nach jedem Update
local function DiscordNotice()
  if not HeilHelferDB or HeilHelferDB.discordNotice == VERSION then return end
  HeilHelferDB.discordNotice = VERSION
  Print(T.DISCORD_NOTICE:format("|cff7289da" .. DISCORD .. "|r"))
end

------------------------------------------------------------
-- NEU 1.4.5: "Was ist neu"-Fenster nach einem Update.
-- Erscheint beim Einloggen, bis "Nicht mehr anzeigen" geklickt wird.
-- Beim naechsten Update erscheint es wieder. /hh neu oeffnet es jederzeit.
------------------------------------------------------------
local whatsNew
local function ShowWhatsNew()
  if not whatsNew then
    local f = CreateFrame("Frame", "HeilHelferWhatsNew", UIParent)
    f:SetSize(460, 380)
    f:SetPoint("CENTER", 0, 60)
    f:SetFrameStrata("DIALOG")
    f:SetMovable(true)
    f:EnableMouse(true)
    f:SetClampedToScreen(true)
    if UISpecialFrames then table.insert(UISpecialFrames, "HeilHelferWhatsNew") end

    local bg = f:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.03, 0.03, 0.05, 0.94)
    for _, e in ipairs({ { "TOPLEFT", "TOPRIGHT", true }, { "BOTTOMLEFT", "BOTTOMRIGHT", true },
                         { "TOPLEFT", "BOTTOMLEFT", false }, { "TOPRIGHT", "BOTTOMRIGHT", false } }) do
      local t = f:CreateTexture(nil, "BORDER")
      t:SetPoint(e[1]); t:SetPoint(e[2])
      if e[3] then t:SetHeight(1) else t:SetWidth(1) end
      t:SetColorTexture(0.3, 0.6, 1, 0.8)
    end

    local title = CreateFrame("Frame", nil, f)
    title:SetPoint("TOPLEFT")
    title:SetPoint("TOPRIGHT")
    title:SetHeight(28)
    local ttex = title:CreateTexture(nil, "BACKGROUND")
    ttex:SetAllPoints()
    ttex:SetColorTexture(0.1, 0.3, 0.6, 0.95)
    local tfs = title:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    tfs:SetPoint("LEFT", 12, 0)
    tfs:SetText(T.WN_TITLE .. "  |cffaaaaaav" .. VERSION .. "|r")
    title:EnableMouse(true)
    title:RegisterForDrag("LeftButton")
    title:SetScript("OnDragStart", function() f:StartMoving() end)
    title:SetScript("OnDragStop", function() f:StopMovingOrSizing() end)

    local x = CreateFrame("Button", nil, f, "UIPanelCloseButton")
    x:SetPoint("TOPRIGHT", 2, 2)

    local body = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    body:SetPoint("TOPLEFT", 18, -42)
    body:SetPoint("TOPRIGHT", -18, -42)
    body:SetJustifyH("LEFT")
    body:SetJustifyV("TOP")
    body:SetSpacing(2)
    body:SetText(T.WN_TEXT)

    local hint = f:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    hint:SetPoint("BOTTOM", 0, 48)
    hint:SetText(T.WN_HINT)

    local close = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    close:SetSize(150, 24)
    close:SetPoint("BOTTOMLEFT", 20, 16)
    close:SetText(T.WN_CLOSE)
    close:SetScript("OnClick", function() f:Hide() end)

    local never = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    never:SetSize(190, 24)
    never:SetPoint("BOTTOMRIGHT", -20, 16)
    never:SetText(T.WN_NEVER)
    never:SetScript("OnClick", function()
      HeilHelferDB.whatsNewSeen = VERSION
      f:Hide()
    end)

    -- Hoehe an den Text anpassen
    local h = (body:GetStringHeight() or 260) + 42 + 80
    f:SetHeight(math.max(260, math.min(680, h)))
    whatsNew = f
  end
  whatsNew:Show()
end

local function WhatsNewOnLogin()
  local db = HeilHelferDB
  if not db or db.whatsNewSeen == VERSION then return end
  if InCombatLockdown() then return end
  local ok, err = pcall(ShowWhatsNew)
  if not ok then Print("|cffff5555" .. tostring(err) .. "|r") end
end

local function SpellData(name)
  if not name then return false, nil end
  local known, icon = false, nil
  local info = try(CS.GetSpellInfo, name)
  if type(info) == "table" then
    known = true
    icon = info.iconID or info.originalIconID
  end
  if not known then
    local n, _, ic = try(GetSpellInfo, name)
    if n then known = true; icon = icon or ic end
  end
  return known, icon
end

local function SpellNameByID(id)
  local n = plain(try(CS.GetSpellName, id))
  if type(n) ~= "string" then n = plain((try(GetSpellInfo, id))) end
  if type(n) == "string" and n ~= "" then return n end
  return nil
end

local function Knows(id, name)
  if IsPlayerSpell then
    local ok, k = pcall(IsPlayerSpell, id)
    if ok and plain(k) then return true end
  end
  return (SpellData(name))
end

local function ActionName(a)
  if not a.id then return IS_DE and a.de or a.en end
  a.spell = a.spell or SpellNameByID(a.id) or (IS_DE and a.de or a.en)
  return a.spell
end

-- Name fuer die Anzeige: bei erzwungener Sprache der Name in dieser Sprache,
-- sonst der Name aus dem Spiel. Gezaubert wird immer mit ActionName.
local function DisplayName(a)
  if FORCED or not a.id then return IS_DE and a.de or a.en end
  return ActionName(a)
end

local function SpellInRange(name, unit)
  local r = try(CS.IsSpellInRange, name, unit)
  if r == nil then r = try(IsSpellInRange, name, unit) end
  r = plain(r)
  if r == nil then return nil end
  return r == true or r == 1
end

------------------------------------------------------------
-- Leben, Mana, Zustand lesen
------------------------------------------------------------
-- Rueckgabe: rohLeben, rohMax (evtl. geheim, nur zum Anzeigen), Anteil 0..1 oder nil
local function ReadHealth(unit)
  local h, m = try(UnitHealth, unit), try(UnitHealthMax, unit)
  local ph, pm = plain(h), plain(m)
  local pct
  if type(ph) == "number" and type(pm) == "number" and pm > 0 then pct = ph / pm end
  if not pct then
    local p = plain(try(UnitHealthPercent, unit))
    if type(p) == "number" then pct = (p > 1) and (p / 100) or p end
  end
  return h, m, pct
end

-- NEU 1.4.7: Lebensanzeige als Prozent, Zahlen oder beides (HeilHelferDB.hpText)
local function ShortNum(n)
  if n >= 100000 then return ("%dk"):format(math.floor(n / 1000 + 0.5)) end
  if n >= 10000 then return ("%.1fk"):format(n / 1000) end
  return tostring(math.floor(n + 0.5))
end

-- NEU 1.4.7: Mana in Prozent (auch wenn das Spiel den Wert geheim haelt)
local function SetManaText(fs, cur, max, unit)
  local pc, pm = plain(cur), plain(max)
  if type(pc) == "number" and type(pm) == "number" and pm > 0 then
    fs:SetText(("%d%%"):format(math.floor(pc / pm * 100 + 0.5)))
    return
  end
  if unit and UnitPowerPercent and CurveConstants and CurveConstants.ScaleTo100 then
    local sp = try(UnitPowerPercent, unit, 0, true, CurveConstants.ScaleTo100)
    if sp ~= nil and pcall(fs.SetFormattedText, fs, "%.0f%%", sp) then return end
  end
  fs:SetText("")
end

-- Nur Prozent anzeigen, auch wenn das Spiel den Wert geheim haelt (fuer Raid-Kacheln)
local function SetPctText(fs, pct, unit)
  if pct then fs:SetText(("%d%%"):format(math.floor(pct * 100 + 0.5))) return end
  if unit and CurveConstants and CurveConstants.ScaleTo100 then
    local sp = try(UnitHealthPercent, unit, true, CurveConstants.ScaleTo100)
    if sp ~= nil and pcall(fs.SetFormattedText, fs, "%.0f%%", sp) then return end
  end
  fs:SetText("")
end

local function SetHealthText(fs, h, m, pct, unit)
  local mode = HeilHelferDB and HeilHelferDB.hpText or "pct"
  local ptxt = pct and ("%d%%"):format(math.floor(pct * 100 + 0.5)) or nil
  if mode == "pct" then
    if ptxt then fs:SetText(ptxt) return end
    -- FIX: Prozent geheim (WoW Forever): als 0..100 vom Spiel holen und vom Spiel anzeigen lassen
    if unit and CurveConstants and CurveConstants.ScaleTo100 then
      local sp = try(UnitHealthPercent, unit, true, CurveConstants.ScaleTo100)
      if sp ~= nil and pcall(fs.SetFormattedText, fs, "%.0f%%", sp) then return end
    end
    fs:SetText("")
    return
  end
  -- FIX: Der Name hat Vorrang. Der Lebenstext darf hoechstens gut die Haelfte
  -- des Balkens belegen; passt er nicht, wird eine kuerzere Form genommen.
  local bar = fs:GetParent()
  local maxW = (bar and bar:GetWidth() or 180) * 0.55
  local function Fits()
    local ok, w = pcall(fs.GetStringWidth, fs)
    w = ok and plain(w) or nil
    return type(w) ~= "number" or w <= maxW
  end
  local ph, pm = plain(h), plain(m)
  local tries = {}
  if type(ph) == "number" and type(pm) == "number" and pm > 0 then
    local cur, max = ShortNum(ph), ShortNum(pm)
    if mode == "both" and ptxt then
      tries = { cur .. " / " .. max .. " · " .. ptxt, cur .. " · " .. ptxt }
    else
      tries = { cur .. " / " .. max, cur }
    end
    for _, t in ipairs(tries) do
      fs:SetText(t)
      if Fits() then return end
    end
    fs:SetText(mode == "both" and (ptxt or cur) or cur)
    return
  end
  -- Werte geheim (WoW Forever): das Spiel darf sie selbst anzeigen
  if h ~= nil then
    local sp
    if mode == "both" and not ptxt and unit and CurveConstants and CurveConstants.ScaleTo100 then
      sp = try(UnitHealthPercent, unit, true, CurveConstants.ScaleTo100)
    end
    local forms = {}
    if mode == "both" then
      if ptxt then
        forms = { { "%d / %d · %s", h, m, ptxt }, { "%d · %s", h, ptxt } }
      elseif sp ~= nil then
        forms = { { "%d / %d · %.0f%%", h, m, sp }, { "%d · %.0f%%", h, sp } }
      end
    end
    forms[#forms + 1] = { "%d / %d", h, m }
    forms[#forms + 1] = { "%d", h }
    for _, f in ipairs(forms) do
      if pcall(fs.SetFormattedText, fs, unpack(f)) and Fits() then return end
    end
    if pcall(fs.SetFormattedText, fs, "%d", h) then return end
  end
  fs:SetText(ptxt or "")
end

-- 1.4.7: Ressource jeder Klasse (Mana, Wut, Energie, Fokus) statt nur Mana
local function ReadPower(unit)
  local ptype = plain(try(UnitPowerType, unit))
  if type(ptype) ~= "number" then ptype = 0 end
  local p, m = try(UnitPower, unit, ptype), try(UnitPowerMax, unit, ptype)
  return ptype, p, m
end

local POWER_COLORS = {
  [0] = { 0.30, 0.55, 1 },    -- Mana
  [1] = { 0.90, 0.20, 0.20 }, -- Wut
  [2] = { 1, 0.55, 0.25 },    -- Fokus
  [3] = { 1, 0.85, 0.15 },    -- Energie
  [6] = { 0, 0.82, 1 },       -- Runenmacht
}
local function PowerColor(ptype)
  local c = POWER_COLORS[ptype]
  if c then return c[1], c[2], c[3] end
  local pc = PowerBarColor and PowerBarColor[ptype]
  if pc and pc.r then return pc.r, pc.g, pc.b end
  return 0.30, 0.55, 1
end

-- Text im Ressourcenbalken: Mana in Prozent, Wut/Energie/Fokus als Wert
local function SetPowerText(fs, ptype, cur, max, unit)
  if ptype == 0 then return SetManaText(fs, cur, max, unit) end
  local pc = plain(cur)
  if type(pc) == "number" then fs:SetText(tostring(math.floor(pc + 0.5))) return end
  if cur ~= nil and pcall(fs.SetFormattedText, fs, "%d", cur) then return end
  fs:SetText("")
end

local function InRange(unit)
  if unit == "player" then return true end
  local r, checked = try(UnitInRange, unit)
  r, checked = plain(r), plain(checked)
  if checked and r ~= nil then return r and true or false end
  local s = SpellInRange(ActionName(ACTION_BY_KEY.flash), unit)
  if s ~= nil then return s end
  return true
end

local function HasAggro(unit)
  local t = plain(try(UnitThreatSituation, unit))
  return type(t) == "number" and t >= 2
end

local function UnitLabel(unit, i)
  local n = plain(try(UnitName, unit))
  if type(n) == "string" and n ~= "" then return n end
  return unit == "player" and T.ME or T.PARTY:format(i - 1)
end

------------------------------------------------------------
-- NEU 1.4.8: Eingehende Heilung (wie die Blizzard-Raidframes)
-- Zwei Balken direkt rechts an der Lebensfuellung: dunkler alle eingehenden
-- Heilungen, darueber hell deine eigene. Werte koennen "geheim" sein; das
-- Spiel darf sie trotzdem in einen Balken schreiben (SetValue), rechnen
-- muessen wir nicht. Was ueber den vollen Balken hinausgeht, wird abgeschnitten.
------------------------------------------------------------
local INC_ALL = { 0.10, 0.75, 0.45, 0.55 }  -- andere Heiler
local INC_MINE = { 0.45, 1.00, 0.65, 0.85 } -- deine Heilung

local function MakeIncBars(hp, texts)
  local clip = CreateFrame("Frame", nil, hp)
  clip:SetAllPoints(hp)
  clip:SetFrameLevel(hp:GetFrameLevel() + 1)
  pcall(clip.SetClipsChildren, clip, true)
  local fill = hp:GetStatusBarTexture()
  local function NewBar(c)
    local sb = CreateFrame("StatusBar", nil, clip)
    sb:SetStatusBarTexture(FLAT)
    sb:SetStatusBarColor(c[1], c[2], c[3], c[4])
    sb:SetPoint("TOPLEFT", fill, "TOPRIGHT")
    sb:SetPoint("BOTTOMLEFT", fill, "BOTTOMRIGHT")
    sb:SetWidth(math.max(1, hp:GetWidth()))
    sb:SetMinMaxValues(0, 1)
    sb:SetValue(0)
    return sb
  end
  local inc = { clip = clip }
  inc.all = NewBar(INC_ALL)
  inc.mine = NewBar(INC_MINE)
  inc.mine:SetFrameLevel(inc.all:GetFrameLevel() + 1)
  -- Schrift ueber die Vorhersage legen, damit Name und Prozent lesbar bleiben
  local over = CreateFrame("Frame", nil, hp)
  over:SetAllPoints(hp)
  over:SetFrameLevel(hp:GetFrameLevel() + 3)
  for _, fs in ipairs(texts or {}) do fs:SetParent(over) end
  inc.over = over
  clip:Hide()
  return inc
end

-- Zahl der eingehenden Heilung: eigene Ebene ganz oben (ueber Name, Prozent
-- und Aura-Symbol), mittig im Lebensbalken, ohne Breitenbegrenzung. So bleibt
-- sie bei jeder Breite und Groesse voll lesbar und wird nie abgeschnitten.
local function AddIncText(inc, hp, size, rightPad)
  if not inc then return end
  local top = CreateFrame("Frame", nil, hp)
  top:SetAllPoints(hp)
  top:SetFrameLevel(hp:GetFrameLevel() + 7)
  local fs = top:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  -- rechts neben dem Lebenstext, damit der Name lesbar bleibt
  fs:SetPoint("RIGHT", hp, "RIGHT", -(rightPad or 40), 0)
  fs:SetJustifyH("RIGHT")
  pcall(fs.SetWordWrap, fs, false)
  pcall(fs.SetFont, fs, STANDARD_TEXT_FONT, size or 12, "THICKOUTLINE")
  fs:SetTextColor(0.55, 1, 0.55)
  fs:SetShadowColor(0, 0, 0, 1)
  fs:SetShadowOffset(1, -1)
  fs:SetText("")
  inc.top, inc.text = top, fs
end

-- unit: echte Einheit; fake: { all = 0..1, mine = 0..1 } im Testmodus
------------------------------------------------------------
-- NEU 1.4.8: Eigene Vorhersage fuer deine Heilzauber.
-- Liefert WoW Forever ueber UnitGetIncomingHeals nichts (oder nur geheime
-- Werte), rechnet das Addon deine laufende Heilung selbst aus: Zauber und
-- Ziel beim Zauberbeginn merken, Menge aus der Zauberbeschreibung (oder
-- Tabelle) plus Heilbonus. Andere Heiler kann nur das Spiel liefern.
------------------------------------------------------------
local HEAL_SPELLS = {
  -- Heiliges Licht: Rang -> mittlere Grundheilung, Koeffizient 2,5 s / 3,5
  [635] = { 46, 0.714 }, [639] = { 88, 0.714 }, [647] = { 181, 0.714 }, [1026] = { 358, 0.714 },
  [1042] = { 554, 0.714 }, [3472] = { 758, 0.714 }, [10328] = { 1071, 0.714 }, [10329] = { 1381, 0.714 },
  [25292] = { 1680, 0.714 },
  -- Lichtblitz: 1,5 s / 3,5
  [19750] = { 72, 0.429 }, [19939] = { 110, 0.429 }, [19940] = { 162, 0.429 }, [19941] = { 218, 0.429 },
  [19942] = { 294, 0.429 }, [19943] = { 368, 0.429 },
}
local HEAL_NAMES -- Zaubername -> Koeffizient (falls Forever andere IDs nutzt)
local function HealNames()
  if HEAL_NAMES then return HEAL_NAMES end
  local t = {}
  local hl, fl = SpellNameByID(635), SpellNameByID(19750)
  if hl then t[hl] = 0.714 end
  if fl then t[fl] = 0.429 end
  HEAL_NAMES = t
  return t
end

local descCache = {}
local function DescAmount(id)
  if descCache[id] ~= nil then return descCache[id] or nil end
  local d = plain(try(CS.GetSpellDescription, id))
  if type(d) ~= "string" then d = plain(try(GetSpellDescription, id)) end
  if type(d) ~= "string" or d == "" then return nil end
  local function num(x) return tonumber((x:gsub("[%.,]", ""))) end
  local a, b = d:match("(%d[%d%.,]*)%s+bis%s+(%d[%d%.,]*)")
  if not a then a, b = d:match("(%d[%d%.,]*)%s+to%s+(%d[%d%.,]*)") end
  local v
  if a and b and num(a) and num(b) then v = (num(a) + num(b)) / 2 end
  descCache[id] = v or false
  return v
end

-- Gelernte echte Heilwerte (ohne kritische Treffer), pro Zauber-ID
local function Learned()
  local db = HeilHelferDB
  if type(db) ~= "table" then return nil end
  if type(db.healLearn) ~= "table" then db.healLearn = {} end
  return db.healLearn
end

local lastAmountSrc = "-"
local function OwnHealAmount(id, name)
  local e = id and HEAL_SPELLS[id]
  local coef = e and e[2] or (name and HealNames()[name])
  if not coef then return nil end
  -- 1. echte Heilung aus dem Kampflog (lernt mit jedem Zauber nach)
  local L = Learned()
  local lv = L and ((id and L[id]) or (name and L[name]))
  if type(lv) == "number" and lv > 0 then lastAmountSrc = "gelernt"; return math.floor(lv + 0.5) end
  -- 2. Zauberbeschreibung: enthaelt in WoW Forever den Heilbonus schon
  --    (FIX: vorher wurde er doppelt gerechnet, z. B. +325 statt 278)
  local d = id and DescAmount(id)
  if d then lastAmountSrc = "Tooltip"; return math.floor(d + 0.5) end
  -- 3. Tabelle mit Grundwerten plus Heilbonus
  if not (e and e[1]) then return nil end
  local bonus = plain(try(GetSpellBonusHealing))
  if type(bonus) ~= "number" then bonus = 0 end
  lastAmountSrc = "Tabelle"
  return math.floor(e[1] + bonus * coef + 0.5)
end

-- NEU: zuletzt von dir geheilte Menge je Ziel (fuer die Anzeige nach dem Wirken)
local HEAL_SHOW = 1 -- Sekunden
local myCast        -- { unit, guid, name, amount, ends }
local recentHeal = {} -- destGUID -> { amount, crit, t }
local clogSeen = false -- liefert das Kampflog lesbare Werte?
local function RecentHealFor(unit)
  local g = plain(try(UnitGUID, unit))
  local h = g and recentHeal[g]
  if h and GetTime() - h.t <= HEAL_SHOW then return h end
  return nil
end

-- FIX: Das Kampflog (COMBAT_LOG_EVENT_UNFILTERED) ist in WoW Forever der
-- Blizzard-UI vorbehalten und loeste "HeilHelfer wurde geblockt" aus.
-- Stattdessen UNIT_COMBAT: meldet jede Heilung auf einer Einheit mit Menge
-- (geheim, darf aber angezeigt werden). Gezeigt wird nur, was kurz nach dem
-- Ende deines Zaubers auf deinem Ziel ankommt.
local lastOwn -- { unit, guid, t } – Ziel deines zuletzt beendeten Heilzaubers
local combatSeen, combatMatched, combatLast = 0, 0, "-"
local function NoteUnitCombat(unit, ev, flag, amount)
  if plain(ev) ~= "HEAL" or amount == nil or type(unit) ~= "string" then return end
  combatSeen = combatSeen + 1
  combatLast = unit .. (plain(flag) == "CRITICAL" and " (kritisch)" or "")
  local now = GetTime()
  local c = (myCast and now >= myCast.ends - 1) and myCast or (lastOwn and now - lastOwn.t <= 1 and lastOwn) or nil
  if not c then return end
  local same = plain(try(UnitIsUnit, unit, c.unit))
  local g = plain(try(UnitGUID, unit))
  if not same and not (g and c.guid and g == c.guid) then return end
  clogSeen = true
  combatMatched = combatMatched + 1
  if g then recentHeal[g] = { amount = amount, crit = plain(flag) == "CRITICAL", t = now } end
  lastOwn = nil
end

local lastClick     -- { unit, t } – zuletzt angeklickte Zeile/Kachel
local sentTarget    -- Zielname aus UNIT_SPELLCAST_SENT

local function NoteClick(self)
  local u = self and (self.GetAttribute and self:GetAttribute("unit")) or nil
  u = u or (self and self.unit)
  if type(u) == "string" then lastClick = { unit = u, t = GetTime() } end
end

local function FindUnitByName(n)
  if type(n) ~= "string" or n == "" then return nil end
  n = n:match("^([^%-]+)") or n
  local list = { "player", "target", "party1", "party2", "party3", "party4" }
  for k = 1, 40 do list[#list + 1] = "raid" .. k end
  for _, u in ipairs(list) do
    local un = plain(try(UnitName, u))
    if un == n then return u end
  end
  return nil
end

local function OwnCastStart()
  local name, _, _, _, endMs, _, _, _, id = try(UnitCastingInfo, "player")
  name, endMs, id = plain(name), plain(endMs), plain(id)
  if type(name) ~= "string" then myCast = nil return end
  local amount = OwnHealAmount(type(id) == "number" and id or nil, name)
  if not amount then myCast = nil return end
  local now = GetTime()
  local u
  if lastClick and now - lastClick.t < 1 then u = lastClick.unit end
  if not u and sentTarget then u = FindUnitByName(sentTarget) end
  if not u and plain(try(UnitExists, "target")) and plain(try(UnitCanAssist, "player", "target")) then u = "target" end
  u = u or "player"
  myCast = { unit = u, guid = plain(try(UnitGUID, u)), name = plain(try(UnitName, u)), amount = amount,
    ends = (type(endMs) == "number" and endMs / 1000 or now + 3.5) + 0.3 }
  lastClick, sentTarget = nil, nil
end

-- Deine laufende Heilung auf diese Einheit (Zahl) oder nil
local function OwnHealFor(unit)
  local c = myCast
  if not c or not unit then return nil end
  if GetTime() > c.ends then myCast = nil return nil end
  if plain(try(UnitIsUnit, unit, c.unit)) then return c.amount end
  local g = plain(try(UnitGUID, unit))
  if g and c.guid and g == c.guid then return c.amount end
  return nil
end

-- NEU 1.4.8: eingehende Heilung als Zahl (+1250). Nur wenn das Spiel den Wert
-- lesbar liefert: Bei geheimen Werten kann das Addon nicht erkennen, ob 0
-- ankommt, dann bleibt es beim Balken.
local function SetIncText(inc, all, fake, own, unit)
  local fs = inc and inc.text
  if not fs then return end
  local v = plain(all)
  if type(v) ~= "number" then v = nil end
  if fake and v then v = v * 4500 end
  if (v == nil or (type(v) == "number" and v < 1)) and own then v = own end
  local on = HeilHelferDB and HeilHelferDB.incHeals and HeilHelferDB.incText
  -- Auf Wunsch: keine Schaetzung als Zahl, nur der echte Wert nach dem Treffer
  -- (im Testmodus weiter Beispielzahlen)
  if on and fake and type(v) == "number" and v >= 1 then
    fs:SetTextColor(0.55, 1, 0.55)
    -- "~" = Schaetzung waehrend des Zauberns (Heilungen wuerfeln, dazu Krits)
    fs:SetText(((own and not fake) and "~+" or "+") .. ShortNum(v))
    return
  end
  -- NEU: nach dem Wirken die tatsaechlich geheilte Menge kurz zeigen (gruen)
  local h = on and unit and RecentHealFor(unit)
  if h then
    fs:SetTextColor(0.55, 1, 0.55)
    local pa = plain(h.amount)
    if type(pa) == "number" then
      fs:SetText("+" .. ShortNum(pa) .. (h.crit and "!" or ""))
    elseif not pcall(fs.SetFormattedText, fs, h.crit and "+%d!" or "+%d", h.amount) then
      fs:SetText("")
    end
    return
  end
  fs:SetText("")
end

local function DrawInc(inc, unit, maxHp, hide, fake)
  if not inc then return end
  if hide or not (HeilHelferDB and HeilHelferDB.incHeals) then inc.clip:Hide(); SetIncText(inc, nil, nil, nil, (not hide) and unit or nil) return end
  local all, mine, max
  if fake then
    all, mine, max = fake.all, fake.mine, 1
  elseif unit then
    if UnitGetIncomingHeals then
      all = try(UnitGetIncomingHeals, unit)
      mine = try(UnitGetIncomingHeals, unit, "player")
    end
    max = maxHp
  end
  -- eigene Vorhersage einsetzen, wenn das Spiel fuer dich nichts Lesbares meldet
  -- FIX: WoW Forever liefert die Werte geheim ("GEHEIM"). Dann weiss das Addon
  -- nicht, ob fuer dich etwas gemeldet wird; die eigene Rechnung hat Vorrang.
  -- Der Balken fuer alle Heiler bleibt beim (geheimen) Wert des Spiels.
  -- Eigene Schaetzung abgeschaltet (Wunsch: nur echte Werte). Die Zauber
  -- werden weiter verfolgt, um die echte Heilung dem Ziel zuzuordnen.
  local own = nil
  if own then
    local pm, pa = plain(mine), plain(all)
    if type(pm) ~= "number" or pm < 1 then
      mine = own
      if all == nil or (type(pa) == "number" and pa < 1) then all = own
      elseif type(pa) == "number" then all = pa + own end
    end
  end
  SetIncText(inc, all, fake, own, (not fake) and unit or nil)
  if all == nil and mine == nil then inc.clip:Hide() return end
  local w = inc.clip:GetWidth()
  for _, sb in ipairs({ inc.all, inc.mine }) do
    if type(w) == "number" and w > 0 then sb:SetWidth(w) end
    if max == nil or not pcall(sb.SetMinMaxValues, sb, 0, max) then sb:SetMinMaxValues(0, 1) end
  end
  if all == nil or not pcall(inc.all.SetValue, inc.all, all) then inc.all:SetValue(0) end
  if mine == nil or not pcall(inc.mine.SetValue, inc.mine, mine) then inc.mine:SetValue(0) end
  inc.clip:Show()
end

------------------------------------------------------------
-- NEU 1.4.8: Wenig Leben erkennen, auch wenn das Spiel die Werte geheim haelt.
-- Eine Stufen-Kurve macht aus dem (geheimen) Prozentwert 1 (= unter der
-- Schwelle) oder 0. Das Ergebnis bleibt geheim, darf aber als Deckkraft
-- (SetAlpha) benutzt werden: Rahmen und Warnzeile erscheinen dann nur bei
-- wenig Leben, ohne dass das Addon den Wert kennen muss.
------------------------------------------------------------
local lowCurve, lowCurveThr
local function LowCurve()
  local thr = ((HeilHelferDB and HeilHelferDB.threshold) or 35) / 100
  if lowCurve and lowCurveThr == thr then return lowCurve end
  if not (C_CurveUtil and C_CurveUtil.CreateCurve) then return nil end
  local ok, c = pcall(C_CurveUtil.CreateCurve)
  if not ok or not c then return nil end
  -- linear mit sehr steiler Kante = Stufe, egal wie das Spiel "Step" auslegt
  local ok2 = pcall(function()
    if c.SetType and Enum and Enum.LuaCurveType then c:SetType(Enum.LuaCurveType.Linear) end
    c:AddPoint(0, 1)
    c:AddPoint(math.max(0, thr - 0.001), 1)
    c:AddPoint(thr, 0)
    c:AddPoint(1, 0)
  end)
  if not ok2 then return nil end
  lowCurve, lowCurveThr = c, thr
  return c
end

-- Liefert eine (evtl. geheime) Deckkraft 0/1 oder nil, wenn es nicht geht
local function SecretLowAlpha(unit)
  if not unit or not UnitHealthPercent then return nil end
  local c = LowCurve()
  if not c then return nil end
  return try(UnitHealthPercent, unit, true, c)
end

------------------------------------------------------------
-- Fenster bauen
------------------------------------------------------------
local bar, handle, warnFrame, resBtn
local rows = {}
local testMode = false

local TEST = {
  { pct = 0.70, mana = 0.80, inc = { all = 0.22, mine = 0.12 }, bless = { key = "wisdom", left = 1500, dur = 3600 }, lh = { disp = { kind = "Disease", icon = "Interface\\Icons\\Spell_Nature_NullifyDisease" }, dispCount = 2 } },
  { pct = 0.24, mana = 0.55, aggro = true, inc = { all = 0.30, mine = 0.18 }, bless = { key = "might", missing = true }, lh = { move = { kind = "Move", icon = "Interface\\Icons\\Spell_Frost_FrostNova", name = IS_DE and "Frostnova" or "Frost Nova" } } },
  { pct = 0.62, mana = 0.30, ptype = 1, inc = { all = 0.15, mine = 0.15 }, bless = { key = "kings", left = 40, dur = 3600 }, lh = { disp = { kind = "Poison", icon = "Interface\\Icons\\Spell_Nature_NullifyPoison" }, dispCount = 1 } },
  { pct = 0, dead = true, lh = {} },
  { pct = 0.12, mana = 0.90, ptype = 3, far = true, inc = { all = 0.25, mine = 0 }, bless = { key = "wisdom", left = 2400, dur = 3600, other = true }, lh = {} },
}
local lhState, lhDirty = {}, {}
local lhErr -- letzter Fehler beim Debuff-Lesen (fuer /hh debuffs)
local EMPTY = {}

local function SavePos(frame, key)
  local p, _, rp, x, y = frame:GetPoint()
  HeilHelferDB[key] = { p, rp, x, y }
end

local function RestorePos(frame, key, point, x, y)
  frame:ClearAllPoints()
  local t = HeilHelferDB[key]
  if t then
    frame:SetPoint(t[1], UIParent, t[2], t[3], t[4])
  else
    frame:SetPoint(point, UIParent, point, x, y)
  end
end

local function ShowRowTip(r)
  if not HeilHelferDB.tooltip then return end
  GameTooltip:SetOwner(r, "ANCHOR_RIGHT")
  -- Bei erzwungener Sprache nur den Namen zeigen (der Spiel-Tooltip waere
  -- sonst in der Sprache des Clients)
  if FORCED or not pcall(GameTooltip.SetUnit, GameTooltip, r.unit) then
    GameTooltip:SetText(UnitLabel(r.unit, r.index))
  end
  GameTooltip:AddLine(" ")
  for _, s in ipairs(SLOTS) do
    local a = ACTION_BY_KEY[HeilHelferDB.bind[s.key]] or ACTION_BY_KEY.none
    if a.key ~= "none" then
      local extra = (a.id and not Knows(a.id, ActionName(a))) and ("  |cffff5555(" .. T.NOT_LEARNED .. ")|r") or ""
      GameTooltip:AddDoubleLine(IS_DE and s.de or s.en, DisplayName(a) .. extra, 0.6, 0.8, 1, 1, 1, 1)
    end
  end
  GameTooltip:Show()
end

------------------------------------------------------------
-- NEU 1.4.6: Segen-Anzeige (Vorschlag aus den CurseForge-Kommentaren)
-- Pro Person ein Symbol rechts neben Läutern/Freiheit. Es leuchtet, wenn der
-- passende Segen fehlt oder in weniger als einer Minute auslaeuft.
-- Welcher Segen passt: der zuletzt von dir auf diese Person gewirkte, sonst
-- einer nach Klasse. Linksklick wirkt ihn, Umschalt+Linksklick den grossen
-- Segen, Rechtsklick waehlt einen anderen (wird pro Spielername gemerkt).
------------------------------------------------------------
local BLESS_KEYS = { "might", "wisdom", "kings", "salv", "light", "sanct" }
local BLESS_TEX = {
  might = "Interface\\Icons\\Spell_Holy_FistOfJustice", wisdom = "Interface\\Icons\\Spell_Holy_SealOfWisdom",
  kings = "Interface\\Icons\\Spell_Magic_MageArmor", salv = "Interface\\Icons\\Spell_Holy_SealOfSalvation",
  light = "Interface\\Icons\\Spell_Holy_PrayerOfHealing02", sanct = "Interface\\Icons\\Spell_Nature_LightningShield",
}
local BLESS_CLASS = {
  WARRIOR = { "might", "kings" }, ROGUE = { "might", "kings" }, HUNTER = { "might", "wisdom", "kings" },
  MAGE = { "wisdom", "kings" }, PRIEST = { "wisdom", "kings" }, WARLOCK = { "wisdom", "kings" },
  PALADIN = { "kings", "wisdom", "might" }, DRUID = { "kings", "wisdom", "might" }, SHAMAN = { "kings", "wisdom", "might" },
}
local BLESS_WARN = 60 -- Sekunden: darunter leuchtet das Symbol
local blessState = {}

local function BlessKnown(key)
  local a = ACTION_BY_KEY[key]
  return a and Knows(a.id, ActionName(a))
end

-- Name (normal und gross) -> Segen
local blessByName
local function BlessNames()
  if blessByName then return blessByName end
  blessByName = {}
  for _, k in ipairs(BLESS_KEYS) do
    for _, key in ipairs({ k, "g" .. k }) do
      local a = ACTION_BY_KEY[key]
      local n = a and a.id and SpellNameByID(a.id)
      if n then blessByName[n] = k end
      if a then blessByName[a.de] = k; blessByName[a.en] = k end
    end
  end
  return blessByName
end

-- Liest die Segen einer Person. Ergebnis: { [segen] = { left, dur, mine } } oder nil, wenn geheim
local function ScanBless(u)
  local names = BlessNames()
  local found, secret, any = {}, false, false
  for i = 1, 40 do
    local a = ns.LH.GetAura(u, i, "HELPFUL")
    if not a then break end
    any = true
    local n = plain(a.name)
    if type(n) ~= "string" then
      secret = true
    else
      local k = names[n]
      if k then
        local ex, du = plain(a.expirationTime), plain(a.duration)
        ex = (type(ex) == "number" and ex > 0) and ex or nil
        local src = plain(a.sourceUnit)
        local mine = (src == "player") or (src == nil and plain(a.isFromPlayerOrPlayerPet) == true)
        local cur = found[k]
        if not cur or (mine and not cur.mine) then
          found[k] = { ex = ex, dur = (type(du) == "number" and du > 0) and du or nil, mine = mine and true or false }
        end
      end
    end
  end
  if secret and not next(found) then return nil end
  -- FIX 1.4.7: Im Kampf liefert WoW Forever die Buffs oft gar nicht. Dann
  -- nicht "fehlt" melden, sondern den letzten lesbaren Stand behalten.
  -- FIX: "kein Segen gefunden" gilt nur, wenn das Spiel Auren gerade wirklich
  -- lesen laesst (nicht nur "ich bin nicht im Kampf", siehe Bannton.lua).
  if not next(found) and not ns.BannTon.Readable(u) then return nil end
  return found
end

local function UnitKey(u)
  local n = plain(try(UnitName, u))
  return (type(n) == "string" and n ~= "") and n or nil
end

-- Welcher Segen soll diese Person bekommen?
local function WantedBless(u, found)
  local db = HeilHelferDB
  local who = UnitKey(u)
  -- Zuletzt von dir gewirkt: merken
  if found and who then
    for k, f in pairs(found) do
      if f.mine and db.blessFor[who] ~= k then db.blessFor[who] = k end
    end
  end
  local k = who and db.blessFor[who]
  if k and BlessKnown(k) then return k end
  local _, cls = UnitClass(u)
  for _, c in ipairs(BLESS_CLASS[plain(cls) or ""] or { "kings", "wisdom", "might" }) do
    if BlessKnown(c) then return c end
  end
  for _, c in ipairs(BLESS_KEYS) do
    if BlessKnown(c) then return c end
  end
  return nil
end

local function FormatLeft(sec)
  if sec >= 60 then return ("%d min"):format(math.floor(sec / 60 + 0.5)) end
  return ("%d s"):format(math.max(0, math.floor(sec)))
end

local function ShowBlessTip(b)
  if not HeilHelferDB.tooltip then return end
  local key = b.want
  GameTooltip:SetOwner(b, "ANCHOR_RIGHT")
  if not key then
    GameTooltip:SetText(T.SEC_BLESS)
    GameTooltip:AddLine(T.NOT_LEARNED, 1, 0.3, 0.3)
    GameTooltip:Show()
    return
  end
  local a, g = ACTION_BY_KEY[key], ACTION_BY_KEY["g" .. key]
  GameTooltip:SetText(DisplayName(a))
  local st = b.state
  if b.unknown then
    GameTooltip:AddLine(T.BLESS_UNKNOWN, 0.7, 0.7, 0.7)
  elseif not st then
    GameTooltip:AddLine(T.BLESS_MISSING, 1, 0.8, 0.2)
  elseif st.left then
    GameTooltip:AddLine(T.BLESS_LEFT:format(FormatLeft(st.left)) .. (st.mine and "" or T.BLESS_OTHER), 0.6, 1, 0.6)
  end
  GameTooltip:AddLine(" ")
  GameTooltip:AddLine(T.BLESS_L:format(DisplayName(a)), 0.6, 0.8, 1)
  if g and Knows(g.id, ActionName(g)) then GameTooltip:AddLine(T.BLESS_SL:format(DisplayName(g)), 0.6, 0.8, 1) end
  GameTooltip:AddLine(T.BLESS_R, 0.6, 0.8, 1)
  GameTooltip:AddLine(T.BLESS_AUTO, 0.7, 0.7, 0.7, true)
  GameTooltip:Show()
end

-- Klick-Belegung des Segen-Symbols (nur ausserhalb des Kampfes)
local function BindBless(b, u, key)
  if InCombatLockdown() then HH.pending = true return end
  b.boundKey = key
  if key then
    local a, g = ACTION_BY_KEY[key], ACTION_BY_KEY["g" .. key]
    b:SetAttribute("type1", "macro")
    b:SetAttribute("macrotext1", "/cast [@" .. u .. "] " .. ActionName(a))
    if g and Knows(g.id, ActionName(g)) then
      b:SetAttribute("shift-type1", "macro")
      b:SetAttribute("shift-macrotext1", "/cast [@" .. u .. "] " .. ActionName(g))
    else
      b:SetAttribute("shift-type1", nil)
    end
  else
    b:SetAttribute("type1", nil)
    b:SetAttribute("shift-type1", nil)
  end
end

local function MakeBlessIcon(r, name)
  local b = CreateFrame("Button", name, r, "SecureActionButtonTemplate")
  b:RegisterForClicks("AnyUp", "AnyDown")
  b.glow = b:CreateTexture(nil, "BACKGROUND")
  b.glow:SetPoint("TOPLEFT", -2, 2)
  b.glow:SetPoint("BOTTOMRIGHT", 2, -2)
  b.glow:SetColorTexture(0, 0, 0, 0)
  b.border = b:CreateTexture(nil, "BORDER")
  b.border:SetPoint("TOPLEFT", -1, 1)
  b.border:SetPoint("BOTTOMRIGHT", 1, -1)
  b.border:SetColorTexture(0, 0, 0, 0.6)
  b.icon = b:CreateTexture(nil, "ARTWORK")
  b.icon:SetAllPoints()
  b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  b.icon:SetTexture(BLESS_TEX.kings)
  b.cd = CreateFrame("Cooldown", nil, b, "CooldownFrameTemplate")
  b.cd:SetAllPoints()
  pcall(b.cd.SetReverse, b.cd, true)
  b.timer = b:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
  b.timer:SetPoint("BOTTOM", b, "BOTTOM", 0, 1)
  pcall(b.timer.SetFont, b.timer, STANDARD_TEXT_FONT, 10, "OUTLINE")
  b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
  b:HookScript("OnEnter", function(self) ShowBlessTip(self) end)
  b:HookScript("OnLeave", function() GameTooltip:Hide() end)
  -- Rechtsklick: anderen Segen fuer diese Person waehlen
  b:HookScript("OnClick", function(self, button, down)
    if button ~= "RightButton" or down then return end
    if InCombatLockdown() then Print(T.AFTERCOMBAT) return end
    local who = UnitKey(self.unit)
    if not who then return end
    local start = 1
    for k, v in ipairs(BLESS_KEYS) do if v == self.want then start = k end end
    for step = 1, #BLESS_KEYS do
      local k = BLESS_KEYS[(start + step - 1) % #BLESS_KEYS + 1]
      if BlessKnown(k) then
        HeilHelferDB.blessFor[who] = k
        self.want = k
        BindBless(self, self.unit, k)
        Print(T.BLESS_SET:format(who, DisplayName(ACTION_BY_KEY[k])))
        break
      end
    end
    ShowBlessTip(self)
  end)
  return b
end

-- Zeichnet das Segen-Symbol einer Zeile
local function DrawBless(r, now, dead, offline, fake)
  local b, u, db = r.bless, r.unit, HeilHelferDB
  b.wantGlow = false
  if not db.blessEnabled then return end
  local found, want
  if fake then
    want = fake.bless and fake.bless.key or "kings"
    local fb = fake.bless
    found = (fb and not fb.missing) and { [want] = { ex = now + fb.left, dur = fb.dur, mine = not fb.other } } or {}
    b.unknown = false
  else
    if blessState[u] == nil and not dead and not offline then blessState[u] = ScanBless(u) or false end
    found = blessState[u] or nil
    b.unknown = (blessState[u] == false)
    want = WantedBless(u, found)
    -- FIX: Haelt das Spiel den Namen geheim, kennt das Addon den gemerkten
    -- Segen nicht und nahm einen nach Klasse, der dann als fehlend leuchtete.
    if b.boundKey and not UnitKey(u) then want = b.boundKey end
    -- Fremder Segen laut Merkzettel abgelaufen, aber gerade nicht lesbar: er
    -- kann erneuert worden sein, also nicht als fehlend melden.
    local f = found and found[want]
    if f and not f.mine and f.ex and f.ex <= now and not ns.BannTon.Readable(u) then b.unknown = true end
  end
  b.want = want
  if not fake and want ~= b.boundKey and not InCombatLockdown() then BindBless(b, u, want) end
  if not want or dead or offline then
    b.icon:SetDesaturated(true)
    b:SetAlpha(want and 0.25 or 0.15)
    b.glow:SetColorTexture(0, 0, 0, 0)
    b.timer:SetText("")
    b.cd:Hide()
    return
  end
  b.icon:SetTexture(BLESS_TEX[want])
  local st = found and found[want]
  if st then st.left = st.ex and (st.ex - now) or nil end
  b.state = st
  if b.unknown then
    -- im Kampf geheim: neutral anzeigen, nicht warnen
    b.icon:SetDesaturated(true)
    b:SetAlpha(0.35)
    b.glow:SetColorTexture(0, 0, 0, 0)
    b.border:SetColorTexture(0, 0, 0, 0.6)
    b.timer:SetText("")
    b.cd:Hide()
  elseif st and (not st.left or st.left > BLESS_WARN) then
    -- Segen ist drauf: ruhig anzeigen, Restzeit klein
    b.icon:SetDesaturated(false)
    b:SetAlpha(0.55)
    b.glow:SetColorTexture(0, 0, 0, 0)
    b.border:SetColorTexture(0.35, 0.65, 1, 0.6)
    b.timer:SetText(st.left and (st.left >= 60 and tostring(math.floor(st.left / 60)) or "") or "")
    b.cd:Hide()
  else
    -- fehlt oder laeuft bald aus: leuchten
    b.wantGlow = true
    local p = 0.55 + 0.45 * math.sin(now * 5)
    b.icon:SetDesaturated(false)
    b:SetAlpha(1)
    b.glow:SetColorTexture(1, 0.82, 0.25, 0.85 * p)
    b.border:SetColorTexture(1, 0.82, 0.25, 1)
    b.timer:SetText(st and st.left and FormatLeft(st.left) or "")
    b.cd:Hide()
  end
end


------------------------------------------------------------
-- NEU 1.4.6: Aura-Anzeige neben deinem Namen (wie im Paladin Debuffer)
-- Zeigt deine aktive Paladin-Aura, leuchtet, wenn keine aktiv ist.
-- Linksklick wirkt die gewaehlte Aura, Rechtsklick waehlt eine andere.
------------------------------------------------------------
-- Reihenfolge = Vorschlag und Durchschalten (Heiler: Konzentration zuerst)
local AURA_KEYS = { "concentration", "devotion", "retribution", "sanctity", "crusader", "shadow", "frost", "fire" }
local AURAS = {
  devotion      = { id = 465,   de = "Aura der Hingabe", en = "Devotion Aura", tex = "Interface\\Icons\\Spell_Holy_DevotionAura" },
  retribution   = { id = 7294,  de = "Vergeltungsaura", en = "Retribution Aura", tex = "Interface\\Icons\\Spell_Holy_AuraOfLight" },
  concentration = { id = 19746, de = "Konzentrationsaura", en = "Concentration Aura", tex = "Interface\\Icons\\Spell_Holy_MindSooth" },
  sanctity      = { id = 20218, de = "Aura der Heiligkeit", en = "Sanctity Aura", tex = "Interface\\Icons\\Spell_Holy_MindVision" },
  crusader      = { id = 32223, de = "Aura des Kreuzfahrers", en = "Crusader Aura", tex = "Interface\\Icons\\Spell_Holy_CrusaderAura" },
  shadow        = { id = 19876, de = "Schattenwiderstandsaura", en = "Shadow Resistance Aura", tex = "Interface\\Icons\\Spell_Shadow_SealOfKings" },
  frost         = { id = 19888, de = "Frostwiderstandsaura", en = "Frost Resistance Aura", tex = "Interface\\Icons\\Spell_Frost_WizardMark" },
  fire          = { id = 19891, de = "Feuerwiderstandsaura", en = "Fire Resistance Aura", tex = "Interface\\Icons\\Spell_Fire_SealOfFire" },
}
local auraState, lastAuraActive = nil, nil -- nil = ungelesen, false = geheim, sonst { active = key|nil }

local function AuraCastName(e) return SpellNameByID(e.id) or (CLIENT_DE and e.de or e.en) end
local function AuraShowName(e)
  if FORCED then return IS_DE and e.de or e.en end
  return AuraCastName(e)
end
local function AuraTex(e)
  local t = plain(try(CS.GetSpellTexture, e.id))
  if t == nil then t = plain(try(GetSpellTexture, e.id)) end
  return t or e.tex
end
local function AuraKnown(k)
  local e = AURAS[k]
  return e and Knows(e.id, AuraCastName(e)) or false
end

local function ScanAura()
  local byName = {}
  for k, e in pairs(AURAS) do byName[AuraCastName(e)] = k; byName[e.de] = k; byName[e.en] = k end
  local secret = false
  for i = 1, 40 do
    local a = ns.LH.GetAura("player", i, "HELPFUL")
    if not a then break end
    local n = plain(a.name)
    if type(n) ~= "string" then
      secret = true
    elseif byName[n] then
      local src = plain(a.sourceUnit)
      if src == nil or src == "player" then return { active = byName[n] } end
    end
  end
  if secret then return nil end
  -- FIX 1.4.7: im Kampf keine Aura gefunden = vermutlich nur nicht lesbar
  if not ns.BannTon.Readable("player") then return nil end
  return { active = nil }
end

-- Eigenen Segen im Kampf gewirkt: Das Spiel zeigt dem Addon den neuen Buff
-- nicht. Darum merken, dass er drauf ist (ohne Restzeit), sonst leuchtete er
-- nach Ablauf des alten. Grosse Segen gelten fuer die ganze Klasse.
function ns.NoteOwnBless(target, spellID)
  local n = type(spellID) == "number" and SpellNameByID(spellID)
  local k = n and BlessNames()[n]
  if not k then return end
  local greater = n == ActionName(ACTION_BY_KEY["g" .. k])
  local cls
  for _, u in ipairs(UNITS) do
    if UnitKey(u) == target then cls = plain(select(2, UnitClass(u))) end
  end
  for _, u in ipairs(UNITS) do
    if plain(UnitExists(u)) and (UnitKey(u) == target or (greater and cls and plain(select(2, UnitClass(u))) == cls)) then
      local st = {}
      for key, e in pairs(blessState[u] or {}) do if not e.mine then st[key] = e end end
      st[k] = { mine = true }
      blessState[u] = st
    end
  end
end

-- FIX 1.4.7: Im (Boss-)Kampf liefert WoW Forever oft nur einen Teil der Buffs.
-- Dann gilt: Was vorher da war, bleibt bis zum gemerkten Ablauf stehen.
local function MergeBless(old, new, u)
  if type(new) ~= "table" or type(old) ~= "table" or ns.BannTon.Readable(u) then return new end
  if plain(try(UnitIsDeadOrGhost, u)) then return new end
  local now = GetTime()
  for k, e in pairs(old) do
    if new[k] == nil and (e.ex == nil or e.ex > now) then new[k] = e end
  end
  return new
end

local function UpdateAuraState()
  local ok, res = pcall(ScanAura)
  if not ok then return end
  -- im Kampf keine Aura gefunden: letzten Stand behalten (ausser nach dem Tod)
  if res and not res.active and not ns.BannTon.Readable("player") and auraState and auraState.active
     and not plain(try(UnitIsDeadOrGhost, "player")) then
    res = nil
  end
  if res then
    auraState = res
    if res.active and res.active ~= lastAuraActive then HeilHelferDB.auraChoice = res.active end
    lastAuraActive = res.active
  elseif auraState == nil then
    auraState = false
  end
end

local function WantedAura()
  local c = HeilHelferDB.auraChoice
  if c and AuraKnown(c) then return c end
  for _, k in ipairs(AURA_KEYS) do
    if AuraKnown(k) then return k end
  end
  return nil
end

local function BindAura(b)
  if InCombatLockdown() then HH.pending = true return end
  local want = WantedAura()
  local active = auraState and auraState.active
  local key = (want and want ~= active) and want or nil
  b.boundAura = key or false
  if key then
    b:SetAttribute("type1", "macro")
    b:SetAttribute("macrotext1", "/cast " .. AuraCastName(AURAS[key]))
  else
    b:SetAttribute("type1", nil)
  end
end

local function ShowAuraTip(b)
  if not HeilHelferDB.tooltip then return end
  GameTooltip:SetOwner(b, "ANCHOR_RIGHT")
  GameTooltip:SetText(T.AURA_TITLE)
  local active = auraState and auraState.active
  if auraState == false then
    GameTooltip:AddLine(T.BLESS_UNKNOWN, 0.7, 0.7, 0.7)
  elseif active then
    GameTooltip:AddLine(T.AURA_ACTIVE:format(AuraShowName(AURAS[active])), 0.6, 1, 0.6)
  else
    GameTooltip:AddLine(T.AURA_NONE, 1, 0.8, 0.2)
  end
  local want = WantedAura()
  if want then
    GameTooltip:AddLine(T.AURA_CHOICE:format(AuraShowName(AURAS[want])), 1, 1, 1)
    GameTooltip:AddLine(" ")
    if want ~= active then GameTooltip:AddLine(T.AURA_L:format(AuraShowName(AURAS[want])), 0.6, 0.8, 1) end
    GameTooltip:AddLine(T.AURA_R, 0.6, 0.8, 1)
  else
    GameTooltip:AddLine(T.NOT_LEARNED, 1, 0.3, 0.3)
  end
  GameTooltip:Show()
end

local function MakeAuraIcon(r)
  local b = CreateFrame("Button", "HeilHelferAuraButton", r, "SecureActionButtonTemplate")
  b:SetSize(20, 20)
  b:RegisterForClicks("AnyUp", "AnyDown")
  b:SetFrameLevel(r.hp:GetFrameLevel() + 3)
  b.glow = b:CreateTexture(nil, "BACKGROUND")
  b.glow:SetPoint("TOPLEFT", -2, 2)
  b.glow:SetPoint("BOTTOMRIGHT", 2, -2)
  b.glow:SetColorTexture(0, 0, 0, 0)
  b.border = b:CreateTexture(nil, "BORDER")
  b.border:SetPoint("TOPLEFT", -1, 1)
  b.border:SetPoint("BOTTOMRIGHT", 1, -1)
  b.border:SetColorTexture(0, 0, 0, 0.7)
  b.icon = b:CreateTexture(nil, "ARTWORK")
  b.icon:SetAllPoints()
  b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  b.icon:SetTexture(AURAS.concentration.tex)
  b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
  b:HookScript("OnEnter", function(self) ShowAuraTip(self) end)
  b:HookScript("OnLeave", function() GameTooltip:Hide() end)
  b:HookScript("OnClick", function(self, button, down)
    if button ~= "RightButton" or down then return end
    if InCombatLockdown() then Print(T.AFTERCOMBAT) return end
    local cur = WantedAura()
    local start = 1
    for k, v in ipairs(AURA_KEYS) do if v == cur then start = k end end
    for step = 1, #AURA_KEYS do
      local k = AURA_KEYS[(start + step - 1) % #AURA_KEYS + 1]
      if AuraKnown(k) then
        HeilHelferDB.auraChoice = k
        Print(T.AURA_SET:format(AuraShowName(AURAS[k])))
        break
      end
    end
    BindAura(self)
    ShowAuraTip(self)
  end)
  return b
end

-- Zeichnet das Aura-Symbol; Rueckgabe true = soll leuchten
local function DrawAura(b)
  if not HeilHelferDB.auraEnabled then return false end
  if testMode then
    b.icon:SetTexture(AuraTex(AURAS.concentration))
    b.icon:SetDesaturated(false)
    b:SetAlpha(1)
    b.glow:SetColorTexture(0, 0, 0, 0)
    b.border:SetColorTexture(0.35, 0.65, 1, 0.8)
    return false
  end
  local active = auraState and auraState.active
  local choice = WantedAura()
  if not InCombatLockdown() and b.boundAura ~= ((choice and choice ~= active) and choice or false) then BindAura(b) end
  local want = active or choice
  if not want then
    b:SetAlpha(0.2)
    b.icon:SetDesaturated(true)
    b.glow:SetColorTexture(0, 0, 0, 0)
    return false
  end
  if not pcall(b.icon.SetTexture, b.icon, AuraTex(AURAS[want])) then b.icon:SetTexture(AURAS[want].tex) end
  if not auraState then
    b.icon:SetDesaturated(true)
    b:SetAlpha(0.4)
    b.glow:SetColorTexture(0, 0, 0, 0)
    b.border:SetColorTexture(0, 0, 0, 0.7)
    return false
  elseif active then
    b.icon:SetDesaturated(false)
    b:SetAlpha(1)
    b.glow:SetColorTexture(0, 0, 0, 0)
    b.border:SetColorTexture(0.35, 0.65, 1, 0.8)
    return false
  end
  local p = 0.55 + 0.45 * math.sin(GetTime() * 5)
  b.icon:SetDesaturated(true)
  b:SetAlpha(1)
  b.glow:SetColorTexture(1, 0.82, 0.25, 0.85 * p)
  b.border:SetColorTexture(1, 0.82, 0.25, 1)
  return true
end

local function BuildRow(i, unit)
  local r = CreateFrame("Button", "HeilHelferRow" .. i, bar, "SecureUnitButtonTemplate")
  r:SetAttribute("unit", unit)
  r:RegisterForClicks("AnyUp", "AnyDown")
  r.unit, r.index = unit, i

  -- Hintergrund und Rahmen nur hinter dem Balken-Bereich (nicht hinter den Läutern-Symbolen)
  r.bg = r:CreateTexture(nil, "BACKGROUND")
  r.bg:SetPoint("TOPLEFT")
  r.bg:SetSize(HeilHelferDB.width, ROW_H)
  r.bg:SetColorTexture(1, 1, 1, 0.04)

  -- feine 1-px-Umrandung (Aggro rot, wenig Leben gelb) und Akzentstreifen links
  r.outline = {}
  for _, e in ipairs({ { "TOPLEFT", "TOPRIGHT", true }, { "BOTTOMLEFT", "BOTTOMRIGHT", true },
                       { "TOPLEFT", "BOTTOMLEFT", false }, { "TOPRIGHT", "BOTTOMRIGHT", false } }) do
    local t = r:CreateTexture(nil, "BORDER")
    t:SetPoint(e[1], r.bg, e[1])
    t:SetPoint(e[2], r.bg, e[2])
    if e[3] then t:SetHeight(1) else t:SetWidth(1) end
    t:SetColorTexture(1, 1, 1, 0.06)
    r.outline[#r.outline + 1] = t
  end
  r.strip = r:CreateTexture(nil, "OVERLAY")
  r.strip:SetPoint("TOPLEFT", r.bg, "TOPLEFT")
  r.strip:SetPoint("BOTTOMLEFT", r.bg, "BOTTOMLEFT")
  r.strip:SetWidth(3)
  r.strip:SetColorTexture(1, 0.8, 0.1, 0)

  r.hp = CreateFrame("StatusBar", nil, r)
  r.hp:SetPoint("TOPLEFT", r, "TOPLEFT", 5, -3)
  r.hp:SetSize(HeilHelferDB.width - 8, HP_H)
  r.hp:SetStatusBarTexture(FLAT)
  r.hp:SetMinMaxValues(0, 1)
  r.hp:SetValue(1)
  r.hpbg = r.hp:CreateTexture(nil, "BACKGROUND")
  r.hpbg:SetAllPoints()
  r.hpbg:SetColorTexture(0.12, 0.13, 0.15, 0.95)

  r.mana = CreateFrame("StatusBar", nil, r)
  r.mana:SetPoint("TOPLEFT", r.hp, "BOTTOMLEFT", 0, -2)
  r.mana:SetPoint("TOPRIGHT", r.hp, "BOTTOMRIGHT", 0, -2)
  r.mana:SetHeight(9) -- 1.4.7: dicker, mit Prozent
  r.mana:SetStatusBarTexture(FLAT)
  r.mana:SetStatusBarColor(0.30, 0.55, 1)
  r.mana:SetMinMaxValues(0, 1)
  r.mana:SetValue(1)
  r.manabg = r.mana:CreateTexture(nil, "BACKGROUND")
  r.manabg:SetAllPoints()
  r.manabg:SetColorTexture(0.10, 0.12, 0.18, 0.9)
  r.manapct = r.mana:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  r.manapct:SetPoint("RIGHT", r.mana, "RIGHT", -4, 0)
  r.manapct:SetJustifyH("RIGHT")
  pcall(r.manapct.SetFont, r.manapct, STANDARD_TEXT_FONT, 9, "OUTLINE")
  r.manapct:SetTextColor(0.85, 0.92, 1)

  r.name = r.hp:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  r.name:SetPoint("LEFT", r.hp, "LEFT", 6, 0)
  r.name:SetJustifyH("LEFT")
  pcall(r.name.SetFont, r.name, STANDARD_TEXT_FONT, 12, "")
  r.name:SetShadowColor(0, 0, 0, 0.9)
  r.name:SetShadowOffset(1, -1)

  r.pct = r.hp:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  r.pct:SetPoint("RIGHT", r.hp, "RIGHT", -6, 0)
  r.pct:SetJustifyH("RIGHT")
  pcall(r.pct.SetFont, r.pct, STANDARD_TEXT_FONT, 11, "")
  r.pct:SetShadowColor(0, 0, 0, 0.9)
  r.pct:SetShadowOffset(1, -1)
  r.name:SetPoint("RIGHT", r.pct, "LEFT", -4, 0)
  -- NEU 1.4.8: eingehende Heilung (Name und Prozent liegen darueber)
  r.inc = MakeIncBars(r.hp, { r.name, r.pct })
  -- Zahl der eingehenden Heilung: hervorgehoben ueber dem Namen
  AddIncText(r.inc, r.hp, 13, 44)

  -- Läutern-Modul: zwei klickbare Symbole rechts neben dem Balken
  local LH = ns.LH
  r.disp = LH.MakeIcon(r, "HeilHelferRow" .. i .. "Disp", LH.TEX.purify)
  r.disp.unit, r.disp.kind = unit, "disp"
  r.move = LH.MakeIcon(r, "HeilHelferRow" .. i .. "Move", LH.TEX.freedom)
  r.move.unit, r.move.kind = unit, "move"
  -- Symbole genau so hoch wie der Balken-Bereich: 32 px Symbol + 2 px Leuchtrand
  -- oben und unten = 36 px, wie die Zeile mit Lebens- und Manabalken
  local isz = ROW_H - 4
  for _, b in ipairs({ r.disp, r.move }) do
    b:SetSize(isz, isz)
    b.border:ClearAllPoints()
    b.border:SetPoint("TOPLEFT", -1, 1)
    b.border:SetPoint("BOTTOMRIGHT", 1, -1)
    b.glow:ClearAllPoints()
    b.glow:SetPoint("TOPLEFT", -2, 2)
    b.glow:SetPoint("BOTTOMRIGHT", 2, -2)
  end
  r.move:SetPoint("LEFT", r.disp, "RIGHT", 5, 0)
  -- NEU: Aura-Container unter dem Laeutern-Symbol (zeigt Debuffs auch im Kampf)
  LH.AttachAuraBox(r.disp, unit)

  -- NEU 1.4.6: Segen-Symbol
  r.bless = MakeBlessIcon(r, "HeilHelferRow" .. i .. "Bless")
  r.bless.unit = unit

  -- NEU 1.4.6: Aura-Symbol in deiner eigenen Zeile, links im Lebensbalken
  if unit == "player" then
    r.aura = MakeAuraIcon(r)
    r.aura:SetPoint("LEFT", r.hp, "LEFT", 3, 0)
    r.aura:SetFrameLevel(r.hp:GetFrameLevel() + 5) -- ueber der Heilungs-Vorhersage
  end
  r.bless:SetSize(isz, isz)

  r:HookScript("PreClick", NoteClick) -- NEU 1.4.8: Ziel fuer die eigene Heil-Vorhersage
  r:HookScript("OnEnter", ShowRowTip)
  r:HookScript("OnLeave", function() GameTooltip:Hide() end)
  return r
end

local function Build()
  bar = CreateFrame("Frame", "HeilHelferBar", UIParent)
  bar:SetSize(HeilHelferDB.width, #UNITS * (ROW_H + 4))
  bar:SetMovable(true)
  bar:SetClampedToScreen(true)
  RestorePos(bar, "barPos", "LEFT", 40, 0)

  -- Rahmen um die ganze Anzeige (eigenes, ungeschuetztes Fenster: darf sich auch
  -- im Kampf an die Zahl der sichtbaren Zeilen anpassen). Modernes, flaches Design.
  handle = CreateFrame("Frame", "HeilHelferFrame", UIParent)
  handle:SetFrameStrata(bar:GetFrameStrata())
  handle:SetFrameLevel(math.max(0, bar:GetFrameLevel() - 1))

  handle.decor = {}
  local function Tex(layer, r, g, b, a, sub)
    local t = handle:CreateTexture(nil, layer, nil, sub)
    t:SetColorTexture(r, g, b, a)
    handle.decor[#handle.decor + 1] = t
    return t
  end
  -- weicher Schatten (drei Lagen nach aussen)
  for k = 3, 1, -1 do
    local sh = Tex("BACKGROUND", 0, 0, 0, 0.12, -8 + k)
    sh:SetPoint("TOPLEFT", -k * 2, k * 2)
    sh:SetPoint("BOTTOMRIGHT", k * 2, -k * 2 - 1)
  end
  -- Panel
  handle.bg = Tex("BACKGROUND", 0.06, 0.07, 0.09, 0.90, 0)
  handle.bg:SetAllPoints()
  -- feine helle Umrandung
  for _, e in ipairs({ { "TOPLEFT", "TOPRIGHT", true }, { "BOTTOMLEFT", "BOTTOMRIGHT", true },
                       { "TOPLEFT", "BOTTOMLEFT", false }, { "TOPRIGHT", "BOTTOMRIGHT", false } }) do
    local t = Tex("BORDER", 1, 1, 1, 0.08)
    t:SetPoint(e[1])
    t:SetPoint(e[2])
    if e[3] then t:SetHeight(1) else t:SetWidth(1) end
  end

  -- Titel: kleiner Schriftzug mit Akzentstrich, darunter eine feine Trennlinie
  handle.title = CreateFrame("Frame", nil, handle)
  handle.title:SetPoint("TOPLEFT", 1, -1)
  handle.title:SetPoint("TOPRIGHT", -1, -1)
  handle.title:SetHeight(TITLE_H)
  local acc = handle.title:CreateTexture(nil, "ARTWORK")
  acc:SetSize(3, 10)
  acc:SetPoint("LEFT", PADDING - 1, 0)
  acc:SetColorTexture(ACCENT[1], ACCENT[2], ACCENT[3], 1)
  handle.ttxt = handle.title:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  handle.ttxt:SetPoint("LEFT", acc, "RIGHT", 6, 0)
  pcall(handle.ttxt.SetFont, handle.ttxt, STANDARD_TEXT_FONT, 10, "")
  handle.ttxt:SetTextColor(0.85, 0.88, 0.95)
  handle.ttxt:SetText(IS_DE and "HEIL-HELFER" or "PALADIN HEALER")
  handle.hint = handle.title:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  handle.hint:SetPoint("RIGHT", -PADDING, 0)
  pcall(handle.hint.SetFont, handle.hint, STANDARD_TEXT_FONT, 9, "")
  handle.hint:SetTextColor(0.55, 0.60, 0.70)
  local line = handle.title:CreateTexture(nil, "ARTWORK")
  line:SetPoint("BOTTOMLEFT", PADDING - 1, 0)
  line:SetPoint("BOTTOMRIGHT", -PADDING + 1, 0)
  line:SetHeight(1)
  line:SetColorTexture(1, 1, 1, 0.07)

  handle.title:EnableMouse(true)
  handle.title:RegisterForDrag("LeftButton")
  handle.title:SetScript("OnDragStart", function()
    if not HeilHelferDB.locked and not InCombatLockdown() then bar:StartMoving() end
  end)
  handle.title:SetScript("OnDragStop", function()
    bar:StopMovingOrSizing()
    SavePos(bar, "barPos")
  end)
  handle.title:SetScript("OnMouseUp", function(_, btn)
    if btn == "RightButton" and HeilHelferOpenOptions then HeilHelferOpenOptions() end
  end)

  for i, unit in ipairs(UNITS) do rows[i] = BuildRow(i, unit) end

  -- Grosse Warnung in der Bildschirmmitte
  warnFrame = CreateFrame("Frame", "HeilHelferWarn", UIParent)
  warnFrame:SetSize(340, 70)
  warnFrame:SetMovable(true)
  warnFrame:SetClampedToScreen(true)
  RestorePos(warnFrame, "warnPos", "CENTER", 0, 110)
  warnFrame.bg = warnFrame:CreateTexture(nil, "BACKGROUND")
  warnFrame.bg:SetAllPoints()
  warnFrame.bg:SetColorTexture(0.06, 0.07, 0.09, 0.75)
  warnFrame.hint = warnFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  warnFrame.hint:SetPoint("BOTTOM", warnFrame, "TOP", 0, 4)
  warnFrame.hint:SetText(T.DRAGWARN)
  warnFrame.text = warnFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
  warnFrame.text:SetPoint("CENTER")
  pcall(warnFrame.text.SetFont, warnFrame.text, STANDARD_TEXT_FONT, 22, "OUTLINE")
  warnFrame.text:SetTextColor(1, 0.85, 0.2)
  warnFrame.text:SetText("")
  warnFrame:RegisterForDrag("LeftButton")
  warnFrame:SetScript("OnDragStart", function(self) self:StartMoving() end)
  warnFrame:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    SavePos(self, "warnPos")
  end)

  bar.err = bar:CreateFontString(nil, "OVERLAY", "GameFontRedSmall")
  bar.err:SetPoint("TOPLEFT", bar, "BOTTOMLEFT", 0, -4)
  bar.err:SetWidth(400)
  bar.err:SetJustifyH("LEFT")
  bar.err:SetText("")

  -- NEU 1.4.4: Knopf "Naechsten Toten wiederbeleben" (eigenes, verschiebbares Fenster)
  resBtn = CreateFrame("Button", "HeilHelferResButton", UIParent, "SecureActionButtonTemplate")
  resBtn:SetSize(200, 26)
  resBtn:SetMovable(true)
  resBtn:SetClampedToScreen(true)
  resBtn:RegisterForClicks("AnyUp", "AnyDown")
  RestorePos(resBtn, "resPos", "CENTER", 0, 40)
  local rb = resBtn:CreateTexture(nil, "BACKGROUND")
  rb:SetAllPoints()
  rb:SetColorTexture(0.06, 0.07, 0.09, 0.9)
  for _, e in ipairs({ { "TOPLEFT", "TOPRIGHT", true }, { "BOTTOMLEFT", "BOTTOMRIGHT", true },
                       { "TOPLEFT", "BOTTOMLEFT", false }, { "TOPRIGHT", "BOTTOMRIGHT", false } }) do
    local t = resBtn:CreateTexture(nil, "BORDER")
    t:SetPoint(e[1]); t:SetPoint(e[2])
    if e[3] then t:SetHeight(1) else t:SetWidth(1) end
    t:SetColorTexture(1, 0.82, 0.3, 0.7)
  end
  resBtn.icon = resBtn:CreateTexture(nil, "ARTWORK")
  resBtn.icon:SetSize(22, 22)
  resBtn.icon:SetPoint("LEFT", 2, 0)
  resBtn.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  resBtn.icon:SetTexture("Interface\\Icons\\Spell_Holy_Resurrection")
  resBtn.text = resBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  resBtn.text:SetPoint("LEFT", resBtn.icon, "RIGHT", 6, 0)
  resBtn.text:SetPoint("RIGHT", -6, 0)
  resBtn.text:SetJustifyH("LEFT")
  pcall(resBtn.text.SetFont, resBtn.text, STANDARD_TEXT_FONT, 12, "")
  resBtn.hint = resBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  resBtn.hint:SetPoint("BOTTOM", resBtn, "TOP", 0, 3)
  resBtn.hint:SetText(T.RES_DRAG)
  resBtn:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
  resBtn:RegisterForDrag("LeftButton")
  resBtn:SetScript("OnDragStart", function(self)
    if not HeilHelferDB.locked and not InCombatLockdown() then self:StartMoving() end
  end)
  resBtn:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    SavePos(self, "resPos")
  end)
  resBtn:HookScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(T.SEC_RES)
    GameTooltip:AddLine(T.RES_TIP, 1, 1, 1, true)
    GameTooltip:Show()
  end)
  resBtn:HookScript("OnLeave", function() GameTooltip:Hide() end)
  resBtn:Hide()
end

local function ShowError(where, err)
  local msg = "Heil-Helfer Fehler (" .. where .. "): " .. tostring(err)
  if bar and bar.err then bar.err:SetText(msg) end
  Print("|cffff5555" .. msg .. "|r")
end

------------------------------------------------------------
-- Belegung, Sichtbarkeit, Groesse (nur ausserhalb des Kampfes)
------------------------------------------------------------
-- NEU 1.4.4: Was ein Klick auf eine Person tut.
-- Gibt typ, makrotext zurueck. "u" ist die Einheit, z. B. "party1" oder "mouseover".
-- Mit "Klick auf Tote wirkt Erlösung" wird jeder Heil-/Segenszauber zu
-- "/cast [@u,dead] Erlösung; [@u] Zauber" – tote Spieler werden also mit
-- demselben Klick wiederbelebt, ohne sie vorher anzuwaehlen.
local function ClickAction(a, u)
  if not a or a.key == "none" then return nil, nil end
  if a.key == "target" then return "target", nil end
  if a.key == "assist" then return "macro", "/assist [@" .. u .. "]" end
  if a.key == "menu" then return "togglemenu", nil end
  local name = ActionName(a)
  local res = ACTION_BY_KEY.redemption
  if HeilHelferDB.autoRes and a.key ~= "redemption" and Knows(res.id, ActionName(res)) then
    return "macro", "/cast [@" .. u .. ",dead] " .. ActionName(res) .. "; [@" .. u .. "] " .. name
  end
  return "macro", "/cast [@" .. u .. "] " .. name
end

local function UpdateAttributes()
  if InCombatLockdown() then HH.pending = true return end
  for _, r in ipairs(rows) do
    local u = r.unit
    for _, s in ipairs(SLOTS) do
      local a = ACTION_BY_KEY[HeilHelferDB.bind[s.key]] or ACTION_BY_KEY.none
      local tk, mk = s.mod .. "type" .. s.btn, s.mod .. "macrotext" .. s.btn
      local ty, mt = ClickAction(a, u)
      r:SetAttribute(tk, ty)
      r:SetAttribute(mk, mt)
    end

    -- Läutern-Modul: Linksklick bannen, Rechtsklick Segen der Freiheit
    local LH = ns.LH
    LH.RefreshCache()
    if LH.cache.disp then
      r.disp:SetAttribute("type1", "macro")
      r.disp:SetAttribute("macrotext1", "/cast [@" .. u .. "] " .. LH.cache.disp)
    else
      r.disp:SetAttribute("type1", nil)
      r.disp:SetAttribute("macrotext1", nil)
    end
    r.disp:SetAttribute("type2", "macro")
    r.disp:SetAttribute("macrotext2", "/cast [@" .. u .. "] " .. LH.SPELL.freedom)
    r.move:SetAttribute("type", "macro")
    r.move:SetAttribute("macrotext", "/cast [@" .. u .. "] " .. LH.SPELL.freedom)
    -- Segen: passend zur Person (Name kann sich mit der Gruppe aendern)
    BindBless(r.bless, u, WantedBless(u, blessState[u] or nil))
    if r.aura then BindAura(r.aura) end
  end
end

-- NEU 1.4.4: naechsten toten Mitspieler suchen und den Knopf darauf richten.
-- Laeuft nur ausserhalb des Kampfes (Erlösung geht im Kampf ohnehin nicht).
local resUnit
local function UpdateResButton()
  if not resBtn or InCombatLockdown() then return end
  local db = HeilHelferDB
  local res = ACTION_BY_KEY.redemption
  local name = ActionName(res)
  local best, far
  if db.resButton and Knows(res.id, name) then
    local units = {}
    if IsInRaid and IsInRaid() then
      for i = 1, 40 do units[#units + 1] = "raid" .. i end
    else
      for i = 1, 4 do units[#units + 1] = "party" .. i end
    end
    for _, u in ipairs(units) do
      if plain(UnitExists(u)) and not plain(try(UnitIsUnit, u, "player"))
        and plain(try(UnitIsDead, u)) and not plain(try(UnitIsGhost, u))
        and plain(try(UnitIsConnected, u)) ~= false then
        if SpellInRange(name, u) ~= false then best = u break end
        far = far or u
      end
    end
    best = best or far
  end
  if best ~= resUnit then
    resUnit = best
    resBtn:SetAttribute("type", best and "spell" or nil)
    resBtn:SetAttribute("spell", best and name or nil)
    resBtn:SetAttribute("unit", best)
  end
  if best then
    local n = plain(try(UnitName, best))
    resBtn.text:SetText(T.RES_BTN:format(type(n) == "string" and n or best))
    resBtn:SetAlpha(SpellInRange(name, best) == false and 0.5 or 1)
    resBtn:Show()
  elseif db.resButton and not db.locked then
    resBtn.text:SetText(T.RES_NONE)  -- zum Verschieben sichtbar, solange entsperrt
    resBtn:SetAlpha(0.5)
    resBtn:Show()
  else
    resBtn:Hide()
  end
end

local function ApplyLayout()
  if InCombatLockdown() then HH.pending = true return end
  local db = HeilHelferDB
  local nIcons = (db.lhEnabled and 2 or 0) + (db.blessEnabled and 1 or 0)
  local extra = (nIcons > 0) and (nIcons * (ROW_H - 4) + (nIcons - 1) * 5 + 8) or 0
  bar:SetWidth(db.width + extra)
  local n = 0
  for i, r in ipairs(rows) do
    local enabled = (i == 1 and db.showSelf) or (i > 1 and db.showParty)
    r:ClearAllPoints()
    r:SetSize(db.width + extra, ROW_H)
    r.bg:SetWidth(db.width)
    r.hp:SetWidth(db.width - 8)
    r.disp:ClearAllPoints()
    r.disp:SetPoint("TOPLEFT", r, "TOPLEFT", db.width + 4, -2)
    r.disp:SetShown(db.lhEnabled)
    r.move:SetShown(db.lhEnabled)
    r.bless:ClearAllPoints()
    if db.lhEnabled then
      r.bless:SetPoint("LEFT", r.move, "RIGHT", 5, 0)
    else
      r.bless:SetPoint("TOPLEFT", r, "TOPLEFT", db.width + 4, -2)
    end
    r.bless:SetShown(db.blessEnabled)
    if r.aura then
      r.aura:SetShown(db.auraEnabled)
      r.name:ClearAllPoints()
      r.name:SetPoint("LEFT", r.hp, "LEFT", db.auraEnabled and 27 or 6, 0)
      r.name:SetPoint("RIGHT", r.pct, "LEFT", -4, 0)
    end
    if enabled then
      n = n + 1
      r:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, -((n - 1) * (ROW_H + 4)))
      if testMode then
        UnregisterUnitWatch(r)
        r:Show()
      else
        RegisterUnitWatch(r)
      end
    else
      UnregisterUnitWatch(r)
      r:Hide()
    end
  end
end

local function ApplyLock()
  local locked = HeilHelferDB.locked
  handle.hint:SetText(locked and "" or (IS_DE and "ziehen zum Verschieben" or "drag to move"))
  handle.lastKey = nil -- Rahmen neu ausrichten
  warnFrame:EnableMouse(not locked)
  warnFrame.hint:SetShown(not locked)
  warnFrame.bg:SetShown(not locked)
  if resBtn then resBtn.hint:SetShown(not locked); pcall(UpdateResButton) end
  if ns.Raid and ns.Raid.ready then pcall(ns.Raid.ApplyLock) end
end

local function ApplyScale()
  if InCombatLockdown() then HH.pending = true return end
  bar:SetScale(HeilHelferDB.scale)
  handle:SetScale(HeilHelferDB.scale)
  handle.lastKey = nil
  warnFrame:SetScale(HeilHelferDB.scale)
  if resBtn then resBtn:SetScale(HeilHelferDB.scale) end
  if ns.Raid and ns.Raid.ready then pcall(ns.Raid.ApplyScale) end
end

local function SetTestMode(on)
  testMode = on and true or false
  local ok, err = pcall(ApplyLayout)
  if not ok then ShowError("Testmodus", err) end
  Print(testMode and T.TEST_MSG_ON or T.TEST_MSG_OFF)
end

------------------------------------------------------------
-- Laufende Aktualisierung
------------------------------------------------------------
local function HealthColor(pct)
  if not pct then return 0.1, 0.8, 0.1 end
  if pct > 0.5 then return (1 - pct) * 2, 0.85, 0.1 end
  return 1, pct * 2 * 0.85, 0.1
end

local function SetBar(sb, cur, max)
  if not pcall(sb.SetMinMaxValues, sb, 0, max or 1) then sb:SetMinMaxValues(0, 1) end
  if not pcall(sb.SetValue, sb, cur or 0) then sb:SetValue(0) end
end

-- Zeichnet eine Zeile und haengt Warnungen {key, pct, text} an "warns" an
local function DrawRow(r, now, warns)
  -- FIX 1.4.8: IsVisible statt IsShown. Im Schlachtzug ist die Gruppenanzeige
  -- ausgeblendet, die Zeilen selbst aber noch "shown". Dadurch kamen die
  -- Warnungen fuer die eigene Gruppe doppelt (Zeile + Raid-Kachel) und haben
  -- andere Spieler aus der Warnung (max. 3 Zeilen) verdraengt.
  if not r:IsVisible() then return end
  local db = HeilHelferDB
  local u, i = r.unit, r.index
  local fake = testMode and TEST[i] or nil
  local exists = plain(UnitExists(u))

  local label = UnitLabel(u, i)
  if exists and not fake then
    if not pcall(r.name.SetText, r.name, (UnitName(u))) then r.name:SetText(label) end
  else
    r.name:SetText(label)
  end

  local _, cls = UnitClass(u)
  cls = plain(cls)
  local cc = cls and RAID_CLASS_COLORS and RAID_CLASS_COLORS[cls]

  local dead, offline, ghost, pct, aggro, far
  local mtype, mcur, mmax
  local hpCur, hpMax

  if fake then
    dead, pct, aggro, far = fake.dead, fake.pct, fake.aggro, fake.far
    SetBar(r.hp, pct, 1)
    pcall(DrawInc, r.inc, nil, 1, dead or not fake.inc, fake.inc)
    hpMax = 4500
    hpCur = math.floor((pct or 0) * hpMax + 0.5)
    mtype = fake.ptype or 0
    if mtype == 0 then mcur, mmax = fake.mana or 0, 1 else mcur, mmax = math.floor((fake.mana or 0) * 100), 100 end
    if not cc then cc = RAID_CLASS_COLORS and RAID_CLASS_COLORS.PALADIN end
  else
    offline = plain(try(UnitIsConnected, u)) == false
    ghost = plain(try(UnitIsGhost, u)) and true or false
    dead = ghost or (plain(try(UnitIsDeadOrGhost, u)) and true or false)
    hpCur, hpMax, pct = ReadHealth(u)
    if dead or offline then SetBar(r.hp, 0, 1) else SetBar(r.hp, hpCur, hpMax) end
    pcall(DrawInc, r.inc, u, hpMax, dead or offline)
    aggro = db.showAggro and HasAggro(u)
    far = db.rangeFade and not InRange(u)
    mtype, mcur, mmax = ReadPower(u)
  end

  -- Farben und Text
  if dead or offline then
    r.hp:SetStatusBarColor(0.35, 0.35, 0.35)
    r.pct:SetText(offline and T.OFFLINE or (ghost and T.GHOST or T.DEAD))
    r.name:SetTextColor(0.6, 0.6, 0.6)
  else
    if db.classColor and cc then
      r.hp:SetStatusBarColor(cc.r * 0.85, cc.g * 0.85, cc.b * 0.85)
    else
      r.hp:SetStatusBarColor(HealthColor(pct))
    end
    r.name:SetTextColor(1, 1, 1)
    SetHealthText(r.pct, hpCur, hpMax, pct, not fake and u or nil)
  end

  -- Ressource (Mana, Wut, Energie, Fokus) in passender Farbe
  if db.showMana and mtype ~= nil and not dead and not offline then
    SetBar(r.mana, mcur, mmax)
    r.mana:SetStatusBarColor(PowerColor(mtype))
    r.mana:SetAlpha(1)
    if db.manaPct then SetPowerText(r.manapct, mtype, mcur, mmax, not fake and u or nil) else r.manapct:SetText("") end
  else
    r.mana:SetAlpha(0.15)
    SetBar(r.mana, 0, 1)
    r.manapct:SetText("")
  end

  -- Reichweite: blass, wenn zu weit weg (nur Grafik, kein geschuetzter Rahmen)
  local a = far and 0.4 or 1
  r.hp:SetAlpha(a)
  r.mana:SetAlpha(r.mana:GetAlpha() * a)

  -- Rahmen: wenig Leben blinkt gelb, Aggro rot
  local low = pct and not dead and not offline and pct * 100 < db.threshold
  -- FIX 1.4.8: Leben geheim (WoW Forever im Kampf)? Dann entscheidet das Spiel
  -- ueber die Kurve, ob der Streifen und die Warnzeile sichtbar sind.
  local secretLow = (exists and not pct and not dead and not offline and not fake) and SecretLowAlpha(u) or nil
  local or_, og, ob, oa = 1, 1, 1, 0.06
  if low or secretLow ~= nil then
    local p = 0.55 + 0.45 * math.sin(now * 7)
    r.strip:SetColorTexture(1, 0.78, 0.15, p)
    if low then or_, og, ob, oa = 1, 0.78, 0.15, 0.7 * p end
  else
    r.strip:SetColorTexture(1, 0.78, 0.15, 0)
  end
  if secretLow == nil or not pcall(r.strip.SetAlpha, r.strip, secretLow) then r.strip:SetAlpha(1) end
  if aggro and not low then or_, og, ob, oa = 1, 0.25, 0.25, 0.9 end
  for _, t in ipairs(r.outline) do t:SetColorTexture(or_, og, ob, oa) end

  if low then
    warns[#warns + 1] = { key = u .. ":heal", kind = "heal", pct = pct, text = T.W_HEAL:format(label, math.floor(pct * 100 + 0.5)) .. (far and T.FAR or "") }
  elseif secretLow ~= nil then
    warns[#warns + 1] = { key = u .. ":heal", kind = "heal", secret = secretLow, unit = u, pct = 1.5, label = label, far = far }
  end

  -- Läutern-Modul
  local LH = ns.LH
  local st = (fake and fake.lh) or lhState[u] or EMPTY
  local dispOn = db.lhEnabled and (LH.cache.disp ~= nil) and (db.poison or db.disease or (db.magic and LH.cache.magic))
  local moveOn = db.lhEnabled and db.move and true or false
  if dead or offline then st = EMPTY end
  pcall(DrawBless, r, now, dead, offline, fake)
  ns.LH.ProcGlow(r.bless, r.bless.wantGlow and r.bless:IsVisible() and not InCombatLockdown())
  if r.aura then
    local okA, glowA = pcall(DrawAura, r.aura)
    ns.LH.ProcGlow(r.aura, okA and glowA and r.aura:IsVisible())
  end
  local s1 = LH.DrawIcon(r.disp, st.disp, LH.cache.disp, LH.cache.disp ~= nil, dispOn, u, st.dispCount)
  local s2 = LH.DrawIcon(r.move, st.move, LH.SPELL.freedom, (LH.cache.freedom or testMode) and true or false, moveOn, u)
  local suffix = { far = T.FAR, cd = T.CD }
  if s1 then warns[#warns + 1] = { key = u .. ":disp", kind = "disp", unit = u, d = st.disp, boss = LH.IsBoss(st.disp), pct = 2, text = T.W_DISP:format(label) .. (suffix[s1] or "") } end
  if s2 then warns[#warns + 1] = { key = u .. ":move", kind = "move", boss = LH.IsBoss(st.move), pct = 2, text = T.W_MOVE:format(label) .. (suffix[s2] or "") } end
end

local lastKeys = {}

-- Rahmen an die sichtbaren Zeilen anpassen (laeuft staendig, auch im Kampf)
local function UpdateFrame()
  local db = HeilHelferDB
  local last
  for _, r in ipairs(rows) do
    if r:IsVisible() then last = r end
  end
  local showTitle = db.showTitle or not db.locked
  local show = last and (db.showFrame or showTitle)
  local key = tostring(last) .. tostring(showTitle) .. tostring(db.showFrame)
  if key == handle.lastKey then return end
  handle.lastKey = key
  if not show then handle:Hide() return end
  local top = PADDING + (showTitle and (TITLE_H - 2) or 0)
  handle:ClearAllPoints()
  handle:SetPoint("TOPLEFT", bar, "TOPLEFT", -PADDING, top)
  handle:SetPoint("BOTTOMRIGHT", last, "BOTTOMRIGHT", PADDING, -PADDING)
  for _, t in ipairs(handle.decor) do t:SetShown(db.showFrame) end
  handle.title:SetShown(showTitle)
  handle:Show()
end

-- Läutern-Modul: Debuffs einer Person neu lesen
local function ScanLH(u)
  lhDirty[u] = nil
  if HeilHelferDB.blessEnabled then
    local ok, res = pcall(ScanBless, u)
    if ok then
      -- im Kampf geheim: letzten lesbaren Stand behalten
      if res then blessState[u] = MergeBless(blessState[u], res, u) elseif blessState[u] == nil then blessState[u] = false end
    end
  end
  if u == "player" and HeilHelferDB.auraEnabled then UpdateAuraState() end
  -- Bei einem Lesefehler (z. B. geheime Werte im Kampf) bleibt der letzte
  -- Stand stehen, wie in 1.4.7 – sonst verschwanden Debuffs im Kampf.
  -- Der Fehler wird fuer /hh debuffs gemerkt.
  if HeilHelferDB.lhEnabled then
    local ok, st = pcall(ns.LH.ScanUnit, u)
    if ok then lhState[u] = st else lhErr = tostring(st) end
  else
    lhState[u] = EMPTY
  end
end


-- NEU: Warnton je Art (Idee aus WeakAuras). kind: "heal", "disp" oder "move"
local SOUND_BY_KIND = { heal = "RAID_WARNING", disp = "READY_CHECK", move = "ALARM_CLOCK_WARNING_3" }
local function PlayWarnSound(kinds, byType)
  if not (PlaySound and SOUNDKIT) then return end
  local id = SOUNDKIT.RAID_WARNING
  if byType then
    for _, k in ipairs({ "heal", "disp", "move" }) do
      if kinds[k] then id = SOUNDKIT[SOUND_BY_KIND[k]] or id break end
    end
  end
  if id then ns.BannTon.Play(id, HeilHelferDB.volume, kinds.disp and not kinds.heal) end
end

-- NEU 1.4.8: Zeilen fuer "wenig Leben", wenn das Spiel das Leben geheim haelt
local SECRET_LINES = 5
local function SecretLine(k)
  warnFrame.sec = warnFrame.sec or {}
  local fs = warnFrame.sec[k]
  if fs then return fs end
  fs = warnFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  pcall(fs.SetFont, fs, STANDARD_TEXT_FONT, 18, "OUTLINE")
  fs:SetTextColor(1, 0.85, 0.2)
  if k == 1 then
    fs:SetPoint("TOP", warnFrame.text, "BOTTOM", 0, -2)
  else
    fs:SetPoint("TOP", warnFrame.sec[k - 1], "BOTTOM", 0, -1)
  end
  warnFrame.sec[k] = fs
  return fs
end

local function DrawSecretWarns(list)
  local n = math.min(SECRET_LINES, #list)
  for k = 1, n do
    local w, fs = list[k], SecretLine(k)
    local label = tostring(w.label or "?"):gsub("%%", "%%%%")
    local fmt = T.W_HEAL:gsub("%%s", function() return label end)
    local suffix = (w.far and T.FAR or ""):gsub("%%", "%%%%")
    local sp = CurveConstants and CurveConstants.ScaleTo100 and try(UnitHealthPercent, w.unit, true, CurveConstants.ScaleTo100)
    local ok = sp ~= nil and pcall(fs.SetFormattedText, fs, fmt:gsub("%%d", "%%.0f") .. suffix, sp)
    if not ok then fs:SetText((T.W_HEAL:gsub("%s*%%d%%%%", "")):format(w.label or "?") .. (w.far and T.FAR or "")) end
    if not pcall(fs.SetAlpha, fs, w.secret) then fs:SetAlpha(0) end
    fs:Show()
  end
  if warnFrame.sec then
    for k = n + 1, #warnFrame.sec do warnFrame.sec[k]:Hide() end
  end
end

-- NEU 1.4.13: Bann-Warnung im Kampf. Das Addon sieht die meisten Debuffs im
-- Kampf nicht mehr; die Zeilen "LÄUTERN: Name" zeigt dann das Spiel selbst
-- (Aura-Container, siehe Laeutern.lua). Fuer Personen, bei denen das Addon
-- den Debuff doch lesen kann, bleibt die normale Warnzeile (keine doppelte).
local warnNames = {}
local function DrawCombatDispWarns(now, plainW)
  local db, LH = HeilHelferDB, ns.LH
  if not LH.UpdateWarnBoxes then return end
  -- unter der letzten sichtbaren Warnzeile anfangen
  local anchor = warnFrame.text
  if warnFrame.sec then
    for k = #warnFrame.sec, 1, -1 do
      if warnFrame.sec[k]:IsShown() then anchor = warnFrame.sec[k] break end
    end
  end
  local labels, suppress = {}, {}
  for k, u in ipairs(LH.WARN_UNITS) do
    local n = plain(try(UnitName, u))
    if type(n) == "string" and n ~= "" then warnNames[u] = n end
    if not plain(UnitExists(u)) and not InCombatLockdown() then warnNames[u] = nil end
    local label = warnNames[u] or (u == "player" and T.ME or T.PARTY:format(k - 1))
    labels[u] = T.W_DISP:format(label)
    -- wie die normale Warnung: nur fuer angezeigte Personen
    if (u == "player" and not db.showSelf) or (u ~= "player" and not db.showParty) then suppress[u] = true end
    for _, w in ipairs(plainW) do
      if w.kind == "disp" and w.unit and (w.unit == u or plain(try(UnitIsUnit, w.unit, u))) then
        suppress[u] = true
        break
      end
    end
  end
  local enabled = db.warn and db.lhEnabled and (LH.cache.disp ~= nil) and not testMode
  LH.UpdateWarnBoxes(warnFrame, anchor, { enabled = enabled and true or false, labels = labels,
    suppress = suppress, alpha = 0.7 + 0.3 * math.sin(now * 6) })
end

-- Bann-Ton: Das Spiel spielt ihn selbst (siehe Bannton.lua)
local function BannExtraIDs() return (select(2, ns.LH.DispCandidates())) end
local function UpdateBannTon()
  local db, LH = HeilHelferDB, ns.LH
  local units = {}
  for _, u in ipairs(LH.WARN_UNITS) do
    if (u == "player" and db.showSelf) or (u ~= "player" and db.showParty) then units[#units + 1] = u end
  end
  -- Bereitschafts-Ton bzw. Raid-Warnung, wie in PlayWarnSound
  ns.BannTon.Update(db.warn and db.sound and db.lhEnabled and LH.cache.disp ~= nil, (LH.AuraTypes()),
    ns.BannTon.File(db.volume, db.soundByType and 567409 or 567397), units, BannExtraIDs)
end

local function Redraw()
  local now = GetTime()
  pcall(UpdateFrame)
  local warns, firstErr = {}, nil
  for _, r in ipairs(rows) do
    local ok, err = pcall(DrawRow, r, now, warns)
    if not ok and not firstErr then firstErr = err end
  end
  if ns.Raid and ns.Raid.ready then
    local ok, err = pcall(ns.Raid.Draw, now, warns)
    if not ok and not firstErr then firstErr = err end
  end
  -- NEU: Boss-Debuffs vor den anderen Bann-Warnungen und rot (Idee aus WeakAuras)
  for _, w in ipairs(warns) do
    if w.boss then w.pct = w.pct - 0.1; w.text = "|cffff5050" .. w.text .. "|r" end
  end
  table.sort(warns, function(x, y) return x.pct < y.pct end)

  local db = HeilHelferDB
  -- FIX 1.4.8: Warnungen mit geheimem Leben bekommen eigene Zeilen, deren
  -- Sichtbarkeit das Spiel selbst setzt (siehe SecretLowAlpha)
  local plainW, secretW = {}, {}
  for _, w in ipairs(warns) do
    if w.secret ~= nil then secretW[#secretW + 1] = w else plainW[#plainW + 1] = w end
  end
  if db.warn and #plainW > 0 then
    local lines = {}
    for k = 1, math.min(3, #plainW) do lines[k] = plainW[k].text end
    if #plainW > 3 then lines[4] = "+" .. (#plainW - 3) end
    warnFrame.text:SetText(table.concat(lines, "\n"))
    warnFrame.text:SetAlpha(0.7 + 0.3 * math.sin(now * 6))
  else
    warnFrame.text:SetText("")
  end
  pcall(DrawSecretWarns, db.warn and secretW or EMPTY)
  local okW, errW = pcall(DrawCombatDispWarns, now, plainW)
  if not okW and not firstErr then firstErr = errW end
  okW, errW = pcall(UpdateBannTon)
  if not okW and not firstErr then firstErr = errW end

  -- Warnton nur fuer lesbare Warnungen (bei geheimen weiss das Addon nicht, ob sie zu sehen sind)
  local keys, isNew, kinds = {}, false, {}
  for _, w in ipairs(plainW) do
    keys[w.key] = true
    -- Bann-Toene spielt das Spiel selbst, wenn sie angemeldet sind (Bannton.lua)
    if not lastKeys[w.key] and not (w.kind == "disp" and ns.BannTon.Covers(w.unit, w.d)) then isNew = true; kinds[w.kind or "heal"] = true end
  end
  if isNew and db.warn and db.sound then PlayWarnSound(kinds, db.soundByType) end
  lastKeys = keys

  if firstErr then error(firstErr, 0) end
end

------------------------------------------------------------
-- Menue
------------------------------------------------------------
local opt
local Sync -- weiter unten festgelegt
local function RefreshOptions() end -- wird beim Bau ersetzt

------------------------------------------------------------
-- NEU: Liste teilen. Export zeigt die ganze Liste als eine Zeile zum
-- Kopieren (z. B. fuer Discord #debuff-liste), Import fuegt so eine Zeile ein.
------------------------------------------------------------
local function ListExportText()
  return "LIST:" .. table.concat(HeilHelferDB.custom or {}, ";")
end

local function ListImport(text)
  text = (text or ""):gsub("^%s*LIST:", "")
  local n = 0
  for entry in text:gmatch("[^;]+") do
    if ns.LH.AddCustom(entry, true) then n = n + 1 end
  end
  Print(T.IMPORTED:format(n))
  if opt and opt:IsShown() then RefreshOptions() end
end

StaticPopupDialogs["HEILHELFER_LISTEXPORT"] = {
  text = "", button1 = CLOSE or "OK", hasEditBox = true, editBoxWidth = 340, maxLetters = 0,
  OnShow = function(self)
    local eb = self.editBox or self.EditBox
    if eb then eb:SetText(ListExportText()); eb:HighlightText(); eb:SetFocus() end
  end,
  EditBoxOnEnterPressed = function(self) self:GetParent():Hide() end,
  EditBoxOnEscapePressed = function(self) self:GetParent():Hide() end,
  timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
}
StaticPopupDialogs["HEILHELFER_LISTIMPORT"] = {
  text = "", button1 = OKAY or "OK", button2 = CANCEL or "Cancel", hasEditBox = true, editBoxWidth = 340, maxLetters = 0,
  OnShow = function(self)
    local eb = self.editBox or self.EditBox
    if eb then eb:SetText(""); eb:SetFocus() end
  end,
  OnAccept = function(self)
    local eb = self.editBox or self.EditBox
    if eb then ListImport(eb:GetText()) end
  end,
  EditBoxOnEnterPressed = function(self)
    local parent = self:GetParent()
    ListImport(self:GetText())
    parent:Hide()
  end,
  EditBoxOnEscapePressed = function(self) self:GetParent():Hide() end,
  timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
}

local function ShowListExport()
  StaticPopupDialogs["HEILHELFER_LISTEXPORT"].text = T.EXPORT_POPUP
  StaticPopup_Show("HEILHELFER_LISTEXPORT")
end

local function ShowListImport()
  StaticPopupDialogs["HEILHELFER_LISTIMPORT"].text = T.IMPORT_POPUP
  StaticPopup_Show("HEILHELFER_LISTIMPORT")
end

local function BuildOptions()
  opt = CreateFrame("Frame", "HeilHelferOptions", UIParent)
  opt:SetSize(830, 866)
  opt:SetPoint("CENTER")
  opt:SetFrameStrata("DIALOG")
  opt:SetMovable(true)
  opt:EnableMouse(true)
  opt:SetClampedToScreen(true)
  opt:Hide()
  if UISpecialFrames then table.insert(UISpecialFrames, "HeilHelferOptions") end

  local bg = opt:CreateTexture(nil, "BACKGROUND")
  bg:SetAllPoints()
  bg:SetColorTexture(0.06, 0.07, 0.09, 0.96)

  local title = CreateFrame("Frame", nil, opt)
  title:SetPoint("TOPLEFT")
  title:SetPoint("TOPRIGHT")
  title:SetHeight(26)
  local ttex = title:CreateTexture(nil, "BACKGROUND")
  ttex:SetAllPoints()
  ttex:SetColorTexture(0.10, 0.12, 0.16, 1)
  local tacc = title:CreateTexture(nil, "ARTWORK")
  tacc:SetPoint("BOTTOMLEFT")
  tacc:SetPoint("BOTTOMRIGHT")
  tacc:SetHeight(1)
  tacc:SetColorTexture(ACCENT[1], ACCENT[2], ACCENT[3], 0.8)
  local tfs = title:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  tfs:SetPoint("LEFT", 10, 0)
  tfs:SetText(T.OPT_TITLE .. "  |cffaaaaaav" .. VERSION .. "|r")
  title:EnableMouse(true)
  title:RegisterForDrag("LeftButton")
  title:SetScript("OnDragStart", function() opt:StartMoving() end)
  title:SetScript("OnDragStop", function() opt:StopMovingOrSizing() end)

  local close = CreateFrame("Button", nil, opt, "UIPanelCloseButton")
  close:SetPoint("TOPRIGHT", 2, 2)

  local checks, values, binds = {}, {}, {}
  local y, cx = -36, 0

  local function Header(text)
    local fs = opt:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    fs:SetPoint("TOPLEFT", cx + 14, y)
    fs:SetText(text)
    y = y - 20
  end

  local function Check(key, onChange)
    local cb = CreateFrame("CheckButton", nil, opt, "UICheckButtonTemplate")
    cb:SetSize(24, 24)
    cb:SetPoint("TOPLEFT", cx + 18, y)
    local fs = cb:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    fs:SetPoint("LEFT", cb, "RIGHT", 4, 1)
    fs:SetWidth(360)
    fs:SetJustifyH("LEFT")
    fs:SetText(T["O_" .. key])
    cb:SetScript("OnClick", function(self)
      HeilHelferDB[key] = self:GetChecked() and true or false
      if onChange then
        if InCombatLockdown() then Print(T.AFTERCOMBAT) end
        local ok, err = pcall(onChange)
        if not ok then ShowError("Menü", err) end
      end
    end)
    cb.key = key
    checks[#checks + 1] = cb
    y = y - 24
  end

  -- Zahlenwert mit - / + Knoepfen
  local function Stepper(label, key, step, minV, maxV, fmt, onChange)
    local fs = opt:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    fs:SetPoint("TOPLEFT", cx + 22, y - 5)
    fs:SetText(label)
    local val = opt:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    val:SetPoint("TOPLEFT", cx + 130, y - 5)
    local function Btn(txt, delta, x)
      local b = CreateFrame("Button", nil, opt, "UIPanelButtonTemplate")
      b:SetSize(28, 22)
      b:SetPoint("TOPLEFT", cx + x, y)
      b:SetText(txt)
      b:SetScript("OnClick", function()
        local v = HeilHelferDB[key] + delta
        v = math.floor(v / step + 0.5) * step
        v = math.max(minV, math.min(maxV, v))
        HeilHelferDB[key] = v
        val:SetText(fmt:format(v))
        if onChange then
          if InCombatLockdown() then Print(T.AFTERCOMBAT) end
          local ok, err = pcall(onChange)
          if not ok then ShowError("Menü", err) end
        end
      end)
    end
    Btn("-", -step, 190)
    Btn("+", step, 222)
    values[#values + 1] = function() val:SetText(fmt:format(HeilHelferDB[key])) end
    y = y - 28
  end

  Header(T.SEC_SHOW)
  Check("locked", ApplyLock)
  Check("showFrame", function() handle.lastKey = nil end)
  Check("showTitle", function() handle.lastKey = nil end)
  Check("showSelf", ApplyLayout)
  Check("showParty", ApplyLayout)
  Check("classColor")
  Check("showMana")
  Check("incHeals")
  Check("incText")
  Check("manaPct")
  Check("showAggro")
  Check("rangeFade")
  Check("tooltip")
  y = y - 4
  Stepper(T.SCALE, "scale", 0.1, 0.5, 2, "%.1f", ApplyScale)
  Stepper(T.WIDTH, "width", 20, 120, 320, "%d", ApplyLayout)

  y = y - 4
  Header(T.SEC_ALERT)
  Check("warn")
  Check("sound")
  ns.BannTon.Slider(opt, cx + 22, y, 150, T.VOLUME, T.VOLUME_TIP,
    function() return HeilHelferDB.volume end, function(v) HeilHelferDB.volume = v end,
    function() PlayWarnSound({ disp = true }, HeilHelferDB.soundByType) end)
  y = y - 28
  Stepper(T.THRESH, "threshold", 5, 10, 90, "%d %%")

  y = y - 4
  Header(T.SEC_BIND)
  for _, s in ipairs(SLOTS) do
    local fs = opt:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    fs:SetPoint("TOPLEFT", cx + 22, y - 5)
    fs:SetText(IS_DE and s.de or s.en)
    local b = CreateFrame("Button", nil, opt, "UIPanelButtonTemplate")
    b:SetSize(220, 22)
    b:SetPoint("TOPLEFT", cx + 170, y)
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    local function Label()
      local a = ACTION_BY_KEY[HeilHelferDB.bind[s.key]] or ACTION_BY_KEY.none
      local name = DisplayName(a)
      if a.id and not Knows(a.id, ActionName(a)) then name = "|cff888888" .. name .. "|r" end
      b:SetText(name)
    end
    b:SetScript("OnClick", function(_, mouse)
      local a = ACTION_BY_KEY[HeilHelferDB.bind[s.key]] or ACTION_BY_KEY.none
      local idx = a.index + ((mouse == "RightButton") and -1 or 1)
      if idx > #ACTIONS then idx = 1 elseif idx < 1 then idx = #ACTIONS end
      HeilHelferDB.bind[s.key] = ACTIONS[idx].key
      Label()
      if InCombatLockdown() then Print(T.AFTERCOMBAT) end
      UpdateAttributes()
    end)
    -- Mausrad blaettert schneller durch die (jetzt laengere) Liste
    b:EnableMouseWheel(true)
    b:SetScript("OnMouseWheel", function(self, delta)
      self:GetScript("OnClick")(self, delta > 0 and "RightButton" or "LeftButton")
    end)
    binds[#binds + 1] = Label
    y = y - 26
  end

  -- Rechte Spalte: Läutern-Modul
  cx, y = 415, -36
  local function Dirty() ns.LH.onChange() end
  Header(T.SEC_LH)
  Check("lhEnabled", function() ApplyLayout(); UpdateAttributes(); Dirty() end)
  Check("poison", Dirty)
  Check("disease", Dirty)
  Check("magic", Dirty)
  Check("useCleanse", function() UpdateAttributes(); Dirty() end)
  Check("move", Dirty)
  Check("hideEmpty")
  y = y - 4
  Header(T.SEC_LIST)
  local eb = CreateFrame("EditBox", nil, opt, "InputBoxTemplate")
  eb:SetSize(220, 20)
  eb:SetPoint("TOPLEFT", cx + 26, y)
  eb:SetAutoFocus(false)
  eb:SetMaxLetters(60)
  local listFs = opt:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  local function RefreshList()
    local list = HeilHelferDB.custom
    local lt = ns.LH.CustomListText(list)
    listFs:SetText(lt ~= "" and lt or T.EMPTYLIST)
  end
  local add = CreateFrame("Button", nil, opt, "UIPanelButtonTemplate")
  add:SetSize(110, 22)
  add:SetPoint("LEFT", eb, "RIGHT", 8, 0)
  add:SetText(T.ADD)
  local function DoAdd()
    ns.LH.AddCustom(eb:GetText())
    eb:SetText("")
    eb:ClearFocus()
    RefreshList()
  end
  add:SetScript("OnClick", DoAdd)
  eb:SetScript("OnEnterPressed", DoAdd)
  eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
  y = y - 28
  listFs:SetPoint("TOPLEFT", cx + 22, y)
  listFs:SetWidth(370)
  listFs:SetJustifyH("LEFT")
  y = y - 34
  local clr = CreateFrame("Button", nil, opt, "UIPanelButtonTemplate")
  clr:SetSize(130, 22)
  clr:SetPoint("TOPLEFT", cx + 20, y)
  clr:SetText(T.CLEAR)
  clr:SetScript("OnClick", function()
    HeilHelferDB.custom = {}
    HeilHelferDB.customType, HeilHelferDB.customTypeLabel = {}, {}
    ns.LH.BuildMoveList()
    Dirty()
    RefreshList()
  end)
  -- NEU: Liste teilen
  local exb = CreateFrame("Button", nil, opt, "UIPanelButtonTemplate")
  exb:SetSize(110, 22)
  exb:SetPoint("LEFT", clr, "RIGHT", 6, 0)
  exb:SetText(T.BTN_EXPORT)
  exb:SetScript("OnClick", function() ShowListExport() end)
  local imb = CreateFrame("Button", nil, opt, "UIPanelButtonTemplate")
  imb:SetSize(110, 22)
  imb:SetPoint("LEFT", exb, "RIGHT", 6, 0)
  imb:SetText(T.BTN_IMPORT)
  imb:SetScript("OnClick", function() ShowListImport() end)
  binds[#binds + 1] = RefreshList

  -- Schlachtzug
  y = y - 34
  Header(T.SEC_RAID)
  local MODES = { "auto", "party", "10", "25", "40" }
  local mfs = opt:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  mfs:SetPoint("TOPLEFT", cx + 22, y - 5)
  mfs:SetText(T.RAIDMODE)
  local mb = CreateFrame("Button", nil, opt, "UIPanelButtonTemplate")
  mb:SetSize(180, 22)
  mb:SetPoint("TOPLEFT", cx + 170, y)
  mb:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  local function ModeLabel() mb:SetText(T["RM_" .. (HeilHelferDB.raidMode or "auto")] or "?") end
  mb:SetScript("OnClick", function(_, mouse)
    local idx = 1
    for k, m in ipairs(MODES) do if m == HeilHelferDB.raidMode then idx = k end end
    idx = idx + ((mouse == "RightButton") and -1 or 1)
    if idx > #MODES then idx = 1 elseif idx < 1 then idx = #MODES end
    HeilHelferDB.raidMode = MODES[idx]
    ModeLabel()
    if InCombatLockdown() then Print(T.AFTERCOMBAT) end
    Sync()
  end)
  binds[#binds + 1] = ModeLabel
  y = y - 28
  Check("raidTanks", function() Sync() end)
  local rt = CreateFrame("Button", nil, opt, "UIPanelButtonTemplate")
  rt:SetSize(110, 22)
  rt:SetPoint("TOPLEFT", cx + 20, y - 2)
  rt:SetText(T.RAIDTEST .. " 10")
  rt:SetScript("OnClick", function() SlashCmdList.HEILHELFER("test 10"); RefreshOptions() end)
  local rt2 = CreateFrame("Button", nil, opt, "UIPanelButtonTemplate")
  rt2:SetSize(110, 22)
  rt2:SetPoint("LEFT", rt, "RIGHT", 6, 0)
  rt2:SetText(T.RAIDTEST .. " 25")
  rt2:SetScript("OnClick", function() SlashCmdList.HEILHELFER("test 25"); RefreshOptions() end)
  local rt3 = CreateFrame("Button", nil, opt, "UIPanelButtonTemplate")
  rt3:SetSize(110, 22)
  rt3:SetPoint("LEFT", rt2, "RIGHT", 6, 0)
  rt3:SetText(T.RAIDTEST .. " 40")
  rt3:SetScript("OnClick", function() SlashCmdList.HEILHELFER("test 40"); RefreshOptions() end)

  -- NEU 1.4.4: Wiederbeleben
  y = y - 34
  Header(T.SEC_RES)
  Check("autoRes", function() Sync() end)
  Check("resButton", function() resUnit = false; UpdateResButton() end)

  -- NEU 1.4.6: Segen-Anzeige
  y = y - 4
  Header(T.SEC_BLESS)
  Check("blessEnabled", function() ApplyLayout(); UpdateAttributes() end)
  Check("auraEnabled", function() ApplyLayout(); UpdateAttributes() end)

  -- NEU: Warnton je Art und Proc-Leuchtrahmen
  y = y - 4
  Header(T.SEC_ALERT)
  Check("soundByType")
  Check("procGlow", function()
    for _, r in ipairs(rows) do
      ns.LH.ProcGlow(r.disp, false); ns.LH.ProcGlow(r.move, false); ns.LH.ProcGlow(r.bless, false)
      if r.aura then ns.LH.ProcGlow(r.aura, false) end
    end
  end)

  -- Sprache
  y = y - 8
  local LANGS = { "auto", "de", "en" }
  local lfs = opt:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  lfs:SetPoint("TOPLEFT", cx + 22, y - 5)
  lfs:SetText(T.LANG)
  local lb = CreateFrame("Button", nil, opt, "UIPanelButtonTemplate")
  lb:SetSize(220, 22)
  lb:SetPoint("TOPLEFT", cx + 130, y)
  lb:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  local function LangLabel() lb:SetText(T["LANG_" .. (HeilHelferDB.lang or "auto")] or "?") end
  lb:SetScript("OnClick", function(_, mouse)
    local idx = 1
    for k, v in ipairs(LANGS) do if v == HeilHelferDB.lang then idx = k end end
    idx = idx + ((mouse == "RightButton") and -1 or 1)
    if idx > #LANGS then idx = 1 elseif idx < 1 then idx = #LANGS end
    HeilHelferDB.lang = LANGS[idx]
    LangLabel()
    Print(T.LANG_RELOAD)
  end)
  binds[#binds + 1] = LangLabel
  y = y - 28

  -- NEU 1.4.7: Lebensanzeige (Prozent / Zahlen / beides)
  local HPMODES = { "pct", "num", "both" }
  local hfs = opt:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  hfs:SetPoint("TOPLEFT", cx + 22, y - 5)
  hfs:SetText(T.HPTEXT)
  local hb = CreateFrame("Button", nil, opt, "UIPanelButtonTemplate")
  hb:SetSize(220, 22)
  hb:SetPoint("TOPLEFT", cx + 130, y)
  hb:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  local function HpLabel() hb:SetText(T["HPTEXT_" .. (HeilHelferDB.hpText or "pct")] or "?") end
  hb:SetScript("OnClick", function(_, mouse)
    local idx = 1
    for k, v in ipairs(HPMODES) do if v == HeilHelferDB.hpText then idx = k end end
    idx = idx + ((mouse == "RightButton") and -1 or 1)
    if idx > #HPMODES then idx = 1 elseif idx < 1 then idx = #HPMODES end
    HeilHelferDB.hpText = HPMODES[idx]
    HpLabel()
  end)
  binds[#binds + 1] = HpLabel
  y = y - 28

  local test = CreateFrame("Button", nil, opt, "UIPanelButtonTemplate")
  test:SetSize(180, 24)
  test:SetPoint("BOTTOMLEFT", 20, 16)
  test:SetScript("OnClick", function(self)
    if InCombatLockdown() then Print(T.AFTERCOMBAT) return end
    -- FIX 1.4.4: Laeuft ein Raid-Test, beendet dieser Knopf ihn und zeigt
    -- wieder die normale Gruppenanzeige (vorher blieb man im Raid-Test haengen).
    if ns.Raid.ready and ns.Raid.GetTest() then
      ns.Raid.SetTest(nil)
      if testMode then SetTestMode(false) else Print(T.TEST_MSG_OFF) end
    else
      SetTestMode(not testMode)
    end
    self:SetText((testMode or (ns.Raid.ready and ns.Raid.GetTest())) and T.TEST_OFF or T.TEST_ON)
  end)
  local reset = CreateFrame("Button", nil, opt, "UIPanelButtonTemplate")
  reset:SetSize(180, 24)
  reset:SetPoint("BOTTOMRIGHT", -20, 16)
  reset:SetText(T.RESET)
  reset:SetScript("OnClick", function()
    if InCombatLockdown() then Print(T.AFTERCOMBAT) return end
    HeilHelferDB.barPos, HeilHelferDB.warnPos, HeilHelferDB.resPos = nil, nil, nil
    RestorePos(bar, "barPos", "LEFT", 40, 0)
    RestorePos(warnFrame, "warnPos", "CENTER", 0, 110)
    RestorePos(resBtn, "resPos", "CENTER", 0, 40)
    if ns.Raid.ready then ns.Raid.ResetPositions() end
  end)
  -- Discord-Knopf in der Mitte der unteren Leiste
  local dc = CreateFrame("Button", nil, opt, "UIPanelButtonTemplate")
  dc:SetSize(240, 24)
  dc:SetPoint("BOTTOM", 0, 16)
  dc:SetText(T.DISCORD_BTN)
  dc:SetScript("OnClick", function() ShowDiscord() end)

  RefreshOptions = function()
    for _, cb in ipairs(checks) do cb:SetChecked(HeilHelferDB[cb.key] and true or false) end
    for _, f in ipairs(values) do f() end
    for _, f in ipairs(binds) do f() end
    test:SetText((testMode or (ns.Raid.ready and ns.Raid.GetTest())) and T.TEST_OFF or T.TEST_ON)
  end
  opt:SetScript("OnShow", function() RefreshOptions() end)
end

local function OpenOptions()
  if not bar then Print(T.ONLY_PALADIN) return end
  if not opt then
    local ok, err = pcall(BuildOptions)
    if not ok then ShowError("Menü", err) return end
  end
  if opt:IsShown() then opt:Hide() else opt:Show() end
end
HeilHelferOpenOptions = OpenOptions

local function RegisterBlizzOptions()
  local p = CreateFrame("Frame")
  p.name = IS_DE and "Heil-Helfer" or "Paladin Healer"
  local t = p:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  t:SetPoint("TOPLEFT", 16, -16)
  t:SetText(p.name .. " " .. VERSION .. " – Goromier")
  local b = CreateFrame("Button", nil, p, "UIPanelButtonTemplate")
  b:SetSize(240, 26)
  b:SetPoint("TOPLEFT", 16, -50)
  b:SetText(T.OPENMENU)
  b:SetScript("OnClick", function()
    if SettingsPanel and SettingsPanel:IsShown() then pcall(HideUIPanel, SettingsPanel) end
    if InterfaceOptionsFrame and InterfaceOptionsFrame:IsShown() then pcall(HideUIPanel, InterfaceOptionsFrame) end
    if not (opt and opt:IsShown()) then OpenOptions() end
  end)
  -- Discord: Link anzeigen und Hinweis
  local d = CreateFrame("Button", nil, p, "UIPanelButtonTemplate")
  d:SetSize(240, 26)
  d:SetPoint("TOPLEFT", b, "BOTTOMLEFT", 0, -10)
  d:SetText(T.DISCORD_BTN)
  d:SetScript("OnClick", function()
    if SettingsPanel and SettingsPanel:IsShown() then pcall(HideUIPanel, SettingsPanel) end
    if InterfaceOptionsFrame and InterfaceOptionsFrame:IsShown() then pcall(HideUIPanel, InterfaceOptionsFrame) end
    ShowDiscord()
  end)
  local dt = p:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  dt:SetPoint("LEFT", d, "RIGHT", 10, 0)
  dt:SetText("|cff7289da" .. DISCORD .. "|r")
  if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
    local cat = Settings.RegisterCanvasLayoutCategory(p, p.name)
    Settings.RegisterAddOnCategory(cat)
  elseif InterfaceOptions_AddCategory then
    InterfaceOptions_AddCategory(p)
  end
end

------------------------------------------------------------
-- Befehle
------------------------------------------------------------
local function Help()
  Print("Version " .. VERSION .. " von Goromier")
  Print("/hh  – Menü öffnen")
  Print("/hh test  – Beispielwerte anzeigen (zum Verschieben und Ausprobieren)")
  Print("/hh test 10  /  25  /  40  – Fake-Schlachtzug anzeigen, Gruppen einzeln verschieben")
  Print("/hh sperren  /  /hh entsperren  – Fenster festmachen oder verschiebbar machen")
  Print("/hh groesse 1.2  – alles größer oder kleiner (0.5 bis 2)")
  Print("/hh check  – prüft, ob das Spiel die Lebenspunkte lesen lässt")
  Print("/hh debuffs  – zeigt, welche Debuffs auf dir erkannt werden")
  Print("/hh container  – zeigt, ob die Aura-Container (Debuffs im Kampf) bereit sind")
  Print("/hh liste add Name  /  /hh liste weg Name  – eigene Bewegungs-Debuffs (Name oder Zauber-ID)")
  Print("/hh liste add Name gift  /  krankheit  /  magie  – eigener bannbarer Debuff mit Art, z. B. /hh liste add Giftstachel gift")
  Print("/hh liste export  /  /hh liste import  – Liste teilen (eine Zeile zum Kopieren)")
  Print("/hh reset  – Fenster zurück an die Standardposition")
  Print("Wiederbeleben: Klick auf einen Toten wirkt Erlösung. Knopf „Wiederbeleben“ oder eigene Taste (Tastaturbelegung > Heil-Helfer) belebt den nächsten Toten.")
  Print("/hh lang de  /  en  /  auto  – Sprache wählen (danach /reload)")
  Print("/hh leben prozent  /  zahlen  /  beides  – Lebensanzeige")
  Print("/hh heilung an  /  aus  – eingehende Heilung im Lebensbalken (hell: deine, dunkler: andere Heiler)")
  Print("/hh heilung zahl an  /  aus  – eingehende Heilung zusätzlich als Zahl (+1250)")
  Print("/hh heilung test  – zeigt, was das Spiel an eingehender Heilung meldet")
  Print("/hh discord  – Link zu unserem Discord-Server (Hilfe, Bugs & Ideen)")
  Print("/hh neu  – Fenster \"Was ist neu\" anzeigen")
  Print("Klick auf eine Zeile heilt diese Person. Belegung im Menü unter „Maus-Belegung“.")
  Print("Symbole rechts: Linksklick bannt (Läutern), Rechtsklick wirkt Segen der Freiheit.")
end

SLASH_HEILHELFER1 = "/hh"
SLASH_HEILHELFER2 = "/heilhelfer"
SlashCmdList.HEILHELFER = function(msg)
  local cmd, arg = (msg or ""):match("^(%S*)%s*(.-)$")
  cmd = (cmd or ""):lower()
  -- Discord-Link funktioniert fuer alle Klassen
  if cmd == "discord" then ShowDiscord() return end
  if cmd == "neu" or cmd == "new" or cmd == "news" or cmd == "whatsnew" then
    local ok, err = pcall(ShowWhatsNew)
    if not ok then Print("|cffff5555" .. tostring(err) .. "|r") end
    return
  end
  if not bar then Print(T.ONLY_PALADIN) return end

  if cmd == "lang" or cmd == "sprache" or cmd == "language" then
    local v = (arg or ""):lower()
    if v == "de" or v == "deutsch" then v = "de" elseif v == "en" or v == "english" or v == "englisch" then v = "en" else v = "auto" end
    HeilHelferDB.lang = v
    Print(T.LANG_RELOAD)
    return
  end
  -- NEU 1.4.8: eingehende Heilung an/aus und Diagnose
  if cmd == "heilung" or cmd == "incoming" or cmd == "inc" or cmd == "heals" then
    local v = (arg or ""):lower()
    if v == "test" or v == "diag" then
      local function S(x)
        if x == nil then return "nil" end
        local okS, sec = pcall(isSecret, x)
        if okS and sec then return "GEHEIM" end
        return tostring(x)
      end
      Print("UnitGetIncomingHeals vorhanden: " .. tostring(UnitGetIncomingHeals ~= nil) .. " | Anzeige an: " .. tostring(HeilHelferDB.incHeals))
      for i, u in ipairs(UNITS) do
        if plain(UnitExists(u)) then
          local r = rows[i]
          local vis = r and r.inc and r.inc.clip:IsVisible() and true or false
          local h, m, pct = ReadHealth(u)
          Print(("%s: alle=%s  deine=%s  Leben=%s  Balken sichtbar=%s  Zeile sichtbar=%s"):format(UnitLabel(u, i),
            S(try(UnitGetIncomingHeals, u)), S(try(UnitGetIncomingHeals, u, "player")),
            pct and ("%d%%"):format(math.floor(pct * 100 + 0.5)) or "geheim", tostring(vis), tostring(r and r:IsVisible() and true or false)))
        end
      end
      local c = myCast
      Print("Eigene Vorhersage: " .. (c and ("%s +%d (Quelle: %s)"):format(tostring(c.name or c.unit), c.amount, lastAmountSrc) or "keine (nur während Heiliges Licht / Lichtblitz gewirkt wird)"))
      Print("Tatsächliche Heilung erkannt: " .. (clogSeen and "ja" or "noch nicht (einmal heilen, dann erneut prüfen)")
        .. (" | Heil-Ereignisse gesehen: %d, davon deine: %d, letztes auf: %s"):format(combatSeen, combatMatched, combatLast))
      Print("Tipp: Bei vollem Leben ist die Vorhersage unsichtbar (wie bei Blizzard). Zum Testen etwas Schaden nehmen und während des Zauberns eingeben.")
      return
    end
    local sub, rest = v:match("^(%S*)%s*(.-)$")
    if sub == "zahl" or sub == "number" or sub == "text" then
      if rest == "aus" or rest == "off" or rest == "0" then HeilHelferDB.incText = false
      elseif rest == "an" or rest == "on" or rest == "1" then HeilHelferDB.incText = true
      else HeilHelferDB.incText = not HeilHelferDB.incText end
      Print((IS_DE and "Heilung als Zahl: " or "Incoming heals as number: ") .. ((HeilHelferDB.incText and (IS_DE and "an" or "on")) or (IS_DE and "aus" or "off")))
      RefreshOptions()
      return
    end
    if v == "aus" or v == "off" or v == "0" then HeilHelferDB.incHeals = false
    elseif v == "an" or v == "on" or v == "1" then HeilHelferDB.incHeals = true
    else HeilHelferDB.incHeals = not HeilHelferDB.incHeals end
    Print(HeilHelferDB.incHeals and T.INC_ON or T.INC_OFF)
    RefreshOptions()
    return
  end
  if cmd == "leben" or cmd == "health" or cmd == "hp" then
    local v = (arg or ""):lower()
    if v == "test" or v == "diag" then
      -- Diagnose: was liefert das Spiel fuer das eigene Leben?
      local function S(x)
        if x == nil then return "nil" end
        local okS, sec = pcall(isSecret, x)
        if okS and sec then return "GEHEIM" end
        return tostring(x)
      end
      local h, m, pct = ReadHealth("player")
      Print(("Leben-Diagnose | Kampf=%s | Modus=%s"):format(tostring(InCombatLockdown() and true or false), tostring(HeilHelferDB.hpText)))
      Print(("UnitHealth=%s  UnitHealthMax=%s  Anteil=%s  UnitHealthPercent=%s"):format(S(h), S(m), S(pct), S(try(UnitHealthPercent, "player"))))
      Print("CurveConstants.ScaleTo100: " .. tostring(CurveConstants and CurveConstants.ScaleTo100 ~= nil))
      local r1 = rows and rows[1]
      if r1 and r1.pct then Print("Text im Balken: " .. S(r1.pct:GetText())) end
      return
    end
    if v == "zahlen" or v == "num" or v == "numbers" or v == "zahl" then v = "num"
    elseif v == "beides" or v == "both" or v == "alles" then v = "both"
    else v = "pct" end
    HeilHelferDB.hpText = v
    Print(T.HPTEXT_SET:format(T["HPTEXT_" .. v]))
    return
  end
  if cmd == "" or cmd == "menu" or cmd == "menue" then
    OpenOptions()
  elseif cmd == "hilfe" or cmd == "help" then
    Help()
  elseif cmd == "test" then
    if InCombatLockdown() then Print(T.AFTERCOMBAT) return end
    local n = tonumber((arg or ""):match("(%d+)"))
    if n == 10 or n == 25 or n == 40 then
      -- Fake-Schlachtzug zum Ausprobieren und Verschieben der Gruppen
      if testMode then SetTestMode(false) end
      local cur = ns.Raid.GetTest()
      ns.Raid.SetTest(cur ~= n and n or nil)
      Print(ns.Raid.GetTest() and T.RAIDTEST_ON:format(n) or T.TEST_MSG_OFF)
    else
      if ns.Raid.GetTest() then ns.Raid.SetTest(nil) end
      SetTestMode(not testMode)
    end
  elseif cmd == "sperren" or cmd == "lock" then
    HeilHelferDB.locked = true
    ApplyLock()
    Print(IS_DE and "Gesperrt." or "Locked.")
  elseif cmd == "entsperren" or cmd == "unlock" then
    HeilHelferDB.locked = false
    ApplyLock()
    Print(IS_DE and "Entsperrt – du kannst die Fenster jetzt verschieben." or "Unlocked.")
  elseif cmd == "groesse" or cmd == "scale" then
    local v = tonumber(arg)
    if v and v >= 0.5 and v <= 2 then
      HeilHelferDB.scale = v
      ApplyScale()
      Print((IS_DE and "Größe: " or "Size: ") .. v)
    else
      Print(IS_DE and "Benutze z. B. /hh groesse 1.2" or "Use e.g. /hh scale 1.2")
    end
  elseif cmd == "liste" or cmd == "list" then
    local sub, name = arg:match("^(%S*)%s*(.-)$")
    sub = (sub or ""):lower()
    if sub == "export" then
      ShowListExport()
    elseif sub == "import" then
      if name ~= "" then ListImport(name) else ShowListImport() end
    elseif sub == "add" or sub == "neu" then
      ns.LH.AddCustom(name)
    elseif sub == "weg" or sub == "del" or sub == "remove" then
      ns.LH.RemoveCustom(name)
      Print((IS_DE and "Entfernt: " or "Removed: ") .. name)
    else
      local lt = ns.LH.CustomListText(HeilHelferDB.custom)
      Print(lt ~= "" and lt or T.EMPTYLIST)
    end
  elseif cmd == "debuffs" then
    local LH = ns.LH
    LH.RefreshCache()
    -- NEU: /hh debuffs party1 (oder 2, 3, 4) prueft ein Gruppenmitglied
    local du = "player"
    local an = (arg or ""):lower():match("^%s*(%S*)")
    if an and an:match("^%d$") then an = "party" .. an end
    if an and an ~= "" and plain(UnitExists(an)) then du = an end
    Print("Einheit: " .. du .. " (" .. tostring(plain(try(UnitName, du)) or "?") .. ")")
    local st = lhState[du]
    if du ~= "player" or st then
      local okS, st2 = pcall(LH.ScanUnit, du)
      if okS then
        Print(("Erkannt: Bannen=%s (Anzahl %s) | Bewegung=%s"):format(st2.disp and tostring(st2.disp.kind) or "-", tostring(st2.dispCount or 0), st2.move and "ja" or "-"))
      else
        Print("|cffff5555Lesefehler: " .. tostring(st2) .. "|r")
      end
    end
    local any = false
    for k = 1, 40 do
      local a = LH.GetAura(du, k, "HARMFUL")
      if not a then break end
      any = true
      local t, mv, n = LH.Classify(du, k, a, "HARMFUL")
      local ic = plain(a.icon)
      Print(("%d: %s | Art=%s | ID=%s | Symbol=%s | Bewegung=%s"):format(k, tostring(n or "geheim"), tostring(t or "-"),
        tostring(plain(a.spellId) or "geheim"), tostring(ic or "geheim"), tostring(mv and true or false)))
    end
    if not any then Print(IS_DE and "Keine Debuffs auf dir." or "No debuffs on you.") end
    Print("Im Kampf: " .. tostring(InCombatLockdown() and true or false))
    Print("Bannzauber: " .. tostring(LH.cache.disp) .. " | Segen der Freiheit gelernt: " .. tostring(LH.cache.freedom))
    do
      local sd, names = HeilHelferDB.seenDisp, {}
      if type(sd) == "table" then for n, t in pairs(sd) do names[#names + 1] = n .. " (" .. t .. ")" end end
      table.sort(names)
      Print(("Gemerkte bannbare Debuffs (für den Kampf): %d%s"):format(#names, #names > 0 and (" – " .. table.concat(names, ", ", 1, math.min(#names, 12))) or ""))
    end
    if lhErr then Print("|cffff5555Letzter Lesefehler: " .. lhErr .. "|r") end
    Print("Version " .. VERSION)
  elseif cmd == "container" then
    -- Stand der Aura-Container (zeigen bannbare Debuffs auch im Kampf)
    Print("Testbau: 5 (Aura-Container wie HealBot) – Im Kampf: " .. tostring(InCombatLockdown() and true or false))
    if ns.LH.WarnBoxStatus then
      local txt, dg = ns.LH.WarnBoxStatus()
      Print(ns.BannTon.Status())
      Print(("Kampf-Warnzeilen: %s%s"):format(txt,
        dg.err and (" |cffff5555Fehler: " .. tostring(dg.err) .. "|r") or ""))
    end
    for i, r in ipairs(rows) do
      local d = r.disp
      if d then
        local c = d.auraBox
        local st = c and ("|cff33ff33da|r, Einheit " .. tostring(c.lhUnit) .. ", Größe " .. tostring(c.lhSize)
          .. ", Arten " .. tostring(c.lhSig) .. ", sichtbar " .. tostring(c:IsVisible()))
          or ("|cffff5555fehlt|r " .. tostring(d.auraBoxErr or "(wird außerhalb des Kampfes gebaut)"))
        Print(("Zeile %d (%s): Container %s"):format(i, tostring(d.unit), st))
      end
    end
    Print("Version " .. VERSION)
  elseif cmd == "check" then
    -- Zeigt, ob Forever die Lebenspunkte verraet
    for i, u in ipairs(UNITS) do
      if plain(UnitExists(u)) then
        local h, m, pct = ReadHealth(u)
        local raw = (plain(h) ~= nil and plain(m) ~= nil) and "lesbar" or "geheim"
        Print(("%s: Leben %s, Prozent=%s, Reichweite=%s, Aggro=%s"):format(UnitLabel(u, i), raw,
          pct and ("%d%%"):format(math.floor(pct * 100 + 0.5)) or "geheim",
          tostring(InRange(u)), tostring(HasAggro(u))))
      end
    end
    Print("Warnung bei wenig Leben funktioniert nur, wenn „Prozent“ eine Zahl zeigt.")
  elseif cmd == "reset" then
    if InCombatLockdown() then Print(T.AFTERCOMBAT) return end
    HeilHelferDB.barPos, HeilHelferDB.warnPos, HeilHelferDB.resPos = nil, nil, nil
    RestorePos(bar, "barPos", "LEFT", 40, 0)
    RestorePos(warnFrame, "warnPos", "CENTER", 0, 110)
    RestorePos(resBtn, "resPos", "CENTER", 0, 40)
    if ns.Raid.ready then ns.Raid.ResetPositions() end
    Print(IS_DE and "Positionen zurückgesetzt." or "Positions reset.")
  else
    Help()
  end
end

------------------------------------------------------------
-- Start
------------------------------------------------------------
HH:RegisterEvent("PLAYER_LOGIN")
for _, ev in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED",
  "GROUP_ROSTER_UPDATE", "PARTY_MEMBERS_CHANGED", "SPELLS_CHANGED", "LEARNED_SPELL_IN_TAB",
  "UNIT_HEALTH", "UNIT_HEALTH_FREQUENT", "UNIT_MAXHEALTH", "UNIT_POWER_UPDATE", "UNIT_DISPLAYPOWER",
  "UNIT_THREAT_SITUATION_UPDATE", "UNIT_CONNECTION", "UNIT_NAME_UPDATE", "UNIT_AURA",
  "LOSS_OF_CONTROL_ADDED", "LOSS_OF_CONTROL_UPDATE", "UNIT_HEAL_PREDICTION",
  "UNIT_SPELLCAST_SENT", "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_FAILED",
  "UNIT_SPELLCAST_INTERRUPTED", "UNIT_SPELLCAST_SUCCEEDED", "UNIT_COMBAT" }) do
  pcall(HH.RegisterEvent, HH, ev)
end

local WATCHED = {}
for _, u in ipairs(UNITS) do WATCHED[u] = true end

Sync = function()
  if InCombatLockdown() then HH.pending = true return end
  UpdateAttributes()
  ApplyLayout()
  if ns.Raid and ns.Raid.ready then
    local ok, err = pcall(ns.Raid.Sync)
    if not ok then ShowError("Schlachtzug", err) end
  end
end

local UNIT_EVENTS = {
  UNIT_HEALTH = true, UNIT_HEALTH_FREQUENT = true, UNIT_MAXHEALTH = true, UNIT_POWER_UPDATE = true,
  UNIT_DISPLAYPOWER = true, UNIT_THREAT_SITUATION_UPDATE = true, UNIT_CONNECTION = true, UNIT_NAME_UPDATE = true,
  UNIT_HEAL_PREDICTION = true, -- NEU 1.4.8: eingehende Heilung sofort zeigen
}

local CAST_END = { UNIT_SPELLCAST_STOP = true, UNIT_SPELLCAST_FAILED = true, UNIT_SPELLCAST_INTERRUPTED = true, UNIT_SPELLCAST_SUCCEEDED = true }

HH:SetScript("OnEvent", function(self, event, ...)
  if event == "UNIT_COMBAT" then pcall(NoteUnitCombat, ...) return end
  -- NEU 1.4.8: eigene Heilzauber fuer die Vorhersage verfolgen
  if event == "UNIT_SPELLCAST_SENT" or event == "UNIT_SPELLCAST_START" or CAST_END[event] then
    local unit = ...
    if unit ~= "player" then return end
    if event == "UNIT_SPELLCAST_SENT" then
      local tn = plain(select(2, ...))
      sentTarget = type(tn) == "string" and tn or nil
      self.blessTarget, self.blessID = sentTarget, plain((select(4, ...)))
    elseif event == "UNIT_SPELLCAST_START" then
      pcall(OwnCastStart)
    elseif event ~= "UNIT_SPELLCAST_SUCCEEDED" or not plain(try(UnitCastingInfo, "player")) then
      if event == "UNIT_SPELLCAST_SUCCEEDED" and myCast then
        lastOwn = { unit = myCast.unit, guid = myCast.guid, t = GetTime() }
      end
      myCast = nil
    end
    if event == "UNIT_SPELLCAST_SUCCEEDED" and bar and self.blessTarget and InCombatLockdown() then
      local id = plain((select(3, ...)))
      if id and id == self.blessID then pcall(ns.NoteOwnBless, self.blessTarget, id) end
    end
    if bar then pcall(Redraw) end
    return
  end
  -- Läutern-Modul: Debuffs sofort neu lesen und anzeigen
  if event == "UNIT_AURA" or event == "LOSS_OF_CONTROL_ADDED" or event == "LOSS_OF_CONTROL_UPDATE" then
    local unit = (event == "UNIT_AURA") and ... or "player"
    if event == "UNIT_AURA" then pcall(ns.LH.NoteAuraUpdate, unit, select(2, ...)) end
    if bar and ns.Raid and ns.Raid.ready and type(unit) == "string" and (unit:find("^raid") or unit == "player") then
      ns.Raid.MarkAura(unit) -- im Schlachtzug: beim naechsten Durchlauf (alle 0,1 s) lesen
    end
    if bar and WATCHED[unit] then
      lhDirty[unit] = true
      pcall(ScanLH, unit)
      local ok, err = pcall(Redraw)
      if not ok then ShowError("Anzeige", err) end
    end
    return
  end
  if UNIT_EVENTS[event] then
    local unit = ...
    if bar and WATCHED[unit] then
      -- sofort neu zeichnen, nicht erst beim naechsten Durchlauf
      local ok, err = pcall(Redraw)
      if not ok then ShowError("Anzeige", err) end
    end
    return
  end

  if event == "PLAYER_LOGIN" then
    -- Neu installiert (noch keine Einstellungen)? Dann kein "Was ist neu"-Fenster.
    local freshInstall = (HeilHelferDB == nil)
    HeilHelferDB = HeilHelferDB or {}
    if freshInstall then HeilHelferDB.whatsNewSeen = VERSION end
    for k, v in pairs(DEFAULTS) do
      if HeilHelferDB[k] == nil then HeilHelferDB[k] = v end
    end
    if type(HeilHelferDB.bind) ~= "table" then HeilHelferDB.bind = {} end
    if type(HeilHelferDB.custom) ~= "table" then HeilHelferDB.custom = {} end
    if type(HeilHelferDB.blessFor) ~= "table" then HeilHelferDB.blessFor = {} end
    for _, s in ipairs(SLOTS) do
      if not ACTION_BY_KEY[HeilHelferDB.bind[s.key] or ""] then HeilHelferDB.bind[s.key] = s.def end
    end

    local _, class = UnitClass("player")
    if class ~= "PALADIN" then return end

    -- Sprache anwenden (Auto / Deutsch / English)
    ApplyLanguage(HeilHelferDB.lang)
    StaticPopupDialogs["HEILHELFER_DISCORD"].text = T.DISCORD_POPUP

    -- Läutern-Modul vorbereiten
    local LH = ns.LH
    pcall(LH.ResolveSpells)
    pcall(LH.BuildMoveList)
    pcall(LH.RefreshCache)
    LH.onChange = function() for _, u in ipairs(UNITS) do lhDirty[u] = true end end

    local ok, err = pcall(Build)
    if not ok then ShowError("Aufbau", err) end
    if not bar or not warnFrame then return end

    -- Schlachtzugs-Modul starten
    local okR, errR = pcall(ns.Raid.Init, {
      plain = plain, try = try, IS_DE = IS_DE, T = T, SLOTS = SLOTS, ACTION_BY_KEY = ACTION_BY_KEY,
      ActionName = ActionName, ClickAction = ClickAction, ReadHealth = ReadHealth, SetPctText = SetPctText, ReadPower = ReadPower, PowerColor = PowerColor, HasAggro = HasAggro, InRange = InRange,
      HealthColor = HealthColor, bar = bar, ShowError = ShowError,
      MakeIncBars = MakeIncBars, DrawInc = DrawInc, AddIncText = AddIncText, NoteClick = NoteClick, SecretLowAlpha = SecretLowAlpha,
      SetPending = function() HH.pending = true end,
    })
    if okR then ns.Raid.ready = true else ShowError("Schlachtzug", errR) end

    for name, f in pairs({ Sperren = ApplyLock, Groesse = ApplyScale, Automatik = Sync, Optionen = RegisterBlizzOptions }) do
      local ok2, err2 = pcall(f)
      if not ok2 then ShowError(name, err2) end
    end

    local elapsed, lastErr, fullAcc, cacheAcc, raidAcc = 0, nil, 0, 0, 0
    self:SetScript("OnUpdate", function(_, dt)
      elapsed = elapsed + dt
      if elapsed >= 0.1 then
        local step = elapsed
        elapsed = 0
        -- Läutern-Modul: jede Sekunde Zauber pruefen, alle 0,5 s alle Debuffs neu lesen
        cacheAcc = cacheAcc + step
        if cacheAcc >= 1 then cacheAcc = 0; pcall(ns.LH.RefreshCache) end
        fullAcc = fullAcc + step
        local full = fullAcc >= 0.5
        if full then fullAcc = 0 end
        for _, u in ipairs(UNITS) do
          if full or lhDirty[u] then pcall(ScanLH, u) end
        end
        if full then pcall(UpdateResButton) end
        if ns.Raid.ready then
          raidAcc = (raidAcc or 0) + step
          local rfull = raidAcc >= 1
          if rfull then raidAcc = 0 end
          pcall(ns.Raid.Scan, rfull)
        end
        local ok3, err3 = pcall(Redraw)
        if not ok3 then
          if err3 ~= lastErr then ShowError("Anzeige", err3) end
          lastErr = err3
        elseif lastErr then
          lastErr = nil
          bar.err:SetText("")
        end
      end
    end)
    Print(T.LOADED)
    -- Hinweis, wenn der eigenstaendige Läutern-Helfer zusaetzlich laeuft
    local isLoaded = (C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded
    if HeilHelferDB.lhEnabled and isLoaded and try(isLoaded, "LaeuternHelfer") then Print(T.LH_BOTH) end
    -- Einmaliger Discord-Hinweis nach einem Update
    if C_Timer and C_Timer.After then C_Timer.After(6, DiscordNotice) else DiscordNotice() end
    -- NEU 1.4.5: "Was ist neu" nach einem Update
    if C_Timer and C_Timer.After then C_Timer.After(3, WhatsNewOnLogin) else WhatsNewOnLogin() end
    return
  end

  if not bar then return end

  if event == "PLAYER_REGEN_DISABLED" then
    if resBtn then resBtn:Hide() end -- Erlösung geht im Kampf nicht
    if testMode then
      testMode = false
      pcall(ApplyLayout)
    end
    if ns.Raid.ready and ns.Raid.GetTest() then pcall(ns.Raid.SetTest, nil) end
  elseif event == "PLAYER_REGEN_ENABLED" then
    -- FIX 1.4.7: nach dem Kampf Segen und Aura neu lesen
    for _, r in ipairs(rows) do if r.unit then lhDirty[r.unit] = true end end
    if self.pending then
      self.pending = nil
      pcall(ApplyScale)
      local ok, err = pcall(Sync)
      if not ok then ShowError("Automatik", err) end
    end
  elseif event == "GROUP_ROSTER_UPDATE" or event == "PARTY_MEMBERS_CHANGED" then
    -- Gruppe/Schlachtzug hat sich geaendert: passende Ansicht waehlen (im Kampf erst danach)
    local ok, err = pcall(Sync)
    if not ok then ShowError("Automatik", err) end
  elseif event == "SPELLS_CHANGED" or event == "LEARNED_SPELL_IN_TAB" or event == "PLAYER_ENTERING_WORLD" then
    for _, a in ipairs(ACTIONS) do a.spell = nil end -- Namen neu holen
    pcall(ns.LH.ResolveSpells)
    pcall(ns.LH.RefreshCache)
    local ok, err = pcall(Sync)
    if not ok then ShowError("Automatik", err) end
  end
end)
