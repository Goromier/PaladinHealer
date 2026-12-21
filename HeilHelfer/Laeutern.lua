-- Heil-Helfer – Läutern-Modul (übernommen aus dem Läutern-Helfer von Goromier)
-- Erkennt Gift, Krankheit, Magie und Bewegungseinschränkungen und zeichnet
-- die klickbaren Symbole neben den Lebensbalken.

local ADDON, ns = ...
local IS_DE = (GetLocale and GetLocale() == "deDE")

local T_DE = {
  Poison = "Gift", Disease = "Krankheit", Magic = "Magie", UNKNOWN = "bannbar", Move = "verlangsamt",
  TIP_L = "Linksklick: %s", TIP_R = "Rechtsklick: %s", NOT_LEARNED = "Noch nicht gelernt",
  TIP_WHAT = "Zu bannen:", TIP_TARGET = "Ziel: %s", TIP_MORE = "+%d weitere bannbare Debuffs",
  TIP_ONE_MORE = "+1 weiterer bannbarer Debuff", TIP_NONE = "Gerade nichts zu bannen",
}
local T_EN = {
  Poison = "Poison", Disease = "Disease", Magic = "Magic", UNKNOWN = "dispellable", Move = "slowed",
  TIP_L = "Left-click: %s", TIP_R = "Right-click: %s", NOT_LEARNED = "Not learned yet",
  TIP_WHAT = "Dispels:", TIP_TARGET = "Target: %s", TIP_MORE = "+%d more dispellable debuffs",
  TIP_ONE_MORE = "+1 more dispellable debuff", TIP_NONE = "Nothing to dispel right now",
}
local T = {}
for k, v in pairs(IS_DE and T_DE or T_EN) do T[k] = v end
local FORCED = false
-- Anzeigenamen der Zauber, wenn die Sprache vom Spiel-Client abweicht
local SPELL_SHOW = { de = { purify = "Läutern", cleanse = "Reinigung des Glaubens", freedom = "Segen der Freiheit" },
                     en = { purify = "Purify", cleanse = "Cleanse", freedom = "Blessing of Freedom" } }

local ICON = 36

local QUESTION_ICON = 134400
local TEX = {
  purify  = "Interface\\Icons\\Spell_Holy_Purify",
  cleanse = "Interface\\Icons\\Spell_Holy_Renew",
  freedom = "Interface\\Icons\\Spell_Holy_SealOfValor",
  Poison  = "Interface\\Icons\\Spell_Nature_NullifyPoison",
  Disease = "Interface\\Icons\\Spell_Nature_NullifyDisease",
  Magic   = "Interface\\Icons\\Spell_Holy_DispelMagic",
  Move    = "Interface\\Icons\\Spell_Frost_FrostNova",
}

-- Rahmenfarbe je Debuff-Art
local TYPE_COLOR = {
  Poison  = { 0.1, 0.75, 0.1 },
  Disease = { 0.65, 0.45, 0.1 },
  Magic   = { 0.2, 0.6, 1 },
  Move    = { 1, 0.8, 0 },
  ["?"]   = { 0.8, 0.8, 0.8 },
}


local unpack = unpack or table.unpack
local function pack(...) return { n = select("#", ...), ... } end
local function try(f, ...)
  if type(f) ~= "function" then return nil end
  local r = pack(pcall(f, ...))
  if r[1] then return unpack(r, 2, r.n) end
  return nil
end

local CS = C_Spell or {}
local CUA = C_UnitAuras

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

-- Zauber im Zauberbuch? (gleiche Logik wie im Paladin-Helfer)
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
  if known and not icon then
    icon = try(CS.GetSpellTexture, name) or try(GetSpellTexture, name)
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


-- Zaubernamen ueber die ID holen: passt automatisch zur Spielsprache
local ID = { purify = 1152, cleanse = 4987, freedom = 1044 }
local SPELL = {}
local function ResolveSpells()
  SPELL.purify  = SpellNameByID(ID.purify)  or (IS_DE and "Läutern" or "Purify")
  SPELL.cleanse = SpellNameByID(ID.cleanse) or (IS_DE and "Reinigung des Glaubens" or "Cleanse")
  SPELL.freedom = SpellNameByID(ID.freedom) or (IS_DE and "Segen der Freiheit" or "Blessing of Freedom")
end

local function SpellOnCD(name)
  -- FIX 1.1: "isActive" ist auch waehrend der globalen Abklingzeit wahr.
  -- Dadurch wurde die Warnung nach jedem Tastendruck unterdrueckt. Jetzt zaehlt
  -- nur eine echte, lesbare Abklingzeit ueber 1,5 Sekunden.
  local start, dur, active
  local i = try(CS.GetSpellCooldown, name)
  if type(i) == "table" then
    start, dur = i.startTime, i.duration
  else
    start, dur = try(GetSpellCooldown, name)
  end
  local ps, pd = plain(start), plain(dur)
  if ps and pd then
    ps, pd = tonumber(ps) or 0, tonumber(pd) or 0
    -- Globale Abklingzeit (bis 1,5 s) zaehlt als "bereit"
    active = ps > 0 and pd > 1.5 and (ps + pd - GetTime()) > 0
  end
  return active and true or false, start, dur
end

local function SpellUsable(name)
  local u
  if CS.IsSpellUsable then
    local ok, v = pcall(CS.IsSpellUsable, name)
    if ok then u = v end
  end
  if u == nil then u = try(IsUsableSpell, name) end
  u = plain(u)
  if u == nil then return true end
  return u and true or false
end

-- true = in Reichweite, false = zu weit weg, nil = keine Pruefung moeglich
local function SpellInRange(name, unit)
  local r = try(CS.IsSpellInRange, name, unit)
  if r == nil then r = try(IsSpellInRange, name, unit) end
  r = plain(r)
  if r ~= nil then return r == true or r == 1 end
  -- NEU: Verraet das Spiel die Zauber-Reichweite nicht, die Gruppen-Reichweite
  -- fragen (ca. 40 m, wie es Raid-Rahmen tun). Idee aus WeakAuras.
  if unit ~= "player" and UnitInRange then
    local ok, inR, checked = pcall(UnitInRange, unit)
    if ok then
      inR, checked = plain(inR), plain(checked)
      if checked and inR ~= nil then return inR and true or false end
    end
  end
  return nil
end

