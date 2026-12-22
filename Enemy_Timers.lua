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
  {"Goku", {"fly kubu", "fight kubu", "kaioken", "ryuken"}},
  {"Vegeta", {"fly kubu", "ultra ego", "afterimage"}},
  {"Piccolo", {"fly kubu", "fight kubu", "makuhoidan", "ki sense"}},
  {"C17", {"fly kubu", "android barrier", "energy field"}},
  {"Gohan", {"fly kubu", "fight kubu", "beast awakening", "beast rush"}},
  {"Trunks", {"fly kubu", "burning vanish", "shining sword attack"}},
  {"Cell", {"fly kubu", "cell rebirth", "cell juniors"}},
  {"Freeza", {"fly kubu", "death vanish", "supernova"}},
  {"Buu", {"fly kubu", "fight kubu", "elastic grab", "chocolate beam"}},
  {"Broly", {"fly kubu", "fight kubu", "wrathful rage", "gigantic roar"}},
  {"Goten", {"fly kubu", "hide and seek", "fusion dance"}},
  {"Kuririn", {"fly kubu", "fight kubu", "taiyoken", "kienzan break"}},
  {"Janemba", {"fly kubu", "dimension grab", "hell dimension"}},
  {"Tapion", {"fly kubu", "sealing sword", "hero flute"}},
  {"Hitto", {"fly kubu", "time skip", "time cage"}},
  {"Kefla", {"fly kubu", "fight kubu", "limit breaker", "gigantic ray"}},
  {"Vegetto", {"fly kubu", "potara power", "ki transfer"}},
  {"Kame", {"fly kubu", "fight kubu", "mafuba", "turtle seal"}},
  {"Kaioh", {"fly kubu", "unlock ability", "kaioshin sanctuary"}},
  {"Goku Black", {"fly kubu", "rose mist", "divine ritual"}},
  {"Zamasu", {"fly kubu", "divine regeneration", "immortal body"}},
  {"Zaiko", {"fly kubu", "fight kubu", "soul prison", "evil eye"}},
  {"Jiren", {"fly kubu", "fight kubu", "lone warrior", "counter stance"}},
  {"Shenron", {"fly kubu", "dragon command", "dragon mirror"}},
  {"Bills", {"fly kubu", "hakaishin swap", "divine nap"}},
  {"Chilled", {"fly kubu", "fight kubu", "dying star", "tail strangle"}},
  {"C18", {"fly kubu", "fight kubu", "energy overload", "android squad"}},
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
  if storage.enemyTimersSharedCatalogV6 ~= true or type(storage.SpellTimers) ~= "string" or storage.SpellTimers:trim() == "" then
    local bundledSpells = [=[fly kubu,45,2,Fly Kubu,fuga
fight kubu,40,3,Fight Kubu,fuga
kaioken,35,8,Kaioken,utilidade
ryuken,8,3,Ryuken,utilidade
ultra ego,50,6,Ultra Ego,fuga
afterimage,60,4,Afterimage,fuga
makuhoidan,45,3,Makuhoidan,utilidade
ki sense,30,5,Ki Sense,utilidade
android barrier,45,4,Android Barrier,fuga
energy field,60,3,Energy Field,fuga
beast awakening,40,10,Beast Awakening,utilidade
beast rush,3.5,0,Beast Rush,utilidade
burning vanish,60,3,Burning Vanish,fuga
shining sword attack,45,0,Shining Sword,utilidade
cell rebirth,60,1,Cell Rebirth,fuga
cell juniors,45,4,Cell Juniors,fuga
death vanish,45,3,Death Vanish,fuga
supernova,40,3,Supernova,utilidade
elastic grab,25,4,Elastic Grab,utilidade
chocolate beam,45,3,Chocolate Beam,utilidade
wrathful rage,35,8,Wrathful Rage,utilidade
gigantic roar,40,3,Gigantic Roar,utilidade
hide and seek,60,3,Hide and Seek,fuga
fusion dance,40,5,Fusion Dance,utilidade
taiyoken,45,6,Taiyoken,utilidade
kienzan break,30,0,Kienzan Break,utilidade
dimension grab,35,2,Dimension Grab,utilidade
hell dimension,60,5,Hell Dimension,fuga
sealing sword,35,4,Sealing Sword,utilidade
hero flute,40,15,Hero Flute,utilidade
time skip,45,3,Time Skip,fuga
time cage,35,3,Time Cage,utilidade
limit breaker,45,10,Limit Breaker,utilidade
gigantic ray,10,0,Gigantic Ray,utilidade
potara power,60,30,Potara Power,utilidade
ki transfer,30,0,Ki Transfer,fuga
mafuba,40,3,Mafuba,utilidade
turtle seal,40,3,Turtle Seal,utilidade
unlock ability,60,20,Unlock Ability,fuga
kaioshin sanctuary,45,6,Kaioshin Sanctuary,utilidade
rose mist,45,3,Rose Mist,fuga
divine ritual,60,7,Divine Ritual,fuga
divine regeneration,45,6,Divine Regeneration,fuga
immortal body,60,10,Immortal Body,fuga
soul prison,35,2,Soul Prison,utilidade
evil eye,60,15,Evil Eye,utilidade
lone warrior,40,8,Lone Warrior,utilidade
counter stance,30,3,Counter Stance,fuga
dragon command,40,5,Dragon Command,fuga
dragon mirror,35,6,Dragon Mirror,utilidade
hakaishin swap,35,1,Hakaishin Swap,fuga
divine nap,50,1,Divine Nap,fuga
dying star,60,5,Dying Star,utilidade
tail strangle,45,3,Tail Strangle,utilidade
energy overload,45,15,Energy Overload,utilidade
android squad,45,10,Android Squad,utilidade
angel staff,4.5,0,Angel Staff,utilidade
temporal rewind,60,3,Temporal Rewind,fuga
sacred barrier,50,5,Sacred Barrier,fuga
shikon jewel,50,8,Shikon Jewel,fuga]=]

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
    storage.enemyTimersSharedCatalogV6 = true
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
fight kubu|fuga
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
    height: 24
    anchors.top: tsToggleBtn.bottom
    anchors.left: parent.left
    margin-top: 10
    font: verdana-11px-rounded
    color: white
    $hover:
      color: #ffee00fa

  Button
    id: tsCharactersBtn
    text: Personagem
    height: 24
    anchors.top: tsSpellListBtn.top
    anchors.left: tsSpellListBtn.right
    anchors.right: parent.right
    margin-left: 10
    font: verdana-11px-rounded
    color: white
    $hover:
      color: #ffee00fa

  HorizontalSeparator
    id: tsSep1
    anchors.top: tsSpellListBtn.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    margin-top: 10

  CheckBox
    id: syncGuild
    text: Sincronizar pela guild
    width: 235
    anchors.top: tsSep1.bottom
    anchors.left: parent.left
    margin-top: 10
    font: verdana-11px-rounded

  CheckBox
    id: syncParty
    text: Sincronizar pela party
    anchors.top: syncGuild.top
    anchors.left: syncGuild.right
    anchors.right: parent.right
    margin-left: 10
    font: verdana-11px-rounded

  CheckBox
    id: hideFriendTimers
    text: Ocultar timers de aliados
    width: 235
    anchors.top: syncGuild.bottom
    anchors.left: parent.left
    margin-top: 6
    font: verdana-11px-rounded

  CheckBox
    id: ignoreSelf
    text: Ignorar eu mesmo
    anchors.top: hideFriendTimers.top
    anchors.left: hideFriendTimers.right
    anchors.right: parent.right
    margin-left: 10
    font: verdana-11px-rounded

  CheckBox
    id: shareUnjust
    text: Avisar morte injustificada nos canais selecionados
    anchors.top: hideFriendTimers.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    margin-top: 6
    font: verdana-11px-rounded

  HorizontalSeparator
    id: tsSep2
    anchors.top: shareUnjust.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    margin-top: 10

  Label
    id: tsPosHeader
    text: Posicao na Tela (Enemy Timers / Friend Timers)
    anchors.top: tsSep2.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    margin-top: 8
    font: verdana-11px-rounded
    color: #ffee00fa

  Label
    id: tsEnemyPosLabel
    text: Enemy Timers:
    width: 105
    anchors.top: tsPosHeader.bottom
    anchors.left: parent.left
    margin-top: 10
    font: verdana-11px-rounded
    color: #00ff88

  Label
    id: tsEnemyXLabel
    text: X:
    width: 18
    anchors.verticalCenter: tsEnemyPosLabel.verticalCenter
    anchors.left: tsEnemyPosLabel.right
    margin-left: 6
    font: verdana-11px-rounded

  TextEdit
    id: tsEnemyX
    width: 65
    height: 20
    anchors.verticalCenter: tsEnemyPosLabel.verticalCenter
    anchors.left: tsEnemyXLabel.right
    margin-left: 4

  Label
    id: tsEnemyYLabel
    text: Y:
    width: 18
    anchors.verticalCenter: tsEnemyPosLabel.verticalCenter
    anchors.left: tsEnemyX.right
    margin-left: 12
    font: verdana-11px-rounded

  TextEdit
    id: tsEnemyY
    width: 65
    height: 20
    anchors.verticalCenter: tsEnemyPosLabel.verticalCenter
    anchors.left: tsEnemyYLabel.right
    margin-left: 4

  Button
    id: tsApplyEnemyPosBtn
    text: Aplicar
    width: 80
    height: 20
    anchors.verticalCenter: tsEnemyPosLabel.verticalCenter
    anchors.left: tsEnemyY.right
    margin-left: 12
    font: verdana-11px-rounded
    color: white
    $hover:
      color: #ffee00fa

  Label
    id: tsFriendPosLabel
    text: Friend Timers:
    width: 105
    anchors.top: tsEnemyPosLabel.bottom
    anchors.left: parent.left
    margin-top: 12
    font: verdana-11px-rounded
    color: #73d7ff

  Label
    id: tsFriendXLabel
    text: X:
    width: 18
    anchors.verticalCenter: tsFriendPosLabel.verticalCenter
    anchors.left: tsFriendPosLabel.right
    margin-left: 6
    font: verdana-11px-rounded

  TextEdit
    id: tsFriendX
    width: 65
    height: 20
    anchors.verticalCenter: tsFriendPosLabel.verticalCenter
    anchors.left: tsFriendXLabel.right
    margin-left: 4

  Label
    id: tsFriendYLabel
    text: Y:
    width: 18
    anchors.verticalCenter: tsFriendPosLabel.verticalCenter
    anchors.left: tsFriendX.right
    margin-left: 12
    font: verdana-11px-rounded

  TextEdit
    id: tsFriendY
    width: 65
    height: 20
    anchors.verticalCenter: tsFriendPosLabel.verticalCenter
    anchors.left: tsFriendYLabel.right
    margin-left: 4

  Button
    id: tsApplyFriendPosBtn
    text: Aplicar
    width: 80
    height: 20
    anchors.verticalCenter: tsFriendPosLabel.verticalCenter
    anchors.left: tsFriendY.right
    margin-left: 12
    font: verdana-11px-rounded
    color: white
    $hover:
      color: #ffee00fa

  Label
    id: tsPosHint
    text: Ative 'Mover na Tela' para arrastar Enemy Timers e Friend Timers com o mouse, ou ajuste X e Y acima.
    anchors.top: tsFriendPosLabel.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    margin-top: 10
    height: 28
    text-wrap: true
    font: verdana-11px-rounded
    color: #bbbbbb

  HorizontalSeparator
    id: tsSep3
    anchors.top: tsPosHint.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    margin-top: 6

  Label
    id: tsTabLabel
    text: Aba do Bot:
    width: 80
    anchors.top: tsSep3.bottom
    anchors.left: parent.left
    margin-top: 10
    font: verdana-11px-rounded
    color: #ffee00fa

  TextEdit
    id: tsTabEdit
    width: 115
    height: 20
    anchors.verticalCenter: tsTabLabel.verticalCenter
    anchors.left: tsTabLabel.right
    margin-left: 6

  Button
    id: tsTabApplyBtn
    text: Aplicar
    width: 64
    height: 20
    anchors.verticalCenter: tsTabLabel.verticalCenter
    anchors.left: tsTabEdit.right
    margin-left: 6
    font: verdana-11px-rounded
    color: white
    $hover:
      color: #ffee00fa

  Button
    id: tsTabMainBtn
    text: Main
    width: 56
    height: 20
    anchors.verticalCenter: tsTabLabel.verticalCenter
    anchors.left: tsTabApplyBtn.right
    margin-left: 8
    font: verdana-11px-rounded
    color: white
    $hover:
      color: #ffee00fa

  Button
    id: tsTabUserBtn
    text: User
    width: 56
    height: 20
    anchors.verticalCenter: tsTabLabel.verticalCenter
    anchors.left: tsTabMainBtn.right
    margin-left: 4
    font: verdana-11px-rounded
    color: white
    $hover:
      color: #ffee00fa

  Button
    id: tsTabOthersBtn
    text: Others
    width: 64
    height: 20
    anchors.verticalCenter: tsTabLabel.verticalCenter
    anchors.left: tsTabUserBtn.right
    margin-left: 4
    font: verdana-11px-rounded
    color: white
    $hover:
      color: #ffee00fa

  Label
    id: tsTabHint
    text: Digite o nome da aba (Main, User, Others, etc.). Se nao existir, sera criada automaticamente.
    anchors.top: tsTabLabel.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    margin-top: 6
    height: 18
    font: verdana-11px-rounded
    color: #bbbbbb

  HorizontalSeparator
    id: footerSeparator
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.bottom: closeButton.top
    margin-bottom: 8

  Label
    id: statusLabel
    text: Pronto.
    anchors.left: parent.left
    anchors.right: closeButton.left
    anchors.verticalCenter: closeButton.verticalCenter
    margin-right: 10
    font: verdana-11px-rounded
    color: #bbbbbb

  Button
    id: closeButton
    !text: tr('Fechar')
    anchors.right: parent.right
    anchors.bottom: parent.bottom
    size: 76 22
]]

local SPELL_ROW_OTUI = [[
UIWidget
  height: 20
  focusable: true
  text-offset: 5 2
  font: verdana-11px-rounded
  background-color: alpha
  $hover:
    background-color: #ffffff22
  $focus:
    background-color: #ffffff33

  UIButton
    id: remove
    text: X
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    width: 18
    height: 18
    margin-right: 2
    color: #ff7777
]]

