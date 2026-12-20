-- ============================================================================
-- Enemy Timers (TimeSpell Enemy) - Versao Standalone (Independente)
-- Nao depende do ConfigPanel nem de arquivos .otui externos.
-- Basta colocar este arquivo .lua na pasta raiz da sua custom!
-- ============================================================================

-- Aba padrao do bot onde o botao "TimeSpell Enemy" vai aparecer.
-- Pode ser alterada a qualquer momento pelo proprio painel (se nao existir, sera criada).
local DEFAULT_PANEL_TAB = "Others"

local function getConfiguredPanelTab()
  if type(storage.enemyTimersTab) == "string" and storage.enemyTimersTab:trim() ~= "" then
    return storage.enemyTimersTab:trim()
  end
  storage.enemyTimersTab = DEFAULT_PANEL_TAB
  return DEFAULT_PANEL_TAB
end

local function getOrCreateBotTab(tabName)
  tabName = tostring(tabName or ""):trim()
  if tabName == "" then tabName = DEFAULT_PANEL_TAB end
  local tabPanel = nil
  if type(getTab) == "function" then
    local ok, res = pcall(getTab, tabName)
    if ok and res then tabPanel = res end
  end
  if not tabPanel and type(addTab) == "function" then
    local ok, res = pcall(addTab, tabName)
    if ok and res then tabPanel = res end
  end
  return tabPanel, tabName
end

do
  local _, initialTab = getOrCreateBotTab(getConfiguredPanelTab())
  if type(setDefaultTab) == "function" then
    pcall(setDefaultTab, initialTab)
  end
end

-- Cadastra as spells e os personagens incluidos no pacote uma vez por perfil.
local BUNDLED_CHARACTER_SPECS = {
  {"Goku", {"fly kubu", "kaioken", "ryuken"}},
  {"Vegeta", {"fly kubu", "ultra ego", "afterimage"}},
  {"Piccolo", {"fly kubu", "makuhoidan", "ki sense"}},
  {"C17", {"fly kubu", "android barrier", "energy field"}},
  {"Gohan", {"fly kubu", "beast awakening", "beast rush"}},
  {"Trunks", {"fly kubu", "burning vanish", "shining sword attack"}},
  {"Cell", {"fly kubu", "cell rebirth", "cell juniors"}},
  {"Freeza", {"fly kubu", "death vanish", "supernova"}},
  {"Buu", {"fly kubu", "elastic grab", "chocolate beam"}},
  {"Broly", {"fly kubu", "wrathful rage", "gigantic roar"}},
  {"Goten", {"fly kubu", "hide and seek", "fusion dance"}},
  {"Kuririn", {"fly kubu", "taiyoken", "kienzan break"}},
  {"Janemba", {"fly kubu", "dimension grab", "hell dimension"}},
  {"Tapion", {"fly kubu", "sealing sword", "hero flute"}},
  {"Hitto", {"fly kubu", "time skip", "time cage"}},
  {"Kefla", {"fly kubu", "limit breaker", "gigantic ray"}},
  {"Vegetto", {"fly kubu", "potara power", "ki transfer"}},
  {"Kame", {"fly kubu", "mafuba", "turtle seal"}},
  {"Kaioh", {"fly kubu", "unlock ability", "kaioshin sanctuary"}},
  {"Goku Black", {"fly kubu", "rose mist", "divine ritual"}},
  {"Zamasu", {"fly kubu", "divine regeneration", "immortal body"}},
  {"Zaiko", {"fly kubu", "soul prison", "evil eye"}},
  {"Jiren", {"fly kubu", "lone warrior", "counter stance"}},
  {"Shenron", {"fly kubu", "dragon command", "dragon mirror"}},
  {"Bills", {"fly kubu", "hakaishin swap", "divine nap"}},
  {"Chilled", {"fly kubu", "dying star", "tail strangle"}},
  {"C18", {"fly kubu", "energy overload", "android squad"}},
  {"Whis", {"fly kubu", "angel staff", "temporal rewind"}},
  {"Kagome", {"fly kubu", "sacred barrier", "shikon jewel"}}
}

