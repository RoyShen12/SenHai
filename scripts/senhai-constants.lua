local Constants = {}

--- 2022–2026 DST 全版本重构积分表（稳定基础分，严格杜绝合成套利）
--- 搭配 RollExpBonus 实现透明基础分 + 温和幸运暴击（15% ×1.5，3% ×2.0）
Constants.WeaponExpTable = {
    -- ======================== T0: 基础杂物/副产 (1 ~ 2) ========================
    -- 本模组原创七色魔豆（吃满 3 颗永久后多余的豆子可直接投喂猪猪杖换高额积分）
    senhai_bean_red = 250,
    senhai_bean_orange = 250,
    senhai_bean_yellow = 250,
    senhai_bean_green = 250,
    senhai_bean_blue = 250,
    senhai_bean_purple = 250,
    senhai_bean_pink = 250,
    -- 实体猪猪币（回收按 25 分换 1 币，直接投喂给 20 分，杜绝刷分套利）
    senhai_coin = 20,

    wetgoop = 1,
    spoiled_food = 1,
    spoiled_fish = 1,
    spoiled_fish_small = 1,
    rottenegg = 1,
    ash = 1,
    cutgrass = 1,
    twigs = 1,
    flint = 1,
    rocks = 1,
    nitre = 2,
    log = 2,
    driftwood_log = 2,
    charcoal = 2,
    pinecone = 1,
    acorn = 1,
    twiggy_nut = 1,
    palmcone_seed = 2,
    palmcone_scale = 4,
    petals = 1,
    petals_evil = 2,
    foliage = 1,
    poop = 2,
    guano = 2,
    boneshard = 2,
    houndstooth = 2,
    silk = 2,
    beardhair = 2,
    stinger = 2,
    feather_crow = 2,
    feather_robin = 2,
    feather_robin_winter = 2,
    feather_canary = 6,
    monstermeat = 2,
    monstermeat_dried = 3,
    smallmeat = 2,
    smallmeat_dried = 3,
    fishmeat_small = 2,
    cutlichen = 2,
    kelp = 2,
    kelp_dried = 3,
    barnacle = 3,
    berries = 2,
    berries_juicy = 2,
    cave_banana = 2,
    butterflywings = 2,
    moonbutterflywings = 4,
    saltrock = 3,
    seeds = 2,
    -- 显式压低廉价帽甲/武器防止合成刷分
    strawhat = 6,
    flowerhat = 10,
    kelphat = 10,
    armorgrass = 12,
    armorwood = 18,
    spear = 6,
    torch = 4,
    axe = 5,
    pickaxe = 5,
    shovel = 5,
    hammer = 8,
    pitchfork = 6,
    razor = 5,
    trap = 6,
    rope = 4,
    boards = 8,
    cutstone = 6,
    papyrus = 12,
    beeswax = 14,
    waxpaper = 18,
    bedroll_straw = 8,
    heatrock = 18,
    sewing_tape = 8,

    -- ======================== T1: 常规食材/采集/加工 (3 ~ 18) ========================
    meat = 4,
    meat_dried = 6,
    drumstick = 3,
    froglegs = 3,
    bird_egg = 3,
    fishmeat = 4,
    eel = 12,
    plantmeat = 5,
    batwing = 4,
    batnose = 6,
    pigskin = 6,
    manrabbit_tail = 6,
    spidergland = 3,
    mosquitosack = 4,
    furtuft = 3,
    beefalowool = 4,
    coontail = 8,
    honey = 4,
    honeycomb = 12,
    cutreeds = 4,
    ice = 3,
    marble = 5,
    marblebean = 6,
    goldnugget = 5,
    gears = 18,
    thulecite_pieces = 14,
    nightmarefuel = 10,
    livinglog = 15,
    lightbulb = 4,
    wormlight_lesser = 8,
    wormlight = 16,
    glommerfuel = 8,
    glommerwings = 14,
    glommerflower = 16,
    tallbirdegg = 15,
    gunpowder = 12,
    goatmilk = 14,
    milkywhites = 22,
    cactus_meat = 4,
    cactus_flower = 10,
    fig = 8,
    rock_avocado_fruit = 4,
    rock_avocado_fruit_ripe = 5,
    red_cap = 3,
    green_cap = 3,
    blue_cap = 3,
    moon_cap = 6,
    spore_small = 10,
    spore_medium = 10,
    spore_tall = 10,
    phlegm = 16,
    slurtleslime = 10,
    slurtle_shellpieces = 14,
    slurper_pelt = 18,
    spidereggsack = 18,
    cookiecuttershell = 18,
    horn = 20,
    trunk_summer = 20,
    trunk_winter = 26,
    trunk_cooked = 24,
    transistor = 16,
    -- 蔬菜与果实
    carrot = 5,
    corn = 6,
    pumpkin = 8,
    eggplant = 8,
    pomegranate = 9,
    durian = 9,
    dragonfruit = 12,
    watermelon = 8,
    garlic = 8,
    onion = 8,
    pepper = 9,
    potato = 7,
    tomato = 7,
    asparagus = 8,
    -- 作物命名种子
    carrot_seeds = 6,
    corn_seeds = 7,
    pumpkin_seeds = 9,
    eggplant_seeds = 9,
    pomegranate_seeds = 10,
    durian_seeds = 10,
    dragonfruit_seeds = 12,
    watermelon_seeds = 9,
    garlic_seeds = 9,
    onion_seeds = 9,
    pepper_seeds = 10,
    potato_seeds = 8,
    tomato_seeds = 8,
    asparagus_seeds = 9,
    -- 挖下的移植植物
    dug_grass = 8,
    dug_sapling = 8,
    dug_sapling_moon = 12,
    dug_berrybush = 10,
    dug_berrybush2 = 10,
    dug_berrybush_juicy = 10,
    dug_marsh_bush = 10,
    dug_rock_avocado_bush = 12,
    dug_bananabush = 14,
    dug_monkeytail = 14,
    -- 常见消耗/武器/护甲
    hambat = 24,
    tentaclespots = 18,
    tentaclespike = 28,
    batbat = 38,
    nightsword = 55,
    armor_sanity = 55,
    glasscutter = 65,
    whip = 24,
    boomerang = 16,
    nightstick = 26,
    spear_wathgrithr = 16,
    wathgrithrhat = 18,
    wathgrithr_shield = 85,
    wathgrithr_improvedhat = 65,
    footballhat = 16,
    armormarble = 45,
    armorsnurtleshell = 75,
    slurtlehat = 75,
    armordragonfly = 1200,
    reviver = 16,
    healingsalve = 12,
    healingsalve_acid = 24,
    tillweedsalve = 14,
    bandage = 18,
    lifeinjector = 28,
    blowdart_pipe = 18,
    blowdart_sleep = 18,
    blowdart_fire = 18,
    blowdart_yellow = 26,
    panflute = 45,
    cane = 140,
    blueprint = 12,
    sketch = 12,
    tacklesketch = 14,

    -- ======================== T2: 宝石、魔法装与全 85 道料理 (18 ~ 95) ========================
    -- 宝石（告别旧版 6~300 抽奖！）
    redgem = 25,
    bluegem = 25,
    purplegem = 45,
    orangegem = 65,
    yellowgem = 65,
    greengem = 70,
    -- 护符与法杖（严格参考原料定价，无套利）
    amulet = 42,
    blueamulet = 42,
    purpleamulet = 68,
    orangeamulet = 88,
    yellowamulet = 88,
    greenamulet = 95,
    icestaff = 38,
    firestaff = 38,
    telestaff = 75,
    orangestaff = 185,
    yellowstaff = 110,
    greenstaff = 120,
    opalstaff = 240,
    staff_tornado = 260,
    -- 全量普通烹饪锅料理 (71道)
    ratatouille = 16,
    jammypreserves = 16,
    fistfullofjam = 16,
    powcake = 14,
    beefalofeed = 14,
    beefalotreat = 18,
    meatballs = 18,
    kabobs = 18,
    monsterlasagna = 18,
    frogglebunwich = 20,
    butterflymuffin = 20,
    trailmix = 20,
    stuffedeggplant = 22,
    pumpkincookie = 22,
    honeynuggets = 22,
    fishsticks = 24,
    fishtacos = 24,
    perogies = 26,
    honeyham = 26,
    baconeggs = 28,
    bonestew = 28,
    turkeydinner = 28,
    fruitmedley = 24,
    taffy = 20,
    watermelonicle = 22,
    flowersalad = 26,
    guacamole = 26,
    hotchili = 26,
    unagi = 30,
    dragonpie = 32,
    waffles = 48,
    icecream = 38,
    jellybean = 65,
    potatotornado = 22,
    mashedpotatoes = 24,
    asparagussoup = 24,
    vegstinger = 24,
    bananapop = 22,
    frozenbananadaiquiri = 24,
    bananajuice = 22,
    ceviche = 28,
    salsa = 26,
    pepperpopper = 26,
    californiaroll = 28,
    seafoodgumbo = 34,
    surfnturf = 38,
    lobsterbisque = 42,
    lobsterdinner = 58,
    barnaclepita = 22,
    barnaclesushi = 26,
    barnaclinguine = 28,
    barnaclestuffedfishhead = 32,
    leafloaf = 24,
    leafymeatburger = 28,
    leafymeatsouffle = 34,
    meatysalad = 26,
    shroomcake = 28,
    shroombait = 24,
    sweettea = 24,
    koalefig_trunk = 46,
    figatoni = 26,
    figkabab = 24,
    frognewton = 22,
    bunnystew = 20,
    justeggs = 18,
    veggieomlet = 22,
    talleggs = 38,
    -- 全量大厨沃利专属料理 (14道)
    nightmarepie = 45,
    voltgoatjelly = 75,
    glowberrymousse = 45,
    frogfishbowl = 48,
    dragonchilisalad = 44,
    gazpacho = 38,
    potatosouffle = 38,
    monstertartare = 34,
    freshfruitcrepes = 58,
    bonesoup = 46,
    moqueca = 54,
    -- 新版技能树与角色常见产出
    willow_ember = 28,
    wortox_soul = 16,
    woby_treat = 24,
    wx78_foodbrick = 26,
    wurt_swampitem_lunar = 120,
    wurt_swampitem_shadow = 120,
    winona_remote = 90,
    winona_telebrella = 140,
    winona_storage_robot = 160,
    wortox_souljar = 110,
    wortox_nabbag = 130,
    wortox_reviver = 65,
    wx78_gestalttrapper = 120,
    wx78_scanner_item = 85,
    pocketwatch_parts = 75,

    -- ======================== T3: 洞穴/月岛/海洋/古树进阶 (80 ~ 280) ========================
    fossil_piece = 80,
    fossil_piece_clean = 80,
    moonrocknugget = 90,
    steelwool = 95,
    lightninggoathorn = 95,
    moonglass = 120,
    gelblob_bottle = 120,
    gnarwail_horn = 150,
    wagpunk_bits = 150,
    ancientfruit_nightvision = 150,
    ancientfruit_nightvision_cooked = 150,
    walrus_tusk = 160,
    gestalt_cage = 160,
    thulecite = 180,
    moonglass_charged = 180,
    ancientfruit_gem = 180,
    moonstorm_spark = 200,
    moonstorm_glass = 200,
    moonstorm_static_item = 220,
    security_pulse_cage = 220,
    ancienttree_seed = 260,
    ancienttree_gem_sapling_item = 260,
    ancienttree_nightvision_sapling_item = 240,
    trident = 280,
    wagpunkbits_kit = 320,

    -- ======================== T4: 四季/常规 Boss 与远古装 (300 ~ 1,500) ========================
    goose_feather = 300,
    royal_jelly = 350,
    spiderhat = 380,
    chestupgrade_stacksize = 380,
    hivehat = 450,
    ruins_bat = 450,
    rabbitkingspear = 450,
    security_pulse_cage_full = 480,
    ruinshat = 520,
    armorruins = 580,
    antlionhat = 650,
    bearger_fur = 800,
    malbatross_feather = 800,
    rabbitkinghorn = 800,
    mandrake = 850,
    cookedmandrake = 880,
    mandrakesoup = 950,
    butter = 900,
    eyemaskhat = 900,
    bootleg = 900,
    scraphat = 900,
    iceskaterhat = 950,
    scrap_monoclehat = 1000,
    shieldofterror = 1100,
    deerclops_eyeball = 1200,
    beargerfur_sack = 1400,
    lavae_egg = 1500,

    -- ======================== T5: 裂隙核心材料、位面装与高阶 Boss (350 ~ 4,000) ========================
    lunarplant_husk = 350,
    dreadstone = 400,
    bomb_lunarplant = 420,
    voidcloth = 500,
    purebrilliance = 600,
    horrorfuel = 600,
    coolant = 1200,
    shadowheart = 1500,
    -- 裂隙位面成品装备（严格按原料定价，杜绝套利）
    shovel_lunarplant = 1400,
    wagpunkhat = 1500,
    armorwagpunk = 1600,
    pickaxe_lunarplant = 1600,
    dreadstonehat = 1800,
    voidcloth_umbrella = 1800,
    sword_lunarplant = 1850,
    staff_lunarplant = 1850,
    lunarplanthat = 2000,
    voidcloth_boomerang = 2100,
    voidclothhat = 2100,
    armor_lunarplant = 2200,
    armordreadstone = 2200,
    voidcloth_scythe = 2300,
    armor_lunarplant_husk = 2400,
    armor_voidcloth = 2400,
    shadow_battleaxe = 2800,
    -- 高阶 Boss 战利品
    dragon_scales = 2500,
    vault_pillar_guard_piece_1 = 2500,
    vault_pillar_guard_piece_2 = 2500,
    vault_pillar_guard_piece_3 = 2500,
    atrium_ritual_organ_bat = 3000,
    atrium_ritual_organ_rocky = 3000,
    atrium_ritual_organ_worm = 3000,
    shroom_skin = 3200,
    malbatross_beak = 3500,
    -- 兼容旧第三方成就 Mod 经验豆
    expbean = 2500,

    -- ======================== T6: 顶级战利品 (5,000 ~ 20,000) ========================
    eyeturret_item = 5000,
    thurible = 5500,
    skeletonhat = 6500,
    armorskeleton = 7500,
    minotaurhorn = 8000,
    shadowheart_infused = 8500,
    alterguardianhatshard = 10000,
    opalpreciousgem = 18000,
    lunar_seed = 20000,

    -- ======================== T7: 终局圣物 (80,000) ========================
    alterguardianhat = 80000,
}

