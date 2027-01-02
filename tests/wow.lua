-- EasyFood : faux environnement WoW pour les tests (hors du jeu).
-- Charge le VRAI code de l'addon (fichiers listés dans EasyFood.toc) dans un environnement isolé, avec des
-- sacs, des infobulles, des macros, une horloge et des événements simulés. Lua 5.1 (comme le jeu) : LuaJIT.
--
--   local W = require("wow")
--   local game = W.new({ lang = "fr" })            -- langue des infobulles et du client
--   game:addToBags(5527, 4)                         -- objet (numéro) et quantité
--   game:login()                                    -- PLAYER_LOGIN + attente de la 1re mise à jour
--   game:macro("Nourriture")                        -- contenu de la macro, ou nil
--   game:bagsChanged()                              -- BAG_UPDATE_DELAYED + mise à jour
--
-- Les objets viennent de tests/fixtures.lua (vraies infobulles WoW Forever, voir tests/tools).
local W = {}

local FIXTURES = dofile("tests/fixtures.lua")
W.FIXTURES = FIXTURES

-- Codes du client (GetLocale) et texte "Prix de vente" du jeu, par langue de fixtures
local CLIENT = { fr = "frFR", en = "enUS", de = "deDE", es = "esES", mx = "esMX", pt = "ptBR",
  ru = "ruRU", ko = "koKR", tw = "zhTW" }
local SELL = { fr = "Prix de vente", en = "Sell Price", de = "Verkaufspreis", es = "Precio de venta",
  mx = "Precio de venta", pt = "Preço de venda", ru = "Цена продажи", ko = "판매 가격", tw = "售價" }
W.LANGS = { "fr", "en", "de", "es", "mx", "pt", "ru", "ko", "tw" }

-- Nom des buffs "en train de manger" (sort 433) et "en train de boire" (sort 430), relevés sur Wowhead (WoW Forever)
W.EAT = { fr = "Nourriture", en = "Food", de = "Essen", es = "Comida", mx = "Comida", pt = "Comida", ru = "Пища",
  ko = "음식", tw = "進食" }
W.DRINK = { fr = "Boisson", en = "Drink", de = "Trinken", es = "Beber", mx = "Beber", pt = "Bebida", ru = "Питье",
  ko = "음료", tw = "喝水" }

