-- EasyFood : coréen (koKR).
-- Textes des infobulles relevés sur les données WoW Forever de Wowhead (13/12/2026), pas encore vérifiés en jeu :
-- si quelque chose n'est pas reconnu, /easyfood dump montre le vrai texte.
--   nourriture "24초에 걸쳐 총 665의 생명력이 회복됩니다. 음식을 먹으려면 앉아 있어야 합니다."
--   boisson    "21초에 걸쳐 546의 마나를 회복합니다. 음료를 마시려면 앉아 있어야 합니다."
--   potion     "생명력이 88 에서 113만큼 회복됩니다."    pierre de soins "즉시 150의 생명력을 회복합니다."
--   bandage    "6초에 걸쳐 생명력을 84만큼 회복시킵니다."
--   bien nourri "음식을 꾸준히 10초 이상 먹으면 포만감을 느끼게 되고 15분 동안 체력이 5만큼 증가합니다.
--               추가로, 적 처치 시 획득하는 경험치가 5%만큼 증가합니다."
-- Un caractère coréen fait 3 octets : jamais de [classe] de motif avec des lettres coréennes (on écrit deux motifs).
local _, ns = ...

ns.RegisterLocale("ko", {
  clients = { "koKR" },

  -- 16 octets maximum par nom : un caractère coréen en fait 3
  MACRO = {
    buff    = "EasyFood",
    food    = "음식",
    drink   = "음료",
    foodDrink = "음식과 음료",
    mana    = "마나 물약",
    heal    = "치유 물약",
    bandage = "붕대",
  },

  TXT = {
    use         = "사용 효과:",
    atLeastFull = "음식을 꾸준히",
    atLeast     = "초 이상 먹",                   -- "10초 이상 먹으면" / "10초 이상 먹게 되면"
    wellFed     = "포만감",
    experience  = "경험치",
    eat         = "음식을 먹으려면",
    drink       = { "음료를 마시려면" },
    conjured    = "창조된",
    pet         = { "소환수", "애완동물" },       -- non vérifié
    alcohol     = { "술입니다", "술에 취" },
    recipe      = { "^제조법", "^주문식" },
    bandage     = "붕대",
    potion      = "물약",
    healthstone = "생명석",
    level       = "레벨",
    required    = "요구",
    sellPrice   = "판매 가격",
    buffLine    = { "포만감", "경험치", "증가" },

    decimal    = ".",
    replace    = {},
    range      = { "{N} 에서 {N}의 {W}",          -- "1313 에서 2188의 생명력이"
                   "{W}이 {N} 에서 {N}만큼",      -- "생명력이 88 에서 113만큼"
                   "{W}가 {N} 에서 {N}만큼" },    -- "마나가 140 에서 180만큼"
    single     = { "{N}의 {W}",                   -- "총 665의 생명력이", "546의 마나를"
                   "{W}을 {N}만큼",               -- bandage : "생명력을 84만큼"
                   "{W}를 {N}만큼",
                   "{W}이 {N}만큼",
                   "{W}가 {N}만큼" },
    mention    = "{W}",
    words      = { life = { "생명력" }, mana = { "마나" }, bandage = { "생명력" } },

    -- La caractéristique vient AVANT la valeur : tout est dans bonusAfter (1re capture : caractéristique)
    --   "15분 동안 체력이 5만큼 증가합니다."   "추가로 10분 동안 힘이 10만큼 증가합니다."
    bonus      = {},
    bonusAfter = { "분 동안 (.-)이 (%d+%%?)만큼",
                   "분 동안 (.-)가 (%d+%%?)만큼" },
    articles   = {},
    duration   = "(%d+분) 동안",
    xp         = "경험치.-(%d+) ?%%",
    xpFormat   = "+%s%% 경험치",
    intro      = "포만감을 느끼게 되고 ",
    cooldown   = "%s*%(%d+ 분 재사용 대기시간%)",
  },

  L = {
    errorFmt        = "오류 (%s): %s",
    listSep         = ": ",
    apiChanged      = "이 게임 버전에서 가방 함수가 바뀌었습니다 (%s, 인터페이스 %s). Core.lua의 'ns.NumSlots'와 'ns.ItemLink' 줄을 고치세요.",

    missingBase     = "선택한 버프의 음식이 없습니다",
    changeBuff      = ". (/easyfood 로 버프 변경)",
    reminder        = "알림: ",
    bankLeft        = " 은행에 %d개 남아 있습니다.",
    levelNeeded     = " %s이(가) 있지만 %d 레벨이 필요합니다.",
    noBuffChosen    = "선택한 버프가 없습니다: /easyfood (또는 미니맵 버튼)로 선택하세요.",
    textChanged     = "(그래도 가방에 음식이 있다면: 게임 버전 %s, 인터페이스 %s. 툴팁 문구가 바뀌었을 수 있습니다.)",

    editFailed      = "매크로 \"%s\"을(를) 수정하지 못했습니다 (%s).",
    created         = "일반 탭에 매크로 \"%s\"을(를) 만들었습니다.",
    createFailed    = "매크로 \"%s\"을(를) 만들지 못했습니다 (%s). 매크로가 너무 많을 수 있습니다: 하나를 지운 뒤 /reload 하세요.",
    macroTaken      = "매크로 \"%s\"이(가) 다른 내용으로 이미 있었습니다: 이제 EasyFood가 사용합니다. 이전 내용 (보관하려면 다른 이름의 매크로에 복사하세요):",
    -- sans apostrophe : ces textes vont dans une macro /run print('...')
    emptyFood       = "가방에 음식이 더 없습니다.",
    emptyDrink      = "가방에 음료가 더 없습니다.",
    emptyFoodDrink  = "가방에 음식도 음료도 없습니다.",
    emptyMana       = "가방에 마나 물약이 더 없습니다.",
    emptyHeal       = "가방에 치유 물약이 더 없습니다.",
    emptyBandage    = "가방에 붕대가 더 없습니다.",

    tipNoBuff       = "선택한 버프 없음: /easyfood 또는 미니맵 버튼",
    duration        = "지속시간: %s",
    nothingInBags   = "가방에 없음",
    loading         = "아이템 불러오는 중…",
    life            = "생명력",
    mana            = "마나",

    uiTitle         = "EasyFood: 버프 선택",
    uiHint          = "하나만 선택하세요. \"%s\" 매크로가 이 버프의 음식을 사용합니다.",
    uiMissing       = "|cffff5555선택한 버프의 음식이 없습니다.|r 다른 버프를 고르세요 (선택하면 바로 적용됩니다).",
    uiEmpty         = "아직 버프 음식을 본 적이 없습니다. 가방에 넣은 뒤 이 창을 다시 여세요.",
    uiCounts        = "가방: %d   은행: %d",
    uiNone          = "가방과 은행에 없음",
    uiScroll        = "버프 %d-%d / %d",
    uiOk            = "확인",

    mmLeft          = "왼쪽 클릭: 음식 선택",
    mmRight         = "오른쪽 클릭: 설정",
    mmDrag          = "끌기: 버튼 이동",

    setDesc         = "%s 매크로를 최신 상태로 유지합니다 (일반 매크로 탭). 한 번만 행동 단축바에 끌어다 놓으세요.",
    setChoose       = "버프 음식 선택",
    setMinimap      = "미니맵 버튼 표시",
    setAutoOpen     = "버프 음식이 없을 때 선택 창 열기 (끄면 채팅 메시지만 표시)",
    setRefresh      = "매크로 업데이트",
    setOrder        = "사용 순서",
    setOrderHint    = "선택한 우선순위가 먼저 적용되고, 같으면 다른 기준으로 정합니다. %s: %s 및 %s의 순서를 따릅니다.",
    orderFirst      = "우선순위",
    orderPower      = "효과",
    orderCount      = "수량",
    orderSpecial    = "가장 먼저",
    orderWeak       = "약함",
    orderStrong     = "강함",
    orderFew        = "적음",
    orderMany       = "많음",
    firstConjured   = "창조된 것",
    firstHealthstone = "생명석",
    setCommands     = "사용 가능한 명령어",
    cmdToggle       = "포만감 버프 창을 열거나 닫습니다.",
    cmdUpdateLabel  = "/easyfood update  또는  /easyfood maj",
    cmdUpdate       = "가방을 다시 읽고 모든 매크로를 새로 쓴 뒤 찾은 것을 보여줍니다 (진단).",
    cmdDump         = "버프 음식, 그리고 생명력이나 마나를 읽지 못한 아이템의 툴팁 전체를 보여줍니다 (문제 신고용).",
    cmdMinimapLabel = "미니맵 버튼",
    cmdMinimap      = "왼쪽 클릭: 선택 창; 오른쪽 클릭: 이 페이지; 끌기: 이동.",

    diagMacros      = "공용 매크로 %s개, 캐릭터 매크로 %s개",
    diagNoScan      = "아직 가방을 읽지 않았습니다 (전투 중?).",
    diagIncomplete  = "게임이 아직 일부 아이템을 불러오지 않았습니다: 1초 뒤 다시 시도합니다.",
    diagBuff        = "선택한 버프: %s; 가방의 음식: %s",
    none            = "없음",
    noBuff          = "없음",
    diagFood        = "  음식: %s",
    diagDrink       = "  음료: %s",
    diagMana        = "  마나 물약: %s",
    diagHeal        = "  치유 물약: %s",
    diagBand        = "  붕대: %s",
    diagMacroOk     = "  매크로 %s: 일반 탭에 있음",
    diagMacroMissing = "  매크로 %s: 없음",
    diagSilent      = "  무시한 문제: %s",
    diagSpellOn     = "  아이템 주문 확인: 사용 중",
    diagSpellOff    = "  아이템 주문 확인: 이 게임 버전에서는 사용할 수 없음",
    diagHidden      = "  버프 음식 바로잡음 (%s): %s",
    diagTooHigh     = "  레벨이 너무 높아 제외됨: %s (레벨 %d)",
    dumpItem        = "dump: %s",
    dumpNothing     = "dump: 보여줄 것이 없습니다 (버프 음식 없음, 모든 값을 읽음).",
    notReady        = "아직 준비되지 않았습니다. 몇 초 뒤 다시 시도하세요.",

    gameUpdated     = "게임이 업데이트되었습니다 (%s -> %s, 인터페이스 %s).",
    gameUpdatedHelp = "매크로가 작동하지 않으면: 1) EasyFood.toc 에서 '## Interface: %s' 로 바꾸세요; 2) Locales 파일의 TXT 표 (툴팁에서 찾는 문구)를 확인하세요. /easyfood dump 로 문구를 볼 수 있습니다.",
  },
})