-- 动态注册全量玩具 (trinket_1 .. NUM_TRINKETS，新版共 46 种)
local num_trinkets = NUM_TRINKETS or 46
for num = 1, num_trinkets do
    local gold_val = (TUNING ~= nil and TUNING.GOLD_VALUES ~= nil and TUNING.GOLD_VALUES.TRINKETS ~= nil and TUNING.GOLD_VALUES.TRINKETS[num]) or 3
    Constants.WeaponExpTable["trinket_" .. tostring(num)] = math.max(18, gold_val * 8)
end

--- 按规则查询已知物品的基础积分（不读取实体组件，专供显式表、规则匹配与配方原料递归调用）
local function LookupStaticExp(prefab)
    if prefab == nil or type(prefab) ~= "string" then
        return nil
    end

    local direct = Constants.WeaponExpTable[prefab]
    if direct ~= nil then
        return type(direct) == "function" and direct() or direct
    end

    -- 烤熟 / 烘干食物尝试回溯原料名
    local cooked_base = string.match(prefab, "^(.+)_cooked$") or string.match(prefab, "^cooked(.+)$")
    if cooked_base ~= nil and Constants.WeaponExpTable[cooked_base] ~= nil then
        local v = Constants.WeaponExpTable[cooked_base]
        return math.max(1, type(v) == "function" and v() or v)
    end
    local dried_base = string.match(prefab, "^(.+)_dried$")
    if dried_base ~= nil and Constants.WeaponExpTable[dried_base] ~= nil then
        local v = Constants.WeaponExpTable[dried_base]
        return math.max(2, math.floor((type(v) == "function" and v() or v) * 1.2 + 0.5))
    end

    -- 原版通用分类规则
    if string.match(prefab, "^oceanfish_small_%d+_inv$") then
        return 35
    elseif string.match(prefab, "^oceanfish_medium_%d+_inv$") then
        return 65
    elseif string.match(prefab, "mooneye$") then
        return 75
    elseif string.match(prefab, "^wx78module_") then
        return 90
    elseif string.match(prefab, "^pocketwatch_") then
        return 85
    elseif string.match(prefab, "^battlesong_") then
        return 45
    elseif string.match(prefab, "^ghostlyelixir_") then
        return 45
    elseif string.match(prefab, "^slingshotammo_") then
        return 6
    elseif string.match(prefab, "^slingshot_") then
        return 55
    elseif string.match(prefab, "^book_") then
        return 32
    elseif string.match(prefab, "^wall_dreadstone") then
        return 90
    elseif string.match(prefab, "^wall_ruins") then
        return 45
    elseif string.match(prefab, "^wall_moonrock") then
        return 25
    elseif string.match(prefab, "^wall_scrap") then
        return 30
    elseif string.match(prefab, "^wall_.*_item$") then
        return 12
    elseif string.match(prefab, "^winter_ornament_boss_") then
        return 60
    elseif string.match(prefab, "^winter_ornament_") then
        return 15
    elseif string.match(prefab, "^halloween_ornament_") then
        return 15
    elseif string.match(prefab, "^turf_") then
        return 4
    elseif string.match(prefab, "_seeds$") then
        return 8
    end

    return nil
