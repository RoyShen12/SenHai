-- 注册猪猪头套与猪猪 T 恤的 4 款附加原生免费皮肤预制体（森系发芽 / 墨镜大佬）
local GearSkins = require("senhai_gear_skins")

local prefs = {}
local ordered = {
    "senhai_hat_forest",
    "senhai_hat_boss",
    "senhai_shirt_forest",
    "senhai_shirt_boss",
}

for _, skin_name in ipairs(ordered) do
    local def = GearSkins.SKINS[skin_name]
    rawset(_G, def.base .. "_clear_fn", GearSkins.ClearSkin)
    local skin_assets = {
        Asset("ANIM", "anim/" .. def.build .. ".zip"),
        Asset("ATLAS", "images/inventoryimages/" .. def.img .. ".xml"),
        Asset("IMAGE", "images/inventoryimages/" .. def.img .. ".tex"),
    }
    table.insert(prefs, CreatePrefabSkin(skin_name, {
        base_prefab = def.base,
        type = "item",
        assets = skin_assets,
        build_name_override = def.build,
        rarity = def.rarity or "Loyal",
        init_fn = function(inst)
            GearSkins.ApplySkin(inst, skin_name)
        end,
        clear_fn = function(inst)
            GearSkins.ClearSkin(inst)
        end,
        skin_tags = { "CRAFTABLE", "SENHAI" },
    }))
end

return unpack(prefs)
