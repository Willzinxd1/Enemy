-- Cadastra as spells e os personagens incluidos no pacote uma vez por perfil.
do
  if storage.enemyTimersSharedCatalogV5 ~= true then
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

    local bundledCharacterSpecs = {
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
    local catalog = type(storage.enemyCharacterCatalog) == "table" and storage.enemyCharacterCatalog or {}
    if type(catalog.characters) ~= "table" then catalog.characters = {} end
    local nowTs = os.time()
    for _, spec in ipairs(bundledCharacterSpecs) do
      local charName = spec[1]
      local spellEntries = {}
      for _, sp in ipairs(spec[2]) do
        spellEntries[#spellEntries + 1] = {category = "custom", spell = sp}
      end
      catalog.characters[charName] = {name = charName, spells = spellEntries, updatedAt = nowTs}
    end
    storage.SpellTimers = table.concat(rows, "\n")
    storage.enemyCharacterCatalog = catalog
    storage.enemyTimersSharedCatalogV1 = true
    storage.enemyTimersSharedCatalogV2 = true
    storage.enemyTimersSharedCatalogV3 = true
    storage.enemyTimersSharedCatalogV4 = true
    storage.enemyTimersSharedCatalogV5 = true
  end
end

--config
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

-- SpellList e manual. Cadastros ja salvos sao preservados; novos comecam vazios.
if type(storage.SpellTimers) ~= "string" then
  storage.SpellTimers = ""
end
-- Esta build do cliente pode nao expor a funcao global `next`. Use pairs,
-- que ja e usado pelo restante do modulo, para testar tabelas vazias.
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
--

local SpellTimers = { }
SpellTimers.spellDataCache = nil
SpellTimers.spellDataCacheSource = nil

local ENEMY_CHARACTER_CATALOG_KEY = "enemyCharacterCatalog"
local ENEMY_PLAYER_CHARACTER_KEY = "enemyPlayerCharacterAssignments"
local ENEMY_EMBLEM_FRIENDS_KEY = "enemyTimersEmblemFriends"
local ENEMY_CACHE_PATH = ((type(configDir) == "string" and configDir ~= "") and configDir or ".") .. "/configs/enemy_cache.json"
local enemyCacheStore = nil
local enemyCacheSavePending = false

local function writeEnemyCacheToDisk()
  enemyCacheSavePending = false
  if not enemyCacheStore then return end
  if not (json and type(json.encode) == "function") then return end
  local ok, encoded = pcall(json.encode, enemyCacheStore)
  if not ok or type(encoded) ~= "string" then return end

  if g_resources and type(g_resources.writeFileContents) == "function" then
    pcall(g_resources.writeFileContents, ENEMY_CACHE_PATH, encoded)
  elseif type(writeFile) == "function" then
    pcall(writeFile, ENEMY_CACHE_PATH, encoded)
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
        local decOk, tbl = pcall(json.decode, raw)
        if decOk and type(tbl) == "table" then
          loaded = tbl
        end
      end
    end
  end

  enemyCacheStore = loaded or {}

  -- Migra eventuais caches antigos de storage para configs/enemy_cache.json e limpa do storage principal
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
  local configName = "KINHO DBO"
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
    "/bot/" .. configName .. "/configs/" .. fileName,
    "/bot/KINHO DBO/configs/" .. fileName,
    "/configs/" .. fileName,
    "configs/" .. fileName
  }
  for _, path in ipairs(paths) do
    local ok, value = pcall(g_resources.readFileContents, path)
    if ok and type(value) == "string" and value:trim() ~= "" then return value end
  end
  return nil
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
  end
  enemyGlobalSpecialCategoryCache = configured
  return configured
end

local function ensureEnemyCharacterCatalog()
  local store = getEnemyCacheStore()
  local catalog = store[ENEMY_CHARACTER_CATALOG_KEY]
  if type(catalog) ~= "table" then catalog = {} end
  -- O catalogo e manual: nao importa os personagens padrao/configurados.
  -- Entradas ja salvas continuam disponiveis para edicao.
  catalog._version = 4
  catalog.characters = type(catalog.characters) == "table" and catalog.characters or {}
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

-- true se a skill de escape esta ATIVA agora (buff rodando), nao so em cd.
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

-- API de leitura para outras macros do bot priorizarem o mesmo estado que o
-- Enemy Spell mostra no Battle. A chamada e protegida contra reloads.
EnemyTimersIsKillOk = function(playerName)
  if not enemyTimersIsCurrent() or type(playerName) ~= "string" or playerName:trim() == "" then
    return false
  end
  local state = evaluateEnemyEscapeState(playerName)
  return state ~= nil and state.killOk == true
end

-- true se o jogador tem ALGUMA fuga ATIVA agora (buff de escape/defesa
-- rodando). Mesma protecao contra reloads do IsKillOk. nil-safe.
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

SpellTimers.setupWindow = g_ui.createWidget("KinhoEnemyTimersSetupWindow", g_ui.getRootWidget())
SpellTimers.setupWindow:hide()

SpellTimers.panel = setupUI(SpellTimers.UIString, g_ui.getRootWidget())
SpellTimers.panel:breakAnchors()
SpellTimers.panel:setPosition({
  x = tonumber(storage.enemyTimersWidget.x) or 50,
  y = tonumber(storage.enemyTimersWidget.y) or 50
})
SpellTimers.friendPanel = setupUI(SpellTimers.UIString:match("^(.-)\nOutlineLabel"):gsub("skillPanel", "friendSkillPanel"),
    g_ui.getRootWidget())
SpellTimers.friendPanel:breakAnchors()
SpellTimers.friendPanel:setPosition({
  x = tonumber(storage.friendTimersWidget.x) or ((tonumber(storage.enemyTimersWidget.x) or 50) + 230),
  y = tonumber(storage.friendTimersWidget.y) or (tonumber(storage.enemyTimersWidget.y) or 50)
})

SpellTimers.moveMode = false

SpellTimers.isEnabled = function()
  return storage.enemyTimersEnabled ~= false
end

local function notifyEnemyTimersPositionChanged()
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
  if SpellTimers.setupWindow and SpellTimers.setupWindow.moveButton then
    SpellTimers.setupWindow.moveButton:setText(SpellTimers.moveMode and "Pronto" or "Mover")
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

SpellTimers.addLabel("Enemy Timers","green")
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
    -- Uma atribuicao antiga/invalida nao deve liberar especiais de outras
    -- classes enquanto o perfil correspondente nao existir.
    allowed = false
  else
    -- Antes de identificar a classe, so registra nomes presentes em algum
    -- perfil de personagem manual; uma fala nunca cria novos especiais.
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

  -- Evita reiniciar o mesmo cooldown quando o servidor repete a mesma fala
  -- ou quando outro callback entrega o evento duplicado.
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

local spellEditorWindow = g_ui.createWidget("KinhoEnemySpellEditor", g_ui.getRootWidget())
spellEditorWindow:hide()
spellEditorWindow.hideFriendTimers:setChecked(storage.enemySpellHideFriendTimers == true)
spellEditorWindow.ignoreSelf:setChecked(storage.enemySpellIgnoreSelf ~= false)
spellEditorWindow.hideFriendTimers.onCheckChange = function(_, checked)
  storage.enemySpellHideFriendTimers = checked == true
  SpellTimers.updatePanelsVisibility()
  SpellTimers.refreshPanelBounds()
  requestEnemyEscapeStateSave()
end
spellEditorWindow.ignoreSelf.onCheckChange = function(_, checked)
  storage.enemySpellIgnoreSelf = checked == true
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
  -- A lista vem somente do cadastro salvo pelo usuario no editor.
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
      local rowOk, row = pcall(g_ui.createWidget, "KinhoEnemySpellRow", list)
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

characterEditorWindow = g_ui.createWidget("KinhoEnemyCharacterEditor", g_ui.getRootWidget())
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
  local rowOk = pcall(function() row = g_ui.createWidget("KinhoEnemyCharacterRow", list) end)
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

  -- Atualiza a lista no ciclo seguinte para materializar as linhas no primeiro desenho.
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

-- Integrado na aba TimeSpell do ConfigPanel (sem botao solto na aba User).
local function openEnemyTimersSetupWindow()
  if not enemyTimersIsCurrent() then return end
  SpellTimers.setupWindow:show()
  SpellTimers.setupWindow:raise()
  SpellTimers.setupWindow:focus()
end

SpellTimers.setupWindow.closeButton.onClick = function(widget)
  SpellTimers.setMoveMode(false)
  SpellTimers.setupWindow:hide()
end

SpellTimers.setupWindow.configButton.onClick = function(widget)
  openSpellConfigEditor()
end

SpellTimers.setupWindow.charactersButton.onClick = function(widget)
  schedule(0, function()
    if enemyTimersIsCurrent() then openCharacterEditor() end
  end)
end

SpellTimers.setupWindow.moveButton.onClick = function(widget)
  SpellTimers.setMoveMode(not SpellTimers.moveMode)
end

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
          -- '?' means that the server-specific cooldown is unknown. Keep a
          -- short internal lifetime so the speech is still visible without
          -- claiming a precise availability time.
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
    {setting = "enemySpellSyncGuild", checkbox = "syncGuild", name = "guild", queue = {}},
    {setting = "enemySpellSyncParty", checkbox = "syncParty", name = "party", queue = {}}
  }
  local prefix = "[ET]S|"
  local CHANNEL_TALK_MODE = (type(MessageModes) == "table" and MessageModes.Channel) or 7
  local CHANNEL_HIGHLIGHT_MODE = (type(MessageModes) == "table" and MessageModes.ChannelHighlight) or 8
  local nextRequest = 0
  local autoRequestUntil = 0
  local lastWarning, lastWarningAt
  local syncErrorReported = false

  local function syncClock()
    return g_clock and g_clock.millis and g_clock.millis() or now or os.time() * 1000
  end

  local function channelKind(id, name)
    if id == 0 then return "guild" end
    name = tostring(name or ""):trim():lower()
    if name:find("guild", 1, true) then return "guild" end
    if name == "party" or name == "grupo" then return "party" end
  end

  local function openChannelId(channel)
    local console = modules.game_console
    if console and type(console.channels) == "table" then
      for rawId, name in pairs(console.channels) do
        local id = tonumber(rawId)
        if id and (channelKind(id, name) == channel.name or (channel.id ~= nil and id == channel.id)) then
          return id
        end
      end
    end

    local tabs = console and console.consoleTabBar
    if not tabs then
      local root = g_ui.getRootWidget()
      tabs = root and root:recursiveGetChildById("consoleTabBar")
    end
    if tabs then
      if channel.displayName and type(tabs.getTab) == "function" then
        local ok, tab = pcall(function() return tabs:getTab(channel.displayName) end)
        if ok and tab and tab.channelId ~= nil then
          return tonumber(tab.channelId)
        end
      end
      local tabList = type(tabs.tabs) == "table" and tabs.tabs
      if not tabList and type(tabs.getTabs) == "function" then
        local ok, list = pcall(function() return tabs:getTabs() end)
        if ok and type(list) == "table" then tabList = list end
      end
      if type(tabList) == "table" then
        for _, tab in ipairs(tabList) do
          local id = tonumber(tab and tab.channelId)
          if id then
            local tabName = ""
            if type(tab.getText) == "function" then
              local ok, text = pcall(function() return tab:getText() end)
              if ok and type(text) == "string" then tabName = text end
            end
            if channelKind(id, tabName) == channel.name or (channel.id ~= nil and id == channel.id) then
              return id
            end
          end
        end
      end
    end
  end

  local function validField(value, maxLength)
    return value and #value > 0 and #value <= maxLength and not value:find("[~;%c]")
  end

  local function enqueue(channel, event)
    if #channel.queue >= 32 then table.remove(channel.queue, 1) end
    channel.queue[#channel.queue + 1] = event
  end

  local function dumpOpenChannels()
    local parts = {}
    local console = modules.game_console
    if console and type(console.channels) == "table" then
      for rawId, name in pairs(console.channels) do
        parts[#parts + 1] = "ch[" .. tostring(rawId) .. "]=" .. tostring(name)
      end
    end
    local tabs = console and console.consoleTabBar
    if not tabs then
      local root = g_ui.getRootWidget()
      tabs = root and root:recursiveGetChildById("consoleTabBar")
    end
    if tabs then
      local tabList = type(tabs.tabs) == "table" and tabs.tabs
      if not tabList and type(tabs.getTabs) == "function" then
        local ok, list = pcall(function() return tabs:getTabs() end)
        if ok and type(list) == "table" then tabList = list end
      end
      if type(tabList) == "table" then
        for _, tab in ipairs(tabList) do
          local tabName = ""
          if type(tab.getText) == "function" then
            local ok, text = pcall(function() return tab:getText() end)
            if ok and type(text) == "string" then tabName = text end
          end
          parts[#parts + 1] = "tab(" .. tostring(tab.channelId) .. ")=" .. tabName
        end
      end
    end
    return #parts > 0 and table.concat(parts, ", ") or "nenhum"
  end

  function enemyTimersSync.publish(name, spell, timer)
    if storage.enemySpellSyncGuild ~= true and storage.enemySpellSyncParty ~= true then return end
    if not timer or not validField(name, 48) or not validField(spell.spell, 100) then return end
    local readyAt = syncClock() + math.random(400, 1500)
    local key = normalizeEnemyPlayerName(name) .. "~" .. spell.spell
    for _, channel in ipairs(channels) do
      if storage[channel.setting] == true then
        enqueue(channel, {key = key, name = name, spell = spell.spell, timer = timer, readyAt = readyAt})
        local openId = openChannelId(channel)
        print("[Enemy Timers] sync fila (" .. channel.name .. "): " .. name .. " -> " .. spell.spell ..
            " | openId=" .. tostring(openId) .. " cachedId=" .. tostring(channel.id))
        if not openId then
          print("[Enemy Timers] canais abertos: " .. dumpOpenChannels())
        end
      end
    end
  end

  function enemyTimersSync.receive(sender, mode, text, channelId)
    local isSync = text:sub(1, 4) == "[ET]"
    if mode ~= CHANNEL_TALK_MODE and mode ~= CHANNEL_HIGHLIGHT_MODE then return isSync end
    for _, channel in ipairs(channels) do
      if channelId ~= nil and tonumber(channelId) == openChannelId(channel) then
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
    local line = prefix
    for i = #channel.queue, 1, -1 do
      local event = channel.queue[i]
      if event.warning then
        if clock > event.expiresAt then
          table.remove(channel.queue, i)
        else
          pcall(g_game.talkChannel, CHANNEL_TALK_MODE, id, event.warning)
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
      local sentOk, sentErr = pcall(g_game.talkChannel, CHANNEL_TALK_MODE, id, line)
      print("[Enemy Timers] sync envio (" .. channel.name .. "): id=" .. tostring(id) ..
          " mode=" .. tostring(CHANNEL_TALK_MODE) .. " ok=" .. tostring(sentOk) ..
          (sentOk and "" or (" err=" .. tostring(sentErr))) .. " msg=" .. line)
      channel.nextSend = clock + 1500
    end
  end

  for _, channel in ipairs(channels) do
    local selected = channel
    local checkbox = SpellTimers.setupWindow[selected.checkbox]
    checkbox:setChecked(storage[selected.setting] == true)
    checkbox.onCheckChange = function(_, checked)
      storage[selected.setting] = checked == true
      selected.queue = {}
      nextRequest = 0
      requestEnemyEscapeStateSave()
    end
  end
  local warningCheckbox = SpellTimers.setupWindow.shareUnjust
  warningCheckbox:setChecked(storage.enemySpellShareUnjust == true)
  warningCheckbox.onCheckChange = function(_, checked)
    storage.enemySpellShareUnjust = checked == true
    for _, channel in ipairs(channels) do
      for i = #channel.queue, 1, -1 do
        if channel.queue[i].warning then table.remove(channel.queue, i) end
      end
    end
    requestEnemyEscapeStateSave()
  end

  function enemyTimersSync.channelList(list)
    if not enemyTimersIsCurrent() or type(list) ~= "table" then return end
    for _, channel in ipairs(channels) do
      if not openChannelId(channel) then
        channel.id, channel.displayName = nil, nil
      end
    end
    for _, entry in pairs(list) do
      if type(entry) == "table" then
        local id = tonumber(entry[1] or entry.id)
        local entryName = entry[2] or entry.name
        for _, channel in ipairs(channels) do
          if id and channelKind(id, entryName) == channel.name then
            channel.id, channel.displayName = id, entryName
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
    local ok, err = pcall(function()
      if not g_game.isOnline() then
        nextRequest = 0
        autoRequestUntil = 0
        lastWarning, lastWarningAt = nil, nil
        for _, channel in ipairs(channels) do
          channel.id, channel.displayName = nil, nil
          channel.nextJoin, channel.nextSend, channel.queue = nil, nil, {}
        end
        return
      end

      local clock = syncClock()
      local needsChannels = false
      for _, channel in ipairs(channels) do
        if storage[channel.setting] == true then
          local id = openChannelId(channel)
          if id then
            channel.id = id
            flush(channel, id, clock)
          elseif channel.id and clock >= (channel.nextJoin or 0) then
            g_game.joinChannel(channel.id)
            channel.nextJoin = clock + 5000
            needsChannels = true
          elseif not channel.id then
            needsChannels = true
          end
        end
      end
      if needsChannels and clock >= nextRequest then
        nextRequest = clock + 30000
        local root = g_ui.getRootWidget()
        if root and not root:recursiveGetChildById("channelsWindow") then
          autoRequestUntil = clock + 5000
          g_game.requestChannels()
        end
      end
    end)
    if not ok and not syncErrorReported then
      syncErrorReported = true
      print("[Enemy Timers] sync protegido: " .. tostring(err))
    end
  end)
end

EnemyTimersChannelSyncHandler = enemyTimersSync
if EnemyTimersChannelSyncDispatcherInstalled ~= true then
  onChannelList(function(list)
    local handler = EnemyTimersChannelSyncHandler
    if handler then handler.channelList(list) end
  end)
  onTextMessage(function(mode, text)
    local handler = EnemyTimersChannelSyncHandler
    if handler then handler.textMessage(mode, text) end
  end)
  EnemyTimersChannelSyncDispatcherInstalled = true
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

-- O executor nao oferece um unregister de onTalk. Um dispatcher unico evita
-- acumular um novo callback completo a cada reload do modulo.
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

-- Aviso seguro dentro da lista Battle. O texto do creature acima do sprite
-- nao e a mesma coisa que a linha do Battle; por isso o rascunho tambem
-- decorava a label nativa da linha. Aqui nao usamos addTopWidget, que era a
-- parte mais sensivel e podia derrubar o cliente durante reload.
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
        -- Usa o relogio para que atrasos do macro nao congelem o contador.
        -- Tambem recupera registros criados antes desta versao.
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

    -- Nao remova entradas da tabela durante pairs; deixe o iterador terminar
    -- e faca a destruicao em uma segunda passada.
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

    -- O cooldown usa o relogio, mesmo se o player sair da tela por alguns instantes.
    if not enemyTimersHasEntries(spells.labels) then
      SpellTimers.timers[playerName] = nil
    end
  end

  -- Recalcula a Battle no mesmo ciclo em que um cooldown termina.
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
      if SpellTimers.setupWindow and SpellTimers.setupWindow.syncGuild then
        SpellTimers.setupWindow.syncGuild:setChecked(checked)
      end
    elseif key == "syncParty" then
      storage.enemySpellSyncParty = checked
      if SpellTimers.setupWindow and SpellTimers.setupWindow.syncParty then
        SpellTimers.setupWindow.syncParty:setChecked(checked)
      end
    elseif key == "shareUnjust" then
      storage.enemySpellShareUnjust = checked
      if SpellTimers.setupWindow and SpellTimers.setupWindow.shareUnjust then
        SpellTimers.setupWindow.shareUnjust:setChecked(checked)
      end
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