end

--- 对未收录的 Mod 物品 / 未来新版本未知物品进行【三重智能兜底估分】：
--- 1. 配方成本反推（查全局 AllRecipes，单层汇总原料总分 / numtogive × 1.05，彻底杜绝 Mod 合成套利）
--- 2. 实体组件属性估分（武器物理+位面伤害、护甲耐久+位面防御、料理三维数值、宝石/暗影/月亮阵营标签）
--- 3. 堆叠稀缺度保底（40堆叠=3分 / 20堆叠=6分 / 10堆叠=12分 / 不可堆叠=15分），统一封顶 [3, 2500]
local function EstimateModItemExp(prefab, item)
    -- 1. 尝试查全局 AllRecipes 反推合成成本（有配方时以真实成本为准，防止廉价 Mod 装备刷爆分）
    local all_recipes = rawget(_G, "AllRecipes")
    local recipe = all_recipes ~= nil and all_recipes[prefab] or nil
    if recipe ~= nil and recipe.ingredients ~= nil and #recipe.ingredients > 0 then
        local cost_sum = 0
        for _, ing in ipairs(recipe.ingredients) do
            if ing ~= nil and ing.type ~= nil and ing.amount ~= nil and ing.amount > 0 then
                local unit_exp = LookupStaticExp(ing.type) or 4
                cost_sum = cost_sum + unit_exp * ing.amount
            end
        end
        local out_cnt = math.max(1, recipe.numtogive or 1)
        if cost_sum > 0 then
            local per_item = math.floor((cost_sum / out_cnt) * 1.05 + 0.5)
            return math.max(3, math.min(2500, per_item))
        end
    end

    -- 2. 无配方（如 Mod 掉落物、Boss 装备、Mod 料理等）：按实体真实组件属性智能估分
    local score = 0
    if item ~= nil and item.components ~= nil then
        -- 武器（物理伤害 + 位面伤害）
        local weapon = item.components.weapon
        if weapon ~= nil then
            local dmg = type(weapon.damage) == "number" and weapon.damage or 34
            local planar = 0
            if item.components.planardamage ~= nil and item.components.planardamage.GetBaseDamage ~= nil then
                planar = item.components.planardamage:GetBaseDamage() or 0
            end
            local eff = math.max(0, dmg) + math.max(0, planar) * 3.0
            if eff <= 40 then
                score = math.max(score, math.floor(eff * 0.55))
            elseif eff <= 80 then
                score = math.max(score, math.floor(22 + (eff - 40) * 2.2))
            else
                score = math.max(score, math.floor(110 + (eff - 80) * 4.5))
            end
        end

        -- 护甲（耐久、减伤率、位面防御）
        local armor = item.components.armor
        if armor ~= nil then
            local maxcond = armor.maxcondition or 300
            local absorb = armor.absorb_percent or 0.6
            local pdef = 0
            if item.components.planardefense ~= nil and item.components.planardefense.GetBaseDefense ~= nil then
                pdef = item.components.planardefense:GetBaseDefense() or 0
            end
            local a_score = math.floor((maxcond / 45) * (0.5 + absorb) + pdef * 28)
            score = math.max(score, a_score)
        end

        -- 食物 / 料理（血量 + 饥饿 + 理智三维）
        local edible = item.components.edible
        if edible ~= nil then
            local h = math.max(0, edible.healthvalue or 0)
            local hu = math.max(0, edible.hungervalue or 0)
            local sa = math.max(0, edible.sanityvalue or 0)
            local f_score = math.floor(h * 0.7 + hu * 0.25 + sa * 0.6)
            if item.HasTag ~= nil and item:HasTag("preparedfood") then
                f_score = math.max(18, f_score + 10)
            end
            score = math.max(score, f_score)
        end

        -- 特殊稀有标签保底
        if item.HasTag ~= nil then
            if item:HasTag("gem") then
                score = math.max(score, 35)
            end
            if item:HasTag("lunar_aligned") or item:HasTag("shadow_aligned") or item.components.shadowlevel ~= nil then
                score = math.max(score, 120)
            end
            if item.components.equippable ~= nil or item.components.tool ~= nil then
                score = math.max(score, 18)
            end
        end

        -- 3. 纯未知 Mod 材料/杂物按堆叠上限区分稀缺度保底（自适应兼容倍率堆叠与全999堆叠 Mod）
        if score < 3 then
            local stack = item.components.stackable
            if stack == nil then
                score = 15
            else
                local maxsz = stack.maxsize or 40
                local large_lim = (TUNING ~= nil and TUNING.STACK_SIZE_LARGEITEM) or 10
                local med_lim = (TUNING ~= nil and TUNING.STACK_SIZE_MEDITEM) or 20
                local small_lim = (TUNING ~= nil and TUNING.STACK_SIZE_SMALLITEM) or 40
                if large_lim >= small_lim then
                    -- 房间开了“全物品统一 99/999 堆叠”类 Mod，无法靠堆叠区分大小项，给体面折中保底
                    score = 5
                elseif maxsz <= large_lim then
                    score = 12
                elseif maxsz <= med_lim then
                    score = 6
                else
                    score = 3
                end
            end
        end
    else
        -- 仅传入 prefab 字符串（无实体上下文时）按命名模式合理保底
        if string.match(prefab, "hat$") or string.match(prefab, "^armor") then
            score = 18
        elseif string.match(prefab, "staff$") or string.match(prefab, "amulet$") then
            score = 45
        elseif string.match(prefab, "gem$") then
            score = 35
        else
            score = 3
        end
    end

    return math.max(3, math.min(2500, math.floor(score + 0.5)))