-- Fichiers du jeu, dans l'ordre du .toc
local function TocFiles()
  local files = {}
  for line in io.lines("EasyFood.toc") do
    line = line:gsub("\r", "")
    if line:match("%.lua$") and not line:match("^#") then files[#files + 1] = (line:gsub("\\", "/")) end
  end
  return files
end

-- Objet "fourre-tout" pour les cadres du jeu : toute méthode inconnue existe et ne fait rien
local NewFrame
function NewFrame(game, name)
  local f = { scripts = {}, events = {}, text = false, checked = false, font = false, shown = true, width = 0, tip = {}, updatingBar = false }
  function f:RegisterEvent(e) self.events[e] = true end
  function f:RegisterUnitEvent(e, unit) self.events[e] = unit end
  function f:UnregisterEvent(e) self.events[e] = nil end
  function f:SetScript(k, fn) self.scripts[k] = fn end
  function f:GetScript(k) return self.scripts[k] end
  function f:NumLines() return 0 end
  function f:GetName() return name end
  function f:CreateFontString() return NewFrame(game) end
  function f:CreateTexture() return NewFrame(game) end
  function f:SetText(t) self.text = t end
  -- largeur d'un texte : 7 points par lettre (le jeu mesure vraiment ; ici, assez pour tester le calcul)
  function f:GetStringWidth() return 7 * select(2, tostring(self.text or ""):gsub("[^\128-\191]", "")) end
  function f:SetWidth(w) self.width = w end
  function f:SetChecked(c) self.checked = c and true or false end
  function f:GetChecked() return self.checked end
  function f:SetNormalFontObject(font) self.font = font end
  function f:Show() self.shown = true; if self.scripts.OnShow then self.scripts.OnShow(self) end end
  function f:Hide() self.shown = false end
  function f:SetShown(s) self.shown = s and true or false end
  function f:IsShown() return self.shown end
  function f:GetThumbTexture() return NewFrame(game) end
  -- infobulle : lignes écrites (gauche, et droite séparée par " / ")
  function f:ClearLines() self.tip = {} end
  function f:AddLine(t) self.tip[#self.tip + 1] = t end
  function f:AddDoubleLine(l, r) self.tip[#self.tip + 1] = l .. " / " .. r end
  setmetatable(f, { __index = function() return function() return nil end end })
  game.frames[#game.frames + 1] = f
  return f
end

function W.new(opts)
  opts = opts or {}
  local game = {
    lang = opts.lang or "fr",
    now = 1000,         -- horloge (GetTime)
    timers = {},        -- { t, fn, ticker }
    frames = {},
    chat = {},          -- tout ce qui a été affiché (print)
    bags = {},          -- bags[bag][slot] = { id, count }
    items = {},         -- objets connus : id -> { name, sub, class, lines, spell, loaded }
    acc = {},           -- macros générales { name, icon, body }
    char = {},          -- macros de personnage
    combat = false,
    level = 60,         -- niveau du personnage (UnitLevel)
    buffs = {},         -- buffs du personnage : { name, spellId, duration }
    alerts = {},        -- messages au milieu de l'écran (UIErrorsFrame)
    edits = 0,          -- nombre de EditMacro/CreateMacro réussis
    openedChoice = 0,   -- nombre d'ouvertures automatiques de la fenêtre de choix
  }
  local fx = FIXTURES[game.lang] or error("langue inconnue : " .. tostring(game.lang))
  game.fixture = fx
  local spellApi = opts.spellApi or "forever" -- "forever" (C_Item/C_Spell), "classic" (globaux), "none"

  -- Objets : copie des fixtures de la langue (modifiables par test)
  for id, it in pairs(fx.items) do
    local lines = {}
    for i, l in ipairs(it.lines) do lines[i] = l end
    game.items[id] = { name = it.name, sub = it.sub, class = 0, lines = lines, spell = it.spell, loaded = true }
  end

  local env = setmetatable({}, { __index = _G })
  env._G = env
  game.env = env

  ------------------------------------------------------------ outils
  local function ItemId(x)
    if type(x) == "number" then return x end
    if type(x) == "string" then return tonumber(x) or tonumber(x:match("item:(%d+)")) end
  end
  local function Link(id)
    local it = game.items[id]
    return string.format("|cffffffff|Hitem:%d::::::::|h[%s]|h|r", id, it and it.name or "?")
  end
  local function Count(id, withBank)
    local n = 0
    for bag, slots in pairs(game.bags) do
      local isBank = bag == -1 or bag > 4
      if withBank or not isBank then
        for _, s in pairs(slots) do if s.id == id then n = n + s.count end end
      end
    end
    return n
  end

  ------------------------------------------------------------ jeu : langue, version, divers
  env.GetLocale = function() return CLIENT[game.lang] end
  env.ITEM_SPELL_TRIGGER_ONUSE = fx.use
  env.SELL_PRICE = SELL[game.lang]
  env.GetBuildInfo = function() return "1.60.1", "71139", "Nov 1 2026", 16001 end
  env.MAX_ACCOUNT_MACROS, env.NUM_BAG_SLOTS, env.BANK_CONTAINER, env.NUM_BANKBAGSLOTS = 120, 4, -1, 7
  env.print = function(...)
    local t = {}
    for i = 1, select("#", ...) do t[#t + 1] = tostring((select(i, ...))) end
    game.chat[#game.chat + 1] = table.concat(t, " ")
    if opts.verbose then print("    [chat] " .. game.chat[#game.chat]) end
  end
  env.wipe = function(t) for k in pairs(t) do t[k] = nil end return t end
  -- on garde les fonctions accrochées au jeu, pour pouvoir les appeler dans un test (game.hooks.SetAction)
  game.hooks = {}
  env.hooksecurefunc = function(target, name, fn) if type(target) == "table" then game.hooks[name] = fn end end
  env.UISpecialFrames = {}
  env.unpack = unpack
  -- barre d'action : case n -> nom de la macro posée dessus
  game.actions = {}
  env.GetActionInfo = function(slot) if game.actions[slot] then return "macro", 0 end end
  env.GetActionText = function(slot) return game.actions[slot] end
  env.UnitLevel = function() return game.level end
  env.UIErrorsFrame = { AddMessage = function(_, t) game.alerts[#game.alerts + 1] = t end }
  -- buffs du personnage ; une valeur { secret = true } est verrouillée par le jeu
  env.issecretvalue = function(v) return type(v) == "table" and v.secret == true end
  if spellApi == "classic" then
    env.UnitBuff = function(_, i)
      local b = game.buffs[i]
      if b then return b.name, 1, 0, nil, b.duration, 0, nil, nil, nil, b.spellId end
    end
  else
    env.C_UnitAuras = { GetAuraDataByIndex = function(_, i) return game.buffs[i] end }
  end
  env.InCombatLockdown = function() return game.combat end
  env.GetTime = function() return game.now end
  env.CreateFrame = function(_, name) local f = NewFrame(game, name); if name then env[name] = f end; return f end
  env.UIParent = NewFrame(game, "UIParent")
  env.GameTooltip = NewFrame(game, "GameTooltip")
  env.Minimap = NewFrame(game, "Minimap")
  env.SlashCmdList = {}

  ------------------------------------------------------------ horloge
  env.C_Timer = {
    After = function(delay, fn) game.timers[#game.timers + 1] = { t = game.now + delay, fn = fn } end,
    NewTicker = function(interval, fn, iterations)
      local ticker = { left = iterations or math.huge }
      function ticker:Cancel() self.cancelled = true end
      local function tick()
        if ticker.cancelled then return end
        fn(ticker)
        ticker.left = ticker.left - 1
        if ticker.left > 0 then env.C_Timer.After(interval, tick) end
      end
      env.C_Timer.After(interval, tick)
      return ticker
    end,
  }

  ------------------------------------------------------------ objets et sacs
  env.GetItemInfo = function(x)
    local id = ItemId(x)
    local it = id and game.items[id]
    if not it or not it.loaded then return nil end
    return it.name, Link(id), 1, 10, it.minLevel or 1, "Consumable", "", 20, "", 134400, 1, it.class, it.sub
  end
  env.GetItemCount = function(x, withBank) return Count(ItemId(x), withBank) end
  env.GetItemIcon = function(x) return 130000 + (ItemId(x) or 0) end
  local function NumSlots(bag)
    if bag == 0 then return 16 end
    if bag >= 1 and bag <= 4 then return game.bags[bag] and 16 or 0 end
    if bag == -1 then return 24 end
    return game.bags[bag] and 16 or 0
  end
  local function ItemLink(bag, slot)
    local s = game.bags[bag] and game.bags[bag][slot]
    return s and Link(s.id) or nil
  end
  env.C_Container = { GetContainerNumSlots = NumSlots, GetContainerItemLink = ItemLink }
  env.C_TooltipInfo = {
    GetBagItem = function(bag, slot)
      local s = game.bags[bag] and game.bags[bag][slot]
      if not s then return nil end
      local it = game.items[s.id]
      local data = { lines = {} }
      if it.loaded then
        for _, l in ipairs(it.lines) do data.lines[#data.lines + 1] = { leftText = l } end
      end
      return data
    end,
  }

  -- Texte de l'effet par le sort de l'objet. Sur WoW Forever, un des deux noms globaux manque.
  local function ItemSpell(x)
    local id = ItemId(x)
    local it = id and game.items[id]
    if not (it and it.loaded and it.spell) then return nil end
    return "Spell" .. id, 900000 + id
  end
  local function SpellText(spellID)
    local it = game.items[spellID - 900000]
    return it and (it.spellText or it.spell) or ""
  end
  local function SpellName(id) return (id == 433 and W.EAT[game.lang]) or (id == 430 and W.DRINK[game.lang]) or nil end
  if spellApi == "classic" then
    env.GetItemSpell, env.GetSpellDescription, env.GetSpellInfo = ItemSpell, SpellText, SpellName
  elseif spellApi == "forever" then
    env.C_Item = { GetItemSpell = ItemSpell }
    env.C_Spell = { GetSpellDescription = SpellText, GetSpellName = SpellName }
  end

  ------------------------------------------------------------ macros
  local MAXACC = 120
  local function Find(name)
    for i, m in ipairs(game.acc) do if m.name == name then return i end end
    for i, m in ipairs(game.char) do if m.name == name then return MAXACC + i end end
    return 0
  end
  local function At(i)
    if i > MAXACC then return game.char[i - MAXACC] end
    return game.acc[i]
  end
  env.GetMacroIndexByName = Find
  env.GetNumMacros = function() return #game.acc, #game.char end
  env.GetMacroInfo = function(i)
    local m = At(i)
    if m then return m.name, m.icon, m.body end
  end
  env.EditMacro = function(i, name, icon, body)
    local m = At(i) or error("EditMacro : pas de macro " .. tostring(i))
    if game.failEdit then error("EditMacro refusé (test)") end
    m.name, m.icon, m.body = name or m.name, icon or m.icon, body or m.body
    game.edits = game.edits + 1
    return i
  end
  env.CreateMacro = function(name, icon, body, perChar)
    if perChar then
      table.insert(game.char, { name = name, icon = icon, body = body })
      return MAXACC + #game.char
    end
    if #game.acc >= MAXACC then error("trop de macros") end
    table.insert(game.acc, { name = name, icon = icon, body = body })
    game.edits = game.edits + 1
    return #game.acc
  end
  env.DeleteMacro = function(i)
    if i > MAXACC then table.remove(game.char, i - MAXACC) else table.remove(game.acc, i) end
  end

  ------------------------------------------------------------ chargement du vrai code
  game.ns = {}
  for _, file in ipairs(TocFiles()) do
    local chunk = assert(loadfile(file))
    setfenv(chunk, env)
    chunk("EasyFood", game.ns)
  end
  -- interface graphique : pas testée ici (cadres, minimap, page d'options)
  local ns = game.ns
  game.createSettings = ns.CreateSettingsPanel -- la vraie page d'options, pour les tests qui la demandent
  ns.CreateSettingsPanel = function() end
  game.openChoice, game.refreshChoice = ns.OpenChoiceUI, ns.RefreshOpenUI -- la vraie fenêtre de choix, même principe
  ns.CreateMinimapButton = function() end
  ns.OpenChoiceUI = function() game.openedChoice = game.openedChoice + 1 end
  ns.RefreshOpenUI = function() end
  ns.ToggleChoiceUI = function() end

  env.EasyFoodDB = opts.db

  return setmetatable(game, { __index = W })
end

------------------------------------------------------------ actions du test

-- Avance l'horloge et lance les minuteries arrivées à échéance, dans l'ordre
function W:advance(seconds)
  local target = self.now + seconds
  while true do
    local best
    for i, tm in ipairs(self.timers) do
      if tm.t <= target and (not best or tm.t < self.timers[best].t) then best = i end
    end
    if not best then break end
    local tm = table.remove(self.timers, best)
    self.now = math.max(self.now, tm.t)
    tm.fn()
  end
  self.now = target
end

-- Envoie un événement du jeu à l'addon
function W:fire(event, ...)
  for _, f in ipairs(self.frames) do
    if f.events[event] and f.scripts.OnEvent then f.scripts.OnEvent(f, event, ...) end
  end
end

-- Met un objet dans le premier emplacement libre des sacs (bag 0 à 4), ou de la banque (bank = true)
function W:addToBags(id, count, bank)
  assert(self.items[id], "objet absent des fixtures (" .. self.lang .. ") : " .. tostring(id))
  local list = bank and { -1 } or { 0, 1, 2, 3, 4 }
  for _, bag in ipairs(list) do
    self.bags[bag] = self.bags[bag] or {}
    local max = bag == -1 and 24 or 16
    for slot = 1, max do
      if not self.bags[bag][slot] then
        self.bags[bag][slot] = { id = id, count = count or 1 }
        return
      end
    end
  end
  error("sacs pleins")
end

function W:removeFromBags(id)
  for _, slots in pairs(self.bags) do
    for slot, s in pairs(slots) do if s.id == id then slots[slot] = nil end end
  end
end

-- Le personnage se met à manger ou à boire cet objet (name : nom du buff), ou arrête tout (sans argument)
function W:meal(name, id, duration)
  if name then
    self.buffs[#self.buffs + 1] = { name = name, spellId = id and 900000 + id or 1, duration = duration or 30 }
  else
    self.buffs = {}
  end
  self:fire("UNIT_AURA", "player")
end

-- Objet de test fabriqué à la main (ex. recette)
function W:defineItem(id, def)
  def.loaded = def.loaded ~= false
  def.class = def.class or 0
  self.items[id] = def
end

-- Connexion : PLAYER_LOGIN puis attente de la 1re mise à jour (3 s après la connexion)
function W:login(wait)
  self:fire("PLAYER_LOGIN")
  self:advance(wait or 3.5)
end

-- Changement dans les sacs
function W:bagsChanged()
  self:fire("BAG_UPDATE_DELAYED")
  self:advance(0.5)
end

-- Clique sur le n-ième bouton (ou case) de la page d'options qui porte ce texte (le 1er si n est absent)
-- (texte d'une case : celui écrit juste après elle, comme dans Options.lua)
function W:click(text, n)
  n = n or 1
  for i, f in ipairs(self.frames) do
    local label = f.text or (self.frames[i + 1] and self.frames[i + 1].text)
    if f.scripts.OnClick and label == text then n = n - 1 end
    if f.scripts.OnClick and label == text and n == 0 then
      if not f.text then f.checked = not f.checked end
      f.scripts.OnClick(f, "LeftButton")
      self:advance(0.1)
      return
    end
  end
  error("bouton introuvable : " .. text)
end

-- Infobulle d'une de nos macros posée sur la barre d'action : toutes ses lignes, sans les couleurs
function W:tooltip(name)
  self.actions[1] = name
  local tip = self.env.GameTooltip
  tip.tip = {}
  self.hooks.SetAction(tip, 1)
  return (table.concat(tip.tip, "\n"):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))
end

-- Contenu d'une macro générale (ou nil)
function W:macro(name)
  for _, m in ipairs(self.acc) do if m.name == name then return m.body end end
  return nil
end

function W:addMacro(name, body, perChar)
  local list = perChar and self.char or self.acc
  list[#list + 1] = { name = name, icon = 134400, body = body }
end

-- Lignes du chat qui contiennent ce texte (recherche simple)
function W:chatWith(text)
  local n = 0
  for _, l in ipairs(self.chat) do if l:find(text, 1, true) then n = n + 1 end end
  return n
end

-- Infobulle (lignes) telle que l'addon la lit, pour ns.ClassifyItem
function W:lines(id)
  local out = {}
  for _, l in ipairs(self.items[id].lines) do out[#out + 1] = { orig = l, low = l:lower() } end
  return out
end

function W:info(id)
  return { self.env.GetItemInfo(id) }
end

-- Classement d'un objet par le vrai code (ns.ClassifyItem)
function W:classify(id)
  local it = self.items[id]
  return self.ns.ClassifyItem(self:lines(id), self:info(id), it.name)
end

return W
