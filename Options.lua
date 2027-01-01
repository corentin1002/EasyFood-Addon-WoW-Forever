-- EasyFood : bouton de la minimap et page dans les paramètres du jeu.
local _, ns = ...

local minimapButton
local settingsCategory, settingsPanel -- remplis par ns.CreateSettingsPanel

local function OpenSettings()
  if Settings and Settings.OpenToCategory and settingsCategory then
    Settings.OpenToCategory(settingsCategory:GetID())
  elseif InterfaceOptionsFrame_OpenToCategory and settingsPanel then
    -- appelé deux fois : vieux bug du jeu qui n'ouvre pas la bonne page la première fois
    InterfaceOptionsFrame_OpenToCategory(settingsPanel)
    InterfaceOptionsFrame_OpenToCategory(settingsPanel)
  end
end

------------------------------------------------------------
-- Bouton sur le contour de la minimap (déplaçable autour en le faisant glisser)
--   clic gauche : fenêtre de choix ; clic droit : paramètres de l'addon
------------------------------------------------------------
local function PlaceMinimapButton()
  local angle = math.rad(EasyFoodDB.minimap.angle or 200)
  local radius = (Minimap:GetWidth() / 2) + 10
  minimapButton:ClearAllPoints()
  minimapButton:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * radius, math.sin(angle) * radius)
end

-- math.atan2 peut manquer selon la version de Lua du jeu : math.atan(y, x) fait la même chose
local atan2 = math.atan2 or function(y, x) return math.atan(y, x) end

local function FollowCursor()
  local mx, my = Minimap:GetCenter()
  local px, py = GetCursorPosition()
  local scale = Minimap:GetEffectiveScale()
  px, py = px / scale, py / scale
  EasyFoodDB.minimap.angle = math.deg(atan2(py - my, px - mx)) % 360
  PlaceMinimapButton()
end

function ns.CreateMinimapButton()
  if minimapButton or not Minimap then return end
  local b = CreateFrame("Button", "EasyFoodMinimapButton", Minimap)
  b:SetSize(31, 31)
  b:SetFrameStrata("MEDIUM")
  b:SetFrameLevel(8)
  b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  b:RegisterForDrag("LeftButton")
  b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

  local bg = b:CreateTexture(nil, "BACKGROUND")
  bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
  bg:SetSize(20, 20)
  bg:SetPoint("TOPLEFT", 7, -5)

  local icon = b:CreateTexture(nil, "ARTWORK")
  icon:SetTexture(ns.ICON.buff)
  icon:SetSize(20, 20)
  icon:SetPoint("TOPLEFT", 7, -5)
  icon:SetTexCoord(0.05, 0.95, 0.05, 0.95)

  local border = b:CreateTexture(nil, "OVERLAY")
  border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
  border:SetSize(53, 53)
  border:SetPoint("TOPLEFT")

  b:SetScript("OnClick", function(_, button)
    if button == "RightButton" then OpenSettings() else ns.ToggleChoiceUI() end
  end)
  b:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine("EasyFood")
    GameTooltip:AddLine(ns.L.mmLeft, 1, 1, 1)
    GameTooltip:AddLine(ns.L.mmRight, 1, 1, 1)
    GameTooltip:AddLine(ns.L.mmDrag, 0.7, 0.7, 0.7)
    GameTooltip:Show()
  end)
  b:SetScript("OnLeave", function() GameTooltip:Hide() end)
  b:SetScript("OnDragStart", function(self) self:SetScript("OnUpdate", FollowCursor) end)
  b:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)

  minimapButton = b
  PlaceMinimapButton()
  b:SetShown(not EasyFoodDB.minimap.hide)
end

local function SetMinimapButtonShown(show)
  EasyFoodDB.minimap.hide = not show
  if minimapButton then minimapButton:SetShown(show) end
end

------------------------------------------------------------
-- Page dans les paramètres du jeu (Options > AddOns > EasyFood)
------------------------------------------------------------

-- Une ligne de l'ordre d'utilisation : nom de la macro, bouton qui passe à l'ordre suivant, et case
-- "invoqué d'abord" / "pierre de soins d'abord" quand le type en a une. Renvoie la ligne et sa mise à jour.
-- (Un bouton plutôt qu'un menu déroulant : il marche dans toutes les versions de l'interface du jeu.)
local ORDER_TEXT = { weak = "orderWeak", strong = "orderStrong", few = "orderFew" }