end

--- 查询任意物品（原版 + 任意 Mod 物品）的基础积分
function Constants.GetItemBaseExp(prefab, item)
    if prefab == nil or type(prefab) ~= "string" then
        return 3
    end
    local known = LookupStaticExp(prefab)
    if known ~= nil then
        return known
    end
    return EstimateModItemExp(prefab, item)
end

--- 批量投喂幸运暴击结算（15% 猪猪大喜 ×1.5，3% 天降猪福 ×2.0，整组逐件摇奖平滑汇总）
function Constants.RollFeedExp(base_exp, count, exp_rate)
    count = math.max(1, math.floor(count or 1))
    exp_rate = exp_rate or 1.0
    local total = 0
    local big_crits = 0
    local small_crits = 0

    for _ = 1, count do
        local r = math.random()
        local mult = 1.0
        if r < 0.03 then
            mult = 2.0
            big_crits = big_crits + 1
        elseif r < 0.18 then
            mult = 1.5
            small_crits = small_crits + 1
        end
        total = total + base_exp * mult
    end

    local final_exp = math.max(1, math.floor(total * exp_rate + 0.5))
    return final_exp, big_crits, small_crits
end

--- 禁止喂食列表（仅排除猪猪杖自身，世界唯一物统一由原版 irreplaceable 标签拦截，其余一切物品皆可投喂）
Constants.FeedForbidPrefabs = {
    senhai = true,
}