local SPELL_EDITOR_OTUI = [[
MainWindow
  id: enemySpellEditorWindow
  !text: tr('Spells do Enemy')
  size: 680 495
  anchors.centerIn: parent
  @onEscape: self:hide()

  Label
    id: hint
    text: Cadastre manualmente o nome do especial, o tempo ativo e o cooldown.
    anchors.top: parent.top
    anchors.left: parent.left
    anchors.right: parent.right
    height: 28
    text-wrap: true
    text-align: center
    font: verdana-11px-rounded

  Label
    id: searchLabel
    text: Pesquisar:
    width: 70
    anchors.left: parent.left
    anchors.top: hint.bottom
    margin-top: 4
    margin-left: 4

  TextEdit
    id: searchEdit
    anchors.left: searchLabel.right
    width: 235
    anchors.top: hint.bottom
    margin-top: 1
    margin-left: 6
    height: 22

  CheckBox
    id: hideFriendTimers
    text: Ocultar timers de aliados
    anchors.left: parent.left
    anchors.top: searchEdit.bottom
    margin-left: 4
    margin-top: 5
    size: 185 20

  CheckBox
    id: ignoreSelf
    text: Ignorar eu mesmo
    anchors.left: hideFriendTimers.right
    anchors.top: hideFriendTimers.top
    margin-left: 4
    size: 122 20

  TextList
    id: spellList
    anchors.left: parent.left
    anchors.top: hideFriendTimers.bottom
    anchors.bottom: separator.top
    width: 315
    margin-top: 6
    margin-bottom: 8
    padding: 2
    vertical-scrollbar: spellListScrollBar

  VerticalScrollBar
    id: spellListScrollBar
    anchors.top: spellList.top
    anchors.bottom: spellList.bottom
    anchors.right: spellList.right
    step: 18
    pixels-scroll: true

  UIWidget
    id: verticalSep
    width: 1
    background-color: #ffffff33
    anchors.top: hint.bottom
    anchors.bottom: separator.top
    anchors.left: spellList.right
    margin-top: 6
    margin-bottom: 8
    margin-left: 10

  Label
    id: spellLabel
    text: Spell original:
    anchors.left: verticalSep.right
    anchors.top: hint.bottom
    margin-left: 16
    margin-top: 12

  TextEdit
    id: spellName
    anchors.left: spellLabel.left
    anchors.right: parent.right
    anchors.top: spellLabel.bottom
    margin-top: 5
    margin-right: 14
    height: 22

  Label
    id: aliasLabel
    text: Apelido exibido:
    anchors.left: spellLabel.left
    anchors.top: spellName.bottom
    margin-top: 16

  TextEdit
    id: alias
    anchors.left: spellLabel.left
    anchors.right: parent.right
    anchors.top: aliasLabel.bottom
    margin-top: 5
    margin-right: 14
    height: 22

  Label
    id: activeLabel
    text: Ativo (segundos):
    anchors.left: spellLabel.left
    anchors.top: alias.bottom
    margin-top: 16

  TextEdit
    id: active
    anchors.left: spellLabel.left
    anchors.right: parent.right
    anchors.top: activeLabel.bottom
    margin-top: 5
    margin-right: 14
    height: 22

  Label
    id: cooldownLabel
    text: Cooldown (segundos):
    anchors.left: spellLabel.left
    anchors.top: active.bottom
    margin-top: 14

  TextEdit
    id: cooldown
    anchors.left: spellLabel.left
    anchors.right: parent.right
    anchors.top: cooldownLabel.bottom
    margin-top: 5
    margin-right: 14
    height: 22

  Label
    id: categoryLabel
    text: Categoria (KILL OK):
    anchors.left: spellLabel.left
    anchors.top: cooldown.bottom
    margin-top: 14

  Button
    id: categoryFugaBtn
    text: Fuga
    anchors.left: spellLabel.left
    anchors.top: categoryLabel.bottom
    margin-top: 5
    size: 150 22

  Button
    id: categoryUtilBtn
    text: Utilidade
    anchors.left: categoryFugaBtn.right
    anchors.right: parent.right
    anchors.top: categoryFugaBtn.top
    margin-left: 8
    margin-right: 14
    height: 22

  Label
    id: summary
    anchors.left: spellLabel.left
    anchors.right: parent.right
    anchors.top: categoryFugaBtn.bottom
    margin-top: 12
    margin-right: 14
    height: 54
    text-wrap: true
    text-auto-resize: false
    color: #c9b49e

  HorizontalSeparator
    id: separator
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.bottom: closeButton.top
    margin-bottom: 8

  Button
    id: saveButton
    text: Salvar alteracao
    anchors.left: parent.left
    anchors.bottom: parent.bottom
    margin-left: 8
    margin-bottom: 8
    size: 110 22

  Button
    id: deleteButton
    text: Remover especial
    anchors.left: saveButton.right
    anchors.bottom: parent.bottom
    margin-left: 6
    margin-bottom: 8
    size: 112 22

  Button
    id: newButton
    text: Novo especial
    anchors.left: deleteButton.right
    anchors.bottom: parent.bottom
    margin-left: 6
    margin-bottom: 8
    size: 104 22

  Button
    id: closeButton
    !text: tr('Fechar')
    anchors.right: parent.right
    anchors.bottom: parent.bottom
    margin-right: 8
    margin-bottom: 8
    size: 64 22
]]

local CHARACTER_ROW_OTUI = [[
UIWidget
  height: 20
  focusable: true
  phantom: false
  text-offset: 7 2
  font: verdana-11px-rounded
  color: #dedede
  background-color: alpha
  $hover:
    background-color: #ffffff18
  $focus:
    background-color: #5cb85c44
]]

local CHARACTER_EDITOR_OTUI = [[
MainWindow
  id: enemyCharacterEditorWindow
  !text: tr('Especiais por personagem')
  size: 720 470
  anchors.centerIn: parent
  @onEscape: self:hide()

  Label
    id: hint
    text: Cadastre manualmente cada personagem e os especiais que ele pode usar. Fly kubu e incluido para todos.
    anchors.top: parent.top
    anchors.left: parent.left
    anchors.right: parent.right
    height: 34
    text-wrap: true
    text-align: center
    font: verdana-11px-rounded

  Label
    id: countLabel
    anchors.left: parent.left
    anchors.right: manualModeLabel.left
    anchors.top: hint.bottom
    margin-left: 8
    margin-right: 8
    margin-top: 2
    height: 18

  Label
    id: manualModeLabel
    text: MODO MANUAL
    anchors.right: parent.right
    anchors.top: hint.bottom
    margin-right: 8
    margin-top: 2
    height: 18
    color: #b8e986

  Label
    id: searchLabel
    text: Pesquisar:
    anchors.left: parent.left
    anchors.top: countLabel.bottom
    margin-left: 8
    margin-top: 5
    width: 70
    height: 20

  TextEdit
    id: searchEdit
    anchors.left: searchLabel.right
    top: countLabel.bottom
    anchors.top: countLabel.bottom
    margin-left: 6
    margin-top: 2
    width: 235
    height: 22

  TextList
    id: characterList
    anchors.left: parent.left
    anchors.top: searchEdit.bottom
    anchors.bottom: separator.top
    margin-left: 8
    margin-top: 6
    margin-bottom: 8
    width: 315
    padding: 2
    background-color: #00000055
    vertical-scrollbar: characterListScrollBar

  VerticalScrollBar
    id: characterListScrollBar
    anchors.top: characterList.top
    anchors.bottom: characterList.bottom
    anchors.right: characterList.right
    step: 18
    pixels-scroll: true

  UIWidget
    id: verticalSep
    width: 1
    background-color: #ffffff33
    anchors.top: hint.bottom
    anchors.bottom: separator.top
    anchors.left: characterList.right
    margin-top: 6
    margin-bottom: 8
    margin-left: 10

  Label
    id: characterLabel
    text: Nome do personagem:
    anchors.left: verticalSep.right
    anchors.top: hint.bottom
    margin-left: 16
    margin-top: 8

  TextEdit
    id: characterName
    anchors.left: characterLabel.left
    anchors.right: parent.right
    anchors.top: characterLabel.bottom
    margin-top: 5
    margin-right: 14
    height: 22

  Label
    id: spellsLabel
    text: Especiais do personagem (um por linha):
    anchors.left: characterLabel.left
    anchors.top: characterName.bottom
    margin-top: 14
    height: 20

  TextEdit
    id: spells
    anchors.left: characterLabel.left
    anchors.right: parent.right
    anchors.top: spellsLabel.bottom
    anchors.bottom: separator.top
    margin-top: 5
    margin-right: 14
    margin-bottom: 8
    text-wrap: true
    multiline: true
    background-color: #00000055

  HorizontalSeparator
    id: separator
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.bottom: closeButton.top
    margin-bottom: 8

  Button
    id: saveButton
    text: Salvar personagem
    anchors.left: parent.left
    anchors.bottom: parent.bottom
    margin-left: 8
    margin-bottom: 8
    size: 132 22

  Button
    id: resetButton
    text: Limpar campos
    anchors.left: saveButton.right
    anchors.bottom: parent.bottom
    margin-left: 6
    margin-bottom: 8
    size: 118 22

  Button
    id: deleteButton
    text: Remover personagem
    anchors.left: resetButton.right
    anchors.bottom: parent.bottom
    margin-left: 6
    margin-bottom: 8
    size: 138 22

  Button
    id: newButton
    text: Novo personagem
    anchors.left: deleteButton.right
    anchors.bottom: parent.bottom
    margin-left: 6
    margin-bottom: 8
    size: 126 22

  Button
    id: closeButton
    !text: tr('Fechar')
    anchors.right: parent.right
    anchors.bottom: parent.bottom
    margin-right: 8
    margin-bottom: 8
    size: 64 22
]]

-- ============================================================================
-- Persistencia em disco / storage (com fallback automatico)
-- ============================================================================
local ENEMY_CHARACTER_CATALOG_KEY = "enemyCharacterCatalog"
local ENEMY_PLAYER_CHARACTER_KEY = "enemyPlayerCharacterAssignments"
local ENEMY_EMBLEM_FRIENDS_KEY = "enemyTimersEmblemFriends"
local ENEMY_CACHE_DIR = ((type(configDir) == "string" and configDir ~= "") and configDir or ".") .. "/configs"
local ENEMY_CACHE_PATH = ENEMY_CACHE_DIR .. "/enemy_cache.json"
local enemyCacheStore = nil
local enemyCacheSavePending = false

local function writeEnemyCacheToDisk()
  enemyCacheSavePending = false
  if not enemyCacheStore then return end
  local wroteToDisk = false

  if json and type(json.encode) == "function" then
    local ok, encoded = pcall(json.encode, enemyCacheStore)
    if ok and type(encoded) == "string" then
      if g_resources and type(g_resources.makeDir) == "function" then
        local exists = type(g_resources.directoryExists) == "function" and g_resources.directoryExists(ENEMY_CACHE_DIR)
        if not exists then
          pcall(g_resources.makeDir, ENEMY_CACHE_DIR)
        end
      end
      if g_resources and type(g_resources.writeFileContents) == "function" then
        local wOk, wRes = pcall(g_resources.writeFileContents, ENEMY_CACHE_PATH, encoded)
        if wOk and wRes ~= false then
          if type(g_resources.fileExists) ~= "function" or g_resources.fileExists(ENEMY_CACHE_PATH) then
            wroteToDisk = true
          end
        end
      elseif type(writeFile) == "function" then
        local wOk = pcall(writeFile, ENEMY_CACHE_PATH, encoded)
        if wOk then
          wroteToDisk = true
        end
      end
    end
  end

  if not wroteToDisk then
    storage._enemyTimersCacheBackup = enemyCacheStore
  else
    storage._enemyTimersCacheBackup = nil
  end
end

local function scheduleEnemyCacheSave()
  if enemyCacheSavePending then return end
  enemyCacheSavePending = true
  if type(schedule) == "function" then
    schedule(1500, writeEnemyCacheToDisk)
  else
    writeEnemyCacheToDisk()
  end
end

local function getEnemyCacheStore()
  if enemyCacheStore then return enemyCacheStore end
  local loaded = nil
  if g_resources and type(g_resources.fileExists) == "function" and g_resources.fileExists(ENEMY_CACHE_PATH) then
    if type(g_resources.readFileContents) == "function" then
      local ok, raw = pcall(g_resources.readFileContents, ENEMY_CACHE_PATH)
      if ok and type(raw) == "string" and raw ~= "" and json and type(json.decode) == "function" then
        raw = raw:gsub("^\239\187\191", "")
        local decOk, tbl = pcall(json.decode, raw)
        if decOk and type(tbl) == "table" then
          loaded = tbl
        end
      end
    end
  end

  if not loaded and type(storage._enemyTimersCacheBackup) == "table" then
    loaded = storage._enemyTimersCacheBackup
  end

  enemyCacheStore = loaded or {}

  -- Migra eventuais caches antigos de storage para configs/enemy_cache.json
  local migrated = false
  for _, key in ipairs({ENEMY_CHARACTER_CATALOG_KEY, ENEMY_PLAYER_CHARACTER_KEY, ENEMY_EMBLEM_FRIENDS_KEY}) do
    if type(storage[key]) == "table" then
      if type(enemyCacheStore[key]) ~= "table" then
        enemyCacheStore[key] = storage[key]
        migrated = true
      end
      storage[key] = nil
    end
  end
  if migrated then
    scheduleEnemyCacheSave()
  end

  return enemyCacheStore
end

local UNIVERSAL_CHARACTER_SPELL = "fly kubu"
local DEFAULT_FLY_KUBU_COOLDOWN = 45
local BRUISER_FLY_KUBU_COOLDOWN = 25
local NO_ESCAPE_FLY_KUBU_COOLDOWN = 30
local BRUISER_CHARACTERS = {
  goku = true,
  gohan = true,
  broly = true,
  kefla = true,
  jiren = true,
  c18 = true
}
local NO_ESCAPE_FLY_KUBU_CHARACTERS = {
  zaiko = true,
  piccolo = true,
  buu = true,
  chilled = true,
  kuririn = true,
  vegetto = true,
  kame = true,
  kaioh = true
}
local getSpellsText
local refreshEnemyBattleText
local adjustActiveFlyKubuForCharacter
local characterEditorWindow
local refreshCharacterEditorList
local enemyCharacterCacheCatalog = nil
local enemyCharacterCacheEntries = nil
local enemyCatalogTalkIndexCache = nil
local enemyGlobalSpecialCategoryCache = nil

local function invalidateEnemyCharacterCache()
  enemyCharacterCacheCatalog = nil
  enemyCharacterCacheEntries = nil
  enemyCatalogTalkIndexCache = nil
  enemyGlobalSpecialCategoryCache = nil
end

local function enemyTimersConfigName()
  local configName = ""
  pcall(function()
    local option = modules.game_bot.contentsPanel.config:getCurrentOption()
    if option and option.text and option.text:trim() ~= "" then configName = option.text:trim() end
  end)
  return configName
end

local function readEnemyConfigFile(fileName)
  if not (g_resources and g_resources.readFileContents) then return nil end
  local configName = enemyTimersConfigName()
  local paths = {
    "/configs/" .. fileName,
    "configs/" .. fileName
  }
  if configName ~= "" then
    table.insert(paths, 1, "/bot/" .. configName .. "/configs/" .. fileName)
  end
  for _, path in ipairs(paths) do
    local ok, value = pcall(g_resources.readFileContents, path)
    if ok and type(value) == "string" and value:trim() ~= "" then return value end
  end
  return nil
end

local function ensureFightKubuInEscapeTypesFile()
  if not g_resources then return end
  local configName = enemyTimersConfigName()
  local paths = {
    ENEMY_CACHE_DIR .. "/enemy_escape_types.txt",
    "/configs/enemy_escape_types.txt",
    "configs/enemy_escape_types.txt"
  }
  if configName ~= "" then
    table.insert(paths, 1, "/bot/" .. configName .. "/configs/enemy_escape_types.txt")
  end
  for _, path in ipairs(paths) do
    local exists = type(g_resources.fileExists) ~= "function" or g_resources.fileExists(path)
    if exists and type(g_resources.readFileContents) == "function" then
      local ok, raw = pcall(g_resources.readFileContents, path)
      if ok and type(raw) == "string" and raw:trim() ~= "" then
        local hasFightKubu = false
        for _, rawLine in ipairs(raw:split("\n")) do
          local line = tostring(rawLine or ""):trim()
          if line ~= "" and not line:match("^#") then
            local sp = line:match("^([^|]+)|")
            if sp and sp:trim():lower():gsub("%s+", " ") == "fight kubu" then
              hasFightKubu = true
              break
            end
          end
        end
        if not hasFightKubu then
          local sep = raw:sub(-1) == "\n" and "" or "\n"
          local updated = raw .. sep .. "fight kubu|fuga\n"
          if type(g_resources.writeFileContents) == "function" then
            pcall(g_resources.writeFileContents, path, updated)
          elseif type(writeFile) == "function" then
            pcall(writeFile, path, updated)
          end
        end
        return
      end
    end
  end