------------------------------------------------------------
-- Bewegungseinschraenkende Debuffs
-- Die Namen werden ueber die Zauber-ID aus dem Spiel geholt (also in der
-- richtigen Sprache). Unbekannte IDs werden einfach uebersprungen.
------------------------------------------------------------
local MOVE_IDS = {
  122,    -- Frostnova
  116,    -- Frostblitz
  120,    -- Kaeltekegel
  6136,   -- Unterkuehlt (Frostruestung)
  12484,  -- Unterkuehlt (Blizzard)
  8056,   -- Frostschock
  13810,  -- Frostfalle-Aura
  12494,  -- Frostbiss
  8398,   -- Frostblitzsalve
  339,    -- Wucherwurzeln
  1715,   -- Kniesehne
  23694,  -- Verbesserte Kniesehne
  12323,  -- Durchdringendes Heulen
  2974,   -- Zurechtstutzen
  19229,  -- Verbessertes Zurechtstutzen
  19306,  -- Gegenangriff
  19185,  -- Fesseln (Entrapment)
  5116,   -- Erschuetternder Schuss
  3409,   -- Verkrueppelndes Gift
  7992,   -- Verlangsamendes Gift
  11443,  -- Verkrueppeln
  15407,  -- Gedankenschinden
  3600,   -- Erdbindung
  1604,   -- Benommen
  18223,  -- Fluch der Erschoepfung
  6533,   -- Netz
  13099,  -- Netzwerfer
  11820,  -- Elektrifiziertes Netz
  745,    -- Gespinst
  4962,   -- Umhuellendes Gespinst
  31589,  -- Verlangsamen
  45524,  -- Eisige Ketten
  -- Gemeldet von Spielern (Discord #debuff-liste)
  11922,  -- Wucherwurzeln (Blutbluetenfalle, Un'Goro)
}

-- NEU: Art fest eingebauter Debuffs (falls das Spiel sie nicht oder geheim meldet)
local KNOWN_TYPE_IDS = {
  [14110] = "Poison", -- Blutbluetengift (Blutbluetenfalle / -schinder, Un'Goro)
  [11922] = "Magic",  -- Wucherwurzeln (Blutbluetenfalle)
}
local KNOWN_TYPE_FALLBACK = {
  ["blutblütengift"] = "Poison", ["bloodpetal poison"] = "Poison",
}
local KNOWN_TYPE_NAMES
-- NEU 1.4.10: eigene Eintraege mit Art (/hh liste add Giftstachel gift)
local function CustomTypes()
  local db = HeilHelferDB
  if type(db) ~= "table" then return nil end
  if type(db.customType) ~= "table" then db.customType = {} end
  return db.customType
end

local function KnownType(id, n)
  local ct = CustomTypes()
  if ct then
    if id and ct[tostring(id)] then return ct[tostring(id)] end
    if n and ct[n:lower()] then return ct[n:lower()] end
  end
  if id and KNOWN_TYPE_IDS[id] then return KNOWN_TYPE_IDS[id] end
  if not n then return nil end
  if not KNOWN_TYPE_NAMES then
    KNOWN_TYPE_NAMES = {}
    for k, v in pairs(KNOWN_TYPE_FALLBACK) do KNOWN_TYPE_NAMES[k] = v end
    for kid, v in pairs(KNOWN_TYPE_IDS) do
      local nm = SpellNameByID(kid)
      -- Wucherwurzeln heisst wie der Druiden-Zauber (auch Magie) – passt
      if nm then KNOWN_TYPE_NAMES[nm:lower()] = v end
    end
  end
  return KNOWN_TYPE_NAMES[n:lower()]
end

-- Ersatznamen, falls das Spiel einen Namen nicht liefert
local MOVE_FALLBACK = {
  "Frost Nova", "Frostnova", "Frostbolt", "Frostblitz", "Cone of Cold", "Kältekegel",
  "Chilled", "Unterkühlt", "Frost Shock", "Frostschock", "Entangling Roots", "Wucherwurzeln",
  "Hamstring", "Kniesehne", "Piercing Howl", "Durchdringendes Heulen", "Wing Clip", "Zurechtstutzen",
  "Concussive Shot", "Erschütternder Schuss", "Crippling Poison", "Verkrüppelndes Gift",
  "Mind Flay", "Gedankenschinden", "Earthbind", "Dazed", "Benommen",
  "Curse of Exhaustion", "Fluch der Erschöpfung", "Net", "Netz", "Web",
  -- Gemeldet von Spielern (Discord #debuff-liste)
  "Fest Frieren",
}

local MOVE, MOVE_ID, MOVE_LIST = {}, {}, {}

local function AddMove(n)
  if type(n) ~= "string" or n == "" then return end
  local k = n:lower()
  if not MOVE[k] then
    MOVE[k] = true
    MOVE_LIST[#MOVE_LIST + 1] = n
  end
end

local function BuildMoveList()
  MOVE, MOVE_ID, MOVE_LIST = {}, {}, {}
  for _, id in ipairs(MOVE_IDS) do
    MOVE_ID[id] = true
    AddMove(SpellNameByID(id))
  end
  for _, n in ipairs(MOVE_FALLBACK) do AddMove(n) end
  -- NEU: Eintraege der eigenen Liste duerfen auch Zauber-IDs sein (z. B. 12345)
  for _, n in ipairs(HeilHelferDB.custom or {}) do
    local id = tonumber(n:match("^%s*(%d+)%s*$") or "")
    if id then
      MOVE_ID[id] = true
      AddMove(SpellNameByID(id))
    else
      AddMove(n)
    end
  end
end

-- Anzeige eines Listeneintrags: bei IDs mit Namen aus dem Spiel
local function CustomLabel(n)
  local id = tonumber((n or ""):match("^%s*(%d+)%s*$") or "")
  if id then
    local nm = SpellNameByID(id)
    return nm and (n .. " (" .. nm .. ")") or n
  end
  return n
end

local TYPE_SHOW = { de = { Poison = "Gift", Disease = "Krankheit", Magic = "Magie" },
  en = { Poison = "poison", Disease = "disease", Magic = "magic" } }
local function CustomListText(list)
  local out = {}
  for k, n in ipairs(list or {}) do out[k] = CustomLabel(n) end
  -- NEU 1.4.10: Eintraege mit Art (bannbar) dazu
  local db = HeilHelferDB
  if type(db) == "table" and type(db.customType) == "table" then
    local names = {}
    for key, t in pairs(db.customType) do
      local label = (db.customTypeLabel and db.customTypeLabel[key]) or key
      names[#names + 1] = CustomLabel(label) .. " [" .. ((IS_DE and TYPE_SHOW.de or TYPE_SHOW.en)[t] or t) .. "]"
    end
    table.sort(names)
    for _, x in ipairs(names) do out[#out + 1] = x end
  end
  return table.concat(out, ", ")
end

------------------------------------------------------------
-- Was kannst du gerade? (wird jede Sekunde und bei neuen Zaubern neu geprueft)
------------------------------------------------------------
local cache = {}
local function RefreshCache()
  local db = HeilHelferDB
  local hasCleanse = Knows(ID.cleanse, SPELL.cleanse)
  local hasPurify = Knows(ID.purify, SPELL.purify)
  if hasCleanse and (db.useCleanse or not hasPurify) then
    cache.disp, cache.magic = SPELL.cleanse, true
  elseif hasPurify then
    cache.disp, cache.magic = SPELL.purify, false
  else
    cache.disp, cache.magic = nil, false
  end
  cache.freedom = Knows(ID.freedom, SPELL.freedom)
end

------------------------------------------------------------
-- Debuffs lesen
------------------------------------------------------------
local function GetAura(unit, i, filter)
  if CUA and CUA.GetAuraDataByIndex then
    local ok, a = pcall(CUA.GetAuraDataByIndex, unit, i, filter)
    if ok then
      if type(a) == "table" then return a end
      return nil
    end
  end
  if UnitAura then
    local name, icon, count, dtype, dur, exp, _, _, _, spellId = try(UnitAura, unit, i, filter)
    if type(name) ~= "nil" then
      return { name = name, icon = icon, applications = count, dispelName = dtype,
               duration = dur, expirationTime = exp, spellId = spellId }
    end
  end
  return nil
end

local function DispAllowed(t)
  local db = HeilHelferDB
  if t == "Poison" then return db.poison end
  if t == "Disease" then return db.disease end
  if t == "Magic" then return db.magic and cache.magic end
  return false
end

------------------------------------------------------------
-- FIX 1.1: Erkennung ueber den Tooltip-Text des Debuffs.
-- Viele Fesseln/Verlangsamungen von Gegnern haben eigene Namen, die in
-- keiner Liste stehen. Der Tooltip sagt es aber immer, z. B.
-- "Bewegungsunfaehig" oder "Bewegungsgeschwindigkeit um 50% verringert".
-- Oben rechts steht ausserdem die Art (Gift, Krankheit, Magie).
------------------------------------------------------------
local MOVE_WORDS = {
  "bewegung", "bewegen", "gewurzelt", "gefesselt", "festgefroren", "immobil",
  "movement", "rooted", "snared", "cannot move", "can't move", "unable to move",
  -- NEU: mehr eindeutige Woerter fuer Fesseln mit eigenen Namen
  "eingefroren", "festgehalten", "festfrieren", "fest frieren",
  "frozen in place", "frozen solid", "ensnared", "entangled",
}
-- NEU: "verlangsamt"/"slowed" zaehlen nur, wenn die Zeile nicht von Angriffs-
-- oder Zaubertempo spricht (das entfernt Segen der Freiheit nicht, z. B. Donnerknall)
local MOVE_WEAK = { "verlangsamt", "slowed", "speed reduced" }
local MOVE_EXCLUDE = { "angriff", "zauber", "attack", "casting", "cast speed" }
local function MoveLine(low)
  for _, w in ipairs(MOVE_WORDS) do
    if low:find(w, 1, true) then return true end
  end
  for _, x in ipairs(MOVE_EXCLUDE) do
    if low:find(x, 1, true) then return false end
  end
  for _, w in ipairs(MOVE_WEAK) do
    if low:find(w, 1, true) then return true end
  end
  return false
end
local TYPE_WORDS = {
  Gift = "Poison", Krankheit = "Disease", Magie = "Magic", Fluch = "Curse",
  Poison = "Poison", Disease = "Disease", Magic = "Magic", Curse = "Curse",
}

-- FIX 1.4.3: WoW Forever liefert die Debuff-Art teils uebersetzt
-- ("Gift" statt "Poison"). Vorher wurde "Gift" dann als unbekannt
-- verworfen und Giftspucke & Co. nie angezeigt.
local function NormType(t)
  if type(t) ~= "string" or t == "" then return nil end
  if TYPE_WORDS[t] then return TYPE_WORDS[t] end
  local low = t:lower()
  for w, v in pairs(TYPE_WORDS) do
    if low == w:lower() then return v end
  end
  return nil
end

local scanTip
local function TooltipLines(unit, index, filter, inst)
  local out = {}
  -- 1.4.8: Ueber die Aura-Kennnummer fragen – nur fuer Debuffs, die gerade
  -- erst auftauchen (UNIT_AURA, noch kein Index) oder wenn die normale
  -- Abfrage nichts liefert. FIX: vorher hatte diese Abfrage Vorrang und
  -- lieferte im Kampf Zeilen ohne die Art (Krankheit/Magie) – dadurch
  -- wurden diese Debuffs im Kampf nicht mehr angezeigt.
  local function ByInstance()
    if not (inst and C_TooltipInfo and C_TooltipInfo.GetUnitDebuffByAuraInstanceID) then return end
    local ok, data = pcall(C_TooltipInfo.GetUnitDebuffByAuraInstanceID, unit, inst, filter)
    if ok and type(data) == "table" and type(data.lines) == "table" then
      for _, l in ipairs(data.lines) do
        local a, b = plain(l.leftText), plain(l.rightText)
        if type(a) == "string" then out[#out + 1] = a end
        if type(b) == "string" then out[#out + 1] = b end
      end
    end
  end
  if not index or index < 1 then ByInstance() return out end
  if C_TooltipInfo and C_TooltipInfo.GetUnitDebuff then
    local ok, data = pcall(C_TooltipInfo.GetUnitDebuff, unit, index, filter)
    if ok and type(data) == "table" and type(data.lines) == "table" then
      for _, l in ipairs(data.lines) do
        local a, b = plain(l.leftText), plain(l.rightText)
        if type(a) == "string" then out[#out + 1] = a end
        if type(b) == "string" then out[#out + 1] = b end
      end
      if #out > 0 then return out end
    end
  end
  pcall(function()
    if not scanTip then
      scanTip = CreateFrame("GameTooltip", "HeilHelferScanTip", nil, "GameTooltipTemplate")
    end
    scanTip:SetOwner(WorldFrame, "ANCHOR_NONE")
    scanTip:ClearLines()
    scanTip:SetUnitDebuff(unit, index, filter)
    local n = plain(scanTip:NumLines()) or 0
    for i = 1, n do
      for _, side in ipairs({ "Left", "Right" }) do
        local fs = _G["HeilHelferScanTipText" .. side .. i]
        local t = fs and plain(fs:GetText())
        if type(t) == "string" then out[#out + 1] = t end
      end
    end
    scanTip:Hide()
  end)
  if #out == 0 then ByInstance() end
  return out
end

-- FIX 1.4.1: Nur sichere Ergebnisse dauerhaft merken. Fand der Tooltip
-- beim ersten Lesen (noch) keine Art, wird nach 2 s neu gefragt – vorher
-- blieb so eine Krankheit bis zum Neuladen unerkannt.
local classCache = {}
local NEG_RETRY = 2

local function TypeFromLine(line)
  local s = line:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):match("^%s*(.-)%s*$")
  if TYPE_WORDS[s] then return TYPE_WORDS[s] end
  local low = s:lower()
  for w, t in pairs(TYPE_WORDS) do
    if low == w:lower() then return t end
  end
  return nil
end

-- Liefert: Art ("Poison"/"Disease"/"Magic"/nil), bewegungseinschraenkend?, Name
-- NEU: Symbol-Gedaechtnis. Was ausserhalb des Kampfes erkannt wurde, wird
-- mit seinem Symbol gemerkt (dauerhaft). Haelt das Spiel im Kampf Name und
-- Zauber-ID geheim, das Symbol aber nicht, wird der Debuff daran erkannt.
local function IconMem()
  local db = HeilHelferDB
  if type(db) ~= "table" then return nil end
  if type(db.iconMem) ~= "table" then db.iconMem = {} end
  return db.iconMem
end

------------------------------------------------------------
-- NEU 0.5.2: Im Kampf sperrt WoW Forever Debuff-Abfragen ueber Index und
-- Kennnummer. Erlaubt bleibt die Frage nach einem bestimmten Zauber (Name
-- oder Zauber-ID). Darum merkt sich das Addon jeden bannbaren Debuff, den es
-- ausserhalb des Kampfes lesbar gesehen hat (Name, ID, Art), und fragt im
-- Kampf gezielt danach – dazu fest eingebaute und eigene Eintraege.
------------------------------------------------------------
local SEEN_MAX = 200
local DISP_TYPES = { Poison = true, Disease = true, Magic = true }
local function NoteSeenDisp(n, id, t)
  if not DISP_TYPES[t] then return end
  local db = HeilHelferDB
  if type(db) ~= "table" then return end
  db.seenDisp = db.seenDisp or {}
  db.seenDispId = db.seenDispId or {}
  db.seenDispN = db.seenDispN or 0
  if type(n) == "string" and n ~= "" and db.seenDisp[n] ~= t and db.seenDispN < SEEN_MAX then
    if not db.seenDisp[n] then db.seenDispN = db.seenDispN + 1 end
    db.seenDisp[n] = t
  end
  if type(id) == "number" and id > 0 and db.seenDispId[id] ~= t then db.seenDispId[id] = t end
end

local function UpFirst(s)
  return (s:gsub("^%l", string.upper))
end

-- Liste der Debuffs, nach denen im Kampf gezielt gefragt wird
local function DispCandidates()
  local names, ids = {}, {}
  for kid, t in pairs(KNOWN_TYPE_IDS) do
    ids[kid] = t
    local nm = SpellNameByID(kid)
    if nm then names[nm] = t end
  end
  for k, t in pairs(KNOWN_TYPE_FALLBACK) do names[UpFirst(k)] = t end
  local db = HeilHelferDB
  if type(db) == "table" then
    if type(db.customType) == "table" then
      for key, t in pairs(db.customType) do
        local id = tonumber(key)
        if id then
          ids[id] = t
          local nm = SpellNameByID(id)
          if nm then names[nm] = t end
        else
          local label = db.customTypeLabel and db.customTypeLabel[key]
          names[label or UpFirst(key)] = t
          if label and label ~= key then names[key] = t end
        end
      end
    end
    if type(db.seenDisp) == "table" then for n, t in pairs(db.seenDisp) do names[n] = t end end
    if type(db.seenDispId) == "table" then for id, t in pairs(db.seenDispId) do ids[id] = t end end
  end
  return names, ids
end

local function FindDispByName(unit, allowed)
  if not CUA then return nil end
  local names, ids = DispCandidates()
  local found, count = nil, 0
  local seen = {}
  if CUA.GetUnitAuraBySpellID then
    for id, t in pairs(ids) do
      if allowed(t) then
        local ok, a = pcall(CUA.GetUnitAuraBySpellID, unit, id)
        if ok and type(a) == "table" and plain(a.isHarmful) ~= false then
          count = count + 1
          seen[SpellNameByID(id) or id] = true
          if not found then found = { aura = a, kind = t, name = SpellNameByID(id), filter = "HARMFUL" } end
        end
      end
    end
  end
  if CUA.GetAuraDataBySpellName then
    for n, t in pairs(names) do
      if not seen[n] and allowed(t) then
        local ok, a = pcall(CUA.GetAuraDataBySpellName, unit, n, "HARMFUL")
        if ok and type(a) == "table" then
          count = count + 1
          if not found then found = { aura = a, kind = t, name = n, filter = "HARMFUL" } end
        end
      end
    end
  end
  return found, count
end

local function ClassifyRawInner(unit, i, a, filter)
  local t = NormType(plain(a.dispelName))
  local n = plain(a.name)
  if type(n) ~= "string" then n = nil end
  local id = plain(a.spellId)
  if type(id) ~= "number" then id = nil end

  if not t then t = KnownType(id, n) end
  local move = (n and MOVE[n:lower()]) or (id and MOVE_ID[id]) or false
  if t and move then return t, true, n end

  local key = id or n
  local c = key and classCache[key]
  if c and c.retry and GetTime() >= c.retry then c = nil end
  if not c then
    local inst = plain(a.auraInstanceID)
    local lines = TooltipLines(unit, i, filter, type(inst) == "number" and inst or nil)
    c = { move = false }
    for _, line in ipairs(lines) do
      if not c.t then c.t = TypeFromLine(line) end
      if not c.move then
        if MoveLine(line:lower()) then c.move = true end
      end
    end
    -- FIX: ohne Index (beim Auftauchen) nur sichere Treffer merken, damit die
    -- normale Abfrage kurz danach die Art noch finden kann
    if key and #lines > 0 and (i >= 1 or c.t or c.move) then
      if not (c.t or c.move) then c.retry = GetTime() + NEG_RETRY end
      classCache[key] = c
    end
  end
  NoteSeenDisp(n, id, t or c.t)
  return t or c.t, move or c.move, n
end

local function ClassifyRaw(unit, i, a, filter)
  local t, mv, n = ClassifyRawInner(unit, i, a, filter)
  local icon = plain(a.icon)
  if type(icon) ~= "number" and type(icon) ~= "string" then return t, mv, n end
  local mem = IconMem()
  if not mem then return t, mv, n end
  local nameKnown = type(plain(a.name)) == "string" or type(plain(a.spellId)) == "number"
  if nameKnown then
    if t or mv then
      local e = mem[icon]
      if not e or e.t ~= t or e.mv ~= (mv and true or false) then
        mem[icon] = { t = t, mv = mv and true or false }
      end
    end
  elseif not (t or mv) then
    local e = mem[icon]
    if e then return e.t, e.mv, n end
  end
  return t, mv, n
end

-- NEU: Gedaechtnis pro Aura-Kennnummer (auraInstanceID). Was einmal lesbar
-- erkannt wurde, bleibt erkannt, auch wenn WoW Forever die Werte danach
-- (z. B. im Kampf) geheim haelt. Idee aus WeakAuras.
local instMem = {}
local function Classify(unit, i, a, filter)
  local t, mv, n = ClassifyRaw(unit, i, a, filter)
  local inst = plain(a.auraInstanceID)
  if type(inst) ~= "number" then return t, mv, n end
  local now = GetTime()
  local m = instMem[unit]
  if not m then m = {}; instMem[unit] = m end
  if i == 1 and (m.prune or 0) < now then
    -- alte Eintraege (Aura laenger nicht gesehen) entfernen
    m.prune = now + 5
    for k, v in pairs(m) do
      if type(v) == "table" and v.last < now - 5 then m[k] = nil end
    end
  end
  local e = m[inst]
  if e then
    t, mv, n = t or e.t, mv or e.mv, n or e.n
  end
  if t or mv or n then
    m[inst] = { t = t, mv = mv and true or false, n = n, last = now }
  elseif e then
    e.last = now
  end
  return t, mv, n
end

-- NEU: Bei UNIT_AURA meldet das Spiel, welche Auren dazukamen oder weg sind.
-- Neue Debuffs werden sofort eingeordnet und gemerkt (wie WeakAuras es macht),
-- entfernte aus dem Gedaechtnis geloescht.
local function NoteAuraUpdate(unit, info)
  if type(info) ~= "table" or type(unit) ~= "string" then return end
  if info.addedAuras then
    for _, a in ipairs(info.addedAuras) do
      if type(a) == "table" and plain(a.isHarmful) ~= false then
        pcall(Classify, unit, 0, a, "HARMFUL")
      end
    end
  end
  local m = instMem[unit]
  if m and info.removedAuraInstanceIDs then
    for _, id in ipairs(info.removedAuraInstanceIDs) do
      local pid = plain(id)
      if pid then m[pid] = nil end
    end
  end
end

-- Kontrollverlust-Anzeige des Spiels (nur fuer dich selbst)
local function LossOfControlMove()
  local L = C_LossOfControl
  if not L or not L.GetActiveLossOfControlData then return nil end
  local n = plain(try(L.GetActiveLossOfControlDataCount))
  if type(n) ~= "number" then n = plain(try(L.GetNumEvents)) end
  if type(n) ~= "number" then return nil end
  for i = 1, n do
    local d = try(L.GetActiveLossOfControlData, i)
    if type(d) == "table" then
      local lt = plain(d.locType)
      if lt == "ROOT" or lt == "SNARE" then
        return { kind = "Move", icon = d.iconTexture, name = plain(d.displayText) }
      end
    end
  end
  return nil
end

-- Ergebnis: { disp = {...}, dispCount = n, move = {...} }

local function ScanUnit(unit)
  local st = {}
  if not plain(UnitExists(unit)) then return st end
  if plain(try(UnitIsDeadOrGhost, unit)) then return st end
  if plain(try(UnitIsConnected, unit)) == false then return st end

  local db = HeilHelferDB
  local wantDisp = cache.disp and (db.poison or db.disease or (db.magic and cache.magic))
  -- FIX 1.1: Bewegungs-Debuffs werden immer erkannt (auch wenn Segen der
  -- Freiheit gerade nicht als gelernt erkannt wird) – die Anzeige entscheidet
  -- spaeter, ob geklickt werden kann.
  local wantMove = db.move
  if not wantDisp and not wantMove then return st end

  local readableName, anyAura = false, false

  for i = 1, 40 do
    local a = GetAura(unit, i, "HARMFUL")
    if not a then break end
    anyAura = true

    local t, mv, n = Classify(unit, i, a, "HARMFUL")
    if n then readableName = true end
    if t and n then NoteSeenDisp(n, plain(a.spellId), t) end

    if wantDisp and t and DispAllowed(t) then
      st.dispCount = (st.dispCount or 0) + 1
      if not st.disp then st.disp = { aura = a, kind = t, index = i, filter = "HARMFUL" } end
    end

    if wantMove and mv and not st.move then
      st.move = { aura = a, kind = "Move", index = i, filter = "HARMFUL", name = n }
    end
  end

  -- FIX 1.1: Immer zusaetzlich fragen, welche Debuffs du laut Spiel bannen
  -- kannst (Filter "RAID") – nicht nur, wenn die Art geheim ist.
  -- FIX 1.4.1: auch fragen, wenn die normale Liste nichts geliefert hat.
  if wantDisp and not st.disp then
    for i = 1, 40 do
      local a = GetAura(unit, i, "HARMFUL|RAID")
      if not a then break end
      -- Das Spiel liefert hier nur, was du bannen kannst. Unbekannte Art
      -- trotzdem anzeigen; abgeschaltete Arten (Menue) auslassen.
      local t = NormType(plain(a.dispelName))
      if not t then
        local tt = Classify(unit, i, a, "HARMFUL|RAID")
        t = tt
      end
      if t then NoteSeenDisp(plain(a.name), plain(a.spellId), t) end
      if not t or DispAllowed(t) then
        st.dispCount = (st.dispCount or 0) + 1
        if not st.disp then
          st.disp = { aura = a, kind = t or "?", index = i, filter = "HARMFUL|RAID" }
        end
      end
    end
  end

  -- FIX: Gruppe im Kampf. Liefert die Index-Abfrage nichts, das Spiel nach
  -- den Kennnummern bannbarer Debuffs fragen (diese Liste ist nicht geheim).
  -- RAID = was DU bannen kannst; RAID_PLAYER_DISPELLABLE als Ersatz, dann
  -- aber ohne Fluch (koennen Paladine nicht).
  if wantDisp and not st.disp and CUA and CUA.GetUnitAuraInstanceIDs then
    for _, f in ipairs({ "HARMFUL|RAID", "HARMFUL|RAID_PLAYER_DISPELLABLE" }) do
      local ok, ids = pcall(CUA.GetUnitAuraInstanceIDs, unit, f)
      if ok and type(ids) == "table" then
        for _, iid in ipairs(ids) do
          local pid = plain(iid)
          local a
          if pid and CUA.GetAuraDataByAuraInstanceID then
            local okA, ad = pcall(CUA.GetAuraDataByAuraInstanceID, unit, pid)
            if okA and type(ad) == "table" then a = ad end
          end
          a = a or { auraInstanceID = pid }
          local t = NormType(plain(a.dispelName))
          if not t then t = (Classify(unit, 0, a, f)) end
          if t ~= "Curse" and (not t or DispAllowed(t)) then
            st.dispCount = (st.dispCount or 0) + 1
            if not st.disp then st.disp = { aura = a, kind = t or "?", filter = f } end
          end
        end
        if st.disp then break end
      end
    end
  end

  -- NEU 0.5.2: im Kampf (oder bei geheimen Namen) gezielt nach bekannten
  -- und gemerkten bannbaren Debuffs fragen – das erlaubt das Spiel noch.
  if wantDisp and not st.disp and (InCombatLockdown() or (anyAura and not readableName)) then
    local d, cnt = FindDispByName(unit, DispAllowed)
    if d then st.disp, st.dispCount = d, cnt end
  end

  -- Namen geheim: direkt nach jedem bekannten Bewegungs-Debuff fragen
  if wantMove and not st.move and ((anyAura and not readableName) or (not anyAura and InCombatLockdown())) and CUA and CUA.GetAuraDataBySpellName then
    for _, n in ipairs(MOVE_LIST) do
      local ok, a = pcall(CUA.GetAuraDataBySpellName, unit, n, "HARMFUL")
      if ok and type(a) == "table" then
        st.move = { aura = a, kind = "Move", name = n }
        break
      end
    end
  end

  -- FIX 1.1: Fuer dich selbst zusaetzlich die Kontrollverlust-Anzeige des
  -- Spiels fragen: meldet "gefesselt"/"verlangsamt" sofort, egal wie der
  -- Debuff heisst.
  if wantMove and not st.move and unit == "player" then
    st.move = LossOfControlMove()
  end

  return st
end

local ShowTip -- weiter unten

local function MakeIcon(parent, name, fallbackTex)
  local b = CreateFrame("Button", name, parent, "SecureActionButtonTemplate")
  b:SetSize(ICON, ICON)
  b:RegisterForClicks("AnyUp", "AnyDown")
  b.fallback = fallbackTex

  b.glow = b:CreateTexture(nil, "BACKGROUND")
  b.glow:SetPoint("TOPLEFT", -4, 4)
  b.glow:SetPoint("BOTTOMRIGHT", 4, -4)
  b.glow:SetColorTexture(0, 0, 0, 0)

  b.border = b:CreateTexture(nil, "BORDER")
  b.border:SetPoint("TOPLEFT", -2, 2)
  b.border:SetPoint("BOTTOMRIGHT", 2, -2)
  b.border:SetColorTexture(0, 0, 0, 0.6)

  b.icon = b:CreateTexture(nil, "ARTWORK")
  b.icon:SetAllPoints()
  b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  b.icon:SetTexture(fallbackTex)

  b.cd = CreateFrame("Cooldown", nil, b, "CooldownFrameTemplate")
  b.cd:SetAllPoints()

  b.count = b:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
  b.count:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -1, 2)
  b.count:SetText("")

  b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
  b:HookScript("OnEnter", function(self) ShowTip(self) end)
  b:HookScript("OnLeave", function() GameTooltip:Hide() end)
  return b
end


------------------------------------------------------------
-- NEU 0.5.2: Aura-Container des Spiels (Weg fuer den Kampf).
-- Seit den 12.1-Regeln darf ein Addon im Kampf Debuffs nicht mehr LESEN,
-- aber vom Spiel ANZEIGEN lassen: Das Addon legt einen Aura-Container an,
-- gibt ihm einen Filter ("HARMFUL|RAID" = was du bannen kannst) und eigene
-- Texturen; das Spiel fuellt sie selbst. Regeln dabei:
--   * Container nur ausserhalb des Kampfes bauen und einschalten.
--   * Reihenfolge: anlegen -> platzieren -> SetUnit -> AddAuraGroup ->
--     SetEnabled zuletzt.
--   * Nichts aus den Knoepfen zuruecklesen (im Kampf geheim).
--   * Maus aus, damit der Klick beim Laeutern-Symbol darunter ankommt.
------------------------------------------------------------
local AURA_FILTER = "HARMFUL|RAID"
local AURA_COLORS = { Poison = { 0.1, 0.8, 0.1 }, Disease = { 0.75, 0.55, 0.15 }, Magic = { 0.2, 0.5, 1 } }
local auraBoxes = {}

local function AuraTypes()
  local db = HeilHelferDB
  local types, keys = {}, {}
  if db.poison then types.Poison = true; keys[#keys + 1] = "P" end
  if db.disease then types.Disease = true; keys[#keys + 1] = "D" end
  if db.magic and cache.magic then types.Magic = true; keys[#keys + 1] = "M" end
  return types, table.concat(keys)
end

local function RetireAuraBox(c)
  if not c then return end
  pcall(c.Hide, c)
  if c.SetEnabled then pcall(c.SetEnabled, c, false) end
end

local function BuildAuraBox(b, unit, size, types, sig)
  local parent = b:GetParent()
  local ok, c = pcall(CreateFrame, "AuraContainer", nil, parent, "CustomAuraContainerTemplate")
  if not ok or not c or type(c.AddAuraGroup) ~= "function" then
    b.auraBoxErr = "CreateFrame: " .. tostring(c)
    return nil
  end
  local colorMap
  if CreateColor then
    colorMap = {}
    for t, rgb in pairs(AURA_COLORS) do colorMap[t] = CreateColor(rgb[1], rgb[2], rgb[3]) end
  end
  local okB, err = pcall(function()
    c:Hide()
    c:ClearAllPoints()
    c:SetPoint("CENTER", b, "CENTER", 0, 0)
    c:SetSize(size, size)
    c:SetFrameLevel(b:GetFrameLevel() + 6)
    if c.SetMouseClickEnabled then c:SetMouseClickEnabled(false) end
    if c.SetMouseMotionEnabled then c:SetMouseMotionEnabled(false) end
    c:SetUnit(unit)
    c:AddAuraGroup("disp", AURA_FILTER, {
      maxFrameCount = 1,
      candidateFilters = { includeDispelTypes = types },
      layout = { elementWidth = size, elementHeight = size, elementSpacing = 0, lineSpacing = 0,
                 groupSpacing = 0, elementSpacingX = 0, elementSpacingY = 0, gapX = 0 },
      initializeFrame = function(f)
        pcall(function()
          f:SetSize(size, size)
          if f.SetMouseClickEnabled then f:SetMouseClickEnabled(false) end
          if f.SetMouseMotionEnabled then f:SetMouseMotionEnabled(false) end
          if not f.lhBorder then
            -- farbiger Rahmen je Art (Gift gruen, Krankheit braun, Magie blau)
            local bd = f:CreateTexture(nil, "BACKGROUND")
            bd:SetAllPoints(f)
            bd:SetColorTexture(1, 1, 1, 1)
            f.lhBorder = bd
            local opt = { customDispelColorMap = colorMap }
            if Enum and Enum.CustomAuraButtonDispelTypeTextureStyle then
              opt.style = Enum.CustomAuraButtonDispelTypeTextureStyle.PreserveAsset
            end
            if f.AddDispelTypeTexture then pcall(f.AddDispelTypeTexture, f, bd, opt)
            elseif f.SetAuraBorder then pcall(f.SetAuraBorder, f, bd, opt) end
          end
          if not f.lhIcon then
            local ic = f:CreateTexture(nil, "ARTWORK")
            ic:SetPoint("TOPLEFT", f, "TOPLEFT", 2, -2)
            ic:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -2, 2)
            ic:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            f.lhIcon = ic
            f:SetIcon(ic)
          end
          if f.SetDurationCooldown and not f.lhCD then
            local cd = CreateFrame("Cooldown", nil, f, "CooldownFrameTemplate")
            cd:SetAllPoints(f.lhIcon)
            cd:SetReverse(true)
            cd:SetDrawEdge(false)
            if cd.SetHideCountdownNumbers then cd:SetHideCountdownNumbers(true) end
            f.lhCD = cd
            f:SetDurationCooldown(cd)
          end
        end)
      end,
    })
    c:SetEnabled(true)
  end)
  if not okB then
    pcall(c.Hide, c)
    b.auraBoxErr = tostring(err)
    return nil
  end
  c.lhSize, c.lhSig, c.lhUnit, c.lhShown = size, sig, unit, false
  b.auraBoxErr = nil
  return c
end

-- Merkt ein Laeutern-Symbol fuer den Container vor; gebaut wird beim
-- naechsten Zeichnen ausserhalb des Kampfes (dann stimmt auch die Groesse).
local function AttachAuraBox(b, unit)
  if b.wantAuraBox then return end
  b.wantAuraBox = true
  auraBoxes[#auraBoxes + 1] = b
end

local function UpdateAuraBox(b, unit, enabled)
  if not b.wantAuraBox then return end
  unit = unit or b.unit or "player"
  local c = b.auraBox
  if not InCombatLockdown() then
    local w = b:GetWidth() or 0
    local size = math.floor(w + 0.5)
    local types, sig = AuraTypes()
    if size >= 8 and (not c or c.lhSize ~= size or c.lhSig ~= sig) then
      RetireAuraBox(c)
      c = nil
      b.auraBox = nil
      if sig ~= "" then
        c = BuildAuraBox(b, unit, size, types, sig)
        b.auraBox = c
      end
    end
  end
  if not c then return end
  if c.lhUnit ~= unit then
    if pcall(c.SetUnit, c, unit) then c.lhUnit = unit else pcall(c.Hide, c); c.lhShown = false; return end
  end
  local want = (enabled and b:IsVisible()) and true or false
  if c.lhShown ~= want then
    c.lhShown = want
    if want then
      pcall(c.Show, c)
      if c.UpdateAllAuras then pcall(c.UpdateAllAuras, c) end
    else
      pcall(c.Hide, c)
    end
  end
end

------------------------------------------------------------
-- NEU 1.4.13: Warnzeile "LÄUTERN: Name" im Kampf – vom Spiel gezeigt.
-- Im Kampf verschweigt WoW Forever dem Addon fast alle Debuffs. Auch die
-- Abfrage nach Namen (seit 1.4.11) liefert nur Debuffs, die das Spiel nie
-- geheim haelt – ein Gift wie das der Giftigen Seuchenfledermaus gehoert
-- nicht dazu. Darum kam im Kampf keine Warnung, obwohl das Laeutern-Symbol
-- (Aura-Container) das Gift zeigte.
-- Loesung wie beim Laeutern-Symbol: Fuer dich und party1-4 liegt je ein
-- Aura-Container an der Warnung. Text und Symbol der Warnzeile haengen am
-- Aura-Knopf, den das Spiel NUR zeigt, wenn ein bannbarer Debuff da ist.
-- Das Addon liest dabei nichts zurueck. Im Schlachtzug sind party1-4 deine
-- eigene Gruppe.
------------------------------------------------------------
local WARN_UNITS = { "player", "party1", "party2", "party3", "party4" }
local WARN_ROW_H = 27
local WARN_ICON = 22
local warnBoxes, warnHolder = {}, nil
local warnDiag = { built = 0, shows = 0 }

local function OnWarnShow(c)
  warnDiag.shows = warnDiag.shows + 1
  warnDiag.last = GetTime()
  warnDiag.lastUnit = c.lhUnit
  -- Warnton: nur wenn die Zeile gerade gewollt ist (Container an)
  if c.lhShown and ns.LH.onWarnShow then pcall(ns.LH.onWarnShow, c.lhUnit) end
end

local function BuildWarnBox(holder, k, unit, types, sig)
  local ok, c = pcall(CreateFrame, "AuraContainer", nil, holder, "CustomAuraContainerTemplate")
  if not ok or not c or type(c.AddAuraGroup) ~= "function" then
    warnDiag.err = "CreateFrame: " .. tostring(c)
    return nil
  end
  local colorMap
  if CreateColor then
    colorMap = {}
    for t, rgb in pairs(AURA_COLORS) do colorMap[t] = CreateColor(rgb[1], rgb[2], rgb[3]) end
  end
  local y = -(k - 1) * WARN_ROW_H
  c.lhUnit, c.lhSig, c.lhShown, c.lhLabel = unit, sig, false, ""
  local okB, err = pcall(function()
    c:Hide()
    c:ClearAllPoints()
    c:SetPoint("TOP", holder, "TOP", 0, y)
    c:SetSize(WARN_ICON, WARN_ICON)
    if c.SetMouseClickEnabled then c:SetMouseClickEnabled(false) end
    if c.SetMouseMotionEnabled then c:SetMouseMotionEnabled(false) end
    c:SetUnit(unit)
    c:AddAuraGroup("warn", AURA_FILTER, {
      maxFrameCount = 1,
      candidateFilters = { includeDispelTypes = types },
      layout = { elementWidth = WARN_ICON, elementHeight = WARN_ICON, elementSpacing = 0, lineSpacing = 0,
                 groupSpacing = 0, elementSpacingX = 0, elementSpacingY = 0, gapX = 0 },
      initializeFrame = function(f)
        pcall(function()
          f:SetSize(WARN_ICON, WARN_ICON)
          if f.SetMouseClickEnabled then f:SetMouseClickEnabled(false) end
          if f.SetMouseMotionEnabled then f:SetMouseMotionEnabled(false) end
          if f.lhText then return end
          -- Text gehoert zum Aura-Knopf (nur sichtbar, wenn das Spiel ihn
          -- zeigt), steht aber mittig in der Warnung
          local fs = f:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
          pcall(fs.SetFont, fs, STANDARD_TEXT_FONT, 22, "OUTLINE")
          fs:SetTextColor(1, 0.85, 0.2)
          fs:ClearAllPoints()
          fs:SetPoint("TOP", holder, "TOP", (WARN_ICON + 6) / 2, y)
          pcall(fs.SetText, fs, c.lhLabel or "")
          f.lhText = fs
          c.lhText = fs
          -- Debuff-Symbol links neben dem Text, Rahmen in der Farbe der Art
          local bd = f:CreateTexture(nil, "BACKGROUND")
          bd:SetSize(WARN_ICON, WARN_ICON)
          bd:SetPoint("RIGHT", fs, "LEFT", -6, 0)
          bd:SetColorTexture(1, 1, 1, 1)
          local opt = { customDispelColorMap = colorMap }
          if Enum and Enum.CustomAuraButtonDispelTypeTextureStyle then
            opt.style = Enum.CustomAuraButtonDispelTypeTextureStyle.PreserveAsset
          end
          if f.AddDispelTypeTexture then pcall(f.AddDispelTypeTexture, f, bd, opt)
          elseif f.SetAuraBorder then pcall(f.SetAuraBorder, f, bd, opt) end
          local ic = f:CreateTexture(nil, "ARTWORK")
          ic:SetPoint("TOPLEFT", bd, "TOPLEFT", 2, -2)
          ic:SetPoint("BOTTOMRIGHT", bd, "BOTTOMRIGHT", -2, 2)
          ic:SetTexCoord(0.08, 0.92, 0.08, 0.92)
          if f.SetIcon then pcall(f.SetIcon, f, ic) end
          -- Warnton (wenn das Spiel uns das Auftauchen meldet)
          f:HookScript("OnShow", function() OnWarnShow(c) end)
        end)
      end,
    })
    c:SetEnabled(true)
  end)
  if not okB then
    pcall(c.Hide, c)
    warnDiag.err = tostring(err)
    return nil
  end
  warnDiag.built = warnDiag.built + 1
  warnDiag.err = nil
  return c
end

-- parent: Warnrahmen; anchor: Zeile, unter der die Warnzeilen beginnen.
-- o.enabled: Warnung an und Laeutern gelernt; o.labels[unit]: Text;
-- o.suppress[unit]: Addon zeigt fuer diese Person schon eine Warnung;
-- o.alpha: Blinken wie die normale Warnung.
local function UpdateWarnBoxes(parent, anchor, o)
  if not parent then return end
  if not warnHolder then
    warnHolder = CreateFrame("Frame", nil, parent)
    warnHolder:SetSize(1, 1)
  end
  if warnHolder.lhAnchor ~= anchor then
    warnHolder.lhAnchor = anchor
    warnHolder:ClearAllPoints()
    warnHolder:SetPoint("TOP", anchor, "BOTTOM", 0, -3)
  end
  local combat = InCombatLockdown() and true or false
  if not combat then
    local types, sig = AuraTypes()
    if not cache.disp then sig = "" end
    for k, unit in ipairs(WARN_UNITS) do
      local c = warnBoxes[k]
      if not c or c.lhSig ~= sig then
        RetireAuraBox(c)
        warnBoxes[k] = nil
        if sig ~= "" then warnBoxes[k] = BuildWarnBox(warnHolder, k, unit, types, sig) end
      end
    end
  end
  for k, unit in ipairs(WARN_UNITS) do
    local c = warnBoxes[k]
    if c then
      local label = o.labels and o.labels[unit] or ""
      if c.lhLabel ~= label then
        c.lhLabel = label
        if c.lhText then pcall(c.lhText.SetText, c.lhText, label) end
      end
      if c.lhText and o.alpha then pcall(c.lhText.SetAlpha, c.lhText, o.alpha) end
      local ex = UnitExists(unit)
      local exists = plain(ex)
      if exists == nil and ex ~= nil then exists = true end -- geheim: lieber zeigen
      local want = (o.enabled and combat and exists and not (o.suppress and o.suppress[unit])) and true or false
      if c.lhShown ~= want then
        c.lhShown = want
        if want then
          pcall(c.Show, c)
          if c.UpdateAllAuras then pcall(c.UpdateAllAuras, c) end
        else
          pcall(c.Hide, c)
        end
      end
    end
  end
end

local function WarnBoxStatus()
  local out = {}
  for k, unit in ipairs(WARN_UNITS) do
    local c = warnBoxes[k]
    out[#out + 1] = unit .. "=" .. (c and (c.lhShown and "an" or "bereit") or "fehlt")
  end
  return table.concat(out, ", "), warnDiag
end

local function Show(name)
  if not FORCED or not name then return name end
  local tbl = SPELL_SHOW[IS_DE and "de" or "en"]
  for key, loc in pairs(SPELL) do
    if loc == name and tbl[key] then return tbl[key] end
  end
  return name
end

-- NEU 1.4.12: Tooltip des Laeutern-Symbols zeigt, WAS gebannt wird:
-- Name des Debuffs, Art (Gift/Krankheit/Magie in Farbe), Ziel und ob es
-- noch mehr zu bannen gibt.
local function DebuffName(unit, d)
  if type(d) ~= "table" then return nil end
  local n = plain(d.name)
  if type(n) ~= "string" and type(d.aura) == "table" then n = plain(d.aura.name) end
  if type(n) ~= "string" and type(d.aura) == "table" then
    local id = plain(d.aura.spellId)
    if type(id) == "number" then n = SpellNameByID(id) end
  end
  if type(n) ~= "string" and type(d.aura) == "table" then
    local inst = plain(d.aura.auraInstanceID)
    local m = inst and instMem[unit]
    if m and type(m[inst]) == "table" then n = m[inst].n end
  end
  if type(n) ~= "string" or n == "" then return nil end
  return n
end

-- Zeile mit Text, der im Kampf geheim sein kann: erst lesbar, sonst den
-- geheimen Wert direkt ans Spiel geben (darf es anzeigen), sonst Ersatz.
local function TipLine(text, raw, fallback, r, g, b)
  if text then GameTooltip:AddLine(text, r, g, b); return true end
  if raw ~= nil and pcall(GameTooltip.AddLine, GameTooltip, raw, r, g, b) then return true end
  if fallback then GameTooltip:AddLine(fallback, r, g, b) end
  return false
end

-- Spiel-eigenen Tooltip des Debuffs zeigen (klappt auch, wenn das Addon die
-- Werte nicht lesen darf; das Spiel schreibt die Art oben rechts dazu).
local function GameDebuffTip(unit, d)
  local ok = false
  if d and d.index then
    ok = pcall(GameTooltip.SetUnitDebuff, GameTooltip, unit, d.index, d.filter)
  end
  if not ok and d and type(d.aura) == "table" and GameTooltip.SetUnitDebuffByAuraInstanceID then
    local id = d.aura.auraInstanceID
    if id then ok = pcall(GameTooltip.SetUnitDebuffByAuraInstanceID, GameTooltip, unit, id) end
  end
  if not ok and not d then
    -- Im Kampf: Der Aura-Container zeigt den Debuff, das Addon kennt ihn
    -- nicht. Das Spiel nach dem ersten Debuff fragen, den du bannen kannst.
    ok = pcall(GameTooltip.SetUnitDebuff, GameTooltip, unit, 1, AURA_FILTER)
  end
  if ok then
    local okN, n = pcall(GameTooltip.NumLines, GameTooltip)
    n = okN and plain(n) or nil
    if type(n) == "number" and n < 1 then ok = false end
  end
  return ok
end

local function TipTarget(unit)
  local raw = try(UnitName, unit)
  local nm = plain(raw)
  if type(nm) ~= "string" then nm = nil end
  local r, g, bl = 1, 1, 1
  local _, cls = try(UnitClass, unit)
  cls = plain(cls)
  local cc = type(cls) == "string" and RAID_CLASS_COLORS and RAID_CLASS_COLORS[cls]
  if cc then r, g, bl = cc.r, cc.g, cc.b end
  if nm then
    GameTooltip:AddLine(T.TIP_TARGET:format(nm), r, g, bl)
  elseif raw ~= nil then
    -- Name geheim: ohne Formatierung anhaengen lassen
    if not pcall(GameTooltip.AddDoubleLine, GameTooltip, T.TIP_TARGET:format(""), raw, 0.8, 0.8, 0.8, r, g, bl) then
      return
    end
  end
end

local function ShowDispTip(b)
  local unit = b.unit or "player"
  local d = b.data
  local title = Show(cache.disp or SPELL.purify) or "?"
  local name = DebuffName(unit, d)
  local known = d and d.kind and d.kind ~= "?" and T[d.kind]

  if d and (name or known) then
    -- Eigene, kompakte Anzeige: Zauber, Art, Debuff, Ziel
    local c = TYPE_COLOR[d.kind] or TYPE_COLOR["?"]
    GameTooltip:SetText(title)
    if not cache.disp then GameTooltip:AddLine(T.NOT_LEARNED, 1, 0.3, 0.3) end
    GameTooltip:AddDoubleLine(T.TIP_WHAT, known or T.UNKNOWN, 1, 0.82, 0, c[1], c[2], c[3])
    TipLine(name, type(d.aura) == "table" and d.aura.name or nil, "?", c[1], c[2], c[3])
  elseif GameDebuffTip(unit, d) then
    -- Spiel-Tooltip des Debuffs steht schon da; Zauber darunter nennen
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(title, 1, 0.82, 0)
    if not cache.disp then GameTooltip:AddLine(T.NOT_LEARNED, 1, 0.3, 0.3) end
  else
    GameTooltip:SetText(title)
    if not cache.disp then GameTooltip:AddLine(T.NOT_LEARNED, 1, 0.3, 0.3) end
    if not d then GameTooltip:AddLine(T.TIP_NONE, 0.6, 0.6, 0.6) end
  end

  TipTarget(unit)
  local cnt = b.dataCount
  if d and type(cnt) == "number" and cnt > 1 then
    if cnt == 2 then GameTooltip:AddLine(T.TIP_ONE_MORE, 0.8, 0.8, 0.8)
    else GameTooltip:AddLine(T.TIP_MORE:format(cnt - 1), 0.8, 0.8, 0.8) end
  end
  GameTooltip:AddLine(" ")
  if cache.disp then GameTooltip:AddLine(T.TIP_L:format(Show(cache.disp)), 0.6, 0.8, 1) end
  if cache.freedom then GameTooltip:AddLine(T.TIP_R:format(Show(SPELL.freedom)), 0.6, 0.8, 1) end
end

ShowTip = function(b)
  if not HeilHelferDB.tooltip then return end
  GameTooltip:SetOwner(b, "ANCHOR_RIGHT")
  if b.kind == "disp" then
    if not pcall(ShowDispTip, b) then
      -- Sicherheitsnetz: nie ohne Tooltip dastehen
      GameTooltip:SetOwner(b, "ANCHOR_RIGHT")
      GameTooltip:SetText(Show(cache.disp or SPELL.purify) or "?")
    end
    GameTooltip:Show()
    return
  end
  local d = b.data
  local shown = false
  if d and d.index then
    shown = pcall(GameTooltip.SetUnitDebuff, GameTooltip, b.unit, d.index, d.filter)
  end
  if not shown and d and d.aura and GameTooltip.SetUnitDebuffByAuraInstanceID then
    local id = d.aura.auraInstanceID
    if id then shown = pcall(GameTooltip.SetUnitDebuffByAuraInstanceID, GameTooltip, b.unit, id) end
  end
  if not shown then
    GameTooltip:SetText(Show(SPELL.freedom) or "?")
    if not cache.freedom then GameTooltip:AddLine(T.NOT_LEARNED, 1, 0.3, 0.3) end
  end
  if cache.freedom then
    GameTooltip:AddLine(T.TIP_L:format(Show(SPELL.freedom)), 0.6, 0.8, 1)
  end
  GameTooltip:Show()
end

local function ClearCD(b)
  if not b.cdOn then return end
  if b.cd.Clear then b.cd:Clear() else b.cd:SetCooldown(0, 0) end
  b.cdOn = nil
end

local function SetVis(b, a)
  b.icon:SetAlpha(a)
  b.border:SetAlpha(a)
  b.cd:SetAlpha(a)
  b.count:SetAlpha(a)
end

-- Zeichnet ein Symbol.
-- Rueckgabe: nil = nichts zu tun, "go" = jetzt klicken,
-- "far" = zu weit weg, "cd" = Zauber hat noch Abklingzeit
-- FIX 1.1: Die Warnung kommt jetzt immer sofort, auch bei Abklingzeit oder
-- zu grosser Entfernung (dann mit Hinweis), statt unterdrueckt zu werden.
local function DrawIconRaw(b, d, spell, known, enabled, unit, count)
  b.data = d
  b.dataCount = count
  -- NEU 1.4.12: offenen Tooltip mitziehen, wenn sich der Debuff aendert
  if GameTooltip:IsOwned(b) and (b.tipAt or 0) < GetTime() then
    b.tipAt = GetTime() + 0.5
    pcall(ShowTip, b)
  end
  local db = HeilHelferDB
  pcall(UpdateAuraBox, b, unit, enabled)

  if not enabled then
    b.icon:SetTexture(b.fallback)
    b.icon:SetDesaturated(true)
    b.icon:SetVertexColor(1, 1, 1)
    b.glow:SetColorTexture(0, 0, 0, 0)
    b.border:SetColorTexture(0, 0, 0, 0.6)
    b.count:SetText("")
    ClearCD(b)
    SetVis(b, db.hideEmpty and 0 or 0.2)
    return nil
  end

  local onCD, cs, cdur = false, nil, nil
  if known then onCD, cs, cdur = SpellOnCD(spell) end

  if not d then
    local _, ic = SpellData(spell)
    if not (ic and pcall(b.icon.SetTexture, b.icon, ic)) then b.icon:SetTexture(b.fallback) end
    b.icon:SetDesaturated(true)
    b.icon:SetVertexColor(1, 1, 1)
    b.glow:SetColorTexture(0, 0, 0, 0)
    b.border:SetColorTexture(0, 0, 0, 0.6)
    b.count:SetText("")
    if onCD and pcall(b.cd.SetCooldown, b.cd, cs, cdur) then b.cdOn = true else ClearCD(b) end
    -- NEU: Im Kampf kann das Addon Debuffs nicht mehr lesen. Dann zeigt der
    -- Aura-Container darunter sie an – das Symbol wird dafuer durchsichtig.
    SetVis(b, db.hideEmpty and 0 or 0.35)
    return nil
  end

  -- Es gibt etwas zu tun
  local tex = d.icon or (d.aura and d.aura.icon)
  if type(tex) == "nil" or not pcall(b.icon.SetTexture, b.icon, tex) then
    b.icon:SetTexture(TEX[d.kind] or b.fallback)
  end
  SetVis(b, 1)

  local c = TYPE_COLOR[d.kind] or TYPE_COLOR["?"]
  b.border:SetColorTexture(c[1], c[2], c[3], 1)
  b.count:SetText((count and count > 1) and ("x" .. count) or "")

  -- Uhr: Abklingzeit des Zaubers, sonst Restzeit des Debuffs
  if onCD and pcall(b.cd.SetCooldown, b.cd, cs, cdur) then
    b.cdOn = true
  elseif d.aura then
    local ok = pcall(function()
      local du, ex = d.aura.duration, d.aura.expirationTime
      if du and du > 0 and ex then
        b.cd:SetCooldown(ex - du, du)
        b.cdOn = true
      else
        ClearCD(b)
      end
    end)
    if not ok then ClearCD(b) end
  else
    ClearCD(b)
  end

  -- Zauber (noch) nicht gelernt: Debuff zeigen, aber nicht klickbar markieren
  if not known then
    b.icon:SetDesaturated(true)
    b.icon:SetVertexColor(1, 1, 1)
    b.glow:SetColorTexture(0, 0, 0, 0)
    return nil
  end

  b.icon:SetDesaturated(false)
  local range = true
  if unit ~= "player" then range = SpellInRange(spell, unit) end
  if SpellUsable(spell) then b.icon:SetVertexColor(1, 1, 1) else b.icon:SetVertexColor(0.45, 0.45, 1) end

  if range == false then
    b.glow:SetColorTexture(1, 0.15, 0.15, 0.8)          -- rot: zu weit weg
    return "far"
  end
  local p = 0.775 + 0.225 * math.sin(GetTime() * 7)
  if onCD then
    b.glow:SetColorTexture(1, 0.8, 0, 0.6 * p)          -- gelb: gleich wieder bereit
    return "cd"
  end
  b.glow:SetColorTexture(0.1, 1, 0.1, 0.9 * p)          -- gruen blinkend: jetzt klicken
  return "go"
end

-- NEU: Leuchtrahmen wie bei Zauber-Procs auf der Aktionsleiste, solange das
-- Symbol jetzt klickbar ist. Nutzt Blizzards eigenen Effekt, falls vorhanden.
local function ProcGlow(b, on)
  on = (on and HeilHelferDB and HeilHelferDB.procGlow) and true or false
  if b.procOn == on then return end
  b.procOn = on
  local M = ActionButtonSpellAlertManager
  if on then
    if M and M.ShowAlert then pcall(M.ShowAlert, M, b)
    elseif ActionButton_ShowOverlayGlow then pcall(ActionButton_ShowOverlayGlow, b) end
  else
    if M and M.HideAlert then pcall(M.HideAlert, M, b)
    elseif ActionButton_HideOverlayGlow then pcall(ActionButton_HideOverlayGlow, b) end
  end
end

local function DrawIcon(b, d, spell, known, enabled, unit, count)
  local res = DrawIconRaw(b, d, spell, known, enabled, unit, count)
  ProcGlow(b, res == "go" and b:IsVisible())
  return res
end

-- NEU: Debuff von einem Boss? (fuer die Reihenfolge der Warnungen)
local function IsBoss(d)
  return (d and type(d.aura) == "table" and plain(d.aura.isBossAura) == true) and true or false
end


-- NEU 1.4.10: Art-Woerter am Ende eines Eintrags
local TYPE_ARG = { gift = "Poison", poison = "Poison", krankheit = "Disease", disease = "Disease",
  magie = "Magic", magic = "Magic" }

local function AddCustom(name, quiet)
  name = (name or ""):gsub("^%s+", ""):gsub("%s+$", "")
  if name == "" then return end
  -- "/hh liste add Giftstachel gift": bannbarer Debuff mit fester Art statt
  -- Bewegungs-Debuff. Vorher landete jeder Eintrag nur in der Bewegungsliste
  -- (Freiheit), deshalb wurde ein eingetragenes Gift nie als Gift erkannt.
  local base, tw = name:match("^(.-)%s+(%S+)$")
  local ty = tw and TYPE_ARG[tw:lower()]
  if ty and base ~= "" then
    local ct = CustomTypes()
    local id = tonumber(base:match("^%s*(%d+)%s*$") or "")
    local key = id and tostring(id) or base:lower()
    ct[key] = ty
    HeilHelferDB.customTypeLabel = HeilHelferDB.customTypeLabel or {}
    HeilHelferDB.customTypeLabel[key] = base
    classCache = {}
    if ns.LH.onChange then ns.LH.onChange() end
    if not quiet then
      Print((IS_DE and "Hinzugefügt: %s als %s" or "Added: %s as %s"):format(CustomLabel(base), (IS_DE and TYPE_SHOW.de or TYPE_SHOW.en)[ty]))
    end
    return true
  end
  local list = HeilHelferDB.custom
  for _, n in ipairs(list) do
    if n:lower() == name:lower() then return end
  end
  list[#list + 1] = name
  BuildMoveList()
  if ns.LH.onChange then ns.LH.onChange() end
  if not quiet then Print((IS_DE and "Hinzugefügt: " or "Added: ") .. CustomLabel(name)) end
  return true
end

local function RemoveCustom(name)
  local ct = CustomTypes()
  if ct then
    local key = (name or ""):gsub("^%s+", ""):gsub("%s+$", ""):lower()
    ct[key] = nil
    if HeilHelferDB.customTypeLabel then HeilHelferDB.customTypeLabel[key] = nil end
  end
  local list = HeilHelferDB.custom
  for k = #list, 1, -1 do
    if list[k]:lower() == (name or ""):lower() then table.remove(list, k) end
  end
  BuildMoveList()
  if ns.LH.onChange then ns.LH.onChange() end
end


------------------------------------------------------------
-- Schnittstelle fuer HeilHelfer.lua
------------------------------------------------------------
-- NEU 1.4.4: Sprache vom Hauptmodul uebernehmen
local function SetLanguage(de, forced)
  IS_DE, FORCED = de, forced
  for k in pairs(T) do T[k] = nil end
  for k, v in pairs(de and T_DE or T_EN) do T[k] = v end
end

ns.LH = { SetLanguage = SetLanguage,
  T = T, TEX = TEX, SPELL = SPELL, cache = cache,
  ResolveSpells = ResolveSpells, BuildMoveList = BuildMoveList, RefreshCache = RefreshCache,
  ScanUnit = ScanUnit, MakeIcon = MakeIcon, DrawIcon = DrawIcon,
  AttachAuraBox = AttachAuraBox,
  UpdateWarnBoxes = UpdateWarnBoxes, WarnBoxStatus = WarnBoxStatus, WARN_UNITS = WARN_UNITS,
  IsBoss = IsBoss, ProcGlow = ProcGlow, NoteAuraUpdate = NoteAuraUpdate,
  AddCustom = AddCustom, RemoveCustom = RemoveCustom,
  GetAura = GetAura, Classify = Classify, CustomListText = CustomListText, LossOfControlMove = LossOfControlMove,
  plain = plain,
}