--- 自动拾取屏蔽表（完整更新至 2026 裂隙/技能树版本，防误捡队友装备、钥匙、容器、建筑套件）
Constants.PickUpForbidPrefabs = {
    senhai = true,
    gift = true,
    bundle = true,
    redpouch = true,
    redpouch_yotr = true,
    spear = true,
    spear_wathgrithr = true,
    torch = true,
    axe = true,
    goldenaxe = true,
    pickaxe = true,
    goldenpickaxe = true,
    pickaxe_lunarplant = true,
    shovel = true,
    goldenshovel = true,
    shovel_lunarplant = true,
    hammer = true,
    multitool_axe_pickaxe = true,
    pitchfork = true,
    goldenpitchfork = true,
    razor = true,
    featherpencil = true,
    fishingrod = true,
    oceanfishingrod = true,
    panflute = true,
    lantern = true,
    pumpkin_lantern = true,
    brush = true,
    farm_hoe = true,
    golden_farm_hoe = true,
    wateringcan = true,
    premiumwateringcan = true,
    tillweedsalve = true,
    seedpouch = true,
    compostingbin = true,
    plantregistryhat = true,
    nutrientsgoggleshat = true,
    trophyscale_oversizedveggies = true,
    fruitfly = true,
    lordfruitfly = true,
    friendlyfruitfly = true,
    fruitflyfruit = true,
    farm_soil_debris = true,
    soil_amender = true,
    soil_amender_fermented = true,
    compost = true,
    compostwrap = true,
    fertilizer = true,
    bugnet = true,
    trap = true,
    birdtrap = true,
    chester_eyebone = true,
    hutch_fishbowl = true,
    glommerflower = true,
    lavae_egg = true,
    lavae_cocoon = true,
    glommerfuel = true,
    glommerwings = true,
    horn = true,
    heatrock = true,
    bedroll_straw = true,
    bedroll_furry = true,
    featherfan = true,
    tentaclespike = true,
    batbat = true,
    nightsword = true,
    ruins_bat = true,
    glasscutter = true,
    wetgoop = true,
    spoiled_food = true,
    sketch = true,
    tacklesketch = true,
    blueprint = true,
    amulet = true,
    bernie_inactive = true,
    lighter = true,
    abigail_flower = true,
    lucy = true,
    reskin_tool = true,
    terrarium = true,
    raincoat = true,
    sweatervest = true,
    reflectivevest = true,
    hawaiianshirt = true,
    beargervest = true,
    cane = true,
    mandrake = true,
    cookedmandrake = true,
    mandrakesoup = true,
    cookbook = true,
    fishingnet = true,
    mast_item = true,
    mast_malbatross_item = true,
    malbatross_feathered_weave = true,
    oar = true,
    oar_driftwood = true,
    oar_monkey = true,
    yotd_oar = true,
    miniflare = true,
    megaflare = true,
    saltbox = true,
    saddlehorn = true,
    saddle_basic = true,
    saddle_war = true,
    saddle_race = true,
    saddle_wathgrithr = true,
    reviver = true,
    diviningrod = true,
    grass_umbrella = true,
    umbrella = true,
    voidcloth_umbrella = true,
    waterballoon = true,
    compass = true,
    onemanband = true,
    mapscroll = true,
    waxwelljournal = true,
    thurible = true,
    trap_teeth = true,
    trap_bramble = true,
    trap_starfish = true,
    beemine = true,
    boomerang = true,
    voidcloth_boomerang = true,
    trap_teeth_maxwell = true,
    beemine_maxwell = true,
    rock_avocado_fruit = true,
    rock_avocado_fruit_sprout = true,
    moonrockseed = true,
    bullkelp_beachedroot = true,
    beef_bell = true,
    moonrockidol = true,
    tacklecontainer = true,
    supertacklecontainer = true,
    -- 2022–2026 新版本重要物品防误捡
    atrium_key = true,
    klaussackkey = true,
    shadowheart = true,
    shadowheart_infused = true,
    hermit_pearl = true,
    hermit_cracked_pearl = true,
    chestupgrade_stacksize = true,
    beargerfur_sack = true,
    wortox_souljar = true,
    wortox_nabbag = true,
    wortox_reviver = true,
    winona_remote = true,
    winona_telebrella = true,
    winona_storage_robot = true,
    wx78_scanner_item = true,
    wx78_moduleremover = true,
    wx78_gestalttrapper = true,
    wx78_drone_zap_remote = true,
    sword_lunarplant = true,
    staff_lunarplant = true,
    voidcloth_scythe = true,
    shadow_battleaxe = true,
    wathgrithr_shield = true,
    shieldofterror = true,
    rabbitkinghorn = true,
    rabbitkingspear = true,
    bootleg = true,
    cursed_monkey_token = true,
    ancienttree_seed = true,
    lunar_seed = true,
    eyeturret_item = true,
    moon_altar_crown = true,
    security_pulse_cage = true,
    security_pulse_cage_full = true,
    gestalt_cage = true,
    gestalt_cage_filled1 = true,
    gestalt_cage_filled2 = true,
    gestalt_cage_filled3 = true,
    wagpunkbits_kit = true,
    voidcloth_kit = true,
    lunarplant_kit = true,
    elixir_container = true,
    battlesong_container = true,
    slingshotammo_container = true,
    slingshotmodkit = true,
    wolfgang_whistle = true,
    charlierose = true,
    scrapbook_page = true,
    scrapbook_page_special = true,
}

