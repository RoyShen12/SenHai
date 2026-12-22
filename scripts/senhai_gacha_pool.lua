-- 自动生成的《饥荒：联机版》全图鉴合法道具分级奖池（配合猪猪杖吃一切！）
-- 覆盖最新全版本共计 652 种安全可生成道具 + 七色魔豆 + 猪猪币暴击，按白/蓝/紫/金 4 品质分级。
local M = {}

M.TIERS = {
    [1] = { id = 1, key = "common",    name_zh = "普通", name_en = "Common",    weight = 50, color = { 0.94, 0.92, 0.86, 1 }, pigs = { 1, 2, 3 } },
    [2] = { id = 2, key = "rare",      name_zh = "稀有", name_en = "Rare",      weight = 31, color = { 0.35, 0.72, 1.00, 1 }, pigs = { 2, 3 } },
    [3] = { id = 3, key = "epic",      name_zh = "史诗", name_en = "Epic",      weight = 14, color = { 0.78, 0.45, 1.00, 1 }, pigs = { 4, 5 } },
    [4] = { id = 4, key = "legendary", name_zh = "传说", name_en = "Legendary", weight = 5,  color = { 1.00, 0.82, 0.22, 1 }, pigs = { 6 } },
}

-- 部分原版道具贴图名与 prefab 名不同的映射，确保弹窗 100% 精准显示高清物品图标
M.TEX_OVERRIDES = {
    heatrock = "heat_rock3.tex",
    onion = "quagmire_onion.tex",
    onion_cooked = "quagmire_onion_cooked.tex",
    redlantern = "redlantern_lit.tex",
    rock_avocado_fruit = "rock_avocado_fruit_rockhard.tex",
    shadow_battleaxe = "shadow_battleaxe_l1.tex",
    tomato = "quagmire_tomato.tex",
    tomato_cooked = "quagmire_tomato_cooked.tex",
}

