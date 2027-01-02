-- EasyFood : état partagé, commandes du jeu, outils.
local _, ns = ...

-- Commandes du jeu (leur nom change selon la version)
ns.GetCount = GetItemCount or (C_Item and C_Item.GetItemCount) or function() return 0 end
ns.GetInfo  = GetItemInfo or (C_Item and C_Item.GetItemInfo) or function() return nil end
ns.GetIcon  = GetItemIcon or (C_Item and C_Item.GetItemIconByID) or function() return nil end
ns.NumSlots = (C_Container and C_Container.GetContainerNumSlots) or GetContainerNumSlots
ns.ItemLink = (C_Container and C_Container.GetContainerItemLink) or GetContainerItemLink
-- Texte de l'effet d'un objet par son sort (vérification d'appoint, voir CheckHiddenBuff dans Scan.lua).
-- Sur WoW Forever, un des deux noms globaux manque : on prend la version C_Item / C_Spell.
local itemSpell = GetItemSpell or (C_Item and C_Item.GetItemSpell)
local spellText = GetSpellDescription or (C_Spell and C_Spell.GetSpellDescription)
ns.HAS_SPELL_TEXT = (itemSpell and spellText) and true or false
ns.GetItemSpell = itemSpell or function() return nil end
ns.GetSpellDescription = spellText or function() return nil end

-- Nom d'un sort dans la langue du jeu
ns.SpellName = (C_Spell and C_Spell.GetSpellName) or GetSpellInfo or function() return nil end

-- Un buff du personnage : { name, duration, spellId }, ou nil s'il n'y en a plus
if C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
  function ns.PlayerBuff(i) return C_UnitAuras.GetAuraDataByIndex("player", i, "HELPFUL") end
elseif UnitBuff then
  function ns.PlayerBuff(i)
    local name, _, _, _, duration, _, _, _, _, spellId = UnitBuff("player", i)
    return name and { name = name, duration = duration, spellId = spellId } or nil
  end
else
  function ns.PlayerBuff() return nil end
end

-- Valeur verrouillée par le jeu pour les addons ("valeur secrète") : la comparer ferait une erreur
function ns.IsSecret(v)
  return issecretvalue ~= nil and issecretvalue(v)
end

-- État de la session (rien de tout ça n'est sauvegardé)
ns.state = {
  ready           = false, -- vrai après PLAYER_LOGIN (données sauvegardées prêtes)
  afterCombat     = false, -- une mise à jour attend la fin du combat
  updateDue       = nil,   -- heure de la mise à jour déjà prévue (GetTime)
  updateToken     = 0,     -- numéro de la dernière mise à jour prévue (les plus anciennes sont abandonnées)
  incompleteSince = nil,   -- depuis quand des objets des sacs ne sont pas chargés
  waitingForItems = false, -- on attend encore leur chargement (l'infobulle affiche "chargement en cours")
  scan            = nil,   -- résultat du dernier scan des sacs
  current         = {},    -- macro -> objets qu'elle utilisera, dans l'ordre (infobulle, compteur)
  xpBonus         = {},    -- résumé du buff choisi (infobulle de la macro EasyFood)
  lastIcon        = {},    -- dernière icône posée sur chaque macro (remplacé par EasyFoodDB.macroIcons, voir DB.lua)
  levelUp         = nil,   -- niveau donné par le dernier PLAYER_LEVEL_UP (UnitLevel peut avoir un peu de retard)
  warned          = {},    -- messages d'erreur déjà affichés cette session
  silentErrors    = {},    -- erreurs sans gravité, affichées par /easyfood maj
  silentSeen      = {},    -- les mêmes, pour ne pas les noter deux fois
  hiddenBuffs     = {},    -- nourritures à buff lues comme nourriture simple, puis rattrapées (diagnostic)
  recheckPlanned  = false, -- relectures de contrôle déjà programmées pour cette session
  tipCache        = {},    -- infobulles déjà lues, par numéro d'objet
  firstSeen       = {},    -- numéro d'objet -> quand on a vu son infobulle sans effet chargé pour la 1re fois
  meal            = {},    -- repas en cours : { eating, buffFood, drinking, hidden } (voir ns.ReadMeal)
  mealSpells      = {},    -- sort d'un objet déjà vu dans les sacs -> "food", "drink" ou "buff"
  wasMissing      = false, -- la nourriture du buff choisi manquait au dernier passage
  reminderTicker  = nil,
}
local state = ns.state

local PREFIX = "|cff33ff99EasyFood|r : "

function ns.Print(msg)
  print(PREFIX .. msg)
end

-- Un message d'erreur une seule fois par session (sinon il reviendrait à chaque changement dans les sacs)
function ns.WarnOnce(key, msg)
  if state.warned[key] then return end
  state.warned[key] = true
  ns.Print(msg)
end

-- Appelle fn et affiche l'erreur dans le chat au lieu de la fenêtre d'erreur du jeu
function ns.SafeCall(what, fn, ...)
  local ok, err = pcall(fn, ...)
  if not ok then ns.Print(string.format(ns.L.errorFmt, what, tostring(err))) end
  return ok
end

-- Note une erreur sans gravité pour /easyfood maj (une seule fois chacune)
local function NoteSilent(msg)
  if state.silentSeen[msg] then return end
  state.silentSeen[msg] = true
  table.insert(state.silentErrors, msg)
end

-- Comme pcall, mais garde l'erreur pour /easyfood maj au lieu de l'ignorer
function ns.TryQuietly(what, fn, ...)
  local ok, err = pcall(fn, ...)
  if not ok then NoteSilent(what .. " : " .. tostring(err)) end
  return ok
end

-- Comme TryQuietly, mais renvoie le résultat de fn (le premier), ou nil en cas d'erreur
function ns.TryGet(what, fn, ...)
  local ok, res = pcall(fn, ...)
  if ok then return res end
  NoteSilent(what .. " : " .. tostring(res))
  return nil
end

-- Un réglage de langue peut être un texte ou une liste de textes : on renvoie toujours une liste
function ns.AsList(x)
  if type(x) == "table" then return x end
  return { x }
end

-- Le texte contient-il un de ces mots ? (words : un mot ou une liste ; recherche simple, sans motif)
function ns.ContainsAny(txt, words)
  for _, w in ipairs(ns.AsList(words)) do
    if txt:find(w, 1, true) then return true end
  end
  return false
end

function ns.Trim(s)
  return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

function ns.Joined(lines, field)
  local t = {}
  for _, l in ipairs(lines) do t[#t + 1] = l[field] end
  return table.concat(t, " ")
end

-- Niveau du personnage, ou nil si le jeu ne le donne pas (rien n'est alors écarté)
local function PlayerLevel()
  local level = ns.TryGet("UnitLevel", function()
    local n = UnitLevel("player")
    return n > 0 and n or nil
  end)
  if level and state.levelUp then level = math.max(level, state.levelUp) end
  return level
end

-- Le niveau requis d'un objet (GetItemInfo) est-il trop haut pour le personnage ?
function ns.TooHighLevel(required)
  local level = PlayerLevel()
  return level ~= nil and (required or 0) > level
end

function ns.InfoVersion()
  local version, build, _, interface = GetBuildInfo()
  return version, build, interface
end