Constants.PickUpForbidPattern = {
    "staff",
    "_tacklesketch",
    "_sketch",
    "deer_antler",
    "blowdart_",
    ".*hat$",
    "^armor.*",
    "trunkvest_",
    "oceanfishingbobber_",
    "_blueprint",
    "archive_lockbox",
    "container",
    "^book_",
    "^pocketwatch_",
    "^slingshot",
    "^battlesong_",
    "^winona_.*_item$",
    "^wx78module_",
    "^wagstaff_tool_",
    "^wagstaff_item_",
    "^chesspiece_",
    "_kit$",
    "^mapscroll_",
    "^moon_altar_",
}

Constants.PickUpCanNotTags = {
    "FX",
    "INLIMBO",
    "NOCLICK",
    "knockbackdelayinteraction",
    "catchable",
    "fire",
    "minesprung",
    "mineactive",
    "spider",
    "tool",
    "weapon",
    "light",
    "heavy",
    "irreplaceable",
    "backpack",
    "trap",
    "itemmimic",
}

--- Lv.20+ 自动采摘安全白名单（已收录新版本香蕉丛、猴尾草、石果、海带、古树果实等，避开扎手植物）
Constants.PickPrefabs = {
    sapling = true,
    sapling_moon = true,
    berrybush = true,
    berrybush2 = true,
    berrybush_juicy = true,
    grass = true,
    reeds = true,
    monkeytail = true,
    bananabush = true,
    rock_avocado_bush = true,
    bullkelp_plant = true,
    wormlight_plant = true,
    flower_cave = true,
    flower_cave_double = true,
    flower_cave_triple = true,
    stalker_bulb = true,
    stalker_bulb_double = true,
    carrot_planted = true,
    cave_banana_tree = true,
    cave_fern = true,
    lichen = true,
    mandrake_planted = true,
    weed_forgetmelots = true,
    weed_tillweed = true,
    ancienttree_gem = true,
    ancienttree_nightvision = true,
}