M.POOL = {
    [1] = {
        "acorn", "acorn_cooked", "armorgrass", "asparagus", "asparagus_cooked", "asparagus_seeds", "axe", "bandage_butterflywings",
        "barnacle", "barnacle_cooked", "bathbomb", "batnose", "batnose_cooked", "batwing", "batwing_cooked", "beardhair",
        "beargervest", "bedroll_furry", "bedroll_straw", "beefalofeed", "beefalowool", "beemine", "beeswax", "beeswax_spray",
        "berries", "berries_cooked", "berries_juicy", "berries_juicy_cooked", "berrysauce", "bibingka", "bird_egg", "bird_egg_cooked",
        "birdtrap", "blue_cap", "blue_cap_cooked", "boards", "boatpatch", "boatpatch_kelp", "boneshard", "bugnet",
        "bullkelp_root", "bundlewrap", "butterflywings", "cabbagerolls", "cactus_flower", "cactus_meat", "cactus_meat_cooked", "carrot",
        "carrot_cooked", "carrot_seeds", "cave_banana", "cave_banana_cooked", "charcoal", "chum", "compass", "compost",
        "compostwrap", "cookbook", "cookedmeat", "cookedmonstermeat", "cookedsmallmeat", "coontail", "corn", "corn_cooked",
        "corn_seeds", "crumbs", "cutgrass", "cutless", "cutlichen", "cutreeds", "cutstone", "decor_centerpiece",
        "decor_flowervase", "decor_lamp", "decor_pictureframe", "decor_portraitframe", "desiccant", "desiccantboosted", "dragonfruit", "dragonfruit_cooked",
        "dragonfruit_seeds", "driftwood_log", "drumstick", "drumstick_cooked", "dumbbell", "durian", "durian_cooked", "durian_seeds",
        "dustmeringue", "eel", "eel_cooked", "eggplant", "eggplant_cooked", "eggplant_seeds", "farm_hoe", "feather_canary",
        "feather_crow", "feather_robin", "feather_robin_winter", "featherfan", "featherpencil", "fertilizer", "festivefish", "fig",
        "fig_cooked", "firecrackers", "fireflies", "firenettles", "firenettles_dried", "firepen", "fishingrod", "fishmeat",
        "fishmeat_cooked", "fishmeat_dried", "fishmeat_small", "fishmeat_small_cooked", "fishmeat_small_dried", "flint", "flotationcushion", "flowerhat",
        "foliage", "foliage_dried", "forgetmelots", "forgetmelots_dried", "froglegs", "froglegs_cooked", "fumarole_farm_hoe", "fumaroleaxe",
        "fumarolehammer", "fumarolepickaxe", "fumaroleshovel", "furtuft", "garlic", "garlic_cooked", "garlic_seeds", "ghostflower",
        "giftwrap", "glommerfuel", "glommerwings", "goatmilk", "golden_farm_hoe", "goldenaxe", "goldenpickaxe", "goldenpitchfork",
        "goldenshovel", "goldnugget", "grass_umbrella", "gravy", "green_cap", "green_cap_cooked", "gunpowder", "halloweenpotion_bravery_large",
        "halloweenpotion_bravery_small", "halloweenpotion_embers", "halloweenpotion_health_large", "halloweenpotion_health_small", "halloweenpotion_moon", "halloweenpotion_sanity_large", "halloweenpotion_sanity_small", "halloweenpotion_sparks",
        "hammer", "hawaiianshirt", "healingsalve", "healingsalve_fumarole", "hermitcrabtea_firenettles", "hermitcrabtea_foliage", "hermitcrabtea_forgetmelots", "hermitcrabtea_moon_tree_blossom",
        "hermitcrabtea_petals", "hermitcrabtea_petals_evil", "hermitcrabtea_succulent_picked", "hermitcrabtea_tillweed", "honey", "honeycomb", "houndstooth", "houndstooth_blowpipe",
        "ice", "ipecacsyrup", "kelp", "kelp_cooked", "kelp_dried", "kelphat", "lantern", "latkes",
        "leif_idol", "lightbulb", "livinglog", "livingtree_root", "log", "lucky_goldnugget", "lureplantbulb", "lutefisk",
        "manrabbit_tail", "marble", "marblebean", "meat", "meat_dried", "meatballs", "megaflare", "miniboatlantern",
        "minifan", "miniflare", "mitegland", "mitegland_cooked", "monstermeat", "monstermeat_dried", "moon_cap", "moon_cap_cooked",
        "moon_tree_blossom", "moon_tree_blossom_dried", "moonbutterflywings", "moonglassaxe", "moonrockidol", "mosquitobomb", "mosquitofertilizer", "mosquitomermsalve",
        "mosquitomusk", "mosquitosack", "mulleddrink", "multitool_axe_pickaxe", "mutator_dropper", "mutator_healer", "mutator_hider", "mutator_moon",
        "mutator_spitter", "mutator_warrior", "mutator_water", "nightmare_timepiece", "nightmarefuel", "nitre", "nonslipgrit", "nonslipgritboosted",
        "oar", "oar_driftwood", "oar_monkey", "oceanfishingrod", "onemanband", "onion", "onion_cooked", "onion_seeds",
        "palmcone_scale", "palmcone_seed", "panettone", "papyrus", "pavlova", "pepper", "pepper_cooked", "pepper_seeds",
        "petals", "petals_dried", "petals_evil", "petals_evil_dried", "pickaxe", "pickledherring", "pig_coin", "pig_token",
        "pigskin", "pinecone", "pitchfork", "plantmeat", "plantmeat_cooked", "pocket_scale", "polishcookie", "pomegranate",
        "pomegranate_cooked", "pomegranate_seeds", "pondeel", "pondfish", "poop", "potato", "potato_cooked", "potato_seeds",
        "powcake", "premiumwateringcan", "pumpkin", "pumpkin_bomb", "pumpkin_cooked", "pumpkin_seeds", "pumpkincarver1", "pumpkincarver2",
        "pumpkincarver3", "pumpkinpie", "raincoat", "razor", "record", "red_cap", "red_cap_cooked", "redlantern",
        "refined_dust", "reflectivevest", "roastturkey", "rock_avocado_fruit", "rock_avocado_fruit_ripe", "rock_avocado_fruit_ripe_cooked", "rock_avocado_fruit_sprout", "rocks",
        "rope", "saltrock", "seeds", "seeds_cooked", "sewing_tape", "shovel", "silk", "sleepbomb",
        "slurtle_shellpieces", "slurtleslime", "smallmeat", "smallmeat_dried", "soil_amender", "soil_amender_fermented", "spear", "spice_chili",
        "spice_garlic", "spice_salt", "spice_sugar", "spiderden_bedazzler", "spidergland", "spore_medium", "spore_small", "spore_tall",
        "stinger", "strawhat", "stuffing", "succulent_picked", "succulent_picked_dried", "sweatervest", "sweetpotato", "tallbirdegg",
        "tallbirdegg_cooked", "tallbirdegg_cracked", "tamales", "thulecite_pieces", "thulecitebugnet", "tillweed", "tillweed_dried", "tillweedsalve",
        "tomato", "tomato_cooked", "tomato_seeds", "torch", "tourtiere", "townportaltalisman", "trap", "trap_bramble",
        "trap_fumarole", "trap_teeth", "treegrowthsolution", "trunkvest_summer", "trunkvest_winter", "twiggy_nut", "twigs", "umbrella",
        "walking_stick", "waterballoon", "wateringcan", "watermelon", "watermelon_cooked", "watermelon_seeds", "waterplant_bomb", "waterplant_planter",
        "winter_food1", "winter_food10", "winter_food2", "winter_food3", "winter_food4", "winter_food5", "winter_food6", "winter_food7",
        "winter_food8", "winter_food9", "wintersfeastfuel", "witchbroom", "wobster_sheller_dead", "wobster_sheller_dead_cooked", "wormlight_lesser",
    },
    [2] = {
        "amulet", "armor_bramble", "armor_carrotlure", "armor_rocky", "armor_sanity", "armormarble", "armorslurper", "armorwood",
        "asparagussoup", "baconeggs", "bananajuice", "bananapop", "bandage", "barnaclepita", "barnaclestuffedfishhead", "barnaclesushi",
        "barnaclinguine", "batbat", "batnosehat", "beefalohat", "beefalotreat", "beehat", "blowdart_fire", "blowdart_pipe",
        "blowdart_sleep", "blowdart_yellow", "blue_mushroomhat", "blueamulet", "bluegem", "bonesoup", "bonestew", "boomerang",
        "bunnystew", "bushhat", "butterflymuffin", "californiaroll", "catcoonhat", "ceviche", "cookiecutterhat", "cookiecuttershell",
        "deserthat", "dragonbodyhat", "dragonchilisalad", "dragonheadhat", "dragonpie", "dragontailhat", "earmuffshat", "featherhat",
        "figatoni", "figkabab", "firestaff", "fishsticks", "fishtacos", "flowersalad", "footballhat", "fossil_piece",
        "frogfishbowl", "frogglebunwich", "frognewton", "frozenbananadaiquiri", "fruitmedley", "gazpacho", "gears", "ghostflowerhat",
        "glowberrymousse", "goggleshat", "green_mushroomhat", "guacamole", "hambat", "healingsalve_acid", "heatrock", "honeyham",
        "honeynuggets", "horn", "hotchili", "icecream", "icehat", "icestaff", "jammypreserves", "justeggs",
        "kabobs", "koalefig_trunk", "leafloaf", "leafymeatburger", "leafymeatsouffle", "lifeinjector", "lobsterbisque", "lobsterdinner",
        "mashedpotatoes", "meatysalad", "mermarmorhat", "mermarmorupgradedhat", "mermhat", "milkywhites", "minerhat", "molehat",
        "monkey_mediumhat", "monkey_smallhat", "monsterlasagna", "monstertartare", "moon_mushroomhat", "moonstorm_goggleshat", "moqueca", "nightmarepie",
        "nightstick", "nightsword", "nutrientsgoggleshat", "pepperpopper", "perogies", "phlegm", "plantregistryhat", "polly_rogershat",
        "potatosouffle", "potatotornado", "pumpkincookie", "pumpkinhat", "purplegem", "rabbithat", "rainhat", "ratatouille",
        "red_mushroomhat", "redgem", "reviver", "salsa", "salty_doghat", "seafoodgumbo", "shroombait", "shroomcake",
        "slurper_pelt", "spear_wathgrithr", "spidereggsack", "stuffedeggplant", "surfnturf", "sweettea", "taffy", "talleggs",
        "tentaclespike", "tentaclespots", "tophat", "trailmix", "transistor", "trinket_1", "trinket_17", "trinket_22",
        "trinket_37", "trinket_4", "trinket_6", "trunk_cooked", "trunk_summer", "trunk_winter", "turkeydinner", "unagi",
        "veggieomlet", "vegstinger", "waffles", "watermelonhat", "watermelonicle", "wathgrithrhat", "waxpaper", "whip",
        "winterhat", "woodcarvedhat", "wormlight",
    },
    [3] = {
        "ancientfruit_gem", "ancientfruit_nightvision", "ancientfruit_nightvision_cooked", "ancienttree_seed", "armorsnurtleshell", "bluemooneye", "butter", "cane",
        "chestupgrade_stacksize", "dreadstone", "freshfruitcrepes", "gelblob_bottle", "glasscutter", "gnarwail_horn", "greenamulet", "greengem",
        "greenmooneye", "horrorfuel", "jellybean", "lightninggoathorn", "lunarplant_husk", "moonglass", "moonglass_charged", "moonrocknugget",
        "moonstorm_spark", "orangeamulet", "orangegem", "orangemooneye", "panflute", "purebrilliance", "purpleamulet", "purplemooneye",
        "redmooneye", "slurtlehat", "staff_tornado", "steelwool", "telestaff", "thulecite", "trident", "voidcloth",
        "voltgoatjelly", "wagpunk_bits", "walrus_tusk", "walrushat", "wathgrithr_improvedhat", "wathgrithr_shield", "yellowamulet", "yellowgem",
        "yellowmooneye",
    },
    [4] = {
        "alterguardianhatshard", "antlionhat", "armor_lunarplant", "armor_lunarplant_husk", "armor_voidcloth", "armordragonfly", "armordreadstone", "armorruins",
        "armorskeleton", "armorwagpunk", "bearger_fur", "beargerfur_sack", "bomb_lunarplant", "bootleg", "cookedmandrake", "coolant",
        "deerclops_eyeball", "dragon_scales", "dreadstonehat", "eyebrellahat", "eyemaskhat", "goose_feather", "greenstaff", "hivehat",
        "iceskaterhat", "krampus_sack", "lunarplanthat", "malbatross_beak", "malbatross_feather", "mandrake", "mandrakesoup", "minotaurhorn",
        "opalpreciousgem", "opalstaff", "orangestaff", "pickaxe_lunarplant", "rabbitkinghorn", "royal_jelly", "ruins_bat", "ruinshat",
        "scrap_monoclehat", "scraphat", "senhai_bean_blue", "senhai_bean_green", "senhai_bean_orange", "senhai_bean_pink", "senhai_bean_purple", "senhai_bean_red",
        "senhai_bean_yellow", "senhai_coin", "shadow_battleaxe", "shadowheart", "shieldofterror", "shovel_lunarplant", "shroom_skin", "skeletonhat",
        "spiderhat", "staff_lunarplant", "sword_lunarplant", "voidcloth_boomerang", "voidcloth_scythe", "voidcloth_umbrella", "voidclothhat", "wagpunkhat",
        "yellowstaff",
    },
}

