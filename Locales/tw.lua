-- EasyFood : chinois traditionnel (zhTW).
-- Textes des infobulles relevés sur les données WoW Forever de Wowhead (13/12/2026), pas encore vérifiés en jeu :
-- si quelque chose n'est pas reconnu, /easyfood dump montre le vrai texte.
--   nourriture "在24秒內恢復總計665點生命力，進食時必須保持坐姿。"
--   boisson    "在21秒內恢復總計546點法力。喝飲料時必須保持坐姿。"  (ou "飲用時必須保持坐姿")
--   potion     "恢復88至113點生命力。"     pierre de soins "立即恢復150點生命力。"
--   bandage    "在6秒內恢復84點生命力。"
--   bien nourri "如果進食時間超過10秒，你將因充分進食而使耐力提高5點，持續15分鐘。此外，擊殺敵人獲得的經驗值提高5%。"
--               (ancienne forme : "如果你花費至少10秒鐘來進食，你的耐力和精神都將提高12點，持續15分鐘。")
-- Un caractère chinois fait 3 octets : jamais de [classe] de motif avec des caractères chinois.
-- Connu : "魔法" (invoqué) est aussi dans le nom du biscuit de manne d'Alterac, rangé alors en tête de la liste.
local _, ns = ...

ns.RegisterLocale("tw", {
  clients = { "zhTW" },

  -- 16 octets maximum par nom : un caractère chinois en fait 3
  MACRO = {
    buff    = "EasyFood",
    food    = "食物",
    drink   = "飲料",
    foodDrink = "食物和飲料",
    mana    = "法力藥水",
    heal    = "治療藥水",
    bandage = "繃帶",
  },

  TXT = {
    use         = "使用:",
    atLeastFull = { "如果進食時間超過", "如果你花費至少" },
    atLeast     = { "進食時間超過", "花費至少" },
    wellFed     = "充分進食",
    experience  = "經驗值",
    eat         = "進食時",
    drink       = { "飲用時", "喝飲料時" },
    conjured    = "魔法",
    pet         = "寵物",                        -- non vérifié
    alcohol     = { "酒類", "酒精", "大醉" },
    recipe      = { "^食譜", "^配方", "^公式" },
    bandage     = "繃帶",
    potion      = "藥水",
    healthstone = "治療石",
    level       = "等級",
    required    = "需要",
    sellPrice   = "售價",
    buffLine    = { "充分進食", "經驗值", "提高", "加成" },

    decimal    = ".",
    replace    = {},
    range      = { "{N}至{N}點{W}", "{N}到{N}點{W}" }, -- "恢復88至113點生命力"
    single     = "{N}點{W}",                            -- "恢復總計73點生命力"
    mention    = "{W}",
    -- "生命" (sans 力) : le sommeil sans rêve dit "2100點生命和2100點法力"
    words      = { life = { "生命" }, mana = { "法力" }, bandage = { "生命" } },

    -- valeur d'abord : "還會獲得25點耐力的加成", "另外你還將得到10點力量的加成"
    bonus      = { "獲得(%d+%%?)點(.-)的加成", "得到(%d+%%?)點(.-)的加成" },
    -- caractéristique d'abord : "而使耐力提高5點", "你的耐力和精神都將提高12點", "另外你的耐力也將提高10點"
    bonusAfter = { "而使(.-)提高(%d+%%?)", "你的(.-)都將提高(%d+%%?)", "你的(.-)也將提高(%d+%%?)" },
    articles   = {},
    duration   = "持續(%d+分鐘)",
    xp         = "經驗值.-(%d+) ?%%",
    xpFormat   = "+%s%% 經驗值",
    intro      = "充分進食而使",
    cooldown   = "%s*%(%d+.-冷卻%)",
  },

  L = {
    errorFmt        = "錯誤 (%s): %s",
    listSep         = ": ",
    apiChanged      = "此遊戲版本的背包函式已變更 (%s，介面 %s)。請修改 Core.lua 的 'ns.NumSlots' 與 'ns.ItemLink' 兩行。",

    missingBase     = "你缺少所選增益的食物",
    changeBuff      = "。(輸入 /easyfood 更換增益)",
    reminder        = "提醒: ",
    bankLeft        = " 銀行裡還有 %d 個。",
    levelNeeded     = " 你有%s，但需要等級 %d。",
    noBuffChosen    = "尚未選擇增益: 輸入 /easyfood (或點小地圖按鈕) 來選擇。",
    textChanged     = "(如果背包裡確實有這種食物: 遊戲版本 %s，介面 %s。可能是物品說明的文字變了。)",

    editFailed      = "無法修改巨集「%s」(%s)。",
    created         = "已在通用分頁建立巨集「%s」。",
    createFailed    = "無法建立巨集「%s」(%s)。巨集可能太多了: 刪除一個後輸入 /reload。",
    macroTaken      = "巨集「%s」已存在且內容不同: 現在由 EasyFood 使用。原本的內容 (想保留的話請複製到另一個名稱的巨集):",
    -- sans apostrophe : ces textes vont dans une macro /run print('...')
    emptyFood       = "背包裡沒有食物了。",
    emptyDrink      = "背包裡沒有飲料了。",
    emptyFoodDrink  = "背包裡沒有食物也沒有飲料了。",
    emptyMana       = "背包裡沒有法力藥水了。",
    emptyHeal       = "背包裡沒有治療藥水了。",
    emptyBandage    = "背包裡沒有繃帶了。",

    tipNoBuff       = "尚未選擇增益: /easyfood 或小地圖按鈕",
    duration        = "持續時間: %s",
    nothingInBags   = "背包裡沒有",
    loading         = "物品載入中…",
    life            = "生命力",
    mana            = "法力",

    uiTitle         = "EasyFood: 選擇增益",
    uiHint          = "只能勾選一個。巨集「%s」會使用這個增益的食物。",
    uiMissing       = "|cffff5555你缺少所選增益的食物。|r 請選擇另一個 (勾選後立即生效)。",
    uiEmpty         = "還沒有看過增益食物。放進背包後再打開這個視窗。",
    uiCounts        = "背包: %d   銀行: %d",
    uiNone          = "背包和銀行裡都沒有",
    uiScroll        = "增益 %d-%d / 共 %d",
    uiOk            = "確定",

    mmLeft          = "左鍵: 選擇食物",
    mmRight         = "右鍵: 設定",
    mmDrag          = "拖曳: 移動按鈕",

    setDesc         = "讓巨集 %s 保持最新 (通用巨集分頁)。只需把它們拖到快捷列上一次。",
    setChoose       = "選擇增益食物",
    setMinimap      = "顯示小地圖按鈕",
    setAutoOpen     = "缺少增益食物時開啟選擇視窗 (否則只顯示聊天訊息)",
    setRefresh      = "更新巨集",
    setOrder        = "使用順序",
    setOrderHint    = "先依所選的優先條件決定，相同時再看另一項。%s 依照 %s 和 %s 的順序。",
    orderFirst      = "優先條件",
    orderPower      = "效果",
    orderCount      = "數量",
    orderSpecial    = "最優先",
    orderWeak       = "弱",
    orderStrong     = "強",
    orderFew        = "少",
    orderMany       = "多",
    firstConjured   = "魔法製造",
    firstHealthstone = "治療石",
    setCommands     = "可用指令",
    cmdToggle       = "開啟或關閉「充分進食」增益視窗。",
    cmdUpdateLabel  = "/easyfood update  或  /easyfood maj",
    cmdUpdate       = "重新讀取背包，重寫所有巨集並顯示找到的內容 (診斷)。",
    cmdDump         = "顯示增益食物，以及無法讀出生命力或法力的物品的完整說明 (用於回報問題)。",
    cmdMinimapLabel = "小地圖按鈕",
    cmdMinimap      = "左鍵: 選擇視窗；右鍵: 這個頁面；拖曳: 移動。",

    diagMacros      = "通用巨集 %s 個，角色巨集 %s 個",
    diagNoScan      = "尚未讀取背包 (戰鬥中?)。",
    diagIncomplete  = "遊戲還沒載入部分物品: 1 秒後重試。",
    diagBuff        = "所選增益: %s；背包裡的食物: %s",
    none            = "無",
    noBuff          = "無",
    diagFood        = "  食物: %s",
    diagDrink       = "  飲料: %s",
    diagMana        = "  法力藥水: %s",
    diagHeal        = "  治療藥水: %s",
    diagBand        = "  繃帶: %s",
    diagMacroOk     = "  巨集 %s: 在通用分頁",
    diagMacroMissing = "  巨集 %s: 不存在",
    diagSilent      = "  略過的問題: %s",
    diagSpellOn     = "  物品法術檢查: 啟用",
    diagSpellOff    = "  物品法術檢查: 此遊戲版本無法使用",
    diagHidden      = "  已修正的增益食物 (%s): %s",
    diagTooHigh     = "  等級需求過高，已忽略: %s (等級 %d)",
    dumpItem        = "dump: %s",
    dumpNothing     = "dump: 沒有可顯示的內容 (沒有增益食物，所有數值都已讀出)。",
    notReady        = "還沒準備好，請幾秒後再試。",

    gameUpdated     = "遊戲已更新 (%s -> %s，介面 %s)。",
    gameUpdatedHelp = "如果巨集失效: 1) 在 EasyFood.toc 中改為 '## Interface: %s'；2) 檢查 Locales 檔案裡的 TXT 表 (在物品說明中搜尋的文字)。/easyfood dump 可以看到文字。",
  },
})
