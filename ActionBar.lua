-- EasyFood : infobulle et compteur de nos macros sur la barre d'action.
local _, ns = ...
local state = ns.state
local MACRO = ns.MACRO

-- Nom de la macro posée sur une case, ou nil si ce n'est pas une macro.
-- Dans cette version du jeu, GetActionInfo ne renvoie pas toujours le numéro de la macro (parfois celui
-- du sort/objet) : on se fie au nom donné par GetActionText. Le numéro ne sert que si GetActionText
-- n'existe pas, sinon une autre macro pourrait prendre l'infobulle d'une des nôtres.
local function MacroNameAt(slot)
  local kind, id = GetActionInfo(slot)
  if kind ~= "macro" then return nil end
  if GetActionText then return GetActionText(slot) end
  return id and GetMacroInfo(id)
end

------------------------------------------------------------
-- Infobulle : la liste des objets que la macro utilisera, dans l'ordre
-- (pour EasyFood : le bonus du buff, puis les nourritures qui le donnent)
------------------------------------------------------------
local GREY, WHITE, GREEN = { 0.6, 0.6, 0.6 }, { 1, 1, 1 }, { 0.25, 1, 0.25 }

local function CountText(it)
  return it.name .. " |cffffd100x" .. (ns.GetCount(it.id) or 0) .. "|r"
end

-- Nos macros, par nom (pour reconnaître une des nôtres avant même le premier scan des sacs)
local ours
local function IsOurMacro(name)
  if not ours then
    ours = {}
    for _, n in ipairs(ns.MACRO_ORDER) do ours[n] = true end
  end
  return ours[name]
end

local function OnActionTooltip(tooltip, slot)
  local name = MacroNameAt(slot)
  if not (name and IsOurMacro(name)) then return end
  local L = ns.L
  local list = state.current[name]
  -- objets encore en cours de chargement par le jeu (lancement) : on le dit, la liste peut être incomplète
  tooltip:ClearLines()
  tooltip:AddLine(name)
  if not list then
    tooltip:AddLine(L.loading, unpack(GREY))
    tooltip:Show()
    return
  end
  if state.waitingForItems then tooltip:AddLine(L.loading, unpack(GREY)) end
  if name == MACRO.buff then
    if not EasyFoodDB.buff then
      tooltip:AddLine(L.tipNoBuff, unpack(GREY))
    else
      for _, l in ipairs(state.xpBonus) do tooltip:AddLine(l, unpack(GREEN)) end
      if state.xpBonus.duration then
        tooltip:AddLine(string.format(L.duration, state.xpBonus.duration), 0.7, 0.7, 0.7)
      end
    end
    if #list == 0 then tooltip:AddLine(L.nothingInBags, unpack(GREY)) end
    for _, it in ipairs(list) do tooltip:AddLine(CountText(it), unpack(WHITE)) end
  elseif #list == 0 then
    tooltip:AddLine(L.nothingInBags, unpack(GREY))
  else
    -- à gauche "nom x quantité", à droite ce que l'objet rend (vie en vert, mana en bleu)
    for _, it in ipairs(list) do
      local gains = {}
      if it.life then gains[#gains + 1] = "|cff40ff40" .. it.life .. " " .. L.life .. "|r" end
      if it.mana then gains[#gains + 1] = "|cff60a0ff" .. it.mana .. " " .. L.mana .. "|r" end
      tooltip:AddDoubleLine(CountText(it), table.concat(gains, "  "), 1, 1, 1, 1, 1, 1)
    end
  end
  tooltip:Show()
end
ns.TryQuietly("tooltip hook", hooksecurefunc, GameTooltip, "SetAction", OnActionTooltip)

------------------------------------------------------------
-- Compteur sur la case : le total de TOUS les objets de la macro (toute la nourriture,
-- toutes les boissons...), au lieu du seul objet qui sera utilisé.
------------------------------------------------------------
local BUTTON_PREFIXES = { "ActionButton", "MultiBarBottomLeftButton", "MultiBarBottomRightButton",
  "MultiBarRightButton", "MultiBarLeftButton", "MultiBar5Button", "MultiBar6Button", "MultiBar7Button",
  "BonusActionButton" }
local BUTTONS_PER_BAR = 12

local function FixCount(button)
  local slot = button and button.action
  local name = slot and MacroNameAt(slot)
  local list = name and state.current[name]
  if not list then return end
  local total = 0
  for _, it in ipairs(list) do total = total + (ns.GetCount(it.id) or 0) end
  local count = button.Count or (button.GetName and button:GetName() and _G[button:GetName() .. "Count"])
  if count then
    count:SetText(total)
    count:Show()
  end
end

local countHooked = false
function ns.RefreshCounts()
  for _, prefix in ipairs(BUTTON_PREFIXES) do
    for i = 1, BUTTONS_PER_BAR do
      local b = _G[prefix .. i]
      if b then
        -- quand le jeu remet son propre compteur, on remet le nôtre juste après
        if not countHooked and b.UpdateCount then
          ns.TryQuietly("count hook " .. prefix .. i, hooksecurefunc, b, "UpdateCount", FixCount)
        end
        FixCount(b)
      end
    end
  end
  if not countHooked and ActionButton_UpdateCount then
    ns.TryQuietly("count hook ActionButton_UpdateCount", hooksecurefunc, "ActionButton_UpdateCount", FixCount)
  end
  countHooked = true
end
