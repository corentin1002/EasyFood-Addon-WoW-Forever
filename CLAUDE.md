# EasyFood — addon WoW Forever

Addon World of Warcraft qui garde à jour 7 macros de consommables, en lisant l'infobulle des objets des sacs
(aucun nom d'objet écrit en dur). **Auteurs : Levie & Matsu** (`## Author` du `.toc`) ; Levie est l'auteur
d'origine (BienNourri). Les auteurs sont francophones : répondre, commenter le code et écrire les messages du
jeu **en français**, de façon simple (ils ne sont pas développeurs Lua).

**Ce qui est propre à une machine** (chemins exacts, compte de jeu, identité git, outils installés, commandes
de déploiement) va dans **`CLAUDE.local.md`**, lu aussi par Claude mais **jamais envoyé** (`.gitignore`, exclu
du zip). Ce fichier-ci est public (dépôt GitHub) : **rien de personnel dedans**.

## Règle : tenir `CHANGELOG.md` à jour

**Toute modification de l'addon (code, `.toc`, comportement) doit ajouter une entrée en haut de `CHANGELOG.md`,
dans le même passage que la modification, avant de refaire le zip.** Format d'une entrée :

- titre : `## JJ/MM/AAAA — <ce qui a été demandé ou constaté en jeu>` (les mots de l'utilisateur si c'est un bug) ;
- **cause** (pour un bug) : pourquoi ça se produisait, en termes simples ;
- **changement** : ce qui a été modifié, côté joueur d'abord, puis côté code si utile ;
- si la sauvegarde change de format : le dire, et préciser que la migration est automatique ;
- si ce n'est pas encore testé en jeu, l'écrire ; mettre à jour l'entrée quand l'utilisateur confirme.

Le changelog est lu par l'auteur d'origine de l'addon : en français, sans jargon inutile.

**Le développement se fait en français** (conversation, commentaires, `CHANGELOG.md`, ce fichier). Seuls les
textes **publiés** sont en anglais :
- `CHANGELOG-EN.md` : journal anglais, **par version publiée** (pas par modification). À chaque nouvelle version
  (`## Version:` du `.toc` augmenté), y ajouter une entrée qui résume en anglais les entrées françaises
  correspondantes. C'est cette entrée que l'Action de publication envoie comme journal (release GitHub et
  fichier CurseForge), jamais le `CHANGELOG.md` français.
- `CURSEFORGE.md` : nom, résumé d'une phrase et description de la page CurseForge, à copier à la main sur le
  site. Le tenir à jour quand une fonction visible change.
- `README.md` : présentation (dépôt GitHub).

## Environnement

- **Jeu** : WoW Forever, client 1.60.1, `## Interface: 16001`, interface « moderne »
  (C_Container, C_Item, Settings, C_TooltipInfo peuvent exister — toujours prévoir un repli).
- **Langues** (fichiers `Locales\*.lua`) :
  - **français** : client de l'utilisateur, vérifié en jeu ;
  - **anglais, allemand, espagnol (ES et MX), portugais (BR), russe, coréen, chinois traditionnel** (ces trois
    derniers depuis le 13/12/2026 : `ru.lua`, `ko.lua`, `tw.lua`) : textes d'infobulle relevés sur les données
    **WoW Forever** de Wowhead, pas encore vérifiés en jeu ;
  - **pas d'italien** : WoW Forever n'existe pas en italien (retiré le 30/11/2026). Langues officielles de WoW
    Forever (boutique Battle.net) : anglais, français, allemand, espagnol ES / Amérique latine, portugais BR,
    russe, coréen, chinois traditionnel : **toutes gérées**. Un client dans une autre langue utilise l'anglais.
- **Attention : WoW Forever n'a pas les mêmes textes que WoW Classic** (ex. Classic « vous serez "bien nourri"…
  8 à l'Endurance et à l'Esprit », Forever « vous obtiendrez l'effet Bien nourri… 5 à l'Endurance… expérience…
  5 % »). Toujours prendre les textes sur `https://nether.wowhead.com/forever/<langue>/tooltip/item/<id>`
  (`<langue>` = rien pour l'anglais, fr, de, es, mx, pt, ru, ko, tw), jamais sur Classic.
- **Installé** (ce que le jeu charge) : `<dossier de WoW>\_forever_\Interface\AddOns\EasyFood\`
- **Données sauvegardées** : `<dossier de WoW>\_forever_\WTF\Account\<COMPTE>\<serveur>\<perso>\SavedVariables\EasyFood.lua`
- **Macros enregistrées par le jeu** (utile pour diagnostiquer) : `<dossier de WoW>\_forever_\WTF\Account\<COMPTE>\macros-cache.txt`
  (écrit à la déconnexion / au `/reload`).
- **Git** : dépôt git, branche `main`, publié sur GitHub (`origin`). **Ne jamais faire de commit ni de push sans
  demande explicite de l'utilisateur.** Ne rien mettre de personnel dans les fichiers suivis par git.
- Fichiers hors du jeu : `README.md` (présentation, en anglais), `CHANGELOG.md` (français, développement),
  `CHANGELOG-EN.md` (anglais, publication), `CURSEFORGE.md` (textes de la page CurseForge), `CLAUDE.md`
  (ce fichier), `CLAUDE.local.md` (machine, non suivi), `LICENSE` (MIT), `Media\` (avatar CurseForge),
  `.github\workflows\release.yml` (publication automatique, voir « Publier une version »), `.pkgmeta`
  (BigWigs Packager : **plus utilisé**, gardé pour mémoire), `.gitignore`, `.gitattributes`, `tests\`
  (tests hors du jeu, voir plus bas ; ni dans le jeu, ni dans le zip, ni dans le paquet publié), `tools\`
  (`package.ps1` : zip d'une version publiée, **solution de secours** si l'Action ne marche pas).
- Sans interpréteur Lua, **la syntaxe ne peut pas être vérifiée avant le jeu** : relire soigneusement, et
  vérifier que chaque `ns.X` utilisé est défini quelque part. Avec LuaJIT installé : lancer les tests.

## Tests hors du jeu (`tests\`)

Simulation du jeu qui fait tourner le **vrai code** de l'addon (fichiers du `.toc`, dans l'ordre) : sacs,
infobulles, macros, horloge, combat, événements. Lua 5.1 comme le jeu → **LuaJIT** (`winget install DEVCOM.LuaJIT`).
- Lancer, depuis le dossier de l'addon : `luajit tests/run.lua` (`-v` : détail de chaque test et du chat).
- `tests/wow.lua` : le faux jeu (`W.new{ lang, spellApi, db }`, `addToBags`, `login`, `bagsChanged`, `advance`,
  `fire`, `macro`, `chatWith`, `classify`). `spellApi` = `"forever"` (C_Item/C_Spell), `"classic"` ou `"none"`.
- `tests/fixtures.lua` : **vraies infobulles WoW Forever** (Wowhead) de ~60 objets × 9 langues. Ne pas modifier à
  la main : ajouter l'objet dans `tests/tools/make-fixtures.pl` puis `.\tests\tools\download-fixtures.ps1`.
- `tests/run.lua` : les tests (classement par langue, clés des buffs sauvegardées, macros, retour de Levie,
  chargement au lancement, combat, macros existantes, sauvegarde, diagnostic).
- **Après chaque modification du code : relancer les tests**, et ajouter un test pour chaque bug corrigé.
- Page d'options : `g.createSettings()` crée la vraie page, `g:click(texte)` clique sur un bouton ou une case (les clics
  sont testés, pas l'apparence).
- `g.openChoice()` ouvre la vraie fenêtre de choix, `g:tooltip(nom)` donne l'infobulle d'une macro posée sur la barre.
- Limites : l'apparence (tailles, positions, textes coupés) et le bouton de la minimap ne sont pas testés ;
  les textes viennent de Wowhead, pas du client (le préfixe « Utilise: » de Wowhead remplace « Utiliser : »).

## Déployer et tester

Après chaque modification : copier dans le jeu, refaire le zip, puis demander à l'utilisateur de tester. Les
commandes exactes (avec les chemins de la machine) sont dans `CLAUDE.local.md`.
- **Dossier du jeu** : seulement ce que WoW charge (`.toc`, `.lua`, `Locales\*.lua`). Les fichiers sont listés
  explicitement : ne pas revenir à une copie de tout le dossier.
- **Zip partagé entre les auteurs** : les fichiers du jeu + les `.md` + `LICENSE`, mais jamais
  `CLAUDE.local.md`, `.git` ni les fichiers de configuration git.
- **Zip d'une version publiée** (CurseForge, release GitHub) : fabriqué par l'Action de publication (ou, en
  secours, par `tools\package.ps1`) depuis l'étiquette git de la version, dossier `EasyFood/` à la racine avec
  `.toc`, les `.lua` listés dans le `.toc` (dont `Locales/*.lua`), `LICENSE`, `CHANGELOG-EN.md` ; chemins en `/`.
  Les deux prennent la même liste (vérifié sur 1.0.2 : 22 fichiers identiques). Procédure : « Publier une
  version » ci-dessous.

**À chaque changement, ajouter une entrée en haut de `CHANGELOG.md`** : ce qui a été demandé ou constaté en jeu,
la cause, ce qui a été changé (en français, avec la date).

Version : `## Version:` du `.toc` (1.0.0 au 30/11/2026 : première version publique, étiquette git `v1.0.0` ;
1.0.1 au 01/12/2026 : correctifs, `v1.0.1` ; 1.0.2 au 09/12/2026 : correctif, `v1.0.2` ; ces trois-là envoyées à
la main sur CurseForge ; 1.1.0 au 13/12/2026 : nouvelles langues, `v1.1.0`, première version publiée par l'Action ;
1.2.0 au 01/01/2027 : fenêtre de choix refaite, ordre d'utilisation réglable, `v1.2.0` ;
1.3.0 au 02/01/2027 : repas en cours détecté, `v1.3.0`).
L'augmenter à chaque publication, avec une entrée dans `CHANGELOG-EN.md` et une étiquette `v<version>`.

## Publier une version (packager l'addon)

**Chaque étape qui touche git ou un site (commit, étiquette, push, mise en ligne) : seulement sur demande
explicite des auteurs.** Commandes PowerShell, depuis le dossier de l'addon.

**Publication automatique** : pousser une étiquette git `v<version>` lance la GitHub Action
`.github/workflows/release.yml` (script maison, **pas le BigWigs Packager** : celui-ci nomme le fichier
« v1.1.0 » sur CurseForge au lieu de « EasyFood 1.1.0 »). L'Action :
- refuse de publier si l'étiquette ne correspond pas à `## Version:` du `.toc`, si `CHANGELOG-EN.md` n'a pas
  d'entrée `## <version>`, ou si les tests hors du jeu échouent (LuaJIT installé sur la machine de GitHub) ;
- fabrique `EasyFood-v<version>.zip` (même contenu que `tools\package.ps1`) ;
- crée la release GitHub « EasyFood <version> » (sans « v »), notes = l'entrée de `CHANGELOG-EN.md` ;
- envoie le fichier sur CurseForge par l'API (`/api/projects/<projet>/upload-file`) : nom affiché
  « EasyFood <version> » (même format que les fichiers 1.0.x), version de jeu 1.60.1 (cherchée par son nom dans
  `/api/game/versions`), type Release, journal = l'entrée de `CHANGELOG-EN.md` en markdown. Elle échoue si
  CurseForge ne renvoie pas d'identifiant de fichier.
Étiquette `v1.1.0-beta1` / `v1.1.0-alpha1` : publiée en bêta / alpha (release GitHub « pre-release »).
Tout ce qui est publié est **en anglais** (`CHANGELOG-EN.md`), même si le dépôt est en français.

À régler une fois : secret GitHub `CF_API_TOKEN` (jeton d'API CurseForge) dans le dépôt ; sur CurseForge,
onglet *Source* du projet, « Automatic Packaging » sur **« No automatic packaging »** (sinon double envoi).
Dans le workflow, ne jamais créer de variable nommée `ZIP` (la commande `zip` la lit comme ses options).

1. **Tout est testé** : tests hors du jeu verts (`luajit tests/run.lua`), et test en jeu après une **relance**
   de WoW (lancement à froid), au moins en français.
2. **Numéro de version** (`MAJEUR.MINEUR.CORRECTIF`) : correctifs seuls → `1.0.1` ; nouvelle fonction visible →
   `1.1.0`. Le changer dans `EasyFood.toc` (`## Version: 1.1.0`).
3. **Journaux** :
   - `CHANGELOG-EN.md` : nouvelle entrée **en haut**, titre exactement `## 1.1.0 — <résumé>` (l'Action cherche
     `## <version>`), en anglais, pour les joueurs : résumé des entrées de `CHANGELOG.md` depuis la version
     précédente (pas le détail du code) ;
   - `CHANGELOG.md` : entrée « Version 1.1.0 publiée » ;
   - `CURSEFORGE.md` / `README.md` si une fonction visible a changé (la description de la page CurseForge n'est
     pas mise à jour par l'Action : la recopier à la main).
4. **Commit**, **étiquette annotée** sur ce commit, puis **pousser** le commit et l'étiquette :
   ```powershell
   git commit -am "EasyFood 1.1.0"
   git tag -a v1.1.0 -m "EasyFood 1.1.0"
   git push origin main
   git push origin v1.1.0
   ```
5. **Suivre l'Action** (onglet *Actions* du dépôt, ou `gh run watch`) ; à la fin, l'étape « Envoyer sur
   CurseForge » affiche le numéro du fichier. Vérifier la release GitHub et la page *Files* de CurseForge.
6. **Si l'Action échoue** : lire son journal, corriger, puis relancer le travail (*Re-run jobs*) ; une release
   GitHub déjà créée est réutilisée (zip remplacé). Une étiquette mal placée : la supprimer (`git tag -d`,
   `git push origin :refs/tags/v1.1.0`) avant d'en pousser une nouvelle. **Secours** : `.\tools\package.ps1`
   fabrique le même zip en local (il vérifie l'étiquette, le `.toc`, `CHANGELOG-EN.md` et lance les tests),
   puis release GitHub (`gh release create`) et envoi CurseForge (*Upload File*) à la main.
7. **Après** : partager le zip avec l'autre auteur si besoin, et retirer la version de « Idées en attente ».

`.pkgmeta` (BigWigs Packager) n'est plus utilisé ; gardé pour mémoire, avec la même liste d'exclusions.

- Fichier **modifié** : `/reload` en jeu suffit.
- Fichier **ajouté, supprimé ou renommé**, ou `.toc` modifié : **relancer WoW** (le `/reload` ne relit pas le `.toc`).
- Si un fichier est supprimé de la source, le supprimer aussi du dossier du jeu.
- Le comportement au **lancement** de WoW (objets pas encore chargés) ne se voit pas avec un `/reload`.
- Commandes en jeu : `/easyfood` (fenêtre de choix), `/easyfood maj` ou `/easyfood update` (diagnostic + réécrit les macros),
  `/easyfood dump` (texte brut des infobulles utiles). Clic droit sur le bouton de la minimap : paramètres.

## Les 7 macros (onglet général des macros)

| Macro | Utilise | Ordre |
|---|---|---|
| EasyFood | nourriture du buff « bien nourri » choisi | ordre des sacs |
| Nourriture | nourriture qui rend de la vie | invoquée (mage) d'abord, puis moins puissante → plus puissante ; à égalité, la moins nombreuse |
| Boisson | boisson qui rend du mana | invoquée d'abord, puis moins puissante → plus puissante ; à égalité, la moins nombreuse |
| Mange et boit | la 1re nourriture ET la 1re boisson en un clic (idée de l'auteur d'origine, v24) | comme Nourriture puis Boisson |
| Potion de mana / Potion de soins | potions (+ pierre de soins du démoniste pour Potion de soins) | Potion de soins : pierre de soins d'abord ; puis moins puissante → plus puissante ; à égalité, la moins nombreuse |
| Bandage | bandages, sur la cible amie sinon sur soi | moins puissant → plus puissant ; à égalité, le moins nombreux |

Pendant un repas (buff « Nourriture » ou « Boisson » du personnage, `ns.ReadMeal`), la macro du même genre n'utilise rien :
`#showtooltip item:<id>` + `/run EasyFoodAPI.Busy()` (message à l'écran). EasyFood attend seulement pendant une nourriture à buff.

L'ordre ci-dessus est celui **par défaut** : pour les cinq types (pas EasyFood), il se règle dans la page d'options
(`EasyFoodDB.order`, règles dans `Config.lua` : `ns.ORDER_CHOICES`, `ns.ORDER_TYPES`, tri `SortByChoice` dans `Scan.lua`).

Corps des macros : `#showtooltip` + `/use item:<id>` (par numéro, pas par nom). Sans objet : `/run print('...')`,
ou `/run EasyFoodAPI.Message()` pour EasyFood. Au survol, l'infobulle liste les objets dans l'ordre
d'utilisation (quantité, vie/mana ; pour EasyFood : bonus du buff + durée). Le chiffre sur la case est le
**total** de tous les objets de la macro.

## Carte du code

Tous les fichiers partagent l'espace de noms de l'addon : `local _, ns = ...`. Ordre de chargement fixé par
`EasyFood.toc` (un fichier peut utiliser au chargement ce que les fichiers **précédents** ont défini ; les appels
faits plus tard, à l'exécution, peuvent viser n'importe quel fichier via `ns.`).

| Fichier | Rôle | Principales fonctions |
|---|---|---|
| `Locale.lua` | Gestion des langues : registre, choix d'après `GetLocale()`, repli sur l'anglais pour un texte manquant, lecture/écriture des nombres selon la langue. **Explique comment ajouter une langue.** | `ns.RegisterLocale`, `ns.SelectLocale`, `ns.TXT.normalize/toNumber/formatNumber` |
| `Locales\fr.lua`, `en.lua`, `de.lua`, `es.lua`, `pt.lua`, `ru.lua`, `ko.lua`, `tw.lua` | Une langue par fichier : `clients` (codes GetLocale), `MACRO` (noms des macros, 16 octets max), `TXT` (mots et motifs cherchés dans les infobulles ; chaque réglage peut être une liste de formulations), `L` (tous les textes affichés). En tête de chaque fichier : exemples des vrais textes du jeu | — |
| `Config.lua` | Appelle `ns.SelectLocale()`, puis les réglages : icônes, délais, versions de données, constantes des sacs, catégories d'objets, dimensions de la fenêtre | `ns.MACRO_ORDER`, `ns.ICON`, `ns.DELAY` (dont `recheck`), `ns.MIN_EFFECT_LEN`, `ns.DEFAULT_XP_PERCENT`, `ns.MACRO_PLACEHOLDER`, `ns.DB_FORMAT`, `ns.MACRO_MIGRATION`, `ns.ITEM`, `ns.ORDER_CHOICES`, `ns.ORDER_TYPES`, `ns.UI` |
| `Core.lua` | État de session, commandes du jeu selon la version, outils | `ns.state`, `ns.GetCount/GetInfo/GetIcon/NumSlots/ItemLink`, `ns.GetItemSpell/GetSpellDescription` + `ns.HAS_SPELL_TEXT`, `ns.Print`, `ns.WarnOnce`, `ns.SafeCall`, `ns.TryQuietly`, `ns.TryGet`, `ns.AsList`, `ns.ContainsAny`, `ns.Trim`, `ns.Joined`, `ns.TooHighLevel`, `ns.InfoVersion` |
| `Parse.lua` | Lecture du texte des infobulles, d'après `ns.TXT`. **Fonctions pures** (ne modifient rien). `what` = `"life"`, `"mana"` ou `"bandage"` | `ns.Gains`, `ns.Mentions`, `ns.AmountText`, `ns.ShortBonus`, `ns.BuffKeyOf`, `ns.ClassifyItem` |
| `DB.lua` | Sauvegarde `EasyFoodDB` et ses migrations | `ns.InitDB` |
| `Scan.lua` | Lecture des sacs, cache des infobulles, enregistrement des buffs connus | `ns.TooltipLines`, `ns.ScanBags` (locales : `MergeBuffKey`, `KnownBuffKey`, `CheckHiddenBuff`, `SortByChoice`) |
| `Buffs.lua` | Repas en cours, buff par défaut, rappels, message de la macro EasyFood | `ns.ReadMeal`, `ns.Busy`, `ns.ChooseDefaultBuff`, `ns.StartReminder`, `ns.StopReminder`, `ns.Message` |
| `Macros.lua` | Création/mise à jour des macros, nettoyage des anciennes | `ns.FindGlobalMacro`, `ns.MigrateMacros`, `ns.SetCurrentLists`, `ns.UpdateMacros` |
| `Update.lua` | **Seule entrée de mise à jour** (regroupée) | `ns.RequestUpdate`, `ns.Update`, `ns.RefreshMeal` (début ou fin d'un repas : réécrit les macros tout de suite, sans relire les sacs) |
| `ActionBar.lua` | Infobulle de nos macros (hook `GameTooltip:SetAction`) et compteur total sur les cases | `ns.RefreshCounts` |
| `ChoiceUI.lua` | Fenêtre de choix du buff : une ligne cliquable par buff **présent dans les sacs** (`scan.buffLists`), plus « Aucun buff » | `ns.OpenChoiceUI`, `ns.RefreshOpenUI`, `ns.ToggleChoiceUI` |
| `Options.lua` | Bouton de la minimap (déplaçable), page Options > AddOns | `ns.CreateMinimapButton`, `ns.CreateSettingsPanel` |
| `Commands.lua` | `/easyfood`, diagnostic, dump, **`EasyFoodAPI`** (seul global : `Message` et `Busy` appelés par les macros, `Update` pour un autre addon ou une macro du joueur) | `ns.Diagnostic` |
| `Events.lua` | Table « événement → fonction », chargé en dernier | — |

### Déroulement d'une mise à jour

```
événement (BAG_UPDATE_DELAYED, GET_ITEM_INFO_RECEIVED d'un objet attendu, fin de combat, clic dans la fenêtre)
  └─ ns.RequestUpdate(délai)        regroupe les demandes (un seul scan)
       └─ ns.Update()               rien en combat (state.afterCombat) ; rien avant PLAYER_LOGIN (state.ready)
            ├─ ns.ScanBags()        pour chaque objet : CachedLines → ns.ClassifyItem → listes triées
            │                       food/drink → CheckHiddenBuff (pas de cache pour elles)
            │                       nourritures à buff → RegisterBuffFood (MergeBuffKey) → EasyFoodDB
            ├─ objets pas chargés ? → réessai chaque seconde, 20 s max (ns.DELAY.loadTimeout), puis on fait avec
            ├─ ns.ChooseDefaultBuff, ns.MigrateMacros
            ├─ nourriture du buff choisi absente → ns.StartReminder + ns.OpenChoiceUI si EasyFoodDB.autoOpen et s'il y a un autre buff dans les sacs
            ├─ ns.UpdateMacros      SetMacro compare avec le vrai corps (GetMacroInfo) avant d'éditer
            ├─ ns.RefreshCounts, ns.RefreshOpenUI
            └─ 1re fois de la session : relectures de contrôle à 10 s et 30 s (ns.DELAY.recheck)
```

### Classement d'un objet (`ns.ClassifyItem`)

1. Recette (catégorie 9 ou nom « Recette… / Formule… ») → ignorée.
2. « passez au moins » ou « bien nourri » → `buff` (texte du buff = `BuffLabel`).
3. « familier » → ignoré. Puis : pierre de soins (nom) → `heal` ; bandage → `band` ; potion → `mana` ou `heal` ; alcool → ignoré ;
   rend de la vie + « mang » (ou catégorie nourriture sans mana) → `food` ; rend du mana → `drink`.
4. `food` avec une durée en minutes (`TXT.duration`, ex. Fruit solaire béni, Lait de poule) → `buff`. Pas les
   boissons, exprès (eau de source d'Alterac).
Ensuite, dans `ns.ScanBags` : niveau requis (`GetItemInfo`) plus haut que celui du personnage (`ns.TooHighLevel`) → rangé
dans `scan.tooHigh`, jamais dans les listes des macros ; une nourriture à buff est quand même enregistrée.

### Sauvegarde `EasyFoodDB` (par personnage), format 4

| Champ | Contenu |
|---|---|
| `known[clé]` | texte complet du buff |
| `ids[clé]` | `{ [numéro d'objet] = true }` |
| `buff`, `buffInit` | clé du buff choisi ; choix déjà fait |
| `minimap` | `{ angle, hide }` (la v24 de l'auteur utilisait `minimapAngle` : repris par `InitDB`) |
| `order[type]` | `{ first, power, count, special }` : ordre d'utilisation. `first` = critère qui décide en premier (`"power"` / `"count"`), `power` = `"weak"` / `"strong"`, `count` = `"few"` / `"many"`, `special` = invoqué / pierre de soins avant tout ; rempli par `InitDB` |
| `autoOpen` | ouvrir la fenêtre de choix quand la nourriture du buff choisi manque (oui par défaut, case dans les options) |
| `macroMigration` | nettoyage des anciennes macros (Mange, Boit, macros de perso) fait |
| `macroIcons` | nom de la macro → dernière icône posée par l'addon (= `state.lastIcon`) : une macro déjà à jour n'est pas réécrite à la connexion ; `/easyfood maj` l'efface pour tout réécrire |
| `format`, `build`, `version` | version des données ; version du jeu au dernier lancement |

Clé d'un buff = `ns.BuffKeyOf(texte)` = résumé en minuscules, ex. `+5 endurance | +5 % d'expérience | 15 min`.
Changer le format → incrémenter `ns.DB_FORMAT` et ajouter une migration dans `DB.lua` (ne jamais perdre le
buff choisi). Changer le nettoyage des macros → incrémenter `ns.MACRO_MIGRATION`.

## Conventions

- **Pas de nouveau global** : tout passe par `ns`. Seuls globaux : `EasyFoodDB`, `EasyFoodAPI`,
  `SLASH_EASYFOOD1`, `SLASH_EASYFOOD2`, et les noms de frames (`EasyFoodFrame`, `EasyFoodTip`, `EasyFoodMinimapButton`,
  `EasyFoodSettingsPanel`).
- **Réglages dans `Config.lua`** ; **tout texte affiché dans `ns.L`, tout mot cherché dans `ns.TXT`**
  (fichiers `Locales\*.lua`). Pas de nombre, de mot ou de phrase en dur ailleurs. Un nouveau texte s'ajoute
  dans **chaque** fichier de langue (sinon il s'affiche en anglais).
- Les étiquettes passées à `SafeCall`/`TryQuietly` sont des noms techniques en anglais (« Update », « ChoiceUI »).
- **Erreurs** : `ns.SafeCall` (affichée dans le chat), `ns.TryQuietly` (gardée pour `/easyfood maj`),
  `ns.WarnOnce` (une fois par session). Jamais de `pcall` muet.
- **Messages** : `ns.Print` (préfixe vert « EasyFood : »).
- Toute modification passe par `ns.RequestUpdate`, jamais d'appel direct à `ns.ScanBags` depuis l'interface.
  Exception voulue : `ns.Diagnostic` (`/easyfood maj`) appelle `ns.Update` directement pour afficher le résultat
  tout de suite.
- `find(mot, 1, true)` (recherche simple) pour les mots ; les motifs Lua seulement quand c'est voulu.
- Toujours prévoir un repli quand une commande du jeu peut manquer selon la version.

## Pièges déjà rencontrés (ne pas les réintroduire)

- **Objets pas chargés au lancement** : l'infobulle est vide → la nourriture semble absente. On attend
  (en **temps**, pas en nombre d'essais : le jeu envoie des dizaines de BAG_UPDATE à la connexion), et
  GET_ITEM_INFO_RECEIVED relance seulement pour les objets attendus (`scan.missingIds`).
- **Effet d'un consommable chargé après l'objet** : au lancement, l'objet est connu (`GetItemInfo` répond) mais
  sa ligne « Utiliser : … » manque encore. Ne jamais garder en cache une telle infobulle (`HasUseEffect` dans
  `Scan.lua`) ; réessayer pendant `DELAY.loadTimeout` par objet (`state.firstSeen`). « Chargé » = du texte après
  « Utiliser : » (`MIN_EFFECT_LEN`), **pas forcément un chiffre** : l'alcool n'en a pas (sinon 20 s d'attente).
- **Nourriture à buff lue comme nourriture simple** (signalé par Levie, non reproduit ; cause supposée : lecture
  au lancement sans la phrase « Si vous passez au moins… »). Garde-fous dans `Scan.lua`, à ne pas retirer :
  pas de cache d'infobulle pour `food`/`drink`, et `CheckHiddenBuff` (texte du sort de l'objet +
  `EasyFoodDB.ids`). `GetItemSpell` ou `GetSpellDescription` global manque sur Forever (replis `C_Item` / `C_Spell`).
- **Infobulle lue incomplète** → même objet sous deux buffs (doublon). `MergeBuffKey` garde la clé la plus longue.
- **`GetActionInfo` renvoie parfois un numéro de sort/objet** pour une macro : identifier nos macros par
  `GetActionText` (nom), jamais par ce numéro.
- **Nombres** : point ou virgule décimale selon la source, milliers avec espace/point/virgule → `TXT.toNumber`
  (dans `Locale.lua`) accepte tout ; ne pas réintroduire un format de nombre par langue.
- **Russe : `string.lower` du jeu ne touche pas au cyrillique** (ni au coréen, ni au chinois, qui n'ont pas de
  majuscules). Les mots de `ru.lua` sont écrits comme dans l'infobulle, avec les deux formes quand un mot peut
  commencer une phrase (« Действие » / « действие »).
- **Coréen, chinois, russe : une lettre fait 2 ou 3 octets** → jamais de classe de motif `[..]` avec ces
  lettres (elle ne prendrait qu'un octet) ; écrire deux motifs. Noms des macros : 16 octets = 8 lettres
  cyrilliques ou 5 caractères coréens/chinois.
- **Coréen, chinois, russe : la caractéristique vient avant la valeur** (« 체력이 5만큼 », « 耐力提高5點 »,
  « выносливость повышается на 5 ») → motifs dans `bonusAfter`, `bonus` vide (sauf chinois « 獲得25點耐力的加成 »).
- **Wowhead : valeurs différentes en russe, coréen et chinois** (pain 117 : 73 vie au lieu de 59). Seul le texte
  compte (les valeurs sont relues en jeu) ; les tests ont des quantités attendues par langue (`AMOUNTS`).
- **Texte français** : espaces insécables (« 151 points de mana », « 5 % »), apostrophe typographique « ’ »,
  « mangez »/« buvez » (d'où « mang »/« buv »).
- **Mots différents selon l'objet**, dans une même langue : anglais pierre de soins « restores 120 **life** »,
  bandage « heals 66 **damage** » ; allemand pierre « **Leben** », boisson « insgesamt 151 Mana » (sans
  « Punkt(e) ») ; portugais nourriture « 531 **de vida** » mais potion « 70 para 90 **pontos de vida** » ;
  espagnol pierre « p. de **vida** », reste « p. de **salud** ». D'où les listes dans `TXT.words`, `single`, `mention`.
- **Espagnol du Mexique** : formulations différentes de l'Espagne (« Si lo haces durante al menos… obtendrás »)
  → listes dans `atLeastFull` et `bonus`.
- « nourri » est aussi dans « nourriture » → chercher « bien nourri ».
- **Anglais : ne jamais chercher « eat » seul** (« gr**eat**er », « s**eat**ed ») → « while eating ».
- **Bonus des buffs** : « bonus de N **à** », « N **aux** », « N **%** » (fr) ; es « ganarás / obtendrás /
  recibirás » ; bonus en % dans toutes les langues. Caractéristique **avant** la valeur (« Augmente aussi votre
  Endurance de 10 pendant 10 min. », Baies de fleur-de-vent, Fruit solaire béni) : réglage `bonusAfter`, essayé
  seulement si `bonus` ne trouve rien ; changer la lecture d'un bonus change la clé → migration dans `DB.lua`
  (format 4 : `MigrateUnreadKeys`). Ne jamais changer la 1re formulation de `bonus` ni l'ordre
  (les clés sauvegardées en dépendent) ; ajouter les nouvelles après. Le buff choisi suit l'objet vers la clé la
  plus longue (`MergeBuffKey`).
- **« 5 % » français** : espace insécable → toujours `TXT.normalize` avant un motif (cf. `ChooseDefaultBuff`).
- **Potions mixtes vie + mana** : ne pas ajouter « et de {W} » à `mention` en français : la potion de sommeil
  sans rêve (« le buveur ») deviendrait une boisson.
- L'infobulle d'une **recette** contient celle du plat → exclure les recettes.
- **Alcool** classé « nourriture & boissons » mais ne rend rien → exclu.
- **Vie et mana verrouillés pour les addons (« valeurs secrètes »)** : règles de Midnight, reprises par WoW Forever.
  Vérifié en jeu le 30/12/2026 : `issecretvalue` répond `true` pour `UnitHealth("player")` et `UnitPower("player", 0)`.
  Un addon peut les faire afficher par le jeu (barre, couleur : c'est ce que fait Grid2), mais les comparer fait une
  erreur, et aucune condition de macro ne les teste. **« Ne pas manger / boire au-dessus de X % » n'est pas faisable, ne
  pas réessayer**, ni avec un bouton de l'addon à la place des macros (même valeur verrouillée), ni en relisant ce qui est
  affiché (longueur d'une barre : verrouillée aussi, vérifié en jeu le 30/12/2026), ni en devinant
  « vie pleine » quand elle ne bouge plus (refusé : « bricolage »).
- **Buffs du personnage** : une valeur peut être verrouillée (« secrète ») → `ns.IsSecret` avant toute comparaison, et dans
  le doute les macros marchent normalement. Lisibles hors combat (vérifié en jeu le 02/01/2027). Le nom des
  buffs manger / boire vient du jeu (`ns.MEAL`, sorts 433 et 430), jamais des fichiers de langue.
- **Macros non modifiables en combat** → `state.afterCombat`, mise à jour à PLAYER_REGEN_ENABLED.
- Le compteur ne marche que sur les barres d'action du jeu (pas Bartender/ElvUI).

- **Fenêtre de choix : seulement ce qui est dans les sacs** (demandé le 01/01/2027) : ne pas y remettre les buffs épuisés.
  L'expérience doit rester **aussi visible que le bonus** (en petit : refusé), dans sa colonne à droite.
- **Réglages : pas de bouton qui boucle** (refusé par l'utilisateur le 01/01/2027, « pas ergonomique, pas clair ») :
  montrer tous les choix, le choix actif allumé (voir `CreateOptionButton` dans `Options.lua`).

## Limites connues (choix de conception, à ne changer que sur demande)

- Les macros de personnage portant le nom d'une de nos macros sont supprimées (une fois).
- Une macro **générale** portant un de nos noms est reprise par EasyFood ; si son contenu n'a pas notre forme
  (`LooksOurs` dans `Macros.lua`), il est affiché une fois dans le chat.
- Le nettoyage « Mange » / « Boit » / « BienNourri » ne se fait que si la macro « BienNourri » existe encore.
- Compétence requise (Premiers soins pour les bandages) : pas vérifiée, seul le niveau du personnage l'est.
- Un objet enregistré une fois comme nourriture à buff (`EasyFoodDB.ids`) ne redevient jamais nourriture simple.
- Potion de régénération majeure : rangée en potion de mana en français et en espagnol (ES et MX).
- Consommables des champs de bataille : classés comme les autres (choix des auteurs, ne pas les exclure).
- La nourriture à buff n'est jamais utilisée par la macro Nourriture.
- Tous les réglages sont par personnage (y compris la position du bouton de la minimap).
- La fenêtre de choix s'ouvre toute seule s'il manque la nourriture du buff choisi et qu'un autre buff est dans les
  sacs (réglable : case dans les options).
- Banque : jamais lue (décidé le 01/01/2027, « on s'en fiche ») : ne pas y revenir sans demande.
- Macro EasyFood sans nourriture : la piste « le texte du jeu a peut-être changé » n'est affichée qu'une fois
  par session (le message « il te manque… » revient à chaque clic).
- Russe : les rations des champs de bataille (vie + mana) vont dans la macro Boisson (Nourriture ailleurs).
  Chinois : « 魔法 » (invoqué) est aussi dans le nom du biscuit de manne d'Alterac, mis en tête de liste.

## Ancien nom : BienNourri

L'addon s'appelait **BienNourri** jusqu'au 30/11/2026 (renommé EasyFood, nom plus international pour la
publication). Ce qui reste de l'ancien nom, volontairement :
- la commande `/biennourri` (alias de `/easyfood`, `SLASH_EASYFOOD2`) ;
- dans `ns.MigrateMacros` (`MACRO_MIGRATION` 2) : la macro « BienNourri » est renommée en `MACRO.buff`
  (« EasyFood ») pour garder sa place sur la barre d'action ;
- les sauvegardes `.bak` et l'historique du `CHANGELOG.md`.
La sauvegarde du jeu est rangée sous le nom du dossier (`SavedVariables\EasyFood.lua`, variable `EasyFoodDB`) :
celle de BienNourri n'est pas relue (à recopier à la main en renommant la variable si besoin).
Noms écartés pendant la recherche : Provisions, Provisioner, Snack Bar, AutoFeed, Eat Me, SmartBite (pris) ;
Larder, Pantry, Rations, FeastKeeper (refusés).

## Idées en attente (à reprendre plus tard, ne pas faire sans demande)

- **Macro bloquée en combat** (signalé le 01/01/2027, reproduit hors du jeu, pas retenu pour l'instant) : une macro ne
  contient qu'un objet et ne change pas en combat. Pierre de soins utilisée (ou dernière potion d'un type) → plus rien
  jusqu'à la fin du combat. Piste : écrire plusieurs objets à l'avance dans la macro ; vérifier en jeu qu'un clic
  n'utilise pas la pierre ET la potion.
- **Barre de boutons EasyFood en option** (01/01/2027, pas décidé) : sans macros, compteur visible avec Bartender / ElvUI ;
  mais barre à part, et l'objet d'un bouton ne change pas non plus en combat.
- **Russe, coréen, chinois traditionnel** : à faire vérifier en jeu par un joueur de ces langues
  (`/easyfood dump`) ; noms des macros et traductions faits sans relecture d'un natif.
- **Tests automatiques à chaque push** (pas seulement à la publication) : remis à plus tard (13/12/2026).
- **Avant publication** : la page CurseForge (textes dans `CURSEFORGE.md`), éventuellement `## IconTexture:`
  (icône du jeu permise dans le jeu, pas sur CurseForge). Fait : avatar `Media/curseforge-avatar.png`
  (fromage 400 × 400 dessiné par `Media/make-avatar.ps1`, sans image du jeu ; dossier `Media` exclu du paquet
  publié), `## Version:`, `## Author:`, dépôt GitHub,
  licence MIT (`LICENSE`, © 2026 Levie & Matsu : à garder dans le zip et le paquet publié, c'est une condition
  de la licence).

## Publication sur CurseForge : règles de modération (lues le 30/11/2026)

Source : « Moderation Policies » de CurseForge (support.curseforge.com, modifiée le 22/10/2026). Ce qui
concerne EasyFood :
- **Nom en anglais**, sans nom du jeu ni numéro de version dans le nom → « EasyFood » est conforme.
- **Description claire et fonctionnelle**, en anglais d'abord (d'autres langues possibles après) : dire ce que
  fait l'addon concrètement, pas de formule vague. Base : `README.md`. Pas de lien de téléchargement externe.
  Liens perso (dons, site, GitHub…) seulement en bas de page, en petit ; badges permis en haut s'ils ne font pas
  de promotion.
- **Résumé** : une phrase, différente de la description.
- **Avatar** : 400 × 400 px, pas une couleur unie, pas d'image protégée (donc **pas d'icône du jeu** Blizzard),
  pas de format webp.
- **Origine** : l'addon est dérivé de la version de Levie → le créditer (il est co-auteur) et le dire.
- **Chaque fichier publié doit avoir un journal des changements** (`CHANGELOG-EN.md`, publié par le packager).
  Pas de mises à jour vides ou minimes juste pour remonter dans les listes.
- **Images générées ou retouchées par IA** sur la page : mention visible obligatoire si elles peuvent tromper ;
  préférer de vraies captures d'écran du jeu.
- **Respect du règlement du jeu (EULA/CGU de Blizzard)**, contenu et fonctionnement. EasyFood ne fait qu'écrire
  des macros hors combat : le joueur clique lui-même.
- Recommandé : un moyen de contact pour les bugs → les **commentaires de la page CurseForge** (pas de lien vers
  le GitHub sur la page : choix des auteurs).
- La règle « zip sans dossier racine » de la page concerne **Minecraft** : un addon WoW se publie avec son
  dossier `EasyFood\` dans le zip (ce que fait le packager).
