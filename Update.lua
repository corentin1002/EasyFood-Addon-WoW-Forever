-- EasyFood : mise à jour. Une seule entrée : ns.RequestUpdate.
local _, ns = ...
local state = ns.state

-- Demande une mise à jour un peu plus tard. Les demandes qui arrivent entre-temps sont regroupées :
-- un seul scan des sacs, même si le jeu envoie des dizaines de "sacs changés" d'un coup.
-- Une demande plus pressée que celle déjà prévue (ex. EasyFoodAPI.Update, délai 0, pendant les 3 s qui suivent la
-- connexion) la remplace : l'ancienne minuterie ne fera rien.
function ns.RequestUpdate(delay)
  delay = delay or ns.DELAY.update
  local due = GetTime() + delay
  if state.updateDue and state.updateDue <= due then return end
  state.updateDue = due
  state.updateToken = state.updateToken + 1
  local token = state.updateToken
  C_Timer.After(delay, function()
    if token ~= state.updateToken then return end -- remplacée par une demande plus pressée
    state.updateDue = nil
    ns.SafeCall("Update", ns.Update)
  end)
end

function ns.Update()
  if not state.ready then return end
  if InCombatLockdown() then
    state.afterCombat = true -- les macros ne peuvent pas être modifiées en combat
    return
  end
  if not ns.NumSlots or not ns.ItemLink then
    local version, _, interface = ns.InfoVersion()
    ns.WarnOnce("api", string.format(ns.L.apiChanged, version, interface))
    return
  end

  local scan = ns.ScanBags()
  state.scan = scan

  -- Des objets des sacs ne sont pas encore chargés (surtout au lancement de WoW) : leur infobulle est vide,
  -- la nourriture semblerait absente. On ne touche à rien et on réessaie, pendant DELAY.loadTimeout au plus.
  -- (Le délai se compte en temps et pas en essais : le jeu envoie beaucoup de "sacs changés" à la connexion.)
  if scan.incomplete then
    state.incompleteSince = state.incompleteSince or GetTime()
    if GetTime() - state.incompleteSince < ns.DELAY.loadTimeout then
      -- en attendant, l'infobulle et le compteur montrent déjà ce qui est lu (avec "chargement en cours")
      local db = EasyFoodDB
      state.waitingForItems = true
      ns.SetCurrentLists(scan, (db.buff and scan.buffLists[db.buff]) or {})
      ns.RefreshCounts()
      ns.RequestUpdate(ns.DELAY.retry)
      return
    end
    -- au-delà : on met à jour avec ce qu'on a ; GET_ITEM_INFO_RECEIVED relancera quand l'objet arrivera
  else
    state.incompleteSince = nil
  end
  state.waitingForItems = false

  local db = EasyFoodDB
  ns.ChooseDefaultBuff(scan)
  ns.MigrateMacros()

  local buffList = (db.buff and scan.buffLists[db.buff]) or {}
  if db.buff and #buffList == 0 then
    if not state.wasMissing then
      state.wasMissing = true
      ns.StartReminder()
      -- réglable dans les options ; rien à choisir dans les sacs : la fenêtre ne s'ouvre pas pour rien
      if db.autoOpen and next(scan.buffLists) then ns.SafeCall("ChoiceUI", ns.OpenChoiceUI) end
    end
  else
    state.wasMissing = false
    ns.StopReminder()
  end

  ns.ReadMeal()
  ns.UpdateMacros(scan, buffList)
  ns.RefreshCounts()
  ns.RefreshOpenUI() -- fenêtre de choix ouverte : quantités et message "il te manque" à jour

  -- Relectures de contrôle (une fois par session) : une nourriture à buff lue comme nourriture simple au
  -- lancement est corrigée sans attendre un changement dans les sacs
  if not state.recheckPlanned then
    state.recheckPlanned = true
    for _, delay in ipairs(ns.DELAY.recheck) do
      C_Timer.After(delay, function() ns.RequestUpdate() end)
    end
  end
end

-- Un buff du personnage a changé : si un repas commence ou se termine, les macros sont réécrites tout de suite, d'après
-- le dernier scan (sans relire les sacs ni attendre le délai habituel : un 2e clic peut arriver vite).
-- En combat, rien : on ne peut ni modifier les macros, ni manger. Rappelée à la fin du combat.
function ns.RefreshMeal()
  if not state.ready or InCombatLockdown() then return end
  if not ns.ReadMeal() then return end
  if state.scan and not state.waitingForItems then
    ns.UpdateMacros(state.scan, state.current[ns.MACRO.buff] or {})
  end
  -- sécurité : si le jeu n'annonçait pas la fin du repas, les macros ne restent pas bloquées
  if state.meal.eating or state.meal.drinking then
    C_Timer.After(ns.MEAL.maxLength + 1, function() ns.SafeCall("RefreshMeal", ns.RefreshMeal) end)
  end
end
