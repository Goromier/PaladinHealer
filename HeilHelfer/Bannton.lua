-- Bann-Ton im Kampf und "sind Auren gerade lesbar?" – von Goromier
-- Diese Datei ist im Laeutern-Helfer und im Heil-Helfer gleich. Aenderungen
-- immer in beiden nachziehen.
--
-- Warum: Den Debuff im Kampf zeigt das Spiel selbst (Aura-Container). Dem
-- Addon sagt es davon nichts, und Skripte (OnShow) an diesen Knoepfen sind
-- verboten. Darum kam kein Warnton. Der erlaubte Weg ist
-- C_UnitAuras.AddAuraSound: Das Addon meldet VOR dem Kampf an, bei welchem
-- Debuff (Zauber-ID) auf welcher Person welcher Ton kommt, das Spiel spielt
-- ihn dann selbst. Die IDs stehen in BannDaten.lua, dazu kommen alle
-- Debuffs, die das Addon selbst schon gesehen hat.

local ADDON, ns = ...
local B = {}
ns.BannTon = B

local BUDGET = 300          -- Anmeldungen je Durchlauf, damit nichts ruckelt
local THROTTLE = 3          -- Sekunden zwischen zwei gleichen Toenen
local reg = {}              -- [Einheit] = { file = Ton, ids = { [ID] = Nummer oder false } }
local doneSig, nextAt = nil, 0
local lastFile = nil
local diag = { ids = 0, units = 0, ok = 0, refused = 0 }

local function plain(v) return ns.LH.plain(v) end

------------------------------------------------------------
-- Sind Auren gerade verlaesslich lesbar? Nur dann heisst "kein Segen
-- gefunden" auch wirklich "fehlt". Das Spiel sperrt sie nicht nur, solange
-- DU im Kampf bist, sondern z. B. auch kurz davor oder im Bosskampf der
-- Gruppe. Wer zu weit weg ist, dessen Buffs kennt das Spiel gar nicht.
------------------------------------------------------------
local function AurasSecret()
  local f = C_Secrets and C_Secrets.ShouldAurasBeSecret
  if type(f) ~= "function" then return false end
  local ok, v = pcall(f)
  if not ok then return false end
  return plain(v) ~= false
end

function B.Readable(unit)
  if InCombatLockdown() or AurasSecret() then return false end
  if unit ~= "player" and type(UnitIsVisible) == "function" then
    local ok, v = pcall(UnitIsVisible, unit)
    if ok and not plain(v) then return false end
  end
  if C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
    if not pcall(C_UnitAuras.GetAuraDataByIndex, unit, 1, "HELPFUL") then return false end
  end
  return true
end

------------------------------------------------------------
-- Toene an- und abmelden
------------------------------------------------------------
local function Available()
  return C_UnitAuras and type(C_UnitAuras.AddAuraSound) == "function" and type(C_UnitAuras.RemoveAuraSound) == "function"
end

-- Meldet Toene einer Person ab; gibt das uebrige Budget zurueck
local function Drop(unit, left)
  local e = reg[unit]
  for id, handle in pairs(e.ids) do
    if left <= 0 then return left end
    if handle then pcall(C_UnitAuras.RemoveAuraSound, handle); left = left - 1 end
    e.ids[id] = nil
  end
  reg[unit] = nil
  return left
end

local function WantedIDs(types, extra)
  local ids, n, sum = {}, 0, 0
  local function add(id)
    if not ids[id] then ids[id] = true; n = n + 1; sum = sum + id end
  end
  for t, list in pairs(ns.BannIDs or {}) do
    if types[t] then for _, id in ipairs(list) do add(id) end end
  end
  for id, t in pairs(extra or {}) do
    if types[t] and type(id) == "number" then add(id) end
  end
  return ids, n, sum
end

