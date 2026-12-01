-- EasyFood : gestion des langues. Chargé en premier, avant les fichiers du dossier Locales.
--
-- Chaque langue est un fichier Locales\<langue>.lua qui appelle ns.RegisterLocale(clé, données).
-- AJOUTER UNE LANGUE :
--   1. copier Locales\en.lua en Locales\<langue>.lua (ex. ru.lua) ;
--   2. changer la clé ("ru") et la liste clients (ex. { "ruRU" }) ;
--   3. traduire MACRO (16 octets maximum par nom) et L, et adapter TXT au texte des infobulles de cette langue.
--      Source fiable des vrais textes WoW Forever : https://nether.wowhead.com/forever/<langue>/tooltip/item/<id>
--      (ex. 3729 nourriture « bien nourri », 117 nourriture, 159 boisson, 118 potion, 1251 bandage,
--      5512 pierre de soins) ; en jeu, /easyfood dump montre le texte réel ;
--   4. ajouter la ligne Locales\<langue>.lua dans EasyFood.toc (avant Config.lua), et une ligne ## Notes-xxXX.
-- Chaque réglage de TXT peut être un texte ou une liste de textes (plusieurs formulations dans une langue).
-- Un texte de L ou un nom de MACRO manquant est pris dans la langue par défaut (anglais).
--
-- Données d'une langue :
--   clients : codes de langue du jeu (GetLocale) qui utilisent cette langue
--   MACRO   : noms des macros
--   TXT     : ce que l'addon cherche dans les infobulles (mots en minuscules, motifs Lua)
--   L       : textes affichés au joueur
local _, ns = ...

ns.LOCALES = {}
ns.DEFAULT_LOCALE = "en"

function ns.RegisterLocale(key, data)
  ns.LOCALES[key] = data
end

-- espaces insécables et espace fine (repérée par l'auteur d'origine) : deviennent des espaces normaux
local NBSP, NNBSP, THIN = "\194\160", "\226\128\175", "\226\128\137"

-- Choisit la langue d'après le client du jeu ; appelé au début de Config.lua, une fois toutes les langues
-- chargées. Remplit ns.MACRO, ns.TXT, ns.L.
function ns.SelectLocale()
  local client = (GetLocale and GetLocale()) or "enUS"
  local key = ns.DEFAULT_LOCALE
  for k, data in pairs(ns.LOCALES) do
    for _, c in ipairs(data.clients) do
      if c == client then key = k end
    end
  end
  local chosen, fallback = ns.LOCALES[key], ns.LOCALES[ns.DEFAULT_LOCALE]
  ns.MACRO, ns.L = chosen.MACRO, chosen.L
  -- repli sur l'anglais pour un texte manquant (pas pour l'anglais lui-même : une table ne peut pas être
  -- son propre repli, le jeu afficherait une erreur au lieu de "rien")
  if chosen ~= fallback then
    setmetatable(ns.MACRO, { __index = fallback.MACRO })
    setmetatable(ns.L, { __index = fallback.L })
  end
  local TXT = chosen.TXT
  ns.TXT = TXT

  -- Le jeu fournit lui-même certains textes de ses infobulles, toujours dans la langue du client :
  -- on les préfère à nos traductions quand ils existent ("Utiliser :", "Prix de vente").
  if type(ITEM_SPELL_TRIGGER_ONUSE) == "string" and ITEM_SPELL_TRIGGER_ONUSE ~= "" then
    TXT.use = ITEM_SPELL_TRIGGER_ONUSE:lower()
  end
  if type(SELL_PRICE) == "string" and SELL_PRICE ~= "" then
    TXT.sellPrice = SELL_PRICE:lower()
  end

  -- Prépare un texte d'infobulle pour la lecture des valeurs : espaces insécables, abréviations
  function TXT.normalize(txt)
    txt = txt:gsub(NBSP, " "):gsub(NNBSP, " "):gsub(THIN, " ")
    for _, r in ipairs(TXT.replace or {}) do txt = txt:gsub(r[1], r[2]) end
    return txt
  end

  -- Un nombre dans le texte, quelle que soit la langue : "61.2", "61,2", "1344", "1 344", "1,344", "1.344,6"
  TXT.number = TXT.number or "(%d[%d %.,]*)"

  -- Nombre lu dans le texte -> nombre. Le dernier séparateur (point ou virgule) suivi de 1 ou 2 chiffres est la
  -- virgule décimale ; les autres séparateurs (et les espaces) sont des séparateurs de milliers.
  --   "61.2" / "61,2" -> 61.2 ; "1,344" / "1.344" / "1 344" -> 1344 ; "1 344,6" -> 1344.6
  function TXT.toNumber(s)
    s = s:gsub("%s", ""):gsub("[%.,]+$", "")
    local int, dec = s:match("^(.-)[%.,](%d%d?)$")
    if int then
      s = int:gsub("[%.,]", "") .. "." .. dec
    else
      s = s:gsub("[%.,]", "")
    end
    return tonumber(s)
  end

  -- Nombre -> texte, comme le jeu l'écrit : 61.2 -> "61,2" (fr) ou "61.2" (en) ; 294 -> "294"
  function TXT.formatNumber(n)
    if n == math.floor(n) then return tostring(math.floor(n)) end
    local s = string.format("%.1f", n)
    if TXT.decimal ~= "." then s = s:gsub("%.", TXT.decimal) end
    return s
  end
end
