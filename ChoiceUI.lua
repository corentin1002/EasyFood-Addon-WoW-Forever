-- EasyFood : fenêtre de choix du buff (/easyfood, bouton de la minimap, paramètres).
-- Une ligne par buff dont la nourriture est dans les sacs : icône et quantité, bonus à gauche, expérience à droite (même
-- taille), puis en petit la durée et les noms des plats.
-- Un clic sur la ligne choisit le buff, tout de suite. La dernière ligne, "Aucun buff", retire le choix.
local _, ns = ...
local state = ns.state
local UI, L = ns.UI, ns.L

local ui
local offset = 0    -- nombre de lignes passées au-dessus de la fenêtre (défilement)
local entries = {}  -- lignes à afficher : { key, foods } ; la dernière ({} sans key) : aucun buff

-- Textes d'un buff : bonus ("+5 Endurance"), expérience ("+5 % d'expérience", ou "") et durée ("15 min", ou nil).
-- L'expérience a sa propre colonne : à la suite du bonus, le texte était trop long ; en petit, elle ne se voyait pas.
local function BuffTexts(key)
  local bonus = ns.ShortBonus(EasyFoodDB.known[key])
  local experience = ""
  if bonus.experience and #bonus > 1 then -- seul bonus du buff : elle reste à gauche
    experience = bonus.experience
    bonus[#bonus] = nil
  end
  return table.concat(bonus, ", "), experience, bonus.duration
end

-- Buffs utilisables maintenant (dernier scan des sacs), toujours dans le même ordre : une ligne ne change pas de
-- place quand on clique dessus
local function BuildEntries()
  entries = {}
  for key, foods in pairs(state.scan and state.scan.buffLists or {}) do
    entries[#entries + 1] = { key = key, foods = foods }
  end
  table.sort(entries, function(a, b) return a.key < b.key end)
  entries[#entries + 1] = {}
end

-- Les trois textes d'une ligne : bonus, expérience, détails (durée et noms des plats)
local function RowTexts(entry)
  if not entry.key then return L.uiNoBuff, "", L.uiNoBuffHelp end
  local title, experience, duration = BuffTexts(entry.key)
  local details = { duration }
  for _, it in ipairs(entry.foods) do details[#details + 1] = it.name end
  return title, experience, table.concat(details, "  -  ")
end

-- Largeur d'un texte, mesurée par le jeu dans un texte invisible (donc jamais coupé)
local function Measure(measure, text)
  measure:SetText(text)
  return measure:GetStringWidth() or 0
end

-- Largeur de la fenêtre : la ligne la plus longue doit tenir en entier (toutes les lignes comptent, même celles qu'il
-- faut faire défiler : la largeur ne change pas avec la molette)
local function FitWidth()
  local widest = 0
  for _, entry in ipairs(entries) do
    local title, experience, details = RowTexts(entry)
    local top = Measure(ui.measureBig, title)
    if experience ~= "" then top = top + UI.textGap + Measure(ui.measureBig, experience) end
    widest = math.max(widest, top, Measure(ui.measureSmall, details))
  end
  local bar = #entries > UI.rows and UI.barWidth or 0
  local around = 2 * UI.padding + bar + UI.iconSize + 12 + UI.checkWidth
  -- 4 de marge : les mesures du jeu sont arrondies
  ui.width = math.max(UI.minWidth, math.min(UI.maxWidth, math.ceil(widest) + around + 4))
  -- jamais plus large que l'écran (sa largeur dépend de la résolution et de l'échelle de l'interface)
  local screen = UIParent:GetWidth() or 0
  if screen > 0 then ui.width = math.min(ui.width, math.floor(screen * UI.maxScreen)) end
  ui.rowWidth = ui.width - 2 * UI.padding - bar
  ui:SetWidth(ui.width)
end

local function FillRow(row, entry)
  row.entry = entry
  local title, experience, details = RowTexts(entry)
  row.title:SetText(title)
  row.experience:SetText(experience)
  row.details:SetText(details)
  if entry.key then
    local total = 0
    for _, it in ipairs(entry.foods) do total = total + (ns.GetCount(it.id) or 0) end
    row.icon:SetTexture(ns.GetIcon(entry.foods[1].id) or ns.ICON.question)
    row.count:SetText(total)
  else
    row.icon:SetTexture(ns.ICON.noBuff)
    row.count:SetText("")
  end
  -- le bonus s'arrête avant l'expérience ; sans expérience, il prend toute la largeur
  if experience ~= "" then
    row.title:SetPoint("TOPRIGHT", row.experience, "TOPLEFT", -UI.textGap, 0)
  else
    row.title:SetPoint("TOPRIGHT", row, "TOPRIGHT", -UI.checkWidth, -UI.textY)
  end
  local chosen = EasyFoodDB.buff == entry.key
  row.chosen:SetShown(chosen)
  row.check:SetShown(chosen)
end

local function RenderRows()
  local maxOffset = math.max(0, #entries - UI.rows)
  offset = math.max(0, math.min(offset, maxOffset))
  local scrolling = maxOffset > 0
  for i, row in ipairs(ui.rows) do
    local entry = entries[offset + i]
    if entry then
      row:SetWidth(ui.rowWidth)
      FillRow(row, entry)
    end
    row:SetShown(entry ~= nil)
  end
  if scrolling then
    ui.updatingBar = true
    ui.bar:SetMinMaxValues(0, maxOffset)
    ui.bar:SetValue(offset)
    ui.updatingBar = false
  end
  ui.bar:SetShown(scrolling)
end

local function OnWheel(_, delta)
  offset = offset + (delta > 0 and -1 or 1)
  RenderRows()
end

local function OnRowClick(row)
  EasyFoodDB.buff = row.entry.key
  EasyFoodDB.buffInit = true
  RenderRows()
  ns.RequestUpdate(0) -- la macro suit tout de suite (ou à la fin du combat)
end

-- Survol : l'infobulle complète du plat qui sera mangé
local function OnRowEnter(row)
  local foods = row.entry and row.entry.foods
  if not foods then return end
  GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
  ns.TryQuietly("choice tooltip", function()
    GameTooltip:SetItemByID(foods[1].id)
    GameTooltip:Show()
  end)
end

local function CreateRow(i)
  local row = CreateFrame("Button", nil, ui)
  row:SetHeight(UI.rowHeight - 2)
  row:SetPoint("TOPLEFT", ui, "TOPLEFT", UI.padding, -UI.top - (i - 1) * UI.rowHeight)

  local bg = row:CreateTexture(nil, "BACKGROUND")
  bg:SetAllPoints()
  bg:SetColorTexture(1, 1, 1, 0.05)
  row.chosen = row:CreateTexture(nil, "BORDER")
  row.chosen:SetAllPoints()
  row.chosen:SetColorTexture(0.75, 0.5, 0, 0.45)
  local hover = row:CreateTexture(nil, "HIGHLIGHT")
  hover:SetAllPoints()
  hover:SetColorTexture(1, 1, 1, 0.12)

  row.icon = row:CreateTexture(nil, "ARTWORK")
  row.icon:SetSize(UI.iconSize, UI.iconSize)
  row.icon:SetPoint("LEFT", 4, 0)
  row.count = row:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
  row.count:SetPoint("BOTTOMRIGHT", row.icon, "BOTTOMRIGHT", -1, 1)

  row.check = row:CreateTexture(nil, "ARTWORK")
  row.check:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
  row.check:SetSize(24, 24)
  row.check:SetPoint("RIGHT", -4, 0)

  -- Textes sur une seule ligne chacun ; trop longs, ils sont coupés (l'infobulle donne tout).
  -- En haut : le bonus à gauche, l'expérience à droite, de la même taille. En bas, en petit : durée et plats.
  local function Text(font, justify)
    local fs = row:CreateFontString(nil, "ARTWORK", font)
    fs:SetJustifyH(justify)
    fs:SetWordWrap(false)
    return fs
  end
  row.experience = Text("GameFontNormal", "RIGHT")
  row.experience:SetPoint("TOPRIGHT", row, "TOPRIGHT", -UI.checkWidth, -UI.textY)
  row.experience:SetTextColor(0.25, 1, 0.25)
  row.title = Text("GameFontNormal", "LEFT")
  row.title:SetPoint("TOPLEFT", row, "TOPLEFT", UI.iconSize + 12, -UI.textY) -- son bord droit : voir FillRow
  row.details = Text("GameFontHighlightSmall", "LEFT")
  row.details:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", UI.iconSize + 12, UI.textY)
  row.details:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -UI.checkWidth, UI.textY)

  row:SetScript("OnClick", OnRowClick)
  row:SetScript("OnEnter", OnRowEnter)
  row:SetScript("OnLeave", function() GameTooltip:Hide() end)
  row:EnableMouseWheel(true)
  row:SetScript("OnMouseWheel", OnWheel)
  return row
end

-- Barre de défilement, visible seulement quand il y a trop de buffs. Construite à la main pour marcher quelle
-- que soit la version de l'interface du jeu.
local function CreateBar()
  local bar = CreateFrame("Slider", nil, ui)
  bar:SetOrientation("VERTICAL")
  bar:SetSize(14, UI.rows * UI.rowHeight - 2)
  bar:SetPoint("TOPRIGHT", ui, "TOPRIGHT", -UI.padding, -UI.top)
  local track = bar:CreateTexture(nil, "BACKGROUND")
  track:SetAllPoints()
  track:SetColorTexture(0, 0, 0, 0.35)
  local thumb = bar:CreateTexture(nil, "ARTWORK")
  thumb:SetColorTexture(0.75, 0.5, 0, 0.9)
  thumb:SetSize(14, 40)
  bar:SetThumbTexture(thumb)
  bar:SetValueStep(1)
  bar:EnableMouseWheel(true)
  bar:SetScript("OnMouseWheel", OnWheel)
  bar:SetScript("OnValueChanged", function(_, value)
    if ui.updatingBar then return end -- changement fait par RenderRows lui-même
    local wanted = math.floor(value + 0.5)
    if wanted ~= offset then
      offset = wanted
      RenderRows()
    end
  end)
  return bar
end

local function BuildUI()
  ui = CreateFrame("Frame", "EasyFoodFrame", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
  ui:SetSize(UI.minWidth, 200)
  ui:SetPoint("CENTER")
  ui:SetFrameStrata("DIALOG")
  ui:SetClampedToScreen(true)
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

  local title = ui:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  title:SetPoint("TOP", 0, -18)
  title:SetText(L.uiTitle)
  ui.hint = ui:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  ui.hint:SetPoint("TOP", title, "BOTTOM", 0, -6)
  ui.hint:SetWidth(UI.minWidth - 2 * UI.padding)
  -- textes invisibles, un par taille de texte des lignes (voir FitWidth)
  ui.measureBig = ui:CreateFontString(nil, "ARTWORK", "GameFontNormal")
  ui.measureSmall = ui:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
  for _, measure in ipairs({ ui.measureBig, ui.measureSmall }) do
    measure:SetPoint("TOPLEFT")
    measure:SetAlpha(0)
  end
  local close = CreateFrame("Button", nil, ui, "UIPanelCloseButton")
  close:SetPoint("TOPRIGHT", -6, -6)

  ui.rows = {}
  for i = 1, UI.rows do ui.rows[i] = CreateRow(i) end
  ui.bar = CreateBar()

  table.insert(UISpecialFrames, "EasyFoodFrame") -- Échap ferme la fenêtre
  ui:Hide()
end

-- Remplit la fenêtre (sans relire les sacs : les buffs viennent du dernier scan)
local function RefreshUI()
  BuildEntries()
  local buff = EasyFoodDB.buff
  if buff and not (state.scan and state.scan.buffLists[buff]) then
    ui.hint:SetText(string.format(L.uiMissing, table.concat(ns.ShortBonus(EasyFoodDB.known[buff]), ", ")))
  elseif #entries == 1 then
    ui.hint:SetText(L.uiEmpty)
  else
    ui.hint:SetText(string.format(L.uiHint, ns.MACRO.buff))
  end
  FitWidth()
  RenderRows()
  ui:SetHeight(UI.top + math.min(UI.rows, #entries) * UI.rowHeight + UI.padding)
end

function ns.OpenChoiceUI()
  if not EasyFoodDB then return end
  if not ui then BuildUI() end
  if not ui:IsShown() then offset = 0 end
  RefreshUI()
  ui:Show()
end

-- Après chaque mise à jour des macros : si la fenêtre est ouverte, elle suit les sacs
function ns.RefreshOpenUI()
  if ui and ui:IsShown() then RefreshUI() end
end

-- Ouvre la fenêtre de choix, ou la ferme si elle est déjà ouverte
function ns.ToggleChoiceUI()
  if ui and ui:IsShown() then
    ui:Hide()
  else
    ns.SafeCall("ChoiceUI", ns.OpenChoiceUI)
  end
end