local function NextOrder(by)
  for i, name in ipairs(ns.ORDER_NAMES) do
    if name == by then return ns.ORDER_NAMES[i % #ns.ORDER_NAMES + 1] end
  end
  return ns.DEFAULT_ORDER
end

local function CreateOrderRow(parent, orderType)
  local L = ns.L
  local row = CreateFrame("Frame", nil, parent)
  row:SetSize(600, 26)

  local name = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
  name:SetPoint("LEFT", 0, 0)
  name:SetWidth(120)
  name:SetJustifyH("LEFT")
  name:SetText(orderType.macro)

  local button = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
  button:SetSize(250, 22)
  button:SetPoint("LEFT", 125, 0)

  local check
  if orderType.special then
    check = CreateFrame("CheckButton", nil, row, "UICheckButtonTemplate")
    check:SetSize(26, 26)
    check:SetPoint("LEFT", button, "RIGHT", 8, 0)
    local label = check:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    label:SetPoint("LEFT", check, "RIGHT", 2, 0)
    label:SetText(L[orderType.specialText])
  end

  local function Refresh()
    local choice = EasyFoodDB.order[orderType.kind]
    button:SetText(L[ORDER_TEXT[choice.by]])
    if check then check:SetChecked(choice.special) end
  end
  button:SetScript("OnClick", function()
    local choice = EasyFoodDB.order[orderType.kind]
    choice.by = NextOrder(choice.by)
    Refresh()
    ns.RequestUpdate(0) -- les macros suivent tout de suite (ou à la fin du combat)
  end)
  if check then
    check:SetScript("OnClick", function(self)
      EasyFoodDB.order[orderType.kind].special = self:GetChecked() and true or false
      ns.RequestUpdate(0)
    end)
  end
  return row, Refresh
end

function ns.CreateSettingsPanel()
  if settingsPanel then return end
  local L = ns.L
  local p = CreateFrame("Frame", "EasyFoodSettingsPanel")
  p.name = "EasyFood"

  local title = p:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
  title:SetPoint("TOPLEFT", 16, -16)
  title:SetText("EasyFood")

  local desc = p:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
  desc:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
  desc:SetWidth(560)
  desc:SetJustifyH("LEFT")
  desc:SetText(string.format(L.setDesc, table.concat(ns.MACRO_ORDER, ", ")))

  local choose = CreateFrame("Button", nil, p, "UIPanelButtonTemplate")
  choose:SetSize(220, 24)
  choose:SetPoint("TOPLEFT", desc, "BOTTOMLEFT", 0, -16)
  choose:SetText(L.setChoose)
  choose:SetScript("OnClick", function() ns.SafeCall("ChoiceUI", ns.OpenChoiceUI, false) end)

  local check = CreateFrame("CheckButton", nil, p, "UICheckButtonTemplate")
  check:SetPoint("TOPLEFT", choose, "BOTTOMLEFT", -4, -8)
  local label = check:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
  label:SetPoint("LEFT", check, "RIGHT", 2, 0)
  label:SetText(L.setMinimap)
  check:SetScript("OnClick", function(self) SetMinimapButtonShown(self:GetChecked()) end)

  local autoOpen = CreateFrame("CheckButton", nil, p, "UICheckButtonTemplate")
  autoOpen:SetPoint("TOPLEFT", check, "BOTTOMLEFT", 0, 4)
  local autoLabel = autoOpen:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
  autoLabel:SetPoint("LEFT", autoOpen, "RIGHT", 2, 0)
  autoLabel:SetText(L.setAutoOpen)
  autoOpen:SetScript("OnClick", function(self) EasyFoodDB.autoOpen = self:GetChecked() and true or false end)

  local refresh = CreateFrame("Button", nil, p, "UIPanelButtonTemplate")
  refresh:SetSize(220, 24)
  refresh:SetPoint("LEFT", choose, "RIGHT", 12, 0)
  refresh:SetText(L.setRefresh)
  refresh:SetScript("OnClick", function() ns.SafeCall("Diagnostic", ns.Diagnostic) end)

  -- Ordre d'utilisation, un réglage par type d'objet
  local orderTitle = p:CreateFontString(nil, "ARTWORK", "GameFontNormal")
  orderTitle:SetPoint("TOPLEFT", autoOpen, "BOTTOMLEFT", 4, -12)
  orderTitle:SetText(L.setOrder)
  local orderHint = p:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
  orderHint:SetPoint("TOPLEFT", orderTitle, "BOTTOMLEFT", 0, -6)
  orderHint:SetWidth(560)
  orderHint:SetJustifyH("LEFT")
  orderHint:SetText(string.format(L.setOrderHint, ns.MACRO.foodDrink, ns.MACRO.food, ns.MACRO.drink))
  local orderRefresh = {}
  local above = orderHint
  for i, orderType in ipairs(ns.ORDER_TYPES) do
    local row, refreshRow = CreateOrderRow(p, orderType)
    row:SetPoint("TOPLEFT", above, "BOTTOMLEFT", 0, i == 1 and -6 or -2)
    orderRefresh[i] = refreshRow
    above = row
  end

  -- Commandes disponibles (à garder à jour avec Commands.lua)
  local cmdTitle = p:CreateFontString(nil, "ARTWORK", "GameFontNormal")
  cmdTitle:SetPoint("TOPLEFT", above, "BOTTOMLEFT", 0, -14)
  cmdTitle:SetText(L.setCommands)

  local commands = {
    { "/easyfood", L.cmdToggle },
    { L.cmdUpdateLabel, L.cmdUpdate },
    { "/easyfood dump", L.cmdDump },
    { L.cmdMinimapLabel, L.cmdMinimap },
  }
  local lines = {}
  for _, c in ipairs(commands) do
    lines[#lines + 1] = "|cffffd100" .. c[1] .. "|r" .. L.listSep .. c[2]
  end
  local help = p:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
  help:SetPoint("TOPLEFT", cmdTitle, "BOTTOMLEFT", 0, -8)
  help:SetWidth(560)
  help:SetJustifyH("LEFT")
  help:SetSpacing(4)
  help:SetText(table.concat(lines, "\n"))

  local function RefreshPanel()
    check:SetChecked(not EasyFoodDB.minimap.hide)
    autoOpen:SetChecked(EasyFoodDB.autoOpen)
    for _, refreshRow in ipairs(orderRefresh) do refreshRow() end
  end
  p:SetScript("OnShow", RefreshPanel)
  RefreshPanel()

  if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
    settingsCategory = Settings.RegisterCanvasLayoutCategory(p, "EasyFood")
    Settings.RegisterAddOnCategory(settingsCategory)
  elseif InterfaceOptions_AddCategory then
    InterfaceOptions_AddCategory(p)
  end
  settingsPanel = p
end