--- 9 只自制方向 2 猪猪灵召唤伙伴权重与定位表
Constants.BuddyRoster = {
    { kind = "spider",         weight = 24, role = "balanced" },
    { kind = "spider_hider",   weight = 14, role = "tank"     },
    { kind = "spider_spitter", weight = 18, role = "ranged"   },
    { kind = "spider_warrior", weight = 16, role = "fighter"  },
    { kind = "spider_healer",  weight = 14, role = "healer"   },
    { kind = "spider_dropper", weight = 14, role = "poison"   },
    { kind = "hound",          weight = 18, role = "speed"    },
    { kind = "icehound",       weight = 14, role = "frost"    },
    { kind = "tallbird",       weight = 14, role = "aoe"      },
}

local total_w = 0
for _, entry in ipairs(Constants.BuddyRoster) do
    total_w = total_w + entry.weight
end
Constants.BuddyTotalWeight = total_w

function Constants.PickRandomBuddyKind(existing_kinds)
    -- 优先尽量避免重复召唤同一种，让猪猪灵小队更热闹多样
    local candidates = {}
    local cand_w = 0
    for _, entry in ipairs(Constants.BuddyRoster) do
        if existing_kinds == nil or not existing_kinds[entry.kind] then
            table.insert(candidates, entry)
            cand_w = cand_w + entry.weight
        end
    end
    if #candidates == 0 then
        candidates = Constants.BuddyRoster
        cand_w = Constants.BuddyTotalWeight
    end
    local roll = math.random() * cand_w
    local acc = 0
    for _, entry in ipairs(candidates) do
        acc = acc + entry.weight
        if roll <= acc then
            return entry.kind
        end
    end
    return candidates[1].kind
end

return Constants
