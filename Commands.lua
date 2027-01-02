-- EasyFood : commande /easyfood, diagnostic, et ce qui est visible des macros (EasyFoodAPI).
local _, ns = ...
local state, L = ns.state, ns.L

-- /easyfood maj (ou update) : relit tout, réécrit les macros et affiche ce qui a été trouvé
function ns.Diagnostic()
  local db = EasyFoodDB
  local shared, char = GetNumMacros()
  ns.Print(string.format(L.diagMacros, tostring(shared), tostring(char)))

  -- on oublie ce qu'on sait : toutes les infobulles sont relues et toutes les macros réécrites
  wipe(state.lastIcon)
  wipe(state.tipCache)
  wipe(state.firstSeen)
  state.incompleteSince = nil
  ns.SafeCall("Update", ns.Update)

  local scan = state.scan
  if not scan then
    ns.Print(L.diagNoScan)
  else
    if scan.incomplete then ns.Print(L.diagIncomplete) end
    local list = db.buff and scan.buffLists[db.buff]
    ns.Print(string.format(L.diagBuff, db.buff or L.noBuff, list and list[1] and list[1].name or L.none))
    local function names(l)
      local t = {}
      for i = 1, math.min(4, #l) do t[#t + 1] = l[i].name end
      return #t > 0 and table.concat(t, ", ") or L.none
    end
    print(string.format(L.diagFood, names(scan.food)))
    print(string.format(L.diagDrink, names(scan.drink)))
    print(string.format(L.diagMana, names(scan.mana)))
    print(string.format(L.diagHeal, names(scan.heal)))
    print(string.format(L.diagBand, names(scan.band)))
    local meal = {}
    if state.meal.eating then meal[#meal + 1] = ns.MACRO.food end
    if state.meal.drinking then meal[#meal + 1] = ns.MACRO.drink end
    print(string.format(L.diagMeal, #meal > 0 and table.concat(meal, ", ") or L.none))
    if (state.meal.hidden or 0) > 0 then print(string.format(L.diagMealHidden, state.meal.hidden)) end
    for _, it in pairs(scan.tooHigh) do print(string.format(L.diagTooHigh, it.name, it.level)) end
  end
  for _, n in ipairs(ns.MACRO_ORDER) do
    print(string.format(ns.FindGlobalMacro(n) ~= 0 and L.diagMacroOk or L.diagMacroMissing, n))
  end
  print(ns.HAS_SPELL_TEXT and L.diagSpellOn or L.diagSpellOff)
  -- nourritures à buff lues une fois comme nourriture simple, puis rattrapées (why = "spell" ou "saved")
  for _, h in pairs(state.hiddenBuffs) do print(string.format(L.diagHidden, h.why, h.name)) end
  for _, e in ipairs(state.silentErrors) do print(string.format(L.diagSilent, e)) end
end

-- /easyfood dump : texte complet des infobulles utiles (nourritures à buff, et objets qui parlent de vie
-- ou de mana sans qu'on arrive à lire combien ils en rendent)
local function Dump()
  local n = 0
  for bag = 0, ns.BAGS_LAST do
    for slot = 1, (ns.NumSlots(bag) or 0) do
      local link = ns.ItemLink(bag, slot)
      if link then
        local lines = ns.TooltipLines(bag, slot)
        local txt = ns.Joined(lines, "low")
        local unread = (ns.Mentions(txt, "life") or ns.Mentions(txt, "mana"))
          and not ns.AmountText(txt, "life") and not ns.AmountText(txt, "mana")
        if ns.ContainsAny(txt, ns.TXT.atLeast) or ns.ContainsAny(txt, ns.TXT.wellFed) or unread then
          n = n + 1
          ns.Print(string.format(L.dumpItem, link))
          for i, l in ipairs(lines) do print("  " .. i .. " : " .. l.orig) end
        end
      end
    end
  end
  if n == 0 then ns.Print(L.dumpNothing) end
end

-- Mots acceptés dans toutes les langues : "maj" et "update" (diagnostic), "dump"
SLASH_EASYFOOD1 = "/easyfood"
SLASH_EASYFOOD2 = "/biennourri" -- ancien nom de l'addon, gardé pour ceux qui en ont l'habitude
SlashCmdList["EASYFOOD"] = function(msg)
  if not state.ready then
    ns.Print(L.notReady)
    return
  end
  msg = (msg or ""):lower()
  if msg:find("dump", 1, true) then
    ns.SafeCall("Dump", Dump)
  elseif msg:find("maj", 1, true) or msg:find("update", 1, true) then
    ns.SafeCall("Diagnostic", ns.Diagnostic)
  else
    ns.ToggleChoiceUI()
  end
end

-- Seule chose visible des autres addons et des macros : la macro EasyFood appelle EasyFoodAPI.Message(), et les macros
-- de nourriture et de boisson appellent EasyFoodAPI.Busy() pendant un repas
EasyFoodAPI = {
  Message = function() ns.Message() end,
  Busy = function() ns.Busy() end,
  Update = function() ns.RequestUpdate(0) end,
}
