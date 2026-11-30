-- EasyFood : fenêtre de choix du buff (/easyfood, bouton de la minimap, paramètres).
local _, ns = ...
local state = ns.state
local UI, L = ns.UI, ns.L

local ui
local offset = 0     -- premier buff affiché
local keysList = {}  -- tous les buffs connus, triés

-- Texte d'un buff : le même résumé court que l'infobulle, puis les quantités
local function LabelFor(key)
  local bonus = ns.ShortBonus(EasyFoodDB.known[key])
  local label = table.concat(bonus, "\n")
  if bonus.duration then label = label .. "\n|cffb3b3b3" .. string.format(L.duration, bonus.duration) .. "|r" end
  local bags, bank = ns.CountsFor(key)
  if bags + bank > 0 then
    label = label .. "\n|cffffd100" .. string.format(L.uiCounts, bags, bank) .. "|r"
  else
    label = label .. "\n|cffff5555" .. L.uiNone .. "|r"
  end
  return label
end

local function RenderRows()
  local n = #keysList
  local maxOffset = math.max(0, n - UI.rows)
  offset = math.max(0, math.min(offset, maxOffset))

  for i = 1, UI.rows do
    local row = ui.rows[i]
    local key = keysList[offset + i]
    row.key = key
    if key then
      row.text:SetText(LabelFor(key))
      row:ClearAllPoints()
      row:SetPoint("TOPLEFT", ui, "TOPLEFT", UI.rowX, UI.rowsTop - (i - 1) * ui.rowH)
      row:SetChecked(EasyFoodDB.buff == key)
      row:Show()
    else
      row:Hide()
    end
  end

  local scrolling = n > UI.rows
  if scrolling then
    ui.scrollInfo:SetText(string.format(L.uiScroll, offset + 1, math.min(offset + UI.rows, n), n))
    -- barre de défilement : position du curseur, flèches grisées en haut / en bas de la liste
    ui.updatingBar = true
    ui.bar:SetMinMaxValues(0, maxOffset)
    ui.bar:SetValue(offset)
    ui.updatingBar = false
    ui.barUp:SetEnabled(offset > 0)
    ui.barDown:SetEnabled(offset < maxOffset)
  end
  ui.scrollInfo:SetShown(scrolling)
  ui.bar:SetShown(scrolling)
  ui.barUp:SetShown(scrolling)
  ui.barDown:SetShown(scrolling)
end

local function ScrollBy(delta)
  offset = offset + delta
  RenderRows()
end

local function OnWheel(_, delta)
  ScrollBy(delta > 0 and -1 or 1)
end

-- Barre de défilement verticale à droite de la liste (flèche haut, curseur à glisser, flèche bas).
-- Construite à la main pour marcher quelle que soit la version de l'interface du jeu.
local function BuildScrollBar()
  local function Arrow(dir, step)
    local b = CreateFrame("Button", nil, ui)
    b:SetSize(18, 18)
    local base = "Interface\\Buttons\\UI-ScrollBar-Scroll" .. dir .. "Button-"
    b:SetNormalTexture(base .. "Up")
    b:SetPushedTexture(base .. "Down")
    b:SetDisabledTexture(base .. "Disabled")
    b:SetHighlightTexture(base .. "Highlight", "ADD")
    b:SetScript("OnClick", function() ScrollBy(step) end)
    return b
  end
  ui.barUp = Arrow("Up", -1)
  ui.barUp:SetPoint("TOPRIGHT", ui, "TOPRIGHT", UI.barX, UI.barTop)
  ui.barDown = Arrow("Down", 1)
  ui.barDown:SetPoint("BOTTOMRIGHT", ui, "BOTTOMRIGHT", UI.barX, UI.barBottom)

  local bar = CreateFrame("Slider", nil, ui)
  bar:SetOrientation("VERTICAL")
  bar:SetWidth(18)
  bar:SetPoint("TOP", ui.barUp, "BOTTOM", 0, 0)
  bar:SetPoint("BOTTOM", ui.barDown, "TOP", 0, 0)
  local track = bar:CreateTexture(nil, "BACKGROUND")
  track:SetAllPoints()
  track:SetColorTexture(0, 0, 0, 0.35)
  bar:SetThumbTexture("Interface\\Buttons\\UI-ScrollBar-Knob")
  local thumb = bar:GetThumbTexture()
  thumb:SetSize(18, 24)
  thumb:SetTexCoord(0.2, 0.8, 0.125, 0.875)
  bar:SetValueStep(1)
  if bar.SetObeyStepOnDrag then bar:SetObeyStepOnDrag(true) end
  bar:EnableMouseWheel(true)
  bar:SetScript("OnMouseWheel", OnWheel)
  bar:SetScript("OnValueChanged", function(_, value)
    if ui.updatingBar then return end -- changement fait par RenderRows lui-même
    local v = math.floor(value + 0.5)
    if v ~= offset then
      offset = v
      RenderRows()
    end
  end)
  ui.bar = bar
end

local function OnRowClick(row)
  EasyFoodDB.buff = row:GetChecked() and row.key or nil
  EasyFoodDB.buffInit = true
  for _, r in ipairs(ui.rows) do r:SetChecked(r:IsShown() and r.key == EasyFoodDB.buff) end
  ns.RequestUpdate(0) -- les macros suivent tout de suite
end