end

local function enemyGlobalSpecialCategories()
  if enemyGlobalSpecialCategoryCache then return enemyGlobalSpecialCategoryCache end

  local function parseSpecialTypes(source)
    local result = {}
    for _, rawLine in ipairs(tostring(source or ""):split("\n")) do
      local line = tostring(rawLine or ""):trim()
      if line ~= "" and not line:match("^#") then
        local spell, category = line:match("^([^|]+)|(.+)$")
        spell = spell and spell:trim():lower():gsub("%s+", " "):trim()
        category = category and category:trim():lower()
        if spell and spell ~= "" and
            (category == "fuga" or category == "escape" or category == "utilidade" or category == "utility") then
          result[spell] = (category == "escape") and "fuga" or (category == "utility") and "utilidade" or category
        end
      end
    end
    return result
  end

  local configured = parseSpecialTypes(readEnemyConfigFile("enemy_escape_types.txt"))
  if not enemyTimersHasEntries(configured) then
    configured = parseSpecialTypes(DEFAULT_GLOBAL_SPECIAL_TYPES)
  elseif not configured["fight kubu"] then
    configured["fight kubu"] = "fuga"
  end
  enemyGlobalSpecialCategoryCache = configured
  return configured
end

local function ensureEnemyCharacterCatalog()
  local store = getEnemyCacheStore()
  local catalog = store[ENEMY_CHARACTER_CATALOG_KEY]
  if type(catalog) ~= "table" then catalog = {} end
  catalog._version = 4
  catalog.characters = type(catalog.characters) == "table" and catalog.characters or {}
  if not enemyTimersHasEntries(catalog.characters) then
    populateBundledCharacters(catalog)
    scheduleEnemyCacheSave()
  end
  store[ENEMY_CHARACTER_CATALOG_KEY] = catalog
  return catalog
end

local function tryEnemyStorageSave(saveFunction)
  if type(saveFunction) ~= "function" then return false end
  local ok, result = pcall(saveFunction)
  return ok and result ~= false
end

local function saveEnemyCharacterCatalog()
  invalidateEnemyCharacterCache()
  scheduleEnemyCacheSave()
  return true
end

do
  if storage.enemyTimersSharedCatalogV7 ~= true then
    local catalog = ensureEnemyCharacterCatalog()
    local fightKubuChars = {
      "Goku", "Piccolo", "Gohan", "Buu", "Broly", "Kuririn",
      "Kefla", "Kame", "Zaiko", "Jiren", "Chilled", "C18"
    }
    local changed = false
    for _, charName in ipairs(fightKubuChars) do
      local entry = catalog.characters[charName]
      if type(entry) == "table" and type(entry.spells) == "table" then
        local hasFightKubu = false
        for _, sp in ipairs(entry.spells) do
          local spName = type(sp) == "table" and (sp.spell or sp.name) or sp
          if tostring(spName or ""):trim():lower():gsub("%s+", " ") == "fight kubu" then
            hasFightKubu = true
            break
          end
        end
        if not hasFightKubu then
          table.insert(entry.spells, {category = "custom", spell = "fight kubu"})
          entry.updatedAt = os.time()
          changed = true
        end
      end
    end
    ensureFightKubuInEscapeTypesFile()
    enemyGlobalSpecialCategoryCache = nil
    if changed then
      saveEnemyCharacterCatalog()
    end
    storage.enemyTimersSharedCatalogV7 = true
  end
end

local function requestEnemyEscapeStateSave()
  scheduleEnemyCacheSave()
  local saved = CharacterStorage and tryEnemyStorageSave(CharacterStorage.requestSave) or false
  if not saved then saved = KinhoRuntime and tryEnemyStorageSave(KinhoRuntime.saveStorage) or false end
  return saved
end

local function normalizeEnemyEscapeSpell(spell)
  return tostring(spell or ""):trim():lower():gsub("%s+", " "):trim()
end

local function normalizeEnemyPlayerName(name)
  return tostring(name or ""):trim():lower():gsub("%s+", " "):trim()
end

local function getCreatureEmblem(creature)
  return (creature and creature.getEmblem and creature:getEmblem()) or 0
end

local function isLocalTimerPlayer(name)
  return player and normalizeEnemyPlayerName(name) == normalizeEnemyPlayerName(player:getName())
end

local function ensureEnemyPlayerCharacterStorage()
  local store = getEnemyCacheStore()
  local saved = store[ENEMY_PLAYER_CHARACTER_KEY]
  if type(saved) ~= "table" then saved = {} end
  saved._version = 1
  saved.players = type(saved.players) == "table" and saved.players or {}
  store[ENEMY_PLAYER_CHARACTER_KEY] = saved
  return saved.players
end

local function ensureEnemyEmblemFriendsStorage()
  local store = getEnemyCacheStore()
  local saved = store[ENEMY_EMBLEM_FRIENDS_KEY]
  if type(saved) ~= "table" then saved = {} end
  saved._version = 1
  saved.players = type(saved.players) == "table" and saved.players or {}
  store[ENEMY_EMBLEM_FRIENDS_KEY] = saved
  return saved.players
end

local function isStoredEmblemFriend(name)
  local key = normalizeEnemyPlayerName(name)
  if key == "" then return false end
  return ensureEnemyEmblemFriendsStorage()[key] ~= nil
end

local function syncCreatureEmblemFriend(creature, deferSave)
  if not creature or not creature.isPlayer or not creature:isPlayer() then return false end
  if creature.isLocalPlayer and creature:isLocalPlayer() then return false end
  local nameOk, rawName = pcall(function() return creature:getName() end)
  if not nameOk or type(rawName) ~= "string" then return false end
  local name = rawName:trim()
  local key = normalizeEnemyPlayerName(name)
  if key == "" then return false end

  local friends = ensureEnemyEmblemFriendsStorage()
  local emblem = getCreatureEmblem(creature)
  local changed = false
  if emblem == 1 then
    if not friends[key] then
      friends[key] = {name = name, updatedAt = os.time()}
      changed = true
    end
  elseif friends[key] ~= nil then
    friends[key] = nil
    changed = true
  end
  if changed and not deferSave then
    requestEnemyEscapeStateSave()
  end
  return changed
end

local function scanEmblemFriends()
  if not enemyTimersIsCurrent() or not g_game.isOnline() or not player then return end
  if type(getSpectators) ~= "function" then return end
  local ok, specs = pcall(getSpectators, true)
  if not ok or type(specs) ~= "table" then return end
  local changed = false
  for _, spec in ipairs(specs) do
    if syncCreatureEmblemFriend(spec, true) then
      changed = true
    end
  end
  if changed then
    requestEnemyEscapeStateSave()
  end
end

local function isEnemyProfileSpecial(spell)
  local normalized = normalizeEnemyEscapeSpell(spell)
  if normalized == "" then return false end
  local spellData = SpellTimers.getSpellsData and SpellTimers.getSpellsData() or {}
  return spellData[normalized] ~= nil
end

local function findEnemyEscapeState(playerName)
  local key = normalizeEnemyPlayerName(playerName)
  for storedName, state in pairs(SpellTimers.escapeStates or {}) do
    if normalizeEnemyPlayerName(storedName) == key then return state, storedName end
  end
  return nil, nil
end

local function findEnemyPlayerTimers(playerName)
  local direct = SpellTimers.timers and SpellTimers.timers[playerName]
  if direct then return direct, playerName end
  local key = normalizeEnemyPlayerName(playerName)
  for storedName, timers in pairs(SpellTimers.timers or {}) do
    if normalizeEnemyPlayerName(storedName) == key then return timers, storedName end
  end
  return nil, nil
end

local function isFriendTimerPlayer(name, creature)
  if isLocalTimerPlayer(name) then return true end
  if creature == nil then
    local ok, found = pcall(getCreatureByName, name)
    if ok then creature = found end
  end
  if creature and creature:isPlayer() then
    syncCreatureEmblemFriend(creature)
    return (creature.isPartyMember and creature:isPartyMember()) or getCreatureEmblem(creature) == 1
  end
  if isStoredEmblemFriend(name) then return true end
  local timers = findEnemyPlayerTimers(name)
  return timers ~= nil and timers.friend == true
end

local function ensureEnemyEscapeStateStorage()
  local saved = storage.enemyEscapeState
  if type(saved) ~= "table" then saved = {} end
  saved._version = 2
  saved.players = type(saved.players) == "table" and saved.players or {}

  for _, state in pairs(saved.players) do
    if type(state) == "table" then
      local oldObserved = type(state.observed) == "table" and state.observed or state.used
      local observed = {}
      if type(oldObserved) == "table" then
        for spell, used in pairs(oldObserved) do
          local normalized = normalizeEnemyEscapeSpell(spell)
          if normalized ~= "" and used then observed[normalized] = true end
        end
      end
      state.observed = observed
      state.used = nil
      state.character = nil
      state.killOk = false
    end
  end

  storage.enemyEscapeState = saved
  return saved.players
end

