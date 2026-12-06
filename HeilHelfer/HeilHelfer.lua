-- Heil-Helfer fuer WoW Forever – von Goromier
-- Gruppen-Heilanzeige fuer Paladine: Lebens- und Manabalken fuer dich und
-- deine Gruppe, Heilen per Mausklick (frei belegbar), Warnung bei wenig Leben,
-- Aggro- und Reichweiten-Anzeige. Dazu das Läutern-Modul (aus dem Läutern-Helfer):
-- Gift, Krankheit, Magie und Bewegungseinschränkungen per Klick entfernen.
-- Befehl im Spiel: /hh

local ADDON, ns = ...
local HH = CreateFrame("Frame", "HeilHelferCore")

local VERSION = "1.4.5"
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
  O_showMana = "Manabalken anzeigen",
  O_showFrame = "Rahmen um die Anzeige",
  O_showTitle = "Titelleiste anzeigen (beim Entsperren immer sichtbar)",
  O_showAggro = "Aggro anzeigen (roter Rahmen)",
  O_rangeFade = "Zu weit Entfernte blass anzeigen",
  O_tooltip = "Tooltip beim Drüberfahren",
  O_warn = "Große Warnung bei wenig Leben",
  O_sound = "Warnton bei neuer Warnung",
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
  SEC_LIST = "Eigene Bewegungs-Debuffs (Name genau wie im Spiel)", ADD = "Hinzufügen", CLEAR = "Liste leeren", EMPTYLIST = "(keine eigenen Einträge)",
  LH_BOTH = "Der Läutern-Helfer ist zusätzlich aktiv – Warnungen können doppelt erscheinen. Du kannst das Läutern-Modul im Menü abschalten oder den Läutern-Helfer deaktivieren.",
  LANG = "Sprache:", LANG_auto = "Automatisch (wie das Spiel)", LANG_de = "Deutsch", LANG_en = "English",
  LANG_RELOAD = "Sprache wird nach /reload übernommen.",
  SEC_RES = "Wiederbeleben",
  O_autoRes = "Klick auf Tote wirkt Erlösung (ohne Ziel wählen)",
  O_resButton = "Knopf „Nächsten Toten wiederbeleben“ (außerhalb des Kampfes)",
  RES_BTN = "Wiederbeleben: %s", RES_DRAG = "Wiederbeleben – hier ziehen", RES_NONE = "Keiner tot",
  RES_TIP = "Klick wirkt Erlösung auf den nächsten toten Mitspieler.\nTaste dafür: Esc > Optionen > Tastaturbelegung > Heil-Helfer.",
  DISCORD_BTN = "Discord: Hilfe, Bugs & Ideen",
  DISCORD_MSG = "Hilfe, Bugs & Ideen auf Discord: ",
  DISCORD_NOTICE = "Hilfe, Bugs & Ideen auf unserem Discord: %s  (/hh discord)",
  DISCORD_POPUP = "Discord-Server |cff4fb3ffForever-Addons|r\nHilfe, Bugs & Ideen\n\nLink mit Strg+C kopieren und im Browser öffnen:",
  WN_TITLE = "Was ist neu im Heil-Helfer?", WN_CLOSE = "Schließen", WN_NEVER = "Nicht mehr anzeigen",
  WN_HINT = "Jederzeit wieder öffnen mit /hh neu",
  WN_TEXT = "|cffffd100Mehr Zauber für die Maus-Belegung|r\n"
    .. "Erlösung, alle Segen und großen Segen, Assistieren und Spieler-Menü. Mit dem Mausrad blätterst du schneller durch die Liste.\n\n"
    .. "|cffffd100Wiederbeleben per Klick|r\n"
    .. "Klick auf einen Toten wirkt Erlösung, ohne ihn anzuwählen. Außerhalb des Kampfes erscheint der Knopf \"Nächsten Toten wiederbeleben\" (eigene Taste unter Tastaturbelegung).\n\n"
    .. "|cffffd100Sprache wählbar|r\n"
    .. "Deutsch oder English im Menü (/hh) oder mit /hh lang en, unabhängig vom Spiel-Client.\n\n"
    .. "|cffffd100Dieses Fenster|r\n"
    .. "Erscheint nach jedem Update mit den Neuerungen.",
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
  O_showMana = "Show mana bars",
  O_showFrame = "Frame around the display",
  O_showTitle = "Show title bar (always visible while unlocked)",
  O_showAggro = "Show aggro (red border)",
  O_rangeFade = "Fade players out of range",
  O_tooltip = "Tooltip on mouseover",
  O_warn = "Big warning on low health",
  O_sound = "Sound on new warning",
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
  SEC_LIST = "Custom movement debuffs (exact in-game name)", ADD = "Add", CLEAR = "Clear list", EMPTYLIST = "(no custom entries)",
  LH_BOTH = "Paladin Debuffer is also active – warnings may appear twice. You can turn off the Purify module in the menu or disable Paladin Debuffer.",
  LANG = "Language:", LANG_auto = "Automatic (game language)", LANG_de = "Deutsch", LANG_en = "English",
  LANG_RELOAD = "Language will change after /reload.",
  SEC_RES = "Resurrection",
  O_autoRes = "Clicking a dead player casts Redemption (no targeting)",
  O_resButton = "Button \"Resurrect next dead player\" (out of combat)",
  RES_BTN = "Resurrect: %s", RES_DRAG = "Resurrect – drag here", RES_NONE = "Nobody dead",
  RES_TIP = "Click casts Redemption on the next dead group member.\nKey binding: Esc > Options > Key Bindings > Paladin Healer.",
  DISCORD_BTN = "Discord: help, bugs & ideas",
  DISCORD_MSG = "Help, bugs & ideas on Discord: ",
  DISCORD_NOTICE = "Help, bugs & ideas on our Discord: %s  (/hh discord)",
  DISCORD_POPUP = "Discord server |cff4fb3ffForever-Addons|r\nHelp, bugs & ideas\n\nCopy the link with Ctrl+C and open it in your browser:",
  WN_TITLE = "What's new in Paladin Healer?", WN_CLOSE = "Close", WN_NEVER = "Don't show again",
  WN_HINT = "Open it again anytime with /hh new",
  WN_TEXT = "|cffffd100More spells for your mouse bindings|r\n"
    .. "Redemption, all Blessings and Greater Blessings, Assist and the unit menu. Use the mouse wheel to scroll through the list faster.\n\n"
    .. "|cffffd100Click to resurrect|r\n"
    .. "Clicking a dead player casts Redemption without targeting. Out of combat, a \"Resurrect next dead player\" button appears (own key binding under Key Bindings).\n\n"
    .. "|cffffd100Choose your language|r\n"
    .. "English or Deutsch in the menu (/hh) or with /hh lang de, independent of your game client.\n\n"
    .. "|cffffd100This window|r\n"
    .. "Shows up after every update with the latest changes.",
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
  showSelf = true, showParty = true, classColor = true, showMana = true,
  showAggro = true, rangeFade = true, tooltip = true,
  warn = true, sound = true, threshold = 35,
  showFrame = true, showTitle = true, raidMode = "auto", raidTanks = true,
  autoRes = true, resButton = true, lang = "auto",
  lhEnabled = true, poison = true, disease = true, magic = true, useCleanse = true, move = true, hideEmpty = false,
}