local function populateBundledCharacters(catalog)
  if type(catalog) ~= "table" then catalog = {} end
  if type(catalog.characters) ~= "table" then catalog.characters = {} end
  local nowTs = os.time()
  for _, spec in ipairs(BUNDLED_CHARACTER_SPECS) do
    local charName = spec[1]
    local spellEntries = {}
    for _, sp in ipairs(spec[2]) do
      spellEntries[#spellEntries + 1] = {category = "custom", spell = sp}
    end
    catalog.characters[charName] = {name = charName, spells = spellEntries, updatedAt = nowTs}
  end
  return catalog
end

do
  if storage.enemyTimersSharedCatalogV5 ~= true or type(storage.SpellTimers) ~= "string" or storage.SpellTimers:trim() == "" then
    local bundledSpells = [=[fly kubu,45,2,Fly Kubu,fuga
kaioken,35,8,Kaioken,utilidade
ryuken,8,3,Ryuken,utilidade
ultra ego,50,6,Ultra Ego,fuga
afterimage,60,5,Afterimage,fuga
makuhoidan,40,3,Makuhoidan,utilidade
ki sense,30,5,Ki Sense,utilidade
android barrier,60,4,Android Barrier,fuga
energy field,60,4,Energy Field,fuga
beast awakening,40,10,Beast Awakening,utilidade
beast rush,4,0,Beast Rush,utilidade
burning vanish,60,3,Burning Vanish,fuga
shining sword attack,40,0,Shining Sword,utilidade
cell rebirth,60,1,Cell Rebirth,fuga
cell juniors,60,3,Cell Juniors,fuga
death vanish,60,3,Death Vanish,fuga
supernova,60,3,Supernova,utilidade
elastic grab,25,4,Elastic Grab,utilidade
chocolate beam,40,2,Chocolate Beam,utilidade
wrathful rage,35,8,Wrathful Rage,utilidade
gigantic roar,40,3,Gigantic Roar,utilidade
hide and seek,60,3,Hide and Seek,fuga
fusion dance,35,5,Fusion Dance,utilidade
taiyoken,60,6,Taiyoken,utilidade
kienzan break,35,0,Kienzan Break,utilidade
dimension grab,30,2,Dimension Grab,utilidade
hell dimension,50,5,Hell Dimension,fuga
sealing sword,30,4,Sealing Sword,utilidade
hero flute,40,15,Hero Flute,utilidade
time skip,60,3,Time Skip,fuga
time cage,40,2,Time Cage,utilidade
limit breaker,45,10,Limit Breaker,utilidade
gigantic ray,10,0,Gigantic Ray,utilidade
potara power,60,30,Potara Power,utilidade
ki transfer,30,0,Ki Transfer,fuga
mafuba,45,2,Mafuba,utilidade
turtle seal,50,3,Turtle Seal,utilidade
unlock ability,60,20,Unlock Ability,fuga
kaioshin sanctuary,45,6,Kaioshin Sanctuary,utilidade
rose mist,60,3,Rose Mist,fuga
divine ritual,60,7,Divine Ritual,fuga
divine regeneration,45,6,Divine Regeneration,fuga
immortal body,60,10,Immortal Body,fuga
soul prison,18,2,Soul Prison,utilidade
evil eye,50,15,Evil Eye,utilidade
lone warrior,40,8,Lone Warrior,utilidade
counter stance,25,3,Counter Stance,fuga
dragon command,35,4,Dragon Command,fuga
dragon mirror,45,4,Dragon Mirror,utilidade
hakaishin swap,35,1,Hakaishin Swap,fuga
divine nap,50,1,Divine Nap,fuga
dying star,50,5,Dying Star,utilidade
tail strangle,40,3,Tail Strangle,utilidade
energy overload,45,15,Energy Overload,utilidade
android squad,45,10,Android Squad,utilidade
angel staff,5,0,Angel Staff,utilidade
temporal rewind,60,4,Temporal Rewind,fuga
sacred barrier,45,5,Sacred Barrier,fuga
shikon jewel,45,8,Shikon Jewel,fuga]=]

    local bundledByName = {}
    local bundledOrder = {}
    for line in bundledSpells:gmatch("[^\r\n]+") do
      local name = line:match("^([^,]+)"):trim():lower():gsub("%s+", " ")
      bundledByName[name] = line
      bundledOrder[#bundledOrder + 1] = name
    end

    local rows = {}
    local seen = {}
    local existing = type(storage.SpellTimers) == "string" and storage.SpellTimers or ""
    for line in existing:gmatch("[^\r\n]+") do
      local name = line:match("^([^,]+)")
      local norm = name and name:trim():lower():gsub("%s+", " ") or nil
      if norm and norm ~= "" and not seen[norm] then
        if bundledByName[norm] then
          rows[#rows + 1] = bundledByName[norm]
        elseif norm ~= "dragon scales" and norm ~= "dragon blessing" then
          rows[#rows + 1] = line
        end
        seen[norm] = true
      end
    end
    for _, name in ipairs(bundledOrder) do
      if not seen[name] then
        rows[#rows + 1] = bundledByName[name]
        seen[name] = true
      end
    end

    local catalog = populateBundledCharacters(type(storage.enemyCharacterCatalog) == "table" and storage.enemyCharacterCatalog or {})
    storage.SpellTimers = table.concat(rows, "\n")
    storage.enemyCharacterCatalog = catalog
    storage.enemyTimersSharedCatalogV1 = true
    storage.enemyTimersSharedCatalogV2 = true
    storage.enemyTimersSharedCatalogV3 = true
    storage.enemyTimersSharedCatalogV4 = true
    storage.enemyTimersSharedCatalogV5 = true
  end
end

-- ============================================================================
-- Config e controle de instancia
-- ============================================================================
local screenMargin = 10

-- Evita duas instancias da macro quando o Loader e reexecutado.
if EnemyTimersRuntime and type(EnemyTimersRuntime.stop) == "function" then
  pcall(EnemyTimersRuntime.stop)
end
EnemyTimersGeneration = (tonumber(EnemyTimersGeneration) or 0) + 1
local enemyTimersGeneration = EnemyTimersGeneration

local function enemyTimersIsCurrent()
  return EnemyTimersGeneration == enemyTimersGeneration
end

if type(storage.SpellTimers) ~= "string" then
  storage.SpellTimers = ""
end

local function enemyTimersHasEntries(value)
  if type(value) ~= "table" then return false end
  for _ in pairs(value) do return true end
  return false
end

local DEFAULT_GLOBAL_SPECIAL_TYPES = [[
fly kubu|fuga
kaioken|utilidade
ryuken|utilidade
ultra ego|fuga
afterimage|fuga
makuhoidan|utilidade
ki sense|utilidade
android barrier|fuga
energy field|fuga
beast awakening|utilidade
beast rush|utilidade
burning vanish|fuga
shining sword attack|utilidade
cell rebirth|fuga
cell juniors|fuga
death vanish|fuga
supernova|utilidade
elastic grab|utilidade
chocolate beam|utilidade
wrathful rage|utilidade
gigantic roar|utilidade
hide and seek|fuga
fusion dance|utilidade
taiyoken|utilidade
kienzan break|utilidade
dimension grab|utilidade
hell dimension|fuga
sealing sword|utilidade
hero flute|utilidade
time skip|fuga
time cage|utilidade
limit breaker|utilidade
gigantic ray|utilidade
potara power|utilidade
ki transfer|fuga
mafuba|utilidade
turtle seal|utilidade
unlock ability|fuga
kaioshin sanctuary|utilidade
rose mist|fuga
divine ritual|fuga
divine regeneration|fuga
immortal body|fuga
soul prison|utilidade
evil eye|utilidade
lone warrior|utilidade
counter stance|fuga
dragon command|fuga
dragon mirror|utilidade
hakaishin swap|fuga
divine nap|fuga
dying star|utilidade
tail strangle|utilidade
energy overload|utilidade
android squad|utilidade
angel staff|utilidade
temporal rewind|fuga
sacred barrier|fuga
shikon jewel|fuga
]]

storage.enemyTimersWidget = storage.enemyTimersWidget or {x = 50, y = 50}
storage.friendTimersWidget = storage.friendTimersWidget or {
  x = (tonumber(storage.enemyTimersWidget.x) or 50) + 230,
  y = tonumber(storage.enemyTimersWidget.y) or 50
}
if storage.enemyTimersEnabled == nil then
  storage.enemyTimersEnabled = true
end

local SpellTimers = {}
SpellTimers.spellDataCache = nil
SpellTimers.spellDataCacheSource = nil

-- ============================================================================
-- Templates OTUI inline (nao precisa de arquivo .otui separado)
-- ============================================================================
local SETUP_WINDOW_OTUI = [[
MainWindow
  id: enemyTimersStandaloneWindow
  !text: tr('TimeSpell Enemy - Painel')
  size: 520 450
  anchors.centerIn: parent
  @onEscape: self:hide()

  Button
    id: tsToggleBtn
    text: Enemy Timers: ON
    width: 165
    height: 24
    anchors.top: parent.top
    anchors.left: parent.left
    margin-top: 4
    font: verdana-11px-rounded

  Button
    id: tsMoveBtn
    text: Mover na Tela: OFF
    width: 165
    height: 24
    anchors.top: tsToggleBtn.top
    anchors.left: tsToggleBtn.right
    margin-left: 8
    font: verdana-11px-rounded

  Button
    id: tsResetPosBtn
    text: Resetar Pos.
    height: 24
    anchors.top: tsToggleBtn.top
    anchors.left: tsMoveBtn.right
    anchors.right: parent.right
    margin-left: 8
    font: verdana-11px-rounded
    color: white
    $hover:
      color: #ffee00fa

  Button
    id: tsSpellListBtn
    text: SpellList
    width: 235
    height