local function characterSpellRows(characterData)
  local rows, seen = {}, {}
  if type(characterData) ~= "table" or type(characterData.spells) ~= "table" then return rows end
  for _, item in ipairs(characterData.spells) do
    local spell, category
    if type(item) == "string" then
      spell = item
      category = "custom"
    elseif type(item) == "table" then
      spell = item.spell or item.name
      category = item.category or "custom"
    end
    spell = tostring(spell or ""):trim():lower():gsub("%s+", " "):trim()
    category = tostring(category or "custom"):trim()
    if spell ~= "" and not seen[spell] then
      seen[spell] = true
      rows[#rows + 1] = {spell = spell, category = category ~= "" and category or "custom"}
    end
  end
  if not seen[UNIVERSAL_CHARACTER_SPELL] then
    table.insert(rows, 1, {spell = UNIVERSAL_CHARACTER_SPELL, category = "custom"})
  end
  return rows
end

local function findEnemyCharacterProfile(characterName)
  local wanted = normalizeEnemyPlayerName(characterName)
  if wanted == "" then return nil end
  for storedName, data in pairs(ensureEnemyCharacterCatalog().characters) do
    local displayName = type(data) == "table" and tostring(data.name or storedName) or tostring(storedName)
    if normalizeEnemyPlayerName(storedName) == wanted or normalizeEnemyPlayerName(displayName) == wanted then
      return data, displayName, storedName
    end
  end
  return nil
end

local function getEnemyPlayerCharacterAssignment(playerName)
  local key = normalizeEnemyPlayerName(playerName)
  if key == "" then return nil end
  local assignment = ensureEnemyPlayerCharacterStorage()[key]
  if type(assignment) == "table" then
    return tostring(assignment.character or ""):trim()
  end
  return type(assignment) == "string" and assignment or nil
end

local function isBruiserCharacterName(characterName)
  local key = normalizeEnemyPlayerName(characterName)
  return key ~= "" and BRUISER_CHARACTERS[key] == true
end

local function isNoEscapeFlyKubuCharacterName(characterName)
  local key = normalizeEnemyPlayerName(characterName)
  return key ~= "" and NO_ESCAPE_FLY_KUBU_CHARACTERS[key] == true
end

local function getCharacterFlyKubuCooldown(characterName, baseCooldown)
  local base = tonumber(baseCooldown) or DEFAULT_FLY_KUBU_COOLDOWN
  if base <= 0 then base = DEFAULT_FLY_KUBU_COOLDOWN end
  if isBruiserCharacterName(characterName) then
    return math.min(base, BRUISER_FLY_KUBU_COOLDOWN)
  end
  if isNoEscapeFlyKubuCharacterName(characterName) then
    return math.min(base, NO_ESCAPE_FLY_KUBU_COOLDOWN)
  end
  return base
end

local function resolveEffectiveSpellCooldown(playerName, spellName, baseCooldown)
  local cooldown = tonumber(baseCooldown) or 0
  if normalizeEnemyEscapeSpell(spellName) == UNIVERSAL_CHARACTER_SPELL then
    local characterName = getEnemyPlayerCharacterAssignment(playerName)
    if characterName and characterName ~= "" then
      return getCharacterFlyKubuCooldown(characterName, cooldown)
    end
  end
  return cooldown
end

local function setEnemyPlayerCharacterAssignment(playerName, characterName)
  local key = normalizeEnemyPlayerName(playerName)
  local displayName = tostring(characterName or ""):trim()
  if key == "" or displayName == "" then return false end
  ensureEnemyPlayerCharacterStorage()[key] = {
    playerName = tostring(playerName):trim(),
    character = displayName,
    updatedAt = os.time()
  }
  if adjustActiveFlyKubuForCharacter then
    adjustActiveFlyKubuForCharacter(playerName, displayName)
  end
  requestEnemyEscapeStateSave()
  return true
end

local function getEnemyCharacterSpecialSet(characterData)
  local specials = {}
  for _, row in ipairs(characterSpellRows(characterData)) do
    if isEnemyProfileSpecial(row.spell) then specials[row.spell] = true end
  end
  return specials
end

local function getEnemyPlayerResolvedSpecials(playerName)
  local characterName = getEnemyPlayerCharacterAssignment(playerName)
  local characterData, displayName = findEnemyCharacterProfile(characterName)
  if not characterData then return nil, nil, false end
  return getEnemyCharacterSpecialSet(characterData), displayName, false
end

local function characterSpellSet(characterData)
  local set, count = {}, 0
  for _, row in ipairs(characterSpellRows(characterData)) do
    if not set[row.spell] then
      set[row.spell] = true
      count = count + 1
    end
  end
  return set, count
end

local function enemyCharacterDefinitions(catalog)
  if enemyCharacterCacheCatalog == catalog and enemyCharacterCacheEntries then
    return enemyCharacterCacheEntries
  end

  local entries = {}
  for character, characterData in pairs(catalog.characters or {}) do
    local required, total = characterSpellSet(characterData)
    if total > 0 then
      entries[#entries + 1] = {
        name = character,
        required = required,
        total = total
      }
    end
  end
  enemyCharacterCacheCatalog = catalog
  enemyCharacterCacheEntries = entries
  return entries
end

local function isEnemyCharacterCatalogSpell(spell)
  local normalized = normalizeEnemyEscapeSpell(spell)
  if normalized == "" then return false end
  for _, definition in ipairs(enemyCharacterDefinitions(ensureEnemyCharacterCatalog())) do
    if definition.required[normalized] then return true end
  end
  return false
end

function enemyEscapeSpellUnavailable(spellData, now)
  if type(spellData) ~= "table" then return false end

  local expiresAt = tonumber(spellData.expiresAt)
  local cooldown = tonumber(spellData.cooldown) or 0
  if expiresAt then
    if expiresAt <= now then return false end
  elseif cooldown <= 0 then
    return false
  end

  local activeUntil = tonumber(spellData.activeUntil)
  local activeRemaining = tonumber(spellData.activeRemaining) or 0
  if activeRemaining > 0 or (activeUntil and activeUntil > now) then return false end
  return true
end

local function enemyEscapeSpellActive(spellData, now)
  if type(spellData) ~= "table" then return false end
  local activeUntil = tonumber(spellData.activeUntil)
  local activeRemaining = tonumber(spellData.activeRemaining) or 0
  if activeRemaining > 0 then return true end
  if activeUntil and now and activeUntil > now then return true end
  return false
end

local function evaluateEnemyEscapeState(playerName, creature)
  if isFriendTimerPlayer(playerName, creature) then return nil end
  local configuredSpecials, characterName = getEnemyPlayerResolvedSpecials(playerName)
  if not configuredSpecials then return nil end

  local state = findEnemyEscapeState(playerName)
  if not state then state = {observed = {}} end
  local globalCategories = enemyGlobalSpecialCategories()
  local timers = findEnemyPlayerTimers(playerName)
  local labels = timers and timers.labels or {}
  local spellData = SpellTimers.getSpellsData and SpellTimers.getSpellsData() or {}
  local manualSpecials = {}
  local manualCount = 0
  for spell, enabled in pairs(configuredSpecials) do
    local normalized = normalizeEnemyEscapeSpell(spell)
    if enabled and isEnemyProfileSpecial(normalized) and not manualSpecials[normalized] then
      manualSpecials[normalized] = true
      manualCount = manualCount + 1
    end
  end
  if manualCount == 0 then return nil end

  local usedCount = 0
  local escapeCount = 0
  local allEscapesUnavailable = true
  local now = os.time()
  local hasActiveEscape = false
  for spell in pairs(manualSpecials) do
    local timerData = labels[spell]
    local spellEntry = spellData[spell]
    local category = (spellEntry and spellEntry.category) or globalCategories[spell] or "fuga"
    local isEscape = category ~= "utilidade"
    if timerData then usedCount = usedCount + 1 end
    if isEscape then
      escapeCount = escapeCount + 1
      if enemyEscapeSpellActive(timerData, now) then
        hasActiveEscape = true
      end
      if not enemyEscapeSpellUnavailable(timerData, now) then
        allEscapesUnavailable = false
      end
    end
  end

  state.character = characterName
  state.total = manualCount
  state.matched = usedCount
  state.needsReset = false
  state.knownSpecials = manualSpecials
  state.manualProfile = true
  state.profileComplete = true
  state.learningMode = false
  state.hasActiveEscape = hasActiveEscape
  state.killOk = escapeCount > 0 and allEscapesUnavailable
  return state
end

EnemyTimersIsKillOk = function(playerName)
  if not enemyTimersIsCurrent() or type(playerName) ~= "string" or playerName:trim() == "" then
    return false
  end
  local state = evaluateEnemyEscapeState(playerName)
  return state ~= nil and state.killOk == true
end

EnemyTimersHasActiveEscape = function(playerName)
  if not enemyTimersIsCurrent() or type(playerName) ~= "string" or playerName:trim() == "" then
    return false
  end
  local state = evaluateEnemyEscapeState(playerName)
  return state ~= nil and state.hasActiveEscape == true
end

local function refreshEnemyEscapeStates()
  for playerName in pairs(SpellTimers.escapeStates or {}) do
    evaluateEnemyEscapeState(playerName)
    if refreshEnemyBattleText then refreshEnemyBattleText(playerName) end
  end
end

SpellTimers.escapeStates = ensureEnemyEscapeStateStorage()

-- ============================================================================
-- Widgets flutuantes (Enemy Timers e Friend Timers) e Painel Standalone
-- ============================================================================
SpellTimers.UIString = [[
UIWidget
  id: skillPanel
  width: P_HOLDER_MR
  height: 30
  focusable: false
  phantom: true
  draggable: true
  background-color: alpha
  border-width: 0

OutlineLabel < Label
  background-color: alpha
  text-auto-resize: true
  font: verdana-11px-rounded
  phantom: true
  anchors.left: parent.left
  $first:
    anchors.top: parent.top
  $!first:
    anchors.top: prev.bottom
]]

SpellTimers.UIString = SpellTimers.UIString:gsub("P_HOLDER_MR", screenMargin)

SpellTimers.setupWindow = setupUI(SETUP_WINDOW_OTUI, g_ui.getRootWidget())
SpellTimers.setupWindow:hide()

SpellTimers.panel = setupUI(SpellTimers.UIString, g_ui.getRootWidget())
SpellTimers.panel:breakAnchors()
SpellTimers.panel:setPosition({
  x = tonumber(storage.enemyTimersWidget.x) or 50,
  y = tonumber(storage.enemyTimersWidget.y) or 50
})

SpellTimers.friendPanel = setupUI(
  SpellTimers.UIString:match("^(.-)\nOutlineLabel"):gsub("skillPanel", "friendSkillPanel"),
  g_ui.getRootWidget()
)
SpellTimers.friendPanel:breakAnchors()
SpellTimers.friendPanel:setPosition({
  x = tonumber(storage.friendTimersWidget.x) or ((tonumber(storage.enemyTimersWidget.x) or 50) + 230),
  y = tonumber(storage.friendTimersWidget.y) or (tonumber(storage.enemyTimersWidget.y) or 50)
})

SpellTimers.moveMode = false

SpellTimers.isEnabled = function()
  return storage.enemyTimersEnabled ~= false
end

local syncingSetupWindowUI = false
local syncSetupWindowPositions
local refreshSetupWindowUI
local openEnemyTimersSetupWindow

local function setSetupStatus(msg, color)
  if SpellTimers.setupWindow and SpellTimers.setupWindow.statusLabel then
    pcall(function()
      SpellTimers.setupWindow.statusLabel:setText(tostring(msg or ""))
      SpellTimers.setupWindow.statusLabel:setColor(color or "#bbbbbb")
    end)
  end
end

local function updateStandaloneToggleBtn(btn, label, active)
  if not btn then return end
  pcall(function()
    btn:setText(label .. ": " .. (active and "ON" or "OFF"))
    btn:setColor(active and "#00ff88" or "white")
  end)
end

local function placeStandaloneButton(tabName)
  local tabPanel, resolvedName = getOrCreateBotTab(tabName)
  if EnemyTimersStandaloneButton and not (EnemyTimersStandaloneButton.isDestroyed and EnemyTimersStandaloneButton:isDestroyed()) then
    pcall(function() EnemyTimersStandaloneButton:destroy() end)
    EnemyTimersStandaloneButton = nil
  end
  local created = nil
  if tabPanel then
    local ok, btn = pcall(UI.Button, "TimeSpell Enemy", openEnemyTimersSetupWindow, tabPanel)
    if ok and btn then created = btn end
  end
  if not created then
    if type(setDefaultTab) == "function" then
      pcall(setDefaultTab, resolvedName)
    end
    created = UI.Button("TimeSpell Enemy", openEnemyTimersSetupWindow)
  end
  EnemyTimersStandaloneButton = created
  return resolvedName
end

local function applyPanelTabSelection(tabName)
  local cleanName = tostring(tabName or ""):trim()
  if cleanName == "" then
    setSetupStatus("Informe um nome valido para a aba.", "#ff6666")
    return nil
  end
  storage.enemyTimersTab = cleanName
  local resolved = placeStandaloneButton(cleanName)
  if SpellTimers.setupWindow and SpellTimers.setupWindow.tsTabEdit then
    pcall(function() SpellTimers.setupWindow.tsTabEdit:setText(resolved) end)
  end
  requestEnemyEscapeStateSave()
  setSetupStatus("Botao colocado na aba '" .. resolved .. "'!", "#00ff88")
  return resolved
end

local function notifyEnemyTimersPositionChanged()
  if syncSetupWindowPositions then
    pcall(syncSetupWindowPositions)
  end
  if EnemyTimersAPI and type(EnemyTimersAPI.onPositionChanged) == "function" then
    pcall(EnemyTimersAPI.onPositionChanged)
  end
end

local function clampTimerPanelPosition(widget, x, y)
  local posX = math.floor(tonumber(x) or 0)
  local posY = math.floor(tonumber(y) or 0)
  local parent = widget and widget:getParent()
  if parent and parent.getRect then
    local parentRect = parent:getRect()
    local marginTop = parent.getMarginTop and parent:getMarginTop() or 0
    local maxX = math.max(parentRect.x, parentRect.x + parentRect.width - math.max(widget:getWidth(), 40))
    local maxY = math.max(parentRect.y - marginTop, parentRect.y + parentRect.height - math.max(widget:getHeight(), 20))
    posX = math.min(math.max(parentRect.x, posX), maxX)
    posY = math.min(math.max(parentRect.y - marginTop, posY), maxY)
  end
  return posX, posY
end

SpellTimers.updatePanelsVisibility = function()
  local enabled = SpellTimers.isEnabled()
  local moving = SpellTimers.moveMode == true
  pcall(function() SpellTimers.panel:setVisible(enabled or moving) end)
  pcall(function()
    SpellTimers.friendPanel:setVisible((enabled and storage.enemySpellHideFriendTimers ~= true) or moving)
  end)
end

SpellTimers.setPanelPosition = function(kind, x, y, skipSave)
  local isFriend = kind == "friend"
  local panel = isFriend and SpellTimers.friendPanel or SpellTimers.panel
  if not panel then return nil end
  local clampedX, clampedY = clampTimerPanelPosition(panel, x, y)
  pcall(function()
    panel:breakAnchors()
    panel:setPosition({x = clampedX, y = clampedY})
  end)
  local key = isFriend and "friendTimersWidget" or "enemyTimersWidget"
  storage[key] = {x = clampedX, y = clampedY}
  if not skipSave then
    requestEnemyEscapeStateSave()
  end
  notifyEnemyTimersPositionChanged()
  return storage[key]
end

SpellTimers.resetPositions = function()
  SpellTimers.setPanelPosition("enemy", 50, 50, true)
  SpellTimers.setPanelPosition("friend", 280, 50, false)
end

SpellTimers.updatePanelsVisibility()

SpellTimers.setMoveMode = function(enabled)
  SpellTimers.moveMode = enabled == true
  SpellTimers.updatePanelsVisibility()
  for _, panel in ipairs({SpellTimers.panel, SpellTimers.friendPanel}) do
    local isFriend = panel == SpellTimers.friendPanel
    pcall(function() panel:setPhantom(not SpellTimers.moveMode) end)
    pcall(function() panel:setFocusable(SpellTimers.moveMode) end)
    pcall(function() panel:setBackgroundColor(SpellTimers.moveMode and "#00000088" or "alpha") end)
    pcall(function() panel:setBorderWidth(SpellTimers.moveMode and 1 or 0) end)
    pcall(function() panel:setBorderColor(isFriend and "#73d7ff" or "#00ff88") end)
  end
  if SpellTimers.refreshPanelBounds then
    pcall(SpellTimers.refreshPanelBounds)
  end
  if SpellTimers.setupWindow and SpellTimers.setupWindow.tsMoveBtn then
    updateStandaloneToggleBtn(SpellTimers.setupWindow.tsMoveBtn, "Mover na Tela", SpellTimers.moveMode)
  end
end

SpellTimers.panel.onDragEnter = function(widget, mousePos)
  local ctrlPressed = modules.corelib and modules.corelib.g_keyboard and modules.corelib.g_keyboard.isCtrlPressed()
  if not SpellTimers.moveMode and not ctrlPressed then
    return false
  end

  widget:breakAnchors()
  widget.movingReference = {x = mousePos.x - widget:getX(), y = mousePos.y - widget:getY()}
  return true
end

SpellTimers.panel.onDragMove = function(widget, mousePos, moved)
  if not moved or not widget.movingReference then
    return false
  end

  local x, y = clampTimerPanelPosition(widget, mousePos.x - widget.movingReference.x, mousePos.y - widget.movingReference.y)
  widget:move(x, y)
  local key = widget == SpellTimers.friendPanel and "friendTimersWidget" or "enemyTimersWidget"
  storage[key] = {x = x, y = y}
  notifyEnemyTimersPositionChanged()
  return true
end

SpellTimers.panel.onDragLeave = function(widget, pos)
  local key = widget == SpellTimers.friendPanel and "friendTimersWidget" or "enemyTimersWidget"
  storage[key] = {x = widget:getX(), y = widget:getY()}
  requestEnemyEscapeStateSave()
  notifyEnemyTimersPositionChanged()
  return true
end

SpellTimers.friendPanel.onDragEnter = SpellTimers.panel.onDragEnter
SpellTimers.friendPanel.onDragMove = SpellTimers.panel.onDragMove
SpellTimers.friendPanel.onDragLeave = SpellTimers.panel.onDragLeave
SpellTimers.timers = {}

SpellTimers.refreshPanelBounds = function()
  local minWidth = SpellTimers.moveMode and 120 or screenMargin
  local minHeight = SpellTimers.moveMode and 24 or 20
  for _, panel in ipairs({SpellTimers.panel, SpellTimers.friendPanel}) do
    local maxBottom = 0
    local maxRight = 0
    for _, child in ipairs(panel:getChildren()) do
      if child:isVisible() then
        maxBottom = math.max(maxBottom, child:getY() + child:getHeight() - panel:getY())
        maxRight = math.max(maxRight, child:getX() + child:getWidth() - panel:getX())
      end
    end
    panel:setHeight(math.max(minHeight, maxBottom + 4))
    panel:setWidth(math.max(minWidth, maxRight + 8))
  end
end

SpellTimers.addLabel = function(text, color, friend)
  local label = UI.createWidget("OutlineLabel", friend and SpellTimers.friendPanel or SpellTimers.panel)
  label:setPhantom(true)
  label:setColoredText({text, color})
  SpellTimers.refreshPanelBounds()
  return label
end

SpellTimers.addLabel("Enemy Timers", "green")
SpellTimers.addLabel("Friend Timers", "#73d7ff", true)

local function renderTrackedSpellLabel(playerName, spellName, spellData)
  if not spellData or not spellData.label then return end
  local displayName = tostring(spellData.alias or spellName or ""):trim()
  if displayName == "" then displayName = spellName end

  if (spellData.activeRemaining or 0) > 0 then
    spellData.label:setColoredText({
      playerName, "white", " ", "white", displayName, "orange", " ", "white", tostring(spellData.activeRemaining), "orange"
    })
    return
  end

  local cooldownText = spellData.cooldownUnknown and "?" or tostring(spellData.cooldown)
  spellData.label:setColoredText({
    playerName, "white", " ", "white", displayName, "orange", " ", "white", cooldownText, "red"
  })
end

adjustActiveFlyKubuForCharacter = function(playerName, characterName)
  local timers, trackedName = findEnemyPlayerTimers(playerName)
  if not timers or type(timers.labels) ~= "table" then return end
  local labelData = timers.labels[UNIVERSAL_CHARACTER_SPELL]
  if not labelData then return end
  local targetCd = getCharacterFlyKubuCooldown(characterName, DEFAULT_FLY_KUBU_COOLDOWN)
  local baseCd = tonumber(labelData.baseCooldown) or DEFAULT_FLY_KUBU_COOLDOWN
  if baseCd == targetCd then return end
  local delta = baseCd - targetCd
  local now = os.time()
  if tonumber(labelData.expiresAt) then
    labelData.expiresAt = labelData.expiresAt - delta
    labelData.cooldown = math.max(0, math.ceil(labelData.expiresAt - now))
  else
    labelData.cooldown = math.max(0, (tonumber(labelData.cooldown) or 0) - delta)
  end
  labelData.baseCooldown = targetCd
  labelData.displayCooldown = nil
  renderTrackedSpellLabel(trackedName or playerName, UNIVERSAL_CHARACTER_SPELL, labelData)
  if not timers.friend and refreshEnemyBattleText then
    refreshEnemyBattleText(trackedName or playerName)
  end
end

SpellTimers.addTrackedSpell = function(name, spellData, friend)
  local normalizedSpell = normalizeEnemyEscapeSpell(spellData and spellData.spell)
  local allowed = false
  local characterSpecials = getEnemyPlayerResolvedSpecials(name)
  if characterSpecials then
    allowed = characterSpecials[normalizedSpell] == true
  elseif getEnemyPlayerCharacterAssignment(name) then
    allowed = false
  else
    allowed = isEnemyCharacterCatalogSpell(normalizedSpell)
  end
  if not allowed then
    return false
  end

  local now = os.time()
  local cooldown = resolveEffectiveSpellCooldown(name, normalizedSpell, spellData.cooldown)
  local activeCooldown = tonumber(spellData.activeCooldown) or 0
  local expiresAt = now + math.max(cooldown, activeCooldown)
  local activeUntil = now + activeCooldown
  local currentTimer, trackedName = findEnemyPlayerTimers(name)
  name = trackedName or name
  if not currentTimer then
    SpellTimers.timers[name] = {
      labels = {},
      friend = friend == true
    }
  end

  currentTimer = SpellTimers.timers[name]
  local currentLabelData = currentTimer.labels[spellData.spell]

  if currentLabelData and tonumber(currentLabelData.expiresAt) and
      currentLabelData.expiresAt > now then
    return
  end

  if not currentLabelData then
    local label = SpellTimers.addLabel("", "white", currentTimer.friend)
    currentTimer.labels[spellData.spell] = {
      label = label,
      cooldown = cooldown,
      baseCooldown = cooldown,
      cooldownUnknown = spellData.cooldownUnknown == true,
      activeRemaining = activeCooldown,
      expiresAt = expiresAt,
      activeUntil = activeUntil,
      alias = spellData.alias or spellData.spell,
      displayCooldown = nil,
      displayActive = nil,
      displayMode = nil
    }
  else
    currentLabelData.cooldown = cooldown
    currentLabelData.baseCooldown = cooldown
    currentLabelData.cooldownUnknown = spellData.cooldownUnknown == true
    currentLabelData.activeRemaining = activeCooldown
    currentLabelData.expiresAt = expiresAt
    currentLabelData.activeUntil = activeUntil
    currentLabelData.alias = spellData.alias or currentLabelData.alias or spellData.spell
    currentLabelData.displayCooldown = nil
    currentLabelData.displayActive = nil
    currentLabelData.displayMode = nil
  end

  renderTrackedSpellLabel(name, spellData.spell, currentTimer.labels[spellData.spell])
  if not currentTimer.friend then
    evaluateEnemyEscapeState(name)
    if refreshEnemyBattleText then refreshEnemyBattleText(name) end
  end
  return currentTimer.labels[spellData.spell]
end

-- ============================================================================
-- Editor de SpellList
-- ============================================================================
local spellEditorWindow = setupUI(SPELL_EDITOR_OTUI, g_ui.getRootWidget())
spellEditorWindow:hide()
spellEditorWindow.hideFriendTimers:setChecked(storage.enemySpellHideFriendTimers == true)
spellEditorWindow.ignoreSelf:setChecked(storage.enemySpellIgnoreSelf ~= false)
spellEditorWindow.hideFriendTimers.onCheckChange = function(_, checked)
  storage.enemySpellHideFriendTimers = checked == true
  if SpellTimers.setupWindow and SpellTimers.setupWindow.hideFriendTimers and not syncingSetupWindowUI then
    syncingSetupWindowUI = true
    SpellTimers.setupWindow.hideFriendTimers:setChecked(checked == true)
    syncingSetupWindowUI = false
  end
  SpellTimers.updatePanelsVisibility()
  SpellTimers.refreshPanelBounds()
  requestEnemyEscapeStateSave()
end
spellEditorWindow.ignoreSelf.onCheckChange = function(_, checked)
  storage.enemySpellIgnoreSelf = checked == true
  if SpellTimers.setupWindow and SpellTimers.setupWindow.ignoreSelf and not syncingSetupWindowUI then
    syncingSetupWindowUI = true
    SpellTimers.setupWindow.ignoreSelf:setChecked(checked == true)
    syncingSetupWindowUI = false
  end
  requestEnemyEscapeStateSave()
end

local selectedSpellIndex = nil
local selectedSpellCategory = "fuga"

local function normalizeSpellCategory(category)
  local normalized = tostring(category or ""):trim():lower()
  if normalized == "utilidade" or normalized == "utility" then
    return "utilidade"
  end
  return "fuga"
end

local function updateSpellCategoryButtons(category)
  selectedSpellCategory = normalizeSpellCategory(category)
  local isFuga = selectedSpellCategory == "fuga"
  if spellEditorWindow.categoryFugaBtn then
    spellEditorWindow.categoryFugaBtn:setText(isFuga and "[Fuga]" or "Fuga")
    pcall(function() spellEditorWindow.categoryFugaBtn:setColor(isFuga and "#00ff88" or "#999999") end)
  end
  if spellEditorWindow.categoryUtilBtn then
    spellEditorWindow.categoryUtilBtn:setText(not isFuga and "[Utilidade]" or "Utilidade")
    pcall(function() spellEditorWindow.categoryUtilBtn:setColor(not isFuga and "#73d7ff" or "#999999") end)
  end
end

if spellEditorWindow.categoryFugaBtn then
  spellEditorWindow.categoryFugaBtn.onClick = function()
    updateSpellCategoryButtons("fuga")
  end
end
if spellEditorWindow.categoryUtilBtn then
  spellEditorWindow.categoryUtilBtn.onClick = function()
    updateSpellCategoryButtons("utilidade")
  end
end
updateSpellCategoryButtons("fuga")

local function readSpellEditorEntries()
  local entries = {}
  local globalCategories = enemyGlobalSpecialCategories()
  for _, line in ipairs((storage.SpellTimers or ""):split("\n")) do
    local parts = line:split(",")
    local spell = tostring(parts[1] or ""):trim()
    if spell ~= "" then
      local normSpell = spell:lower():gsub("%s+", " "):trim()
      local rawCategory = tostring(parts[5] or ""):trim()
      local category = rawCategory ~= "" and normalizeSpellCategory(rawCategory) or (globalCategories[normSpell] or "fuga")
      entries[#entries + 1] = {
        spell = spell,
        cooldown = tostring(parts[2] or ""):trim(),
        active = tostring(parts[3] or "0"):trim(),
        alias = tostring(parts[4] or spell):trim(),
        category = category
      }
    end
  end
  return entries
end

local function writeSpellEditorEntries(entries)
  local lines = {}
  for _, entry in ipairs(entries) do
    local category = normalizeSpellCategory(entry.category)
    lines[#lines + 1] = table.concat({entry.spell, entry.cooldown, entry.active, entry.alias, category}, ",")
  end
  storage.SpellTimers = table.concat(lines, "\n")
  SpellTimers.spellDataCache = nil
  SpellTimers.spellDataCacheSource = nil
  requestEnemyEscapeStateSave()
  refreshEnemyEscapeStates()
end

local clearSpellEditorFields

local function refreshSpellEditorList()
  local filter = (spellEditorWindow.searchEdit:getText() or ""):lower():trim()
  local list = spellEditorWindow.spellList
  list:destroyChildren()
  local entries = readSpellEditorEntries()
  spellEditorWindow.hint:setText("Lista manual: " .. tostring(#entries) .. " especiais. Use Novo especial para cadastrar.")
  for index, entry in ipairs(entries) do
    local haystack = (entry.alias .. " " .. entry.spell .. " " .. entry.category):lower()
    if filter == "" or haystack:find(filter, 1, true) then
      local rowOk, row = pcall(setupUI, SPELL_ROW_OTUI, list)
      if not rowOk or not row then
        row = g_ui.createWidget("Label", list)
        row:setHeight(20)
      end
      row:setText(entry.alias .. "  [" .. entry.spell .. "] (" .. entry.category .. ")")
      row.onClick = function()
        selectedSpellIndex = index
        spellEditorWindow.spellName:setText(entry.spell)
        spellEditorWindow.alias:setText(entry.alias)
        spellEditorWindow.active:setText(entry.active)
        spellEditorWindow.cooldown:setText(entry.cooldown)
        updateSpellCategoryButtons(entry.category)
        spellEditorWindow.summary:setText(entry.category == "fuga"
          and "Categoria Fuga: exigida para liberar KILL OK."
          or "Categoria Utilidade: mostra timer sem travar KILL OK.")
      end
      row.onDoubleClick = row.onClick
      if row.remove then
        row.remove.onClick = function()
          if selectedSpellIndex == index then selectedSpellIndex = nil end
          table.remove(entries, index)
          writeSpellEditorEntries(entries)
          clearSpellEditorFields("Spell removida.")
          refreshSpellEditorList()
        end
      end
    end
  end
end

clearSpellEditorFields = function(message)
  selectedSpellIndex = nil
  spellEditorWindow.spellName:setText("")
  spellEditorWindow.alias:setText("")
  spellEditorWindow.active:setText("0")
  spellEditorWindow.cooldown:setText("")
  updateSpellCategoryButtons("fuga")
  spellEditorWindow.summary:setText(message or "Novo especial personalizado.")
end

spellEditorWindow.saveButton.onClick = function()
  local spell = spellEditorWindow.spellName:getText():lower():trim()
  local alias = spellEditorWindow.alias:getText():trim()
  local active = spellEditorWindow.active:getText():trim()
  local cooldown = spellEditorWindow.cooldown:getText():trim()
  if spell == "" or alias == "" or active == "" or cooldown == "" then
    spellEditorWindow.summary:setText("Preencha nome, apelido, ativo e cooldown.")
    return
  end
  if cooldown ~= "?" and not tonumber(cooldown) then
    spellEditorWindow.summary:setText("Cooldown precisa ser um numero ou ?.")
    return
  end
  if not tonumber(active) then
    spellEditorWindow.summary:setText("Ativo precisa ser um numero.")
    return
  end
  local entries = readSpellEditorEntries()
  local entry = {
    spell = spell,
    alias = alias,
    active = active,
    cooldown = cooldown,
    category = selectedSpellCategory
  }
  if selectedSpellIndex and entries[selectedSpellIndex] then
    entries[selectedSpellIndex] = entry
  else
    entries[#entries + 1] = entry
  end
  writeSpellEditorEntries(entries)
  selectedSpellIndex = nil
  spellEditorWindow.summary:setText("Spell salva como " .. selectedSpellCategory .. ".")
  refreshSpellEditorList()
end

spellEditorWindow.deleteButton.onClick = function()
  if not selectedSpellIndex then return end
  local entries = readSpellEditorEntries()
  table.remove(entries, selectedSpellIndex)
  writeSpellEditorEntries(entries)
  clearSpellEditorFields("Spell removida.")
  refreshSpellEditorList()
end

spellEditorWindow.newButton.onClick = function()
  clearSpellEditorFields()
end

spellEditorWindow.searchEdit.onTextChange = refreshSpellEditorList
spellEditorWindow.closeButton.onClick = function() spellEditorWindow:hide() end

local function openSpellConfigEditor()
  refreshSpellEditorList()
  spellEditorWindow:show()
  spellEditorWindow:raise()
  spellEditorWindow:focus()
end

-- ============================================================================
-- Editor de Personagens
-- ============================================================================
characterEditorWindow = setupUI(CHARACTER_EDITOR_OTUI, g_ui.getRootWidget())
characterEditorWindow:hide()
local selectedCharacterName = nil
local selectedCharacterRow = nil

local function characterEditorSpellsText(characterData)
  local lines = {}
  for _, row in ipairs(characterSpellRows(characterData)) do
    lines[#lines + 1] = row.spell
  end
  return table.concat(lines, "\n")
end

local function parseCharacterEditorSpells(text)
  local rows, seen = {}, {}
  for _, rawLine in ipairs(tostring(text or ""):split("\n")) do
    local line = tostring(rawLine or ""):trim()
    if line ~= "" then
      local spell, category = line:match("^([^|]+)|(.+)$")
      if not spell then spell, category = line, "custom" end
      spell = tostring(spell or ""):trim():lower()
      category = tostring(category or "custom"):trim()
      if spell ~= "" and not seen[spell] then
        seen[spell] = true
        rows[#rows + 1] = {spell = spell, category = category ~= "" and category or "custom"}
      end
    end
  end
  return rows
end

local function setCharacterEditorMessage(message)
  characterEditorWindow.hint:setText(message or "Edite os especiais do personagem, um nome por linha. Fly kubu e incluido para todos.")
end

local function createCharacterEditorRow(list)
  local row
  local rowOk = pcall(function() row = setupUI(CHARACTER_ROW_OTUI, list) end)
  if not rowOk or not row then row = g_ui.createWidget("Label", list) end
  row:setHeight(20)
  pcall(function() row:setFocusable(true) end)
  pcall(function() row:setPhantom(false) end)
  return row
end

local function selectCharacterEditorRow(row, name)
  if selectedCharacterRow and selectedCharacterRow ~= row then
    pcall(function() selectedCharacterRow:setBackgroundColor("alpha") end)
  end
  selectedCharacterName = name
  selectedCharacterRow = row
  pcall(function() row:setBackgroundColor("#5cb85c55") end)
end

refreshCharacterEditorList = function()
  local function render(catalog)
    local filter = tostring(characterEditorWindow.searchEdit:getText() or ""):lower():trim()
    local list = characterEditorWindow.characterList
    selectedCharacterRow = nil
    list:destroyChildren()
    local names = {}

    for name, data in pairs(catalog.characters) do
      local haystack = tostring(name):lower() .. " " .. characterEditorSpellsText(data):lower()
      if filter == "" or haystack:find(filter, 1, true) then names[#names + 1] = name end
    end
    table.sort(names, function(a, b) return tostring(a):lower() < tostring(b):lower() end)

    characterEditorWindow.countLabel:setText("Personagens cadastrados: " .. tostring(#names))
    for _, name in ipairs(names) do
      local row = createCharacterEditorRow(list)
      row:setText(tostring(name) .. "  [" .. tostring(#characterSpellRows(catalog.characters[name])) .. " especiais]")
      pcall(function() row:setTooltip(tostring(name)) end)
      if selectedCharacterName == name then
        selectedCharacterRow = row
        pcall(function() row:setBackgroundColor("#5cb85c55") end)
      end
      row.onClick = function()
        selectCharacterEditorRow(row, name)
        characterEditorWindow.characterName:setText(name)
        characterEditorWindow.spells:setText(characterEditorSpellsText(catalog.characters[name]))
        setCharacterEditorMessage("Editando " .. tostring(name) .. ". Salve para aplicar ao reconhecimento.")
      end
    end
    setCharacterEditorMessage("Personagens: " .. tostring(#names) .. ". Fly kubu e incluido para todos os personagens.")
  end

  local ok, err = pcall(function()
    render(ensureEnemyCharacterCatalog())
  end)
  if ok then return end

  print("[Enemy Timers] lista de personagens protegida: " .. tostring(err))
  pcall(function() render({characters = {}}) end)
end

local function clearCharacterEditorFields(message)
  selectedCharacterName = nil
  selectedCharacterRow = nil
  characterEditorWindow.characterName:setText("")
  characterEditorWindow.spells:setText("")
  setCharacterEditorMessage(message)
end

local function openCharacterEditor()
  selectedCharacterName = nil
  selectedCharacterRow = nil
  characterEditorWindow.characterName:setText("")
  characterEditorWindow.spells:setText("")
  characterEditorWindow.searchEdit:setText("")
  refreshCharacterEditorList()
  characterEditorWindow:show()
  characterEditorWindow:raise()
  characterEditorWindow:focus()

  schedule(0, function()
    if not enemyTimersIsCurrent() then return end
    local ok, err = pcall(function()
      refreshCharacterEditorList()
      characterEditorWindow:updateLayout()
    end)
    if not ok then
      print("[Enemy Timers] erro ao abrir editor de personagens: " .. tostring(err))
      setCharacterEditorMessage("Nao foi possivel carregar os personagens.")
    end
  end)
end

local function saveEnemyCharacterProfile()
  local name = tostring(characterEditorWindow.characterName:getText() or ""):trim()
  local rows = parseCharacterEditorSpells(characterEditorWindow.spells:getText())
  if name == "" then
    setCharacterEditorMessage("Informe o nome do personagem antes de salvar.")
    return
  end
  local hasUniversal = false
  for _, row in ipairs(rows) do
    if row.spell == UNIVERSAL_CHARACTER_SPELL then
      hasUniversal = true
      break
    end
  end
  if not hasUniversal and isEnemyProfileSpecial(UNIVERSAL_CHARACTER_SPELL) then
    table.insert(rows, 1, {spell = UNIVERSAL_CHARACTER_SPELL, category = "custom"})
  end
  if #rows == 0 then
    setCharacterEditorMessage("Informe pelo menos um especial cadastrado na SpellList.")
    return
  end
  for _, row in ipairs(rows) do
    if not isEnemyProfileSpecial(row.spell) then
      setCharacterEditorMessage("Nao salvou: " .. row.spell .. " nao esta na SpellList. Cadastre nome, ativo e cooldown primeiro.")
      return
    end
  end

  local catalog = ensureEnemyCharacterCatalog()
  local normalizedName = normalizeEnemyPlayerName(name)
  local storedName = name
  for existingName in pairs(catalog.characters) do
    if normalizeEnemyPlayerName(existingName) == normalizedName then
      storedName = existingName
      break
    end
  end
  catalog.characters[storedName] = {name = name, spells = rows, updatedAt = os.time()}
  saveEnemyCharacterCatalog()
  selectedCharacterName = storedName
  characterEditorWindow.spells:setText(characterEditorSpellsText(catalog.characters[storedName]))
  local refreshed, refreshError = pcall(refreshCharacterEditorList)
  if not refreshed then
    print("[Enemy Timers] lista de personagens protegida apos salvar: " .. tostring(refreshError))
  end
  setCharacterEditorMessage("Personagem " .. name .. " salvo com " .. tostring(#rows) .. " especiais.")
end

characterEditorWindow.saveButton.onClick = function()
  local ok, err = pcall(saveEnemyCharacterProfile)
  if not ok then
    print("[Enemy Timers] erro ao salvar personagem: " .. tostring(err))
    setCharacterEditorMessage("Falha ao salvar. Revise os campos e tente novamente.")
  end
end

characterEditorWindow.deleteButton.onClick = function()
  if not selectedCharacterName then
    setCharacterEditorMessage("Selecione um personagem para remover.")
    return
  end
  local catalog = ensureEnemyCharacterCatalog()
  local normalizedName = normalizeEnemyPlayerName(selectedCharacterName)
  local removedCharacterName = selectedCharacterName
  for existingName in pairs(catalog.characters) do
    if normalizeEnemyPlayerName(existingName) == normalizedName then
      removedCharacterName = type(catalog.characters[existingName]) == "table" and
          tostring(catalog.characters[existingName].name or existingName) or tostring(existingName)
      catalog.characters[existingName] = nil
      break
    end
  end
  local assignments = ensureEnemyPlayerCharacterStorage()
  for playerKey, assignment in pairs(assignments) do
    local assignedName = type(assignment) == "table" and assignment.character or assignment
    if normalizeEnemyPlayerName(assignedName) == normalizedName or
        normalizeEnemyPlayerName(assignedName) == normalizeEnemyPlayerName(removedCharacterName) then
      assignments[playerKey] = nil
    end
  end
  saveEnemyCharacterCatalog()
  requestEnemyEscapeStateSave()
  clearCharacterEditorFields("Personagem removido.")
  refreshCharacterEditorList()
end

characterEditorWindow.newButton.onClick = function()
  clearCharacterEditorFields("Digite o nome do personagem e os especiais cadastrados na SpellList, um por linha.")
  characterEditorWindow.spells:setText(UNIVERSAL_CHARACTER_SPELL .. "\n")
end

characterEditorWindow.resetButton.onClick = function()
  clearCharacterEditorFields("Campos limpos. O personagem salvo continua na lista.")
end

characterEditorWindow.searchEdit.onTextChange = refreshCharacterEditorList
characterEditorWindow.closeButton.onClick = function() characterEditorWindow:hide() end

-- ============================================================================
-- Logica do Painel Standalone (independente do ConfigPanel)
-- ============================================================================
syncSetupWindowPositions = function()
  local win = SpellTimers.setupWindow
  if not win or (win.isDestroyed and win:isDestroyed()) then return end
  local enemyPos = {
    x = (SpellTimers.panel and SpellTimers.panel:getX()) or tonumber(storage.enemyTimersWidget.x) or 50,
    y = (SpellTimers.panel and SpellTimers.panel:getY()) or tonumber(storage.enemyTimersWidget.y) or 50
  }
  local friendPos = {
    x = (SpellTimers.friendPanel and SpellTimers.friendPanel:getX()) or tonumber(storage.friendTimersWidget.x) or 280,
    y = (SpellTimers.friendPanel and SpellTimers.friendPanel:getY()) or tonumber(storage.friendTimersWidget.y) or 50
  }
  pcall(function()
    win.tsEnemyX:setText(tostring(math.floor(tonumber(enemyPos.x) or 50)))
    win.tsEnemyY:setText(tostring(math.floor(tonumber(enemyPos.y) or 50)))
    win.tsFriendX:setText(tostring(math.floor(tonumber(friendPos.x) or 280)))
    win.tsFriendY:setText(tostring(math.floor(tonumber(friendPos.y) or 50)))
  end)
end

refreshSetupWindowUI = function()
  local win = SpellTimers.setupWindow
  if not win or (win.isDestroyed and win:isDestroyed()) then return end
  syncingSetupWindowUI = true
  updateStandaloneToggleBtn(win.tsToggleBtn, "Enemy Timers", SpellTimers.isEnabled())
  updateStandaloneToggleBtn(win.tsMoveBtn, "Mover na Tela", SpellTimers.moveMode == true)
  win.syncGuild:setChecked(storage.enemySpellSyncGuild == true)
  win.syncParty:setChecked(storage.enemySpellSyncParty == true)
  win.hideFriendTimers:setChecked(storage.enemySpellHideFriendTimers == true)
  win.ignoreSelf:setChecked(storage.enemySpellIgnoreSelf ~= false)
  win.shareUnjust:setChecked(storage.enemySpellShareUnjust == true)
  if win.tsTabEdit then
    pcall(function() win.tsTabEdit:setText(getConfiguredPanelTab()) end)
  end
  syncSetupWindowPositions()
  syncingSetupWindowUI = false
end

local function closeEnemyTimersSetupWindow()
  SpellTimers.setMoveMode(false)
  if SpellTimers.setupWindow then
    SpellTimers.setupWindow:hide()
  end
end

openEnemyTimersSetupWindow = function()
  if not enemyTimersIsCurrent() then return end
  refreshSetupWindowUI()
  SpellTimers.setupWindow:show()
  SpellTimers.setupWindow:raise()
  SpellTimers.setupWindow:focus()
end

SpellTimers.setupWindow.onEscape = closeEnemyTimersSetupWindow
SpellTimers.setupWindow.closeButton.onClick = closeEnemyTimersSetupWindow

SpellTimers.setupWindow.tsToggleBtn.onClick = function()
  local nextState = not SpellTimers.isEnabled()
  SpellTimers.setEnabled(nextState)
  updateStandaloneToggleBtn(SpellTimers.setupWindow.tsToggleBtn, "Enemy Timers", nextState)
  setSetupStatus("Enemy Timers " .. (nextState and "ativado!" or "desativado."), nextState and "#00ff88" or "#ffaa55")
end

SpellTimers.setupWindow.tsMoveBtn.onClick = function()
  local nextMove = not (SpellTimers.moveMode == true)
  SpellTimers.setMoveMode(nextMove)
  setSetupStatus(nextMove and "Arraste Enemy Timers e Friend Timers na tela." or "Posicao travada.", nextMove and "#00ff88" or "#ffaa55")
end

SpellTimers.setupWindow.tsResetPosBtn.onClick = function()
  SpellTimers.resetPositions()
  setSetupStatus("Posicoes de Enemy e Friend Timers resetadas.", "#00ff88")
end

SpellTimers.setupWindow.tsSpellListBtn.onClick = function()
  openSpellConfigEditor()
end

SpellTimers.setupWindow.tsCharactersBtn.onClick = function()
  schedule(0, function()
    if enemyTimersIsCurrent() then openCharacterEditor() end
  end)
end

SpellTimers.setupWindow.hideFriendTimers.onCheckChange = function(_, checked)
  if syncingSetupWindowUI then return end
  storage.enemySpellHideFriendTimers = checked == true
  if spellEditorWindow and spellEditorWindow.hideFriendTimers then
    spellEditorWindow.hideFriendTimers:setChecked(checked == true)
  end
  SpellTimers.updatePanelsVisibility()
  SpellTimers.refreshPanelBounds()
  requestEnemyEscapeStateSave()
  setSetupStatus("Ocultar Aliados: " .. (checked and "ON" or "OFF"), checked and "#00ff88" or "#ffaa55")
end

SpellTimers.setupWindow.ignoreSelf.onCheckChange = function(_, checked)
  if syncingSetupWindowUI then return end
  storage.enemySpellIgnoreSelf = checked == true
  if spellEditorWindow and spellEditorWindow.ignoreSelf then
    spellEditorWindow.ignoreSelf:setChecked(checked == true)
  end
  requestEnemyEscapeStateSave()
  setSetupStatus("Ignorar Eu Mesmo: " .. (checked and "ON" or "OFF"), checked and "#00ff88" or "#ffaa55")
end

SpellTimers.setupWindow.tsApplyEnemyPosBtn.onClick = function()
  local win = SpellTimers.setupWindow
  local x = tonumber((win.tsEnemyX:getText() or ""):trim())
  local y = tonumber((win.tsEnemyY:getText() or ""):trim())
  if not x or not y then
    setSetupStatus("Informe X e Y validos para Enemy Timers.", "#ff6666")
    return
  end
  SpellTimers.setPanelPosition("enemy", x, y)
  setSetupStatus("Posicao do Enemy Timers atualizada!", "#00ff88")
end

SpellTimers.setupWindow.tsApplyFriendPosBtn.onClick = function()
  local win = SpellTimers.setupWindow
  local x = tonumber((win.tsFriendX:getText() or ""):trim())
  local y = tonumber((win.tsFriendY:getText() or ""):trim())
  if not x or not y then
    setSetupStatus("Informe X e Y validos para Friend Timers.", "#ff6666")
    return
  end
  SpellTimers.setPanelPosition("friend", x, y)
  setSetupStatus("Posicao do Friend Timers atualizada!", "#00ff88")
end

SpellTimers.setupWindow.tsTabApplyBtn.onClick = function()
  local win = SpellTimers.setupWindow
  applyPanelTabSelection(win.tsTabEdit and win.tsTabEdit:getText() or "")
end

SpellTimers.setupWindow.tsTabMainBtn.onClick = function()
  applyPanelTabSelection("Main")
end

SpellTimers.setupWindow.tsTabUserBtn.onClick = function()
  applyPanelTabSelection("User")
end

SpellTimers.setupWindow.tsTabOthersBtn.onClick = function()
  applyPanelTabSelection("Others")
end

-- ============================================================================
-- Leitura de spells, Sync Guild/Party e Deteccao de falas
-- ============================================================================
SpellTimers.getSpellsData = function()
  local source = tostring(storage.SpellTimers or "")
  if SpellTimers.spellDataCache and SpellTimers.spellDataCacheSource == source then
    return SpellTimers.spellDataCache
  end

  local spells = {}
  local globalCategories = enemyGlobalSpecialCategories()
  for _, line in ipairs(source:split("\n")) do
    local split = line:split(",")
    if split[1] and split[2] then
      local spell = split[1]:trim():lower():gsub("%s+", " "):trim()
      local cooldownText = split[2]:trim()
      local cooldown = tonumber(cooldownText)
      local activeCooldown = tonumber((split[3] or ""):trim()) or 0
      local alias = (split[4] or spell):trim()
      local rawCategory = tostring(split[5] or ""):trim()
      local category = rawCategory ~= "" and normalizeSpellCategory(rawCategory) or (globalCategories[spell] or "fuga")
      if spell ~= "" and (cooldown or cooldownText == "?") then
        spells[spell] = {
          spell = spell,
          cooldown = cooldown or 1,
          cooldownUnknown = cooldown == nil,
          activeCooldown = activeCooldown,
          alias = alias,
          category = category
        }
      end
    end
  end

  SpellTimers.spellDataCache = spells
  SpellTimers.spellDataCacheSource = source
  return spells
end

local function getEnemyCatalogTalkIndex()
  local catalog = ensureEnemyCharacterCatalog()
  if enemyCharacterCacheCatalog == catalog and enemyCatalogTalkIndexCache then
    return enemyCatalogTalkIndexCache
  end

  local ownersBySpell = {}
  for storedName, characterData in pairs(catalog.characters) do
    local displayName = type(characterData) == "table" and
        tostring(characterData.name or storedName) or tostring(storedName)
    for _, row in ipairs(characterSpellRows(characterData)) do
      local spellName = normalizeEnemyEscapeSpell(row.spell)
      if spellName ~= "" then
        local entry = ownersBySpell[spellName]
        if not entry then
          ownersBySpell[spellName] = {spell = spellName, length = #spellName, owner = displayName, count = 1}
        elseif entry.owner ~= displayName then
          entry.count = entry.count + 1
          entry.owner = nil
        end
      end
    end
  end

  local index = {}
  for _, entry in pairs(ownersBySpell) do
    index[#index + 1] = entry
  end
  table.sort(index, function(a, b) return a.length > b.length end)
  enemyCharacterCacheCatalog = catalog
  enemyCatalogTalkIndexCache = index
  return index
end

local function findEnemyCharacterTalkMatch(text)
  local spellDataByName = SpellTimers.getSpellsData()
  for _, entry in ipairs(getEnemyCatalogTalkIndex()) do
    local spellData = spellDataByName[entry.spell]
    if spellData and text:find(entry.spell, 1, true) then
      return spellData, entry.count == 1 and entry.owner or nil
    end
  end
  return nil, nil
end

local enemyTimersSync = {}
do
  local channels = {
    {setting = "enemySpellSyncGuild", checkbox = "syncGuild", label = "Sync Guild", name = "guild", queue = {}},
    {setting = "enemySpellSyncParty", checkbox = "syncParty", label = "Sync Party", name = "party", queue = {}}
  }
  local prefix = "[ET]S|"
  local nextRequest = 0
  local autoRequestUntil = 0
  local lastWarning, lastWarningAt

  local function getChannelTalkMode()
    return 7
  end

  local function isChannelMessageMode(mode)
    if mode == getChannelTalkMode() then return true end
    if MessageModes then
      if mode == MessageModes.ChannelHighlight or mode == MessageModes.ChannelManagement or mode == MessageModes.GamemasterChannel then
        return true
      end
    end
    return mode == 7 or mode == 8 or mode == 10
  end

  local function syncClock()
    return g_clock and g_clock.millis and g_clock.millis() or now or os.time() * 1000
  end

  local function channelKind(id, name)
    if id == 0 then return "guild" end
    name = tostring(name or ""):trim():lower()
    if name == "guild" or name == "guild chat" or name:find("guild", 1, true) then return "guild" end
    if name == "party" or name == "grupo" or name == "party chat" then return "party" end
  end

  local function getTabChannelId(tab)
    if not tab then return nil end
    local tid = tonumber(tab.channelId)
    if tid ~= nil then return tid end
    if tab.tabPanel then
      tid = tonumber(tab.tabPanel.channelId)
      if tid ~= nil then return tid end
    end
    return nil
  end

  local function openChannelId(channel)
    local console = modules.game_console
    if console and type(console.channels) == "table" then
      for rawId, name in pairs(console.channels) do
        local id = tonumber(rawId)
        if id ~= nil and channelKind(id, name) == channel.name then
          return id
        end
      end
    end

    local root = g_ui.getRootWidget()
    local tabs = root and root:recursiveGetChildById("consoleTabBar")
    if tabs and type(tabs.getTabs) == "function" then
      local ok, tabList = pcall(function() return tabs:getTabs() end)
      if ok and type(tabList) == "table" then
        for _, tab in ipairs(tabList) do
          local tid = getTabChannelId(tab)
          local tname = ""
          pcall(function() tname = tostring(tab:getText() or "") end)
          if tid ~= nil then
            if channelKind(tid, tname) == channel.name then
              return tid
            end
            if channel.displayName and tname == channel.displayName then
              return tid
            end
            if channel.id ~= nil and tid == channel.id then
              return tid
            end
          end
        end
      end
    end

    if channel.displayName and tabs and type(tabs.getTab) == "function" then
      local ok, tab = pcall(function() return tabs:getTab(channel.displayName) end)
      if ok and tab then
        local tid = getTabChannelId(tab)
        if tid ~= nil then return tid end
      end
    end

    if channel.openedId ~= nil then
      return channel.openedId
    end
    return nil
  end

  local function validField(value, maxLength)
    return value and #value > 0 and #value <= maxLength and not value:find("[~;%c]")
  end

  local function enqueue(channel, event)
    if #channel.queue >= 32 then table.remove(channel.queue, 1) end
    channel.queue[#channel.queue + 1] = event
  end

  function enemyTimersSync.publish(name, spell, timer)
    if storage.enemySpellSyncGuild ~= true and storage.enemySpellSyncParty ~= true then return end
    if not timer or not validField(name, 48) or not validField(spell.spell, 100) then return end
    local readyAt = syncClock() + math.random(400, 1500)
    local key = normalizeEnemyPlayerName(name) .. "~" .. spell.spell
    for _, channel in ipairs(channels) do
      if storage[channel.setting] == true then
        enqueue(channel, {key = key, name = name, spell = spell.spell, timer = timer, readyAt = readyAt})
      end
    end
  end

  function enemyTimersSync.receive(sender, mode, text, channelId)
    local isSync = text:sub(1, 4) == "[ET]"
    if not isChannelMessageMode(mode) then return isSync end
    for _, channel in ipairs(channels) do
      local openId = openChannelId(channel)
      if openId == nil and channel.name == "guild" then openId = 0 end
      if channelId ~= nil and openId ~= nil and tonumber(channelId) == openId then
        if not isSync or storage[channel.setting] ~= true or
            normalizeEnemyPlayerName(sender) == normalizeEnemyPlayerName(player:getName()) or
            #text > 240 or text:sub(1, #prefix) ~= prefix then return true end

        local spells = SpellTimers.getSpellsData()
        for entry in text:sub(#prefix + 1):gmatch("[^;]+") do
          local name, key, cooldown, active = entry:match("^([^~]+)~([^~]+)~(%d+)~(%d+)$")
          if validField(name, 48) and validField(key, 100) then
            name, key = name:trim(), normalizeEnemyEscapeSpell(key)
            local spell = spells[key]
            if name ~= "" and spell and not isFriendTimerPlayer(name) then
              local activeLimit = math.max(0, spell.activeCooldown)
              local effectiveMaxCooldown = resolveEffectiveSpellCooldown(name, key, spell.cooldown)
              local remaining = math.min(tonumber(cooldown), math.max(0, effectiveMaxCooldown, activeLimit))
              local activeRemaining = math.min(tonumber(active), activeLimit, remaining)
              if remaining > 0 then
                local eventKey = normalizeEnemyPlayerName(name) .. "~" .. key
                for i = #channel.queue, 1, -1 do
                  if channel.queue[i].key == eventKey then table.remove(channel.queue, i) end
                end
                local timer = SpellTimers.addTrackedSpell(name, {
                  spell = key, alias = spell.alias, cooldownUnknown = spell.cooldownUnknown,
                  cooldown = remaining, activeCooldown = activeRemaining
                })
                if timer and not getEnemyPlayerCharacterAssignment(name) then
                  local matched, character = findEnemyCharacterTalkMatch(key)
                  if character and matched.spell == key then
                    setEnemyPlayerCharacterAssignment(name, character)
                    if refreshEnemyBattleText then refreshEnemyBattleText(name) end
                  end
                end
              end
            end
          end
        end
        return true
      end
    end
    return true
  end

  local function flush(channel, id, clock)
    if clock < (channel.nextSend or 0) then return end
    local now = os.time()
    local talkMode = getChannelTalkMode()
    local line = prefix
    for i = #channel.queue, 1, -1 do
      local event = channel.queue[i]
      if event.warning then
        if clock > event.expiresAt then
          table.remove(channel.queue, i)
        else
          pcall(g_game.talkChannel, talkMode, id, event.warning)
          table.remove(channel.queue, i)
          channel.nextSend = clock + 1500
          return
        end
      elseif clock > event.readyAt + 15000 then
        table.remove(channel.queue, i)
      end
    end
    local sent = 0
    while channel.queue[1] and channel.queue[1].readyAt <= clock do
      local event = channel.queue[1]
      local remaining = math.max(0, event.timer.expiresAt - now)
      if remaining > 0 or event.timer.cooldownUnknown then
        local active = math.max(0, event.timer.activeUntil - now)
        local entry = string.format("%s~%s~%d~%d", event.name, event.spell, math.max(1, remaining), active)
        if #line + #entry + 1 > 220 then break end
        line = line .. (sent > 0 and ";" or "") .. entry
        sent = sent + 1
      end
      table.remove(channel.queue, 1)
    end
    if sent > 0 then
      local ok, err = pcall(g_game.talkChannel, talkMode, id, line)
      if ok then
        setSetupStatus("Sync " .. channel.name .. " (ID " .. tostring(id) .. "): enviado!", "#00ff88")
      else
        print("[Enemy Timers] erro talkChannel (" .. tostring(channel.name) .. ", id=" .. tostring(id) .. "): " .. tostring(err))
        setSetupStatus("Erro ao enviar no chat " .. channel.name .. ".", "#ff6666")
      end
      channel.nextSend = clock + 1500
    end
  end

  for _, channel in ipairs(channels) do
    local selected = channel
    local checkbox = SpellTimers.setupWindow[selected.checkbox]
    checkbox:setChecked(storage[selected.setting] == true)
    checkbox.onCheckChange = function(_, checked)
      if syncingSetupWindowUI then return end
      storage[selected.setting] = checked == true
      selected.queue = {}
      nextRequest = 0
      requestEnemyEscapeStateSave()
      setSetupStatus(selected.label .. ": " .. (checked and "ON" or "OFF"), checked and "#00ff88" or "#ffaa55")
    end
  end
  local warningCheckbox = SpellTimers.setupWindow.shareUnjust
  warningCheckbox:setChecked(storage.enemySpellShareUnjust == true)
  warningCheckbox.onCheckChange = function(_, checked)
    if syncingSetupWindowUI then return end
    storage.enemySpellShareUnjust = checked == true
    for _, channel in ipairs(channels) do
      for i = #channel.queue, 1, -1 do
        if channel.queue[i].warning then table.remove(channel.queue, i) end
      end
    end
    requestEnemyEscapeStateSave()
    setSetupStatus("Avisar Unjust: " .. (checked and "ON" or "OFF"), checked and "#00ff88" or "#ffaa55")
  end

  function enemyTimersSync.openChannel(channelId, channelName)
    if not enemyTimersIsCurrent() then return end
    local id = tonumber(channelId)
    if id == nil then return end
    for _, channel in ipairs(channels) do
      if channelKind(id, channelName) == channel.name then
        channel.id = id
        channel.openedId = id
        channel.displayName = channelName
      end
    end
  end

  function enemyTimersSync.closeChannel(channelId)
    if not enemyTimersIsCurrent() then return end
    local id = tonumber(channelId)
    if id == nil then return end
    for _, channel in ipairs(channels) do
      if channel.openedId == id then
        channel.openedId = nil
      end
    end
  end

  function enemyTimersSync.channelList(list)
    if not enemyTimersIsCurrent() or type(list) ~= "table" then return end
    for _, channel in ipairs(channels) do channel.id, channel.displayName = nil, nil end
    for _, entry in pairs(list) do
      if type(entry) == "table" then
        local id = tonumber(entry[1])
        for _, channel in ipairs(channels) do
          if id ~= nil and channelKind(id, entry[2]) == channel.name then
            channel.id, channel.displayName = id, entry[2]
          end
        end
      end
    end
    if autoRequestUntil > 0 and syncClock() <= autoRequestUntil then
      autoRequestUntil = 0
      local root = g_ui.getRootWidget()
      local window = root and root:recursiveGetChildById("channelsWindow")
      if window then window:destroy() end
    end
  end

  function enemyTimersSync.textMessage(_, text)
    if not enemyTimersIsCurrent() or storage.enemySpellShareUnjust ~= true or
        not g_game.isOnline() or type(text) ~= "string" then return end
    text = text:trim():gsub("^%d%d?:%d%d%s+", "")
    local name = text:match("^Warning! The murder of (.-) was unjustified[.!]?$")
        or text:match("^Warning! The murder of (.-) was not justified[.!]?$")
    if not validField(name, 48) then return end
    local clock = syncClock()
    if lastWarning == text and clock - lastWarningAt < 5000 then return end
    lastWarning, lastWarningAt = text, clock
    for _, channel in ipairs(channels) do
      if storage[channel.setting] == true then
        enqueue(channel, {warning = text, expiresAt = clock + 30000})
      end
    end
  end

  SpellTimers.syncMacro = macro(250, function()
    if not enemyTimersIsCurrent() or not SpellTimers.isEnabled() then return end
    if not g_game.isOnline() then
      nextRequest = 0
      autoRequestUntil = 0
      lastWarning, lastWarningAt = nil, nil
      for _, channel in ipairs(channels) do
        channel.id, channel.openedId, channel.displayName = nil, nil, nil
        channel.nextJoin, channel.nextSend, channel.queue = nil, nil, {}
      end
      return
    end

    local clock = syncClock()
    local needsChannels = false
    for _, channel in ipairs(channels) do
      if storage[channel.setting] == true then
        local id = openChannelId(channel)
        if id == nil and channel.name == "guild" then
          -- No protocolo Tibia/DBO, o canal da guild e sempre ID 0.
          -- Envia direto mesmo que o cliente nao exponha console.channels / tab.channelId.
          id = 0
        end
        if id ~= nil then
          channel.id = id
          flush(channel, id, clock)
        elseif channel.id ~= nil and clock >= (channel.nextJoin or 0) then
          pcall(g_game.joinChannel, channel.id)
          channel.nextJoin = clock + 5000
          needsChannels = true
        elseif channel.id == nil then
          needsChannels = true
        end
      end
    end
    if needsChannels and clock >= nextRequest then
      nextRequest = clock + 30000
      local root = g_ui.getRootWidget()
      if root and not root:recursiveGetChildById("channelsWindow") then
        autoRequestUntil = clock + 5000
        pcall(g_game.requestChannels)
      end
    end
  end)
end

EnemyTimersChannelSyncHandler = enemyTimersSync
if EnemyTimersChannelSyncDispatcherInstalled ~= true then
  onChannelList(function(list)
    local handler = EnemyTimersChannelSyncHandler
    if handler and handler.channelList then handler.channelList(list) end
  end)
  onTextMessage(function(mode, text)
    local handler = EnemyTimersChannelSyncHandler
    if handler and handler.textMessage then handler.textMessage(mode, text) end
  end)
  EnemyTimersChannelSyncDispatcherInstalled = true
end
if EnemyTimersOpenChannelDispatcherInstalled ~= true then
  if type(onOpenChannel) == "function" then
    onOpenChannel(function(channelId, channelName)
      local handler = EnemyTimersChannelSyncHandler
      if handler and handler.openChannel then handler.openChannel(channelId, channelName) end
    end)
  end
  if type(onCloseChannel) == "function" then
    onCloseChannel(function(channelId)
      local handler = EnemyTimersChannelSyncHandler
      if handler and handler.closeChannel then handler.closeChannel(channelId) end
    end)
  end
  EnemyTimersOpenChannelDispatcherInstalled = true
end

local function enemyTimersHandleTalk(name, level, mode, text, channelId, pos)
  if not enemyTimersIsCurrent() or not SpellTimers.isEnabled() or not g_game.isOnline() or not player or type(text) ~= "string" then return end
  if type(name) ~= "string" or name:trim() == "" then return end
  local ok, message = pcall(function()
    if enemyTimersSync.receive(name, mode, text, channelId) then return end
    if storage.enemySpellIgnoreSelf ~= false and isLocalTimerPlayer(name) then return end
    local friend = isFriendTimerPlayer(name)
    text = tostring(text):lower():gsub("%s+", " "):trim()
    local spell, bestLength = nil, 0

    local assignedCharacter = getEnemyPlayerCharacterAssignment(name)
    local spells = SpellTimers.getSpellsData()
    if assignedCharacter then
      local characterData = findEnemyCharacterProfile(assignedCharacter)
      for _, row in ipairs(characterSpellRows(characterData)) do
        local specialName = normalizeEnemyEscapeSpell(row.spell)
        local spellData = spells[specialName]
        if spellData and #specialName > bestLength and text:find(specialName, 1, true) then
          spell = spellData
          bestLength = #specialName
        end
      end
    end
    if not spell then
      local matchedSpell, characterName = findEnemyCharacterTalkMatch(text)
      if matchedSpell then
        spell = matchedSpell
        if characterName then setEnemyPlayerCharacterAssignment(name, characterName) end
      end
    end
    if spell then
      local timer = SpellTimers.addTrackedSpell(name, spell, friend)
      if not friend then enemyTimersSync.publish(name, spell, timer) end
    end
  end)
  if not ok then print("[Enemy Timers] onTalk protegido: " .. tostring(message)) end
end

EnemyTimersTalkHandler = enemyTimersHandleTalk
if EnemyTimersTalkDispatcherInstalled ~= true then
  onTalk(function(name, level, mode, text, channelId, pos)
    local handler = EnemyTimersTalkHandler
    if type(handler) == "function" then
      handler(name, level, mode, text, channelId, pos)
    end
  end)
  EnemyTimersTalkDispatcherInstalled = true
end

-- ============================================================================
-- Texto acima do player e aviso KILL OK na Battle List
-- ============================================================================
getSpellsText = function(playerName, creature)
  if isFriendTimerPlayer(playerName, creature) then return "" end
  local spells = findEnemyPlayerTimers(playerName)
  local escapeState = evaluateEnemyEscapeState(playerName, creature)
  if not spells and not escapeState then return "" end

  local output = {}
  if escapeState and escapeState.killOk then
    return "KILL OK"
  elseif escapeState and escapeState.manualProfile then
    local prefix = escapeState.character and ("Personagem " .. escapeState.character .. " — ") or ""
    output[#output + 1] = prefix .. "Especiais usados: " .. tostring(escapeState.matched) .. "/" .. tostring(escapeState.total)
  end
  for spellName, spellData in pairs(spells and spells.labels or {}) do
    local shownValue = (spellData.activeRemaining or 0) > 0 and spellData.activeRemaining or spellData.cooldown
    local displayName = tostring(spellData.alias or spellName):trim()
    table.insert(output, string.format("%s: %s", displayName, shownValue))
  end

  return table.concat(output, "\n")
end

refreshEnemyBattleText = function(playerName)
  local creatureOk, creature = pcall(getCreatureByName, playerName)
  if not creatureOk then creature = nil end
  if not creature then return end
  local spells = findEnemyPlayerTimers(playerName)
  local text = getSpellsText(playerName, creature)
  if not spells or spells.lastBattleText ~= text then
    pcall(function() creature:setText(text) end)
    if spells then spells.lastBattleText = text end
  end
end

local battleKillRows = {}
local battleKillActive = true
local battleKillErrorReported = false

local function battleWidgetAlive(widget)
  if not widget then return false end
  local ok, destroyed = pcall(function() return widget:isDestroyed() end)
  return ok and not destroyed
end

local function getBattleRowCreature(row)
  local creature
  if row and type(row.getCreature) == "function" then
    pcall(function() creature = row:getCreature() end)
  end
  if not creature and row then
    pcall(function() creature = row.creature end)
  end
  return creature
end

local function battleKillColor()
  local clockMs = os.time() * 1000
  pcall(function()
    if g_clock and type(g_clock.millis) == "function" then clockMs = g_clock.millis() end
  end)
  local phase = (clockMs % 1800) / 1800 * math.pi * 2
  local red = math.floor((math.sin(phase) + 1) * 127.5)
  local green = math.floor((math.sin(phase + math.pi * 2 / 3) + 1) * 127.5)
  local blue = math.floor((math.sin(phase + math.pi * 4 / 3) + 1) * 127.5)
  return string.format("#%02x%02x%02x", red, green, blue)
end

local function battleRowLabel(row)
  local label
  pcall(function() label = row.labelWidget end)
  if not label then
    pcall(function() label = row:getChildById("label") end)
  end
  return label
end

local function battleLabelHasKillMarker(label)
  local currentText
  pcall(function() currentText = label:getText() end)
  if type(currentText) ~= "string" then return false end
  return currentText:match("%s+%(KILL OK%)$") ~= nil or
      currentText:match("%s+%(REAPRENDER%)$") ~= nil
end

local function paintBattleKill(row, mark)
  if not battleKillActive or not battleWidgetAlive(row) or not battleWidgetAlive(mark.label) then return end
  local creature = getBattleRowCreature(row)
  if not creature then return end

  local nameOk, name = pcall(function() return creature:getName() end)
  if not nameOk or type(name) ~= "string" or name == "" then return end
  local isPlayer = false
  pcall(function() isPlayer = creature:isPlayer() end)

  local hasTimers = isPlayer and findEnemyPlayerTimers(name) ~= nil
  if not hasTimers and not mark.written then return end

  local state = hasTimers and evaluateEnemyEscapeState(name, creature) or nil
  local statusText = state and state.killOk and " (KILL OK)" or nil
  local statusColor = statusText and battleKillColor() or nil

  if statusText then
    if not mark.written or mark.playerName ~= name then
      mark.originalText = name
    end
    local written = name .. statusText
    local colorTick = statusText == " (KILL OK)" and os.time() or 0
    if mark.written ~= written or mark.colorTick ~= colorTick then
      pcall(function()
        mark.label:setColoredText({name, "#888888", statusText, statusColor})
      end)
      mark.colorTick = colorTick
    end
    mark.ready = statusText == " (KILL OK)"
    mark.playerName = name
    mark.written = written
  elseif mark.written or battleLabelHasKillMarker(mark.label) then
    pcall(function() mark.label:setText(name) end)
    mark.written = nil
    mark.originalText = nil
    mark.playerName = nil
    mark.ready = false
    mark.colorTick = nil
  end
end

local function safePaintBattleKill(row, mark)
  local ok, message = pcall(paintBattleKill, row, mark)
  if not ok and not battleKillErrorReported then
    battleKillErrorReported = true
    print("[Enemy Timers] Falha no aviso do battle: " .. tostring(message))
  end
end

local function clearBattleKillMarks()
  battleKillActive = false
  for row, mark in pairs(battleKillRows) do
    if battleWidgetAlive(row) and battleWidgetAlive(mark.label) and mark.written then
      if mark.ready or battleLabelHasKillMarker(mark.label) then
        pcall(function() mark.label:setText(mark.originalText or "") end)
      end
    end
  end
  battleKillRows = {}
end

local function updateBattleKillMarks()
  if not battleKillActive or not enemyTimersIsCurrent() or not SpellTimers.isEnabled() then return end
  local battle = modules.game_battle
  if not battle then return end

  local rows = battle.battleButtons
  local hasRows = false
  if type(rows) == "table" then
    for _ in pairs(rows) do hasRows = true break end
  end
  if not hasRows then
    local root = g_ui.getRootWidget()
    local panel = root and root:recursiveGetChildById("battlePanel")
    if panel then pcall(function() rows = panel:getChildren() end) end
  end
  if type(rows) ~= "table" then return end

  local stale = {}
  for row in pairs(battleKillRows) do
    if not battleWidgetAlive(row) then stale[#stale + 1] = row end
  end
  for _, row in ipairs(stale) do battleKillRows[row] = nil end

  for _, row in pairs(rows) do
    if battleWidgetAlive(row) then
      local mark = battleKillRows[row]
      if mark and not battleWidgetAlive(mark.label) then
        battleKillRows[row] = nil
        mark = nil
      end
      if not mark then
        local label = battleRowLabel(row)
        if battleWidgetAlive(label) then
          mark = {label = label}
          battleKillRows[row] = mark
        end
      end
      if mark then safePaintBattleKill(row, mark) end
    end
  end
end

SpellTimers.killMarkMacro = macro(500, function()
  pcall(updateBattleKillMarks)
end)

local function updateTimers()
  if not enemyTimersIsCurrent() or not SpellTimers.isEnabled() or not g_game.isOnline() or not player then return end
  if not enemyTimersHasEntries(SpellTimers.timers) then return end
  local now = os.time()
  local battleKillDirty = false
  for playerName, spells in pairs(SpellTimers.timers) do
    local creatureOk, p = pcall(getCreatureByName, playerName)
    if not creatureOk then p = nil end
    local ignored = storage.enemySpellIgnoreSelf ~= false and isLocalTimerPlayer(playerName)
    local friend = isFriendTimerPlayer(playerName, p or false)
    local panelChanged = friend ~= spells.friend
    spells.friend = friend
    local expired = {}
    local textDirty = panelChanged
    for spellName, spellData in pairs(spells.labels or {}) do
      local ok, message = pcall(function()
        if ignored then
          expired[#expired + 1] = {name = spellName, data = spellData}
          return
        end
        if panelChanged then
          spellData.label:destroy()
          spellData.label = SpellTimers.addLabel("", "white", friend)
          spellData.displayMode = nil
        end
        local cooldown = tonumber(spellData.cooldown) or 0
        local activeRemaining = tonumber(spellData.activeRemaining) or 0
        spellData.expiresAt = tonumber(spellData.expiresAt) or (now + cooldown)
        spellData.activeUntil = tonumber(spellData.activeUntil) or (now + activeRemaining)
        cooldown = math.max(0, spellData.expiresAt - now)
        activeRemaining = math.max(0, spellData.activeUntil - now)
        local visibleCooldown = math.ceil(cooldown)
        local visibleActive = math.ceil(activeRemaining)
        local displayMode = visibleActive > 0 and "active" or "cooldown"
        spellData.cooldown = visibleCooldown
        spellData.activeRemaining = visibleActive

        if visibleCooldown > 0 then
          if spellData.displayCooldown ~= visibleCooldown or
              spellData.displayActive ~= visibleActive or
              spellData.displayMode ~= displayMode then
            spellData.displayCooldown = visibleCooldown
            spellData.displayActive = visibleActive
            spellData.displayMode = displayMode
            pcall(function() renderTrackedSpellLabel(playerName, spellName, spellData) end)
            textDirty = true
          end
        else
          expired[#expired + 1] = {name = spellName, data = spellData}
        end
      end)
      if not ok then
        print("[Enemy Timers] contador protegido (" .. tostring(spellName) .. "): " .. tostring(message))
        expired[#expired + 1] = {name = spellName, data = spellData}
      end
    end

    for _, item in ipairs(expired) do
      if spells.labels[item.name] == item.data then
        if item.data.label then pcall(function() item.data.label:destroy() end) end
        spells.labels[item.name] = nil
        textDirty = true
        battleKillDirty = true
      end
    end
    if #expired > 0 or panelChanged then pcall(SpellTimers.refreshPanelBounds) end

    if p and spells.lastCreature ~= p then
      spells.lastCreature = p
      textDirty = true
    end
    if p and textDirty and (not friend or spells.lastBattleText) then
      local text = getSpellsText(playerName, p)
      if spells.lastBattleText ~= text then
        pcall(function() p:setText(text) end)
        spells.lastBattleText = text
      end
    end

    if not enemyTimersHasEntries(spells.labels) then
      SpellTimers.timers[playerName] = nil
    end
  end

  if battleKillDirty then pcall(updateBattleKillMarks) end
end

local timerErrorReported = false
SpellTimers.updateMacro = macro(250, function()
  if not enemyTimersIsCurrent() then return end
  local ok, message = pcall(updateTimers)
  if not ok and not timerErrorReported then
    timerErrorReported = true
    print("[Enemy Timers] update protegido: " .. tostring(message))
  end
end)

SpellTimers.emblemFriendMacro = macro(500, function()
  if not enemyTimersIsCurrent() then return end
  pcall(scanEmblemFriends)
end)

local function destroyEnemyTimersWidget(widget)
  if not widget then return end
  local destroyed = false
  local ok = pcall(function()
    if type(widget.isDestroyed) == "function" and widget:isDestroyed() then
      destroyed = true
      return
    end
    widget:destroy()
    destroyed = true
  end)
  if not ok or not destroyed then pcall(function() widget:hide() end) end
end

SpellTimers.setEnabled = function(enabled)
  storage.enemyTimersEnabled = enabled == true
  if storage.enemyTimersEnabled then
    battleKillActive = true
  else
    pcall(clearBattleKillMarks)
  end
  SpellTimers.updatePanelsVisibility()
  requestEnemyEscapeStateSave()
end

-- ============================================================================
-- API publica (opcional para integracao com outros scripts) e Botao no Bot
-- ============================================================================
EnemyTimersAPI = {
  isEnabled = function()
    return SpellTimers.isEnabled()
  end,
  setEnabled = function(enabled)
    if not enemyTimersIsCurrent() then return end
    SpellTimers.setEnabled(enabled)
  end,
  isMoveMode = function()
    return SpellTimers.moveMode == true
  end,
  setMoveMode = function(enabled)
    if not enemyTimersIsCurrent() then return end
    SpellTimers.setMoveMode(enabled == true)
  end,
  getTab = function()
    return getConfiguredPanelTab()
  end,
  setTab = function(tabName)
    if not enemyTimersIsCurrent() then return nil end
    return applyPanelTabSelection(tabName)
  end,
  getPositions = function()
    local enemyPos = storage.enemyTimersWidget or {x = 50, y = 50}
    local friendPos = storage.friendTimersWidget or {x = (tonumber(enemyPos.x) or 50) + 230, y = tonumber(enemyPos.y) or 50}
    return {
      enemy = {
        x = (SpellTimers.panel and SpellTimers.panel:getX()) or tonumber(enemyPos.x) or 50,
        y = (SpellTimers.panel and SpellTimers.panel:getY()) or tonumber(enemyPos.y) or 50
      },
      friend = {
        x = (SpellTimers.friendPanel and SpellTimers.friendPanel:getX()) or tonumber(friendPos.x) or 280,
        y = (SpellTimers.friendPanel and SpellTimers.friendPanel:getY()) or tonumber(friendPos.y) or 50
      }
    }
  end,
  setEnemyPosition = function(x, y)
    if not enemyTimersIsCurrent() then return nil end
    return SpellTimers.setPanelPosition("enemy", x, y)
  end,
  setFriendPosition = function(x, y)
    if not enemyTimersIsCurrent() then return nil end
    return SpellTimers.setPanelPosition("friend", x, y)
  end,
  resetPositions = function()
    if not enemyTimersIsCurrent() then return end
    SpellTimers.resetPositions()
  end,
  getOptions = function()
    return {
      syncGuild = storage.enemySpellSyncGuild == true,
      syncParty = storage.enemySpellSyncParty == true,
      shareUnjust = storage.enemySpellShareUnjust == true,
      hideFriendTimers = storage.enemySpellHideFriendTimers == true,
      ignoreSelf = storage.enemySpellIgnoreSelf ~= false
    }
  end,
  setOption = function(key, value)
    if not enemyTimersIsCurrent() then return end
    local checked = value == true
    if key == "syncGuild" then
      storage.enemySpellSyncGuild = checked
    elseif key == "syncParty" then
      storage.enemySpellSyncParty = checked
    elseif key == "shareUnjust" then
      storage.enemySpellShareUnjust = checked
    elseif key == "hideFriendTimers" then
      storage.enemySpellHideFriendTimers = checked
      if spellEditorWindow and spellEditorWindow.hideFriendTimers then
        spellEditorWindow.hideFriendTimers:setChecked(checked)
      end
      SpellTimers.updatePanelsVisibility()
      SpellTimers.refreshPanelBounds()
    elseif key == "ignoreSelf" then
      storage.enemySpellIgnoreSelf = checked
      if spellEditorWindow and spellEditorWindow.ignoreSelf then
        spellEditorWindow.ignoreSelf:setChecked(checked)
      end
    end
    refreshSetupWindowUI()
    requestEnemyEscapeStateSave()
  end,
  openSpellList = function()
    if not enemyTimersIsCurrent() then return end
    openSpellConfigEditor()
  end,
  openCharacters = function()
    if not enemyTimersIsCurrent() then return end
    openCharacterEditor()
  end,
  openSetup = function()
    openEnemyTimersSetupWindow()
  end,
  onPositionChanged = nil
}

-- Botao proprio no bot para abrir o painel standalone (cria a aba se nao existir)
placeStandaloneButton(getConfiguredPanelTab())

refreshSetupWindowUI()

EnemyTimersRuntime = {
  stop = function()
    pcall(function() if SpellTimers.updateMacro then SpellTimers.updateMacro:setOff() end end)
    pcall(function() if SpellTimers.emblemFriendMacro then SpellTimers.emblemFriendMacro:setOff() end end)
    pcall(function() if SpellTimers.killMarkMacro then SpellTimers.killMarkMacro:setOff() end end)
    pcall(function() if SpellTimers.syncMacro then SpellTimers.syncMacro:setOff() end end)
    pcall(clearBattleKillMarks)
    for _, widget in ipairs({
      SpellTimers.setupWindow,
      spellEditorWindow,
      characterEditorWindow,
      SpellTimers.panel,
      SpellTimers.friendPanel
    }) do
      destroyEnemyTimersWidget(widget)
    end
  end
}