function M.GetTexName(prefab)
    if type(prefab) ~= "string" then
        return "senhai_coin.tex"
    end
    return M.TEX_OVERRIDES[prefab] or (prefab .. ".tex")
end

-- 抽中后根据品质与物品是否可堆叠决定实用掉落数量（基础素材给一小把更爽，装备/Boss件固定 1 个，传说猪猪币暴击给 10 枚！）
function M.RollReward(min_tier)
    min_tier = min_tier or 1
    local total_w = 0
    for t = min_tier, 4 do
        total_w = total_w + M.TIERS[t].weight
    end
    local r = math.random() * total_w
    local chosen_tier = min_tier
    local acc = 0
    for t = min_tier, 4 do
        acc = acc + M.TIERS[t].weight
        if r <= acc then
            chosen_tier = t
            break
        end
    end
    local list = M.POOL[chosen_tier]
    local prefab = list[math.random(#list)]
    local count = 1
    if prefab == "senhai_coin" then
        count = 10
    elseif chosen_tier == 1 then
        count = math.random(2, 5)
    elseif chosen_tier == 2 then
        count = math.random(1, 3)
    end
    -- 为三列滚轴生成与品质完全契合的 3 只平面奇魔猪头像编号（1白 2发芽 3围巾 4墨镜 5天使 6纯金皇冠）
    local r1, r2, r3
    if chosen_tier == 4 then
        r1, r2, r3 = 6, 6, 6
    elseif chosen_tier == 3 then
        local p = (math.random() < 0.5) and 4 or 5
        r1, r2, r3 = p, p, p
    elseif chosen_tier == 2 then
        local p = (math.random() < 0.5) and 2 or 3
        r1, r2, r3 = p, p, p
    else
        r1 = math.random(1, 3)
        r2 = math.random(1, 3)
        r3 = math.random(1, 3)
        if r1 == r2 and r2 == r3 and r1 ~= 1 then
            r3 = 1
        end
    end
    return chosen_tier, prefab, count, { r1, r2, r3 }
end

return M