local function BuildUI()
  ui = CreateFrame("Frame", "EasyFoodFrame", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
  ui:SetSize(UI.width, 190)
  ui:SetPoint("CENTER")
  ui:SetFrameStrata("DIALOG")
  ui:SetMovable(true)
  ui:EnableMouse(true)
  ui:EnableMouseWheel(true)
  ui:SetScript("OnMouseWheel", OnWheel)
  ui:RegisterForDrag("LeftButton")
  ui:SetScript("OnDragStart", ui.StartMoving)
  ui:SetScript("OnDragStop", ui.StopMovingOrSizing)
  ui:SetBackdrop({
    bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
    edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
    tile = true, tileSize = 32, edgeSize = 32,
    insets = { left = 11, right = 12, top = 12, bottom = 11 },
  })
  ui.rowH = UI.minRowH + UI.rowPadding

  ui.title = ui:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  ui.title:SetPoint("TOP", 0, -18)
  ui.title:SetText(L.uiTitle)

  ui.hint = ui:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  ui.hint:SetPoint("TOP", ui.title, "BOTTOM", 0, -6)
  ui.hint:SetWidth(360)

  local close = CreateFrame("Button", nil, ui, "UIPanelCloseButton")
  close:SetPoint("TOPRIGHT", -6, -6)

  ui.empty = ui:CreateFontString(nil, "OVERLAY", "GameFontDisable")
  ui.empty:SetPoint("TOP", ui.hint, "BOTTOM", 0, -20)
  ui.empty:SetWidth(360)
  ui.empty:SetText(L.uiEmpty)

  -- texte invisible, sert à mesurer la hauteur du texte de chaque buff
  ui.measure = ui:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  ui.measure:SetWidth(UI.textWidth)
  ui.measure:SetJustifyH("LEFT")
  ui.measure:SetPoint("TOPLEFT", ui, "TOPLEFT", -1000, 0)
  ui.measure:SetAlpha(0)

  ui.scrollInfo = ui:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  ui.scrollInfo:SetPoint("BOTTOM", ui, "BOTTOM", 0, 52)
  ui.scrollInfo:SetWidth(380)

  local ok = CreateFrame("Button", nil, ui, "UIPanelButtonTemplate")
  ok:SetSize(110, 26)
  ok:SetPoint("BOTTOM", ui, "BOTTOM", 0, 18)
  ok:SetText(L.uiOk)
  ok:SetScript("OnClick", function() ui:Hide() end)

  -- UI.rows lignes fixes, réutilisées quand on fait défiler
  ui.rows = {}
  for i = 1, UI.rows do
    local row = CreateFrame("CheckButton", nil, ui, "UICheckButtonTemplate")
    row:EnableMouseWheel(true)
    row:SetScript("OnMouseWheel", OnWheel)
    row.text = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    row.text:SetPoint("TOPLEFT", row, "TOPRIGHT", 2, -4)
    row.text:SetWidth(UI.textWidth)
    row.text:SetJustifyH("LEFT")
    row.text:SetJustifyV("TOP")
    row:SetScript("OnClick", OnRowClick)
    ui.rows[i] = row
  end

  BuildScrollBar()

  table.insert(UISpecialFrames, "EasyFoodFrame") -- Échap ferme la fenêtre
  ui:Hide()
end

-- Remplit la fenêtre (sans relire les sacs : la liste des buffs vient du dernier scan)
local function RefreshUI(missing, goToChosen)
  local db = EasyFoodDB

  -- buffs dont tu as la nourriture (sacs ou banque) d'abord, puis par texte
  keysList = {}
  local have = {}
  for key in pairs(db.known) do
    keysList[#keysList + 1] = key
    local bags, bank = ns.CountsFor(key)
    have[key] = (bags + bank) > 0
  end
  table.sort(keysList, function(a, b)
    if have[a] ~= have[b] then return have[a] end
    return db.known[a]:lower() < db.known[b]:lower()
  end)

  ui.empty:SetShown(#keysList == 0)
  if missing then
    ui.hint:SetText(L.uiMissing)
  else
    ui.hint:SetText(string.format(L.uiHint, ns.MACRO.buff))
  end

  -- à l'ouverture, on affiche le buff coché
  if goToChosen then
    offset = 0
    for i, key in ipairs(keysList) do
      if key == db.buff then
        offset = i - 1
        break
      end
    end
  end

  -- hauteur d'une ligne : celle du texte le plus long (rien n'est coupé)
  local maxH = UI.minRowH
  for _, key in ipairs(keysList) do
    ui.measure:SetText(LabelFor(key))
    maxH = math.max(maxH, ui.measure:GetStringHeight() or 0)
  end
  ui.rowH = maxH + UI.rowPadding

  RenderRows()

  local shown = math.max(1, math.min(UI.rows, #keysList))
  ui:SetHeight(-UI.rowsTop + shown * ui.rowH + UI.bottom)
end

function ns.OpenChoiceUI(missing)
  if not EasyFoodDB then return end
  if not ui then BuildUI() end
  if ui:IsShown() then
    -- déjà ouverte (par exemple tu viens de cocher un buff) : mise à jour sans faire sauter la liste
    RefreshUI(missing, false)
    return
  end
  RefreshUI(missing, true)
  ui:Show()
end

-- Après chaque mise à jour des macros : si la fenêtre est ouverte, ses quantités restent justes
function ns.RefreshOpenUI()
  if ui and ui:IsShown() then RefreshUI(state.wasMissing, false) end
end

-- Ouvre la fenêtre de choix, ou la ferme si elle est déjà ouverte
function ns.ToggleChoiceUI()
  if ui and ui:IsShown() then
    ui:Hide()
  else
    ns.SafeCall("ChoiceUI", ns.OpenChoiceUI, false)
  end
end