-- Bei jedem Zeichnen aufgerufen.
-- on: Ton gewuenscht; types: { Poison = true, ... }; file: Ton-Datei;
-- units: Liste der Personen; extra(): Funktion, liefert { [ID] = Art }
function B.Update(on, types, file, units, extra)
  if not Available() then return end
  local left = BUDGET
  if not on then
    -- Abmelden ist auch im Kampf erlaubt
    doneSig, nextAt = nil, 0
    for unit in pairs(reg) do
      left = Drop(unit, left)
      if left <= 0 then return end
    end
    return
  end
  local now = GetTime()
  -- Regler wird gerade bewegt: kurz warten, statt bei jeder Stufe alles neu anzumelden
  if file ~= lastFile then
    if lastFile ~= nil then nextAt = now + 1 end
    lastFile = file
  end
  if now < nextAt or InCombatLockdown() or AurasSecret() then return end

  local ids, n, sum = WantedIDs(types, extra())
  local want, names = {}, {}
  for _, u in ipairs(units) do
    if plain(UnitExists(u)) then want[u] = true; names[#names + 1] = u end
  end
  local sig = table.concat({ n, sum, tostring(file), table.concat(names, ",") }, ":")
  if sig == doneSig then nextAt = now + 1 return end
  doneSig = nil

  for unit, e in pairs(reg) do
    if not want[unit] or e.file ~= file then left = Drop(unit, left) end
    if left <= 0 then return end
  end
  local trigger = Enum and Enum.UnitAuraSoundTrigger and Enum.UnitAuraSoundTrigger.Added or 0
  for _, unit in ipairs(names) do
    local e = reg[unit]
    if not e then e = { file = file, ids = {} }; reg[unit] = e end
    for id, handle in pairs(e.ids) do
      if not ids[id] then
        if handle then pcall(C_UnitAuras.RemoveAuraSound, handle); left = left - 1 end
        e.ids[id] = nil
      end
      if left <= 0 then return end
    end
    for id in pairs(ids) do
      if e.ids[id] == nil then
        if left <= 0 then return end
        left = left - 1
        local info = { unitToken = unit, spellID = id, outputChannel = "SFX", throttleSeconds = THROTTLE }
        if type(file) == "number" then info.soundFileID = file else info.soundFileName = file end
        local ok, handle = pcall(C_UnitAuras.AddAuraSound, trigger, info)
        e.ids[id] = (ok and type(plain(handle)) == "number") and handle or false
        if not ok then diag.err = tostring(handle) end
      end
    end
  end

  -- fertig: zaehlen
  diag.ids, diag.units, diag.ok, diag.refused = n, #names, 0, 0
  for _, e in pairs(reg) do
    for _, handle in pairs(e.ids) do
      if handle then diag.ok = diag.ok + 1 else diag.refused = diag.refused + 1 end
    end
  end
  if diag.ok == 0 and diag.refused > 0 then
    -- alles abgelehnt: spaeter noch einmal von vorn versuchen
    for unit in pairs(reg) do reg[unit] = nil end
    nextAt = now + 30
    return
  end
  doneSig, nextAt = sig, now + 1
end

-- Spielt das Spiel den Ton fuer diesen Debuff schon selbst? Dann spielt das
-- Addon keinen zweiten. d: Debuff aus ScanUnit
function B.Covers(unit, d)
  local id = type(d) == "table" and type(d.aura) == "table" and plain(d.aura.spellId) or nil
  if not unit or type(id) ~= "number" then return false end
  for u, e in pairs(reg) do
    if e.ids[id] and (u == unit or plain(ns.LH.try(UnitIsUnit, u, unit))) then return true end
  end
  return false
end

------------------------------------------------------------
-- Lautstaerke des Warntons (10 - 100 %)
-- Die Toene, die das Addon selbst abspielt, macht das Spiel leiser. Beim
-- angemeldeten Bann-Ton nimmt es keine Lautstaerke an. Darum liegt dafuer
-- unter 100 % ein eigener Ton in neun Lautstaerken im Ordner Sounds
-- (erzeugt mit tools/build-bannton.py im Laeutern-Helfer). ns.TonPfad ist
-- der Pfad dorthin.
------------------------------------------------------------
function B.VolStep(v)
  v = type(v) == "number" and v or 100
  return math.max(10, math.min(100, math.floor(v / 10 + 0.5) * 10))
end

-- Ton-Datei fuer den Bann-Ton: bei 100 % der Originalton des Spiels
function B.File(vol, original)
  vol = B.VolStep(vol)
  if vol >= 100 then return original end
  return ns.TonPfad .. "Bannton_" .. vol .. ".ogg"
end

-- Ton jetzt abspielen. kit: SOUNDKIT-Nummer; bann: es ist der Bann-Ton
function B.Play(kit, vol, bann)
  vol = B.VolStep(vol)
  if vol >= 100 then pcall(PlaySound, kit) return end
  if not bann and C_Sound and C_Sound.PlaySoundWithOptions then
    local ok, played = pcall(C_Sound.PlaySoundWithOptions, { soundKitID = kit, uiSoundSubType = "SFX", volumeOverride = vol / 100 })
    if ok and played ~= false then return end
  end
  pcall(PlaySoundFile, B.File(vol), "SFX")
end

-- Schieberegler fuers Menue. get()/set(v): Wert lesen und merken;
-- test(): Ton zur Probe abspielen
function B.Slider(parent, x, y, width, label, tip, get, set, test)
  local fs = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  fs:SetPoint("TOPLEFT", x, y - 5)
  fs:SetText(label)
  local s = CreateFrame("Slider", nil, parent)
  s:SetOrientation("HORIZONTAL")
  s:SetSize(width, 20)
  s:SetPoint("TOPLEFT", x + 150, y - 1)
  s:EnableMouse(true)
  s:SetHitRectInsets(0, 0, -3, -3)
  local track = s:CreateTexture(nil, "BACKGROUND")
  track:SetPoint("LEFT", 0, 0)
  track:SetPoint("RIGHT", 0, 0)
  track:SetHeight(6)
  track:SetColorTexture(0.35, 0.35, 0.4, 0.9)
  s:SetThumbTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
  local thumb = s:GetThumbTexture()
  if thumb then thumb:SetSize(32, 32) end
  s:SetMinMaxValues(10, 100)
  s:SetValueStep(10)
  if s.SetObeyStepOnDrag then s:SetObeyStepOnDrag(true) end
  local val = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  val:SetPoint("LEFT", s, "RIGHT", 10, 0)
  local function Show() val:SetText(B.VolStep(get()) .. " %") end
  s:SetScript("OnValueChanged", function(_, v)
    v = B.VolStep(v)
    if v ~= B.VolStep(get()) then set(v) end
    Show()
  end)
  s:SetScript("OnMouseUp", function() test() end)
  s:EnableMouseWheel(true)
  s:SetScript("OnMouseWheel", function(self, delta)
    self:SetValue(B.VolStep(get()) + (delta > 0 and 10 or -10))
    test()
  end)
  s:SetScript("OnShow", function(self) self:SetValue(B.VolStep(get())) Show() end)
  s:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(label)
    GameTooltip:AddLine(tip, 1, 1, 1, true)
    GameTooltip:Show()
  end)
  s:SetScript("OnLeave", function() GameTooltip:Hide() end)
  s:SetValue(B.VolStep(get()))
  Show()
  return s
end

-- Fuer die Diagnose im Chat
function B.Status()
  if not Available() then return "Bann-Töne: Das Spiel bietet AddAuraSound nicht an." end
  return ("Bann-Töne: %d angemeldet (%d Debuffs × %d Personen), abgelehnt: %d%s%s"):format(diag.ok, diag.ids, diag.units,
    diag.refused, doneSig and "" or " – noch nicht fertig oder Ton aus",
    diag.err and (" |cffff5555Fehler: " .. diag.err .. "|r") or "")
end
