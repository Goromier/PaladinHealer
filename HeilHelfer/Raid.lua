-- Heil-Helfer – Schlachtzugs-Modul
-- 8 Gruppen und eine Tank-Gruppe, jede einzeln verschiebbar. Benutzt WoWs
-- eigene Gruppenrahmen (SecureGroupHeader): Spieler erscheinen und
-- verschwinden damit auch im Kampf zuverlaessig.

local ADDON, ns = ...
local R = {}
ns.Raid = R

local A -- Schnittstelle aus HeilHelfer.lua (wird in R.Init gesetzt)

-- Kachelgroessen je Ansicht
local PRESETS = {
  [10] = { w = 112, h = 40, pct = true },
  [25] = { w = 92,  h = 34, pct = true },
  [40] = { w = 76,  h = 30, pct = false },
}
local SPACING = 3
local GROUP_GAP = 10
local FLAT = "Interface\\Buttons\\WHITE8X8"

local KEYS = { "tank", "1", "2", "3", "4", "5", "6", "7", "8" }
local headers, anchors = {}, {}
local tiles = {}          -- alle geschmueckten Kacheln (echte und Test-Kacheln)
local dummies = {}        -- Test-Kacheln je Gruppe
local rstate, rdirty = {}, {}
local testRaid = nil
local curPreset = 25
local EMPTY = {}

local function db() return HeilHelferDB end

------------------------------------------------------------
-- Welche Ansicht gilt gerade?
------------------------------------------------------------
local function GroupSize()
  local n = A.plain(A.try(GetNumGroupMembers)) or A.plain(A.try(GetNumRaidMembers)) or 0
  return type(n) == "number" and n or 0
end

local function WantedPreset()
  if testRaid then return testRaid end
  local m = db().raidMode
  if m == "10" or m == "25" or m == "40" then return tonumber(m) end
  local n = GroupSize()
  if n <= 10 then return 10 elseif n <= 25 then return 25 end
  return 40
end

------------------------------------------------------------
-- Anker (verschiebbarer Griff je Gruppe)
------------------------------------------------------------
local function GroupLabel(key)
  if key == "tank" then return A.IS_DE and "Tanks" or "Tanks" end
  return (A.IS_DE and "Gruppe " or "Group ") .. key
end

local function DefaultPos(key, p)
  local x0, y0 = 300, -200
  if key == "tank" then return x0 - (p.w + GROUP_GAP * 3), y0 end
  local i = tonumber(key)
  return x0 + (i - 1) * (p.w + GROUP_GAP), y0
end

local function PlaceAnchor(a)
  a:ClearAllPoints()
  local saved = db().raidPos and db().raidPos[a.key]
  if saved then
    a:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", saved[1], saved[2])
  else
    local x, y = DefaultPos(a.key, PRESETS[curPreset])
    a:SetPoint("TOPLEFT", UIParent, "TOPLEFT", x, y)
  end
end

local function MakeAnchor(key)
  local a = CreateFrame("Frame", "HeilHelferRaidAnchor" .. key, UIParent)
  a:SetSize(10, 10)
  a:SetMovable(true)
  a:SetClampedToScreen(true)
  a.key = key

  local h = CreateFrame("Frame", nil, a)
  h:SetPoint("BOTTOMLEFT", a, "TOPLEFT", 0, 3)
  h:SetSize(76, 14)
  local bg = h:CreateTexture(nil, "BACKGROUND")
  bg:SetAllPoints()
  bg:SetColorTexture(0.10, 0.12, 0.16, 0.95)
  local acc = h:CreateTexture(nil, "ARTWORK")
  acc:SetPoint("TOPLEFT")
  acc:SetPoint("BOTTOMLEFT")
  acc:SetWidth(2)
  if key == "tank" then acc:SetColorTexture(0.95, 0.78, 0.30, 1) else acc:SetColorTexture(0.35, 0.65, 1, 1) end
  local fs = h:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  fs:SetPoint("LEFT", 6, 0)
  pcall(fs.SetFont, fs, STANDARD_TEXT_FONT, 9, "")
  fs:SetText(GroupLabel(key))
  h:EnableMouse(true)
  h:RegisterForDrag("LeftButton")
  h:SetScript("OnDragStart", function()
    if not db().locked and not InCombatLockdown() then a:StartMoving() end
  end)
  h:SetScript("OnDragStop", function()
    a:StopMovingOrSizing()
    db().raidPos = db().raidPos or {}
    db().raidPos[key] = { a:GetLeft(), a:GetTop() }
    PlaceAnchor(a)
  end)
  h:SetScript("OnMouseUp", function(_, btn)
    if btn == "RightButton" and HeilHelferOpenOptions then HeilHelferOpenOptions() end
  end)
  a.handle = h
  return a
