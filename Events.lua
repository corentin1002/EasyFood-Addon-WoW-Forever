-- EasyFood : événements du jeu. Chargé en dernier (voir EasyFood.toc).
local _, ns = ...
local state = ns.state

local events = {}

function events.PLAYER_LOGIN()
  ns.InitDB()
  local db = EasyFoodDB
  local version, build, interface = ns.InfoVersion()
  if db.build and db.build ~= build then
    ns.Print(string.format(ns.L.gameUpdated, tostring(db.version), version, interface))
    print(string.format(ns.L.gameUpdatedHelp, interface))
  end
  db.build, db.version = build, version

  -- un souci avec l'interface du jeu ne doit pas empêcher les macros de marcher
  ns.SafeCall("Settings", ns.CreateSettingsPanel)
  ns.SafeCall("Minimap", ns.CreateMinimapButton)

  state.ready = true
  ns.RequestUpdate(ns.DELAY.login)
end

function events.BAG_UPDATE_DELAYED() ns.RequestUpdate() end

-- une macro a été posée/déplacée, ou la barre a changé de page : on attend que le jeu ait fini sa mise à jour
function events.ACTIONBAR_SLOT_CHANGED() C_Timer.After(0, ns.RefreshCounts) end
events.ACTIONBAR_PAGE_CHANGED = events.ACTIONBAR_SLOT_CHANGED
events.UPDATE_BONUS_ACTIONBAR = events.ACTIONBAR_SLOT_CHANGED

-- le jeu vient de charger un objet : si c'est un objet de tes sacs qui manquait au dernier scan, on refait
-- la mise à jour. Les autres objets (survolés, hôtel des ventes...) sont ignorés.
function events.GET_ITEM_INFO_RECEIVED(itemID)
  if state.scan and itemID and state.scan.missingIds[itemID] then ns.RequestUpdate() end
end

-- niveau gagné : des objets jusque-là trop haut niveau deviennent utilisables
function events.PLAYER_LEVEL_UP(level)
  state.levelUp = tonumber(level)
  ns.RequestUpdate()
end

-- un buff apparaît ou disparaît : peut-être le début ou la fin d'un repas
function events.UNIT_AURA() ns.RefreshMeal() end

function events.PLAYER_REGEN_ENABLED()
  ns.RefreshMeal() -- repas interrompu par le combat
  if state.afterCombat then
    state.afterCombat = false
    ns.RequestUpdate()
  end
end

-- événements envoyés pour tout le monde (groupe, monstres...) : on ne demande que ceux du personnage
local PLAYER_ONLY = { UNIT_AURA = true }

local frame = CreateFrame("Frame")
for event in pairs(events) do
  -- un événement qui n'existe pas dans cette version du jeu ne doit pas empêcher l'addon de se charger
  if PLAYER_ONLY[event] then
    ns.TryQuietly("event " .. event, frame.RegisterUnitEvent, frame, event, "player")
  else
    ns.TryQuietly("event " .. event, frame.RegisterEvent, frame, event)
  end
end
frame:SetScript("OnEvent", function(_, event, ...)
  ns.SafeCall(event, events[event], ...)
end)