local ROW_H = 36
local HP_H = 26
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
    f:SetHeight(math.max(260, math.min(560, h)))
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

local function ReadPower(unit)
  local ptype = plain(try(UnitPowerType, unit))
  local p, m = try(UnitPower, unit, 0), try(UnitPowerMax, unit, 0)
  return ptype, p, m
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
-- Fenster bauen
------------------------------------------------------------
local bar, handle, warnFrame, resBtn
local rows = {}
local testMode = false

local TEST = {
  { pct = 1.00, mana = 0.80, lh = { disp = { kind = "Disease", icon = "Interface\\Icons\\Spell_Nature_NullifyDisease" }, dispCount = 2 } },
  { pct = 0.24, mana = 0.55, aggro = true, lh = { move = { kind = "Move", icon = "Interface\\Icons\\Spell_Frost_FrostNova", name = IS_DE and "Frostnova" or "Frost Nova" } } },
  { pct = 0.62, mana = 0.30, lh = { disp = { kind = "Poison", icon = "Interface\\Icons\\Spell_Nature_NullifyPoison" }, dispCount = 1 } },
  { pct = 0, dead = true, lh = {} },
  { pct = 0.12, mana = 0.90, far = true, lh = {} },
}
local lhState, lhDirty = {}, {}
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
  r.mana:SetHeight(3)
  r.mana:SetStatusBarTexture(FLAT)
  r.mana:SetStatusBarColor(0.30, 0.55, 1)
  r.mana:SetMinMaxValues(0, 1)
  r.mana:SetValue(1)
  r.manabg = r.mana:CreateTexture(nil, "BACKGROUND")
  r.manabg:SetAllPoints()
  r.manabg:SetColorTexture(0.10, 0.12, 0.18, 0.9)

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
  local extra = db.lhEnabled and (2 * (ROW_H - 4) + 13) or 0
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
  if not r:IsShown() then return end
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

  if fake then
    dead, pct, aggro, far = fake.dead, fake.pct, fake.aggro, fake.far
    SetBar(r.hp, pct, 1)
    mtype, mcur, mmax = 0, fake.mana or 0, 1
    if not cc then cc = RAID_CLASS_COLORS and RAID_CLASS_COLORS.PALADIN end
  else
    offline = plain(try(UnitIsConnected, u)) == false
    ghost = plain(try(UnitIsGhost, u)) and true or false
    dead = ghost or (plain(try(UnitIsDeadOrGhost, u)) and true or false)
    local h, m
    h, m, pct = ReadHealth(u)
    if dead or offline then SetBar(r.hp, 0, 1) else SetBar(r.hp, h, m) end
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
    if pct then
      r.pct:SetText(("%d%%"):format(math.floor(pct * 100 + 0.5)))
    else
      r.pct:SetText("")
    end
  end

  -- Mana (nur fuer Klassen mit Mana)
  if db.showMana and mtype == 0 and not dead and not offline then
    SetBar(r.mana, mcur, mmax)
    r.mana:SetAlpha(1)
  else
    r.mana:SetAlpha(0.15)
    SetBar(r.mana, 0, 1)
  end

  -- Reichweite: blass, wenn zu weit weg (nur Grafik, kein geschuetzter Rahmen)
  local a = far and 0.4 or 1
  r.hp:SetAlpha(a)
  r.mana:SetAlpha(r.mana:GetAlpha() * a)

  -- Rahmen: wenig Leben blinkt gelb, Aggro rot
  local low = pct and not dead and not offline and pct * 100 < db.threshold
  local or_, og, ob, oa = 1, 1, 1, 0.06
  if low then
    local p = 0.55 + 0.45 * math.sin(now * 7)
    r.strip:SetColorTexture(1, 0.78, 0.15, p)
    or_, og, ob, oa = 1, 0.78, 0.15, 0.7 * p
  else
    r.strip:SetColorTexture(1, 0.78, 0.15, 0)
  end
  if aggro and not low then or_, og, ob, oa = 1, 0.25, 0.25, 0.9 end
  for _, t in ipairs(r.outline) do t:SetColorTexture(or_, og, ob, oa) end

  if low then
    warns[#warns + 1] = { key = u .. ":heal", pct = pct, text = T.W_HEAL:format(label, math.floor(pct * 100 + 0.5)) .. (far and T.FAR or "") }
  end

  -- Läutern-Modul
  local LH = ns.LH
  local st = (fake and fake.lh) or lhState[u] or EMPTY
  local dispOn = db.lhEnabled and (LH.cache.disp ~= nil) and (db.poison or db.disease or (db.magic and LH.cache.magic))
  local moveOn = db.lhEnabled and db.move and true or false
  if dead or offline then st = EMPTY end
  local s1 = LH.DrawIcon(r.disp, st.disp, LH.cache.disp, LH.cache.disp ~= nil, dispOn, u, st.dispCount)
  local s2 = LH.DrawIcon(r.move, st.move, LH.SPELL.freedom, (LH.cache.freedom or testMode) and true or false, moveOn, u)
  local suffix = { far = T.FAR, cd = T.CD }
  if s1 then warns[#warns + 1] = { key = u .. ":disp", pct = 2, text = T.W_DISP:format(label) .. (suffix[s1] or "") } end
  if s2 then warns[#warns + 1] = { key = u .. ":move", pct = 2, text = T.W_MOVE:format(label) .. (suffix[s2] or "") } end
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
  if HeilHelferDB.lhEnabled then lhState[u] = ns.LH.ScanUnit(u) else lhState[u] = EMPTY end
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
  table.sort(warns, function(x, y) return x.pct < y.pct end)

  local db = HeilHelferDB
  if db.warn and #warns > 0 then
    local lines = {}
    for k = 1, math.min(3, #warns) do lines[k] = warns[k].text end
    if #warns > 3 then lines[4] = "+" .. (#warns - 3) end
    warnFrame.text:SetText(table.concat(lines, "\n"))
    warnFrame.text:SetAlpha(0.7 + 0.3 * math.sin(now * 6))
  else
    warnFrame.text:SetText("")
  end

  local keys, isNew = {}, false
  for _, w in ipairs(warns) do
    keys[w.key] = true
    if not lastKeys[w.key] then isNew = true end
  end
  if isNew and db.warn and db.sound and PlaySound and SOUNDKIT and SOUNDKIT.RAID_WARNING then
    pcall(PlaySound, SOUNDKIT.RAID_WARNING)
  end
  lastKeys = keys

  if firstErr then error(firstErr, 0) end
end

------------------------------------------------------------
-- Menue
------------------------------------------------------------
local opt
local Sync -- weiter unten festgelegt
local function RefreshOptions() end -- wird beim Bau ersetzt

local function BuildOptions()
  opt = CreateFrame("Frame", "HeilHelferOptions", UIParent)
  opt:SetSize(830, 750)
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
    listFs:SetText(#list > 0 and table.concat(list, ", ") or T.EMPTYLIST)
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
    ns.LH.BuildMoveList()
    Dirty()
    RefreshList()
  end)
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
  Print("/hh liste add Name  /  /hh liste weg Name  – eigene Bewegungs-Debuffs")
  Print("/hh reset  – Fenster zurück an die Standardposition")
  Print("Wiederbeleben: Klick auf einen Toten wirkt Erlösung. Knopf „Wiederbeleben“ oder eigene Taste (Tastaturbelegung > Heil-Helfer) belebt den nächsten Toten.")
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
    if sub == "add" or sub == "neu" then
      ns.LH.AddCustom(name)
    elseif sub == "weg" or sub == "del" or sub == "remove" then
      ns.LH.RemoveCustom(name)
      Print((IS_DE and "Entfernt: " or "Removed: ") .. name)
    else
      local list = HeilHelferDB.custom
      Print(#list > 0 and table.concat(list, ", ") or T.EMPTYLIST)
    end
  elseif cmd == "debuffs" then
    local LH = ns.LH
    LH.RefreshCache()
    local any = false
    for k = 1, 40 do
      local a = LH.GetAura("player", k, "HARMFUL")
      if not a then break end
      any = true
      local t, mv, n = LH.Classify("player", k, a, "HARMFUL")
      Print(("%d: %s | Art=%s | ID=%s | Bewegung=%s"):format(k, tostring(n or "geheim"), tostring(t or "-"),
        tostring(plain(a.spellId) or "geheim"), tostring(mv and true or false)))
    end
    if not any then Print(IS_DE and "Keine Debuffs auf dir." or "No debuffs on you.") end
    Print("Bannzauber: " .. tostring(LH.cache.disp) .. " | Segen der Freiheit gelernt: " .. tostring(LH.cache.freedom))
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
  "LOSS_OF_CONTROL_ADDED", "LOSS_OF_CONTROL_UPDATE" }) do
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
}

HH:SetScript("OnEvent", function(self, event, ...)
  -- Läutern-Modul: Debuffs sofort neu lesen und anzeigen
  if event == "UNIT_AURA" or event == "LOSS_OF_CONTROL_ADDED" or event == "LOSS_OF_CONTROL_UPDATE" then
    local unit = (event == "UNIT_AURA") and ... or "player"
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
      ActionName = ActionName, ClickAction = ClickAction, ReadHealth = ReadHealth, HasAggro = HasAggro, InRange = InRange,
      HealthColor = HealthColor, bar = bar, ShowError = ShowError,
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