end

------------------------------------------------------------
-- Kachel schmuecken (Balken, Rahmen, Mini-Bann-Symbole)
------------------------------------------------------------
local function Decorate(b, secure)
  if b.hhDone then return end
  b.hhDone = true

  b.bg = b:CreateTexture(nil, "BACKGROUND")
  b.bg:SetAllPoints()
  b.bg:SetColorTexture(0.06, 0.07, 0.09, 0.9)

  b.outline = {}
  for _, e in ipairs({ { "TOPLEFT", "TOPRIGHT", true }, { "BOTTOMLEFT", "BOTTOMRIGHT", true },
                       { "TOPLEFT", "BOTTOMLEFT", false }, { "TOPRIGHT", "BOTTOMRIGHT", false } }) do
    local t = b:CreateTexture(nil, "BORDER")
    t:SetPoint(e[1])
    t:SetPoint(e[2])
    if e[3] then t:SetHeight(1) else t:SetWidth(1) end
    t:SetColorTexture(1, 1, 1, 0.07)
    b.outline[#b.outline + 1] = t
  end

  b.hp = CreateFrame("StatusBar", nil, b)
  b.hp:SetPoint("TOPLEFT", 2, -2)
  b.hp:SetPoint("BOTTOMRIGHT", -2, 5)
  b.hp:SetStatusBarTexture(FLAT)
  b.hp:SetMinMaxValues(0, 1)
  b.hp:SetValue(1)
  local hbg = b.hp:CreateTexture(nil, "BACKGROUND")
  hbg:SetAllPoints()
  hbg:SetColorTexture(0.12, 0.13, 0.15, 0.95)

  b.mana = CreateFrame("StatusBar", nil, b)
  b.mana:SetPoint("TOPLEFT", b.hp, "BOTTOMLEFT", 0, -1)
  b.mana:SetPoint("TOPRIGHT", b.hp, "BOTTOMRIGHT", 0, -1)
  b.mana:SetHeight(2)
  b.mana:SetStatusBarTexture(FLAT)
  b.mana:SetStatusBarColor(0.30, 0.55, 1)
  b.mana:SetMinMaxValues(0, 1)

  b.strip = b.hp:CreateTexture(nil, "OVERLAY")
  b.strip:SetPoint("TOPLEFT", b, "TOPLEFT")
  b.strip:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT")
  b.strip:SetWidth(3)
  b.strip:SetColorTexture(1, 0.78, 0.15, 0)

  b.name = b.hp:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  b.name:SetPoint("LEFT", b.hp, "LEFT", 5, 0)
  b.name:SetJustifyH("LEFT")
  b.name:SetWordWrap(false)
  b.name:SetShadowColor(0, 0, 0, 0.9)
  b.name:SetShadowOffset(1, -1)

  b.pct = b.hp:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  b.pct:SetPoint("BOTTOMRIGHT", b.hp, "BOTTOMRIGHT", -2, 1)
  pcall(b.pct.SetFont, b.pct, STANDARD_TEXT_FONT, 9, "")
  b.pct:SetShadowColor(0, 0, 0, 0.9)
  b.pct:SetShadowOffset(1, -1)

  -- NEU 1.4.8: eingehende Heilung (Name und Prozent liegen darueber)
  if A.MakeIncBars then b.inc = A.MakeIncBars(b.hp, { b.name, b.pct }) end
  if A.AddIncText then A.AddIncText(b.inc, b.hp, 11, 26) end

  -- zwei kleine Bann-Symbole uebereinander am rechten Rand
  local LH = ns.LH
  local base = (b:GetName() or ("HeilHelferRaidTile" .. #tiles + 1))
  b.disp = LH.MakeIcon(b, base .. "Disp", LH.TEX.purify)
  b.move = LH.MakeIcon(b, base .. "Move", LH.TEX.freedom)
  b.disp.kind, b.move.kind = "disp", "move"
  for _, ic in ipairs({ b.disp, b.move }) do
    ic:SetFrameLevel(b.hp:GetFrameLevel() + 2)
    ic.border:ClearAllPoints()
    ic.border:SetPoint("TOPLEFT", -1, 1)
    ic.border:SetPoint("BOTTOMRIGHT", 1, -1)
    ic.glow:ClearAllPoints()
    ic.glow:SetPoint("TOPLEFT", -1, 1)
    ic.glow:SetPoint("BOTTOMRIGHT", 1, -1)
    pcall(ic.count.SetFont, ic.count, STANDARD_TEXT_FONT, 8, "OUTLINE")
    if secure then ic:SetAttribute("useparent-unit", true) end
  end
  -- NEU: Aura-Container unter dem Laeutern-Symbol (zeigt Debuffs auch im Kampf)
  LH.AttachAuraBox(b.disp)

  if secure then
    b:RegisterForClicks("AnyUp", "AnyDown")
    if A.NoteClick then b:HookScript("PreClick", A.NoteClick) end
    b:HookScript("OnEnter", function(self)
      if not db().tooltip then return end
      local u = self:GetAttribute("unit")
      if not u then return end
      GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
      pcall(GameTooltip.SetUnit, GameTooltip, u)
      GameTooltip:Show()
    end)
    b:HookScript("OnLeave", function() GameTooltip:Hide() end)
  end
  b.secure = secure
  tiles[#tiles + 1] = b
end

-- Groesse einer Kachel und ihrer Symbole (nur ausserhalb des Kampfes)
local function SizeTile(b, p)
  b:SetSize(p.w, p.h)
  local isz = math.floor((p.h - 6) / 2)
  b.disp:SetSize(isz, isz)
  b.move:SetSize(isz, isz)
  b.disp:ClearAllPoints()
  b.disp:SetPoint("TOPRIGHT", b, "TOPRIGHT", -3, -3)
  b.move:ClearAllPoints()
  b.move:SetPoint("TOPRIGHT", b.disp, "BOTTOMRIGHT", 0, -1)
  b.hp:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -(isz + 6), 5)
  pcall(b.name.SetFont, b.name, STANDARD_TEXT_FONT, p.h >= 34 and 11 or 10, "")
  b.name:SetPoint("RIGHT", b.hp, "RIGHT", -2, 0)
end

-- Klick-Belegung einer echten Kachel (nur ausserhalb des Kampfes)
local function BindTile(b)
  if not b.secure then return end
  for _, s in ipairs(A.SLOTS) do
    local a = A.ACTION_BY_KEY[db().bind[s.key]] or A.ACTION_BY_KEY.none
    local tk, sk, mk = s.mod .. "type" .. s.btn, s.mod .. "spell" .. s.btn, s.mod .. "macrotext" .. s.btn
    b:SetAttribute(sk, nil)
    b:SetAttribute(mk, nil)
    if a.key == "none" then
      b:SetAttribute(tk, nil)
    elseif a.key == "target" or a.key == "assist" or a.key == "menu" then
      b:SetAttribute(tk, (a.key == "menu") and "togglemenu" or a.key)
    else
      -- NEU 1.4.4: mit "Klick auf Tote wirkt Erlösung" ein Makro ueber die
      -- Maus-Einheit (die Kachel unter dem Mauszeiger), sonst direkt der Zauber
      local ty, mt = A.ClickAction(a, "mouseover")
      if mt and mt:find(",dead]", 1, true) then
        b:SetAttribute(tk, "macro")
        b:SetAttribute(mk, mt)
      else
        b:SetAttribute(tk, "spell")
        b:SetAttribute(sk, A.ActionName(a))
      end
    end
  end
  local LH = ns.LH
  if LH.cache.disp then
    b.disp:SetAttribute("type1", "spell")
    b.disp:SetAttribute("spell1", LH.cache.disp)
  else
    b.disp:SetAttribute("type1", nil)
  end
  b.disp:SetAttribute("type2", "spell")
  b.disp:SetAttribute("spell2", LH.SPELL.freedom)
  b.move:SetAttribute("type", "spell")
  b.move:SetAttribute("spell", LH.SPELL.freedom)
end

------------------------------------------------------------
-- Gruppen-Header
------------------------------------------------------------
local function MakeHeader(key)
  local h = CreateFrame("Frame", "HeilHelferRaidHeader" .. key, UIParent, "SecureGroupHeaderTemplate")
  h.key = key
  h:SetAttribute("template", "SecureUnitButtonTemplate")
  h:SetAttribute("templateType", "Button")
  h:SetAttribute("showRaid", true)
  h:SetAttribute("showParty", false)
  h:SetAttribute("showPlayer", true)
  h:SetAttribute("showSolo", false)
  if key == "tank" then
    h:SetAttribute("groupFilter", "MAINTANK,TANK")
    h:SetAttribute("unitsPerColumn", 8)
  else
    h:SetAttribute("groupFilter", key)
    h:SetAttribute("unitsPerColumn", 5)
  end
  h:SetAttribute("maxColumns", 1)
  h:SetAttribute("point", "TOP")
  h:SetAttribute("yOffset", -SPACING)
  h:SetAttribute("sortMethod", "INDEX")
  local p = PRESETS[curPreset]
  h:SetAttribute("tileW", p.w)
  h:SetAttribute("tileH", p.h)
  -- neue Kacheln bekommen sofort die richtige Groesse (laeuft im geschuetzten Bereich)
  h:SetAttribute("initialConfigFunction", [[
    local hdr = self:GetParent()
    self:SetWidth(hdr:GetAttribute("tileW"))
    self:SetHeight(hdr:GetAttribute("tileH"))
  ]])
  h:SetPoint("TOPLEFT", anchors[key], "TOPLEFT")
  return h
end

-- Alle Kinder eines Headers durchgehen
local function HeaderChildren(h)
  local list = {}
  for i = 1, 40 do
    local c = h:GetAttribute("child" .. i)
    if not c then break end
    list[#list + 1] = c
  end
  return list
end

-- Kacheln im Voraus anlegen, damit sie auch im Kampf fertig geschmueckt sind
local function PrecreateChildren(h)
  local n = (h.key == "tank") and 8 or 5
  h:SetAttribute("startingIndex", -(n - 1))
  h:Show()
  h:SetAttribute("startingIndex", 1)
end

------------------------------------------------------------
-- Test-Kacheln (Fake-Raid)
------------------------------------------------------------
local FAKE_CLASSES = { "WARRIOR", "PRIEST", "MAGE", "ROGUE", "DRUID", "HUNTER", "WARLOCK", "PALADIN", "SHAMAN" }
local FAKE_NAMES = { "Thorgar", "Lyria", "Brakk", "Selina", "Morvan", "Ivy", "Kaelor", "Nessa", "Duran", "Fenja",
  "Grom", "Aleri", "Torin", "Mira", "Vex", "Orla", "Bran", "Sila", "Ragna", "Tilo" }

local function FakeData(g, i)
  local n = (g - 1) * 5 + i                       -- 1..40
  local d = { name = FAKE_NAMES[((n * 7) % #FAKE_NAMES) + 1], class = FAKE_CLASSES[((n * 5) % #FAKE_CLASSES) + 1],
    pct = 0.4 + ((n * 37) % 60) / 100, mana = 0.2 + ((n * 53) % 80) / 100 }
  if n % 9 == 4 then d.pct = 0.12 + (n % 3) * 0.08 end -- ein paar mit wenig Leben
  if n % 13 == 6 then d.dead = true end
  if n % 11 == 3 then d.aggro = true end
  if n % 6 == 2 then d.lh = { disp = { kind = (n % 4 == 0) and "Disease" or "Poison",
    icon = (n % 4 == 0) and "Interface\\Icons\\Spell_Nature_NullifyDisease" or "Interface\\Icons\\Spell_Nature_NullifyPoison" }, dispCount = 1 } end
  if n % 5 == 1 then d.inc = { all = 0.22, mine = (n % 2 == 0) and 0.12 or 0 } end
  if n % 10 == 7 then d.lh = d.lh or {}; d.lh.move = { kind = "Move", icon = "Interface\\Icons\\Spell_Frost_FrostNova" } end
  return d
end

local function ShowDummies()
  for _, key in ipairs(KEYS) do
    dummies[key] = dummies[key] or {}
    local count = 0
    if testRaid then
      if key == "tank" then
        count = db().raidTanks and 2 or 0
      else
        count = (tonumber(key) <= math.ceil(testRaid / 5)) and 5 or 0
      end
    end
    local p = PRESETS[curPreset]
    for i = 1, 8 do
      local b = dummies[key][i]
      if i <= count then
        if not b then
          b = CreateFrame("Button", nil, anchors[key])
          Decorate(b, false)
          dummies[key][i] = b
        end
        SizeTile(b, p)
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", anchors[key], "TOPLEFT", 0, -((i - 1) * (p.h + SPACING)))
        b.fake = (key == "tank") and { name = (A.IS_DE and "Tank " or "Tank ") .. i, class = "WARRIOR", pct = 0.45 + i * 0.2, mana = 0, aggro = true }
          or FakeData(tonumber(key), i)
        b:Show()
      elseif b then
        b:Hide()
        b.fake = nil
      end
    end
  end
end

------------------------------------------------------------
-- Layout, Sichtbarkeit, Belegung (nur ausserhalb des Kampfes)
------------------------------------------------------------
function R.Sync()
  if not A or InCombatLockdown() then if A then A.SetPending() end return end
  local old = curPreset
  curPreset = WantedPreset()
  local p = PRESETS[curPreset]
  local mode = db().raidMode

  for _, key in ipairs(KEYS) do
    local h = headers[key]
    h:SetAttribute("tileW", p.w)
    h:SetAttribute("tileH", p.h)
    for _, c in ipairs(HeaderChildren(h)) do
      Decorate(c, true)
      SizeTile(c, p)
      BindTile(c)
    end
    -- Sichtbarkeit: nur im Schlachtzug (oder nie, wenn "Gruppe" gewaehlt)
    local show
    if mode == "party" then
      show = "hide"
    elseif key == "tank" and not db().raidTanks then
      show = "hide"
    elseif testRaid then
      show = "hide" -- im Test zeigen die Test-Kacheln
    else
      show = "[group:raid] show; hide"
    end
    RegisterStateDriver(h, "visibility", show)
  end

  -- Gruppenanzeige im Schlachtzug ausblenden
  if A.bar then
    if mode == "party" or testRaid then
      RegisterStateDriver(A.bar, "visibility", testRaid and "hide" or "show")
    else
      RegisterStateDriver(A.bar, "visibility", "[group:raid] hide; show")
    end
  end

  if old ~= curPreset then
    for _, a in pairs(anchors) do PlaceAnchor(a) end
  end
  ShowDummies()
  R.ApplyLock()
end

function R.ApplyLock()
  if not A then return end
  local unlocked = not db().locked or testRaid
  local inRaid = A.plain(A.try(IsInRaid)) or (GroupSize() > 5)
  for key, a in pairs(anchors) do
    local active = (db().raidMode ~= "party") and (inRaid or testRaid) and (key ~= "tank" or db().raidTanks)
    a.handle:SetShown(unlocked and active and true or false)
  end
end

function R.ApplyScale()
  if not A or InCombatLockdown() then return end
  for _, a in pairs(anchors) do a:SetScale(db().scale) end
  for _, h in pairs(headers) do h:SetScale(db().scale) end
end

function R.ResetPositions()
  db().raidPos = nil
  for _, a in pairs(anchors) do PlaceAnchor(a) end
end

function R.SetTest(n)
  testRaid = n
  local ok, err = pcall(R.Sync)
  if not ok then A.ShowError("Raid-Test", err) end
end
function R.GetTest() return testRaid end

------------------------------------------------------------
-- Debuffs lesen
------------------------------------------------------------
function R.MarkAura(unit) rdirty[unit] = true end

function R.Scan(full)
  if not A then return end
  local mine = rdirty.player
  for _, b in ipairs(tiles) do
    if b.secure and b:IsVisible() then
      local u = b:GetAttribute("unit")
      -- FIX 1.4.1: UNIT_AURA fuer dich kommt als "player", nicht als "raidN"
      local me = rdirty.player and A.plain(A.try(UnitIsUnit, u, "player"))
      -- FIX 1.4.8: Hat die Kachel eine andere Person bekommen (Gruppenwechsel,
      -- jemand kam dazu oder ging), sofort neu lesen. Vorher stand bis zum
      -- naechsten Durchlauf (1 s) der Debuff der vorigen Person auf der Kachel.
      local guid = u and A.plain(A.try(UnitGUID, u)) or nil
      local moved = u and (b.hhUnit ~= u or b.hhGUID ~= guid)
      if u and (full or rdirty[u] or me or moved) and db().lhEnabled then
        rdirty[u] = nil
        b.hhUnit, b.hhGUID = u, guid
        local ok, st = pcall(ns.LH.ScanUnit, u)
        rstate[u] = ok and st or EMPTY
      end
    end
  end
  if mine then rdirty.player = nil end
end

------------------------------------------------------------
-- Zeichnen
------------------------------------------------------------
local function SetBar(sb, cur, max)
  if not pcall(sb.SetMinMaxValues, sb, 0, max or 1) then sb:SetMinMaxValues(0, 1) end
  if not pcall(sb.SetValue, sb, cur or 0) then sb:SetValue(0) end
end

local function DrawTile(b, now, warns, seen)
  local d = db()
  local u = b.secure and b:GetAttribute("unit") or nil
  local fake = b.fake
  if not fake and not u then return end
  local p = PRESETS[curPreset]

  local name, cls, dead, offline, pct, aggro, far, mcur, mmax, mtype, st
  if fake then
    name, cls, dead, pct, aggro = fake.name, fake.class, fake.dead, fake.pct, fake.aggro
    SetBar(b.hp, dead and 0 or pct, 1)
    if A.DrawInc then pcall(A.DrawInc, b.inc, nil, 1, dead or not fake.inc, fake.inc) end
    mtype, mcur, mmax = 0, fake.mana, 1
    st = fake.lh or EMPTY
  else
    name = A.plain(A.try(UnitName, u))
    local _, c = A.try(UnitClass, u)
    cls = A.plain(c)
    offline = A.plain(A.try(UnitIsConnected, u)) == false
    dead = A.plain(A.try(UnitIsDeadOrGhost, u)) and true or false
    local h, m
    h, m, pct = A.ReadHealth(u)
    if dead or offline then SetBar(b.hp, 0, 1) else SetBar(b.hp, h, m) end
    if A.DrawInc then pcall(A.DrawInc, b.inc, u, m, dead or offline) end
    aggro = d.showAggro and A.HasAggro(u)
    far = d.rangeFade and not A.InRange(u)
    if A.ReadPower then
      mtype, mcur, mmax = A.ReadPower(u)
    else
      mtype = A.plain(A.try(UnitPowerType, u))
      mcur, mmax = A.try(UnitPower, u, 0), A.try(UnitPowerMax, u, 0)
    end
    st = rstate[u] or EMPTY
  end

  if type(name) == "string" then b.name:SetText(name) elseif u then pcall(b.name.SetText, b.name, (UnitName(u))) end
  local cc = cls and RAID_CLASS_COLORS and RAID_CLASS_COLORS[cls]

  if dead or offline then
    b.hp:SetStatusBarColor(0.35, 0.35, 0.35)
    b.name:SetTextColor(0.6, 0.6, 0.6)
    b.pct:SetText(offline and A.T.OFFLINE or A.T.DEAD)
  else
    if d.classColor and cc then
      b.hp:SetStatusBarColor(cc.r * 0.85, cc.g * 0.85, cc.b * 0.85)
    else
      b.hp:SetStatusBarColor(A.HealthColor(pct))
    end
    b.name:SetTextColor(1, 1, 1)
    if p.pct then
      if A.SetPctText then A.SetPctText(b.pct, pct, (not fake) and u or nil) else b.pct:SetText(pct and ("%d%%"):format(math.floor(pct * 100 + 0.5)) or "") end
    else
      b.pct:SetText("")
    end
  end

  if d.showMana and mtype ~= nil and (mtype == 0 or A.PowerColor) and not dead and not offline then
    SetBar(b.mana, mcur, mmax)
    if A.PowerColor then b.mana:SetStatusBarColor(A.PowerColor(mtype)) end
    b.mana:SetAlpha(1)
  else
    b.mana:SetAlpha(0)
  end
  b.hp:SetAlpha(far and 0.4 or 1)

  local low = pct and not dead and not offline and pct * 100 < d.threshold
  -- FIX 1.4.8: Leben geheim? Dann setzt das Spiel die Sichtbarkeit des Streifens
  local secretLow = (not pct and not dead and not offline and not fake and A.SecretLowAlpha) and A.SecretLowAlpha(u) or nil
  local r_, g_, b_, a_ = 1, 1, 1, 0.07
  if low or secretLow ~= nil then
    local pl = 0.55 + 0.45 * math.sin(now * 7)
    b.strip:SetColorTexture(1, 0.78, 0.15, pl)
    if low then r_, g_, b_, a_ = 1, 0.78, 0.15, 0.7 * pl end
  else
    b.strip:SetColorTexture(1, 0.78, 0.15, 0)
  end
  if secretLow == nil or not pcall(b.strip.SetAlpha, b.strip, secretLow) then b.strip:SetAlpha(1) end
  if aggro and not low then r_, g_, b_, a_ = 1, 0.25, 0.25, 0.9 end
  for _, t in ipairs(b.outline) do t:SetColorTexture(r_, g_, b_, a_) end

  -- Bann-Symbole
  local LH = ns.LH
  if dead or offline then st = EMPTY end
  b.disp.unit, b.move.unit = u or "player", u or "player"
  local dispOn = d.lhEnabled and (LH.cache.disp ~= nil) and (d.poison or d.disease or (d.magic and LH.cache.magic))
  local moveOn = d.lhEnabled and d.move and true or false
  local s1 = LH.DrawIcon(b.disp, st.disp, LH.cache.disp, LH.cache.disp ~= nil, dispOn, u or "player", st.dispCount)
  local s2 = LH.DrawIcon(b.move, st.move, LH.SPELL.freedom, (LH.cache.freedom or fake) and true or false, moveOn, u or "player")

  -- Warnungen (jede Person nur einmal, auch wenn sie zusaetzlich bei den Tanks steht)
  local key = u or ("fake" .. tostring(b))
  if seen[key] then return end
  seen[key] = true
  local label = type(name) == "string" and name or "?"
  if low then
    warns[#warns + 1] = { key = key .. ":heal", kind = "heal", pct = pct,
      text = A.T.W_HEAL:format(label, math.floor(pct * 100 + 0.5)) .. (far and A.T.FAR or "") }
  elseif secretLow ~= nil then
    -- Bei geheimem Leben nur Tanks und du selbst in der grossen Warnung
    -- (jede Zeile belegt ihren Platz, auch wenn sie unsichtbar ist)
    local parent = b:GetParent()
    local isTank = parent and parent.key == "tank"
    if isTank or A.plain(A.try(UnitIsUnit, u, "player")) then
      warns[#warns + 1] = { key = key .. ":heal", kind = "heal", secret = secretLow, unit = u,
        pct = isTank and 1.4 or 1.5, label = label, far = far }
    end
  end
  local suffix = { far = A.T.FAR, cd = A.T.CD }
  if s1 then warns[#warns + 1] = { key = key .. ":disp", kind = "disp", unit = u, d = st.disp, boss = LH.IsBoss(st.disp), pct = 2, text = A.T.W_DISP:format(label) .. (suffix[s1] or "") } end
  if s2 then warns[#warns + 1] = { key = key .. ":move", kind = "move", boss = LH.IsBoss(st.move), pct = 2, text = A.T.W_MOVE:format(label) .. (suffix[s2] or "") } end
end

function R.Draw(now, warns)
  if not A then return end
  local seen = {}
  local firstErr
  -- Tanks zuerst, damit ihre Warnungen vorne stehen
  -- FIX 1.4.8: Ein Fehler in einer Kachel bricht nicht mehr alle folgenden ab
  -- (vorher blieben Debuffs und Warnungen dahinter eingefroren).
  for _, b in ipairs(tiles) do
    if b:IsVisible() then
      local ok, err = pcall(DrawTile, b, now, warns, seen)
      if not ok and not firstErr then firstErr = err end
    end
  end
  if firstErr then error(firstErr, 0) end
end

-- Ist gerade die Raid-Ansicht aktiv? (Warnung zeigt dann nur die dringendsten 3)
function R.Active()
  if testRaid then return true end
  if not A or db().raidMode == "party" then return false end
  return (A.plain(A.try(IsInRaid)) or GroupSize() > 5) and true or false
end

------------------------------------------------------------
-- Start
------------------------------------------------------------
function R.Init(api)
  A = api
  local d = db()
  if d.raidMode == nil then d.raidMode = "auto" end
  if d.raidTanks == nil then d.raidTanks = true end
  curPreset = WantedPreset()
  for _, key in ipairs(KEYS) do
    anchors[key] = MakeAnchor(key)
    PlaceAnchor(anchors[key])
  end
  for _, key in ipairs(KEYS) do
    headers[key] = MakeHeader(key)
    PrecreateChildren(headers[key])
  end
  R.ApplyScale()
  R.Sync()
end
