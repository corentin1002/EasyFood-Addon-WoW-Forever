-- EasyFood : création et mise à jour des macros.
local _, ns = ...
local state = ns.state
local MACRO, ICON = ns.MACRO, ns.ICON

-- Macros de l'onglet général ("Toutes les macros")
function ns.FindGlobalMacro(name)
  local idx = GetMacroIndexByName(name)
  if idx and idx > 0 and idx <= ns.MAX_ACCOUNT then return idx end
  return 0
end
local FindGlobalMacro = ns.FindGlobalMacro

-- Nettoyage des anciennes versions de l'addon, une seule fois
function ns.MigrateMacros()
  local db = EasyFoodDB
  if (db.macroMigration or 0) >= ns.MACRO_MIGRATION then return end

  -- macros de personnage du même nom que les nôtres
  local _, numChar = GetNumMacros()
  local first = ns.MAX_ACCOUNT + 1
  for i = first + (numChar or 0) - 1, first, -1 do
    local name = GetMacroInfo(i)
    for _, n in ipairs(ns.MACRO_ORDER) do
      if name == n then
        DeleteMacro(i)
        break
      end
    end
  end

  -- Nettoyage hérité de l'ancien addon BienNourri : seulement si sa macro "BienNourri" existe encore
  -- (preuve d'une mise à niveau : il la créait toujours). Un nouveau joueur garde ses macros "Mange", "Boit".
  if FindGlobalMacro("BienNourri") ~= 0 then
    -- "Mange" est remplacée par "Nourriture"
    local idx = FindGlobalMacro("Mange")
    if idx ~= 0 then DeleteMacro(idx) end

    -- "Boit" est renommée "Boisson" : elle reste à sa place sur ta barre d'action
    idx = FindGlobalMacro("Boit")
    if idx ~= 0 then
      if FindGlobalMacro(MACRO.drink) == 0 then
        ns.TryQuietly("rename Boit", EditMacro, idx, MACRO.drink, ICON.drink, ns.MACRO_PLACEHOLDER)
      else
        DeleteMacro(idx)
      end
    end

    -- l'addon s'appelait "BienNourri" : sa macro "BienNourri" est renommée (elle reste sur ta barre d'action)
    idx = FindGlobalMacro("BienNourri")
    if idx ~= 0 and MACRO.buff ~= "BienNourri" then
      if FindGlobalMacro(MACRO.buff) == 0 then
        ns.TryQuietly("rename BienNourri", EditMacro, idx, MACRO.buff, ICON.buff, ns.MACRO_PLACEHOLDER)
      else
        DeleteMacro(idx)
      end
    end
  end

  db.macroMigration = ns.MACRO_MIGRATION
end

-- Le contenu ressemble-t-il à une macro écrite par l'addon (ou par son ancienne version) ?
local function LooksOurs(body)
  body = ns.Trim(body or "")
  return body == "" or body:find("item:%d+") ~= nil or body:find("EasyFoodAPI", 1, true) ~= nil
    or body:find("BienNourri", 1, true) ~= nil or body:find("^/run print%('") ~= nil
end

-- Crée ou met à jour une macro de l'onglet général
local function SetMacro(name, icon, body)
  local idx = FindGlobalMacro(name)
  if idx ~= 0 then
    -- on compare avec le vrai contenu de la macro : si tu l'as modifiée à la main, elle est remise d'aplomb.
    -- L'icône ne se relit pas de façon fiable (nom ou numéro) : on compare avec la dernière posée.
    local _, _, currentBody = GetMacroInfo(idx)
    if ns.Trim(currentBody or "") == ns.Trim(body) and state.lastIcon[name] == icon then return end
    -- une macro du joueur porte déjà ce nom : on la reprend, mais on affiche son ancien contenu pour qu'il
    -- puisse la recréer sous un autre nom. Affiché seulement si l'écriture a marché (ensuite le contenu est
    -- le nôtre : le message ne revient pas).
    local foreign = not LooksOurs(currentBody)
    local ok, err = pcall(EditMacro, idx, name, icon, body)
    if not ok then ok, err = pcall(EditMacro, idx, name, ICON.question, body) end
    if ok then
      state.lastIcon[name] = icon
      if foreign then
        ns.Print(string.format(ns.L.macroTaken, name))
        for line in (currentBody or ""):gmatch("[^\n]+") do print("   " .. line) end
      end
    else
      ns.WarnOnce("edit " .. name, string.format(ns.L.editFailed, name, tostring(err)))
    end
    return
  end

  local ok, id = pcall(CreateMacro, name, icon, body)
  if not (ok and id) then ok, id = pcall(CreateMacro, name, ICON.question, body) end
  if ok and id then
    ns.Print(string.format(ns.L.created, name))
    state.lastIcon[name] = icon
    state.warned["create " .. name] = nil
  else
    ns.WarnOnce("create " .. name, string.format(ns.L.createFailed, name, tostring(id)))
  end
end

-- "/use item:12345" plutôt que le nom : ne dépend ni du nom exact, ni de ses caractères, ni de la langue
local function UseItem(id) return "/use item:" .. id end
local function UseBandage(id) return "/use [@target,help,nodead][@player] item:" .. id end -- cible amie, sinon toi

-- Corps d'une macro qui n'a rien à utiliser : affiche un message
-- (une apostrophe dans le message casserait le /run print('...') : on la retire par sécurité)
local function EmptyBody(msg)
  return "/run print('" .. msg:gsub("'", " ") .. "')"
end

-- Corps d'une macro pendant un repas : elle n'utilise rien (un 2e clic gâcherait l'objet), elle dit pourquoi
local function BusyBody(id) return "#showtooltip item:" .. id .. "\n/run EasyFoodAPI.Busy()" end

-- Une macro : utilise le premier objet de sa liste. iconFromItem : prend l'icône de l'objet utilisé.
-- busy : un repas du même genre est en cours.
local function UpdateMacro(name, icon, list, emptyMsg, useLine, iconFromItem, busy)
  local first = list[1]
  local body = EmptyBody(emptyMsg)
  if first then body = busy and BusyBody(first.id) or ("#showtooltip\n" .. useLine(first.id)) end
  if iconFromItem and first then icon = ns.GetIcon(first.id) or icon end
  SetMacro(name, icon, body)
end

-- "Mange et boit" (idée de l'auteur d'origine) : la première nourriture ET la première boisson en un clic,
-- dans le même ordre que les macros Nourriture et Boisson. Pendant un repas : seulement ce qui n'est pas en cours.
local function UpdateFoodAndDrink(scan)
  local food, drink, meal = scan.food[1], scan.drink[1], state.meal
  local lines = {}
  if food and not meal.eating then lines[#lines + 1] = UseItem(food.id) end
  if drink and not meal.drinking then lines[#lines + 1] = UseItem(drink.id) end
  local body = EmptyBody(ns.L.emptyFoodDrink)
  if #lines > 0 then
    body = "#showtooltip\n" .. table.concat(lines, "\n")
  elseif food or drink then
    body = BusyBody((food or drink).id)
  end
  SetMacro(MACRO.foodDrink, ICON.foodDrink, body)
end

-- Listes utilisées par l'infobulle et le compteur des macros (sans modifier les macros elles-mêmes).
-- Appelée aussi pendant le chargement des objets au lancement : l'infobulle garde notre format même avant
-- que les macros soient écrites (sinon le jeu affichait l'infobulle de l'objet, à cause de #showtooltip).
function ns.SetCurrentLists(scan, buffList)
  local db = EasyFoodDB
  local current = state.current
  current[MACRO.buff] = buffList
  state.xpBonus = ns.ShortBonus(db.buff and db.known[db.buff])
  current[MACRO.food] = scan.food
  current[MACRO.drink] = scan.drink
  local both = {} -- Mange et boit : les nourritures puis les boissons
  for _, it in ipairs(scan.food) do both[#both + 1] = it end
  for _, it in ipairs(scan.drink) do both[#both + 1] = it end
  current[MACRO.foodDrink] = both
  current[MACRO.mana] = scan.mana
  current[MACRO.heal] = scan.heal
  current[MACRO.bandage] = scan.band
end

-- Met à jour toutes les macros d'après le scan. buffList : nourritures du buff choisi dans les sacs.
function ns.UpdateMacros(scan, buffList)
  ns.SetCurrentLists(scan, buffList)

  -- EasyFood : la nourriture du buff choisi (sinon un message qui dit ce qui manque)
  -- pendant une nourriture simple elle reste utilisable ; pendant une nourriture à buff, non (gâchis)
  local first, meal = buffList[1], state.meal
  local body = "/run EasyFoodAPI.Message()"
  if first then body = meal.buffFood and BusyBody(first.id) or ("#showtooltip\n" .. UseItem(first.id)) end
  SetMacro(MACRO.buff, ICON.buff, body)

  local L = ns.L
  UpdateMacro(MACRO.food, ICON.food, scan.food, L.emptyFood, UseItem, false, meal.eating)
  UpdateMacro(MACRO.drink, ICON.drink, scan.drink, L.emptyDrink, UseItem, false, meal.drinking)
  UpdateFoodAndDrink(scan)
  UpdateMacro(MACRO.mana, ICON.mana, scan.mana, L.emptyMana, UseItem, true)
  UpdateMacro(MACRO.heal, ICON.heal, scan.heal, L.emptyHeal, UseItem, true)
  UpdateMacro(MACRO.bandage, ICON.bandage, scan.band, L.emptyBandage, UseBandage)
end
