-- 猪猪头套与猪猪 T 恤原生免费皮肤系统（支持制作栏选皮 + 清洁扫把 reskin_tool 原地无损换皮）
-- 默认外观为「暖冬毛球（方案 I）」，附加皮肤为「森系发芽（方案 G）」与「墨镜大佬（方案 H）」。
-- 所有等级、积分、耐久在换皮与存读档时 100% 保留不丢失。

local I18N = require("senhai_i18n")

local M = {}

M.SKINS = {
    senhai_hat_forest = {
        base = "senhai_hat",
        build = "senhai_hat_forest",
        img = "senhai_hat_forest",
        fullhelm = false,
        name_zh = "森系发芽 · 猪猪头套",
        name_en = "Sprout Forest · Piggy Hood",
        item_name_zh = "森系发芽猪猪头套",
        item_name_en = "Sprout Piggy Hood",
        desc_zh = "头顶冒出翠绿嫩芽与小红浆果的软萌奇魔猪兜帽。",
        desc_en = "A fluffy Kimoju hood sprouted with tiny green leaves and red berries.",
        rarity = "Loyal",
    },
    senhai_hat_boss = {
        base = "senhai_hat",
        build = "senhai_hat_boss",
        img = "senhai_hat_boss",
        fullhelm = true,
        name_zh = "墨镜大佬 · 猪猪头套",
        name_en = "Boss Shades · Piggy Mask",
        item_name_zh = "墨镜大佬猪猪头套",
        item_name_en = "Boss Piggy Head",
        desc_zh = "黄框酷墨镜加浓黑挑眉，戴上瞬间化身全场最拽的奇魔猪大佬。",
        desc_en = "Full-head Kimoju mask with bold yellow shades and smug brows.",
        rarity = "Loyal",
    },
    senhai_shirt_forest = {
        base = "senhai_shirt",
        build = "senhai_shirt_forest",
        img = "senhai_shirt_forest",
        name_zh = "森系发芽 · 猪猪 T 恤",
        name_en = "Sprout Forest · Piggy Tee",
        item_name_zh = "森系发芽猪猪 T 恤",
        item_name_en = "Sprout Piggy Tee",
        desc_zh = "复古鼠尾草绿短袖 T 恤，胸口印着捧小红果的发芽奇魔猪。",
        desc_en = "Vintage sage-green tee with a berry-holding sprouted Kimoju.",
        rarity = "Loyal",
    },
    senhai_shirt_boss = {
        base = "senhai_shirt",
        build = "senhai_shirt_boss",
        img = "senhai_shirt_boss",
        name_zh = "墨镜大佬 · 猪猪 T 恤",
        name_en = "Boss Shades · Piggy Tee",
        item_name_zh = "墨镜大佬猪猪 T 恤",
        item_name_en = "Boss Piggy Tee",
        desc_zh = "奶油白拼红黑条纹下摆潮 T，胸前墨镜抱胸奇魔猪气场全开。",
        desc_en = "Cream-and-crimson striped street tee featuring a shaded Kimoju boss.",
        rarity = "Loyal",
    },
}

M.BASE_INFO = {
    senhai_hat = {
        build = "senhai_hat",
        img = "senhai_hat",
        fullhelm = false,
        base_skin_name_zh = "暖冬毛球（默认）",
        base_skin_name_en = "Cozy Pom-Pom (Default)",
        item_name_zh = "猪猪头套",
        item_name_en = "Piggy Hood",
    },
    senhai_shirt = {
        build = "senhai_shirt",
        img = "senhai_shirt",
        base_skin_name_zh = "暖冬格纹（默认）",
        base_skin_name_en = "Winter Plaid (Default)",
        item_name_zh = "猪猪 T 恤",
        item_name_en = "Piggy T-Shirt",
    },
}

function M.GetSkinDef(inst)
    if inst ~= nil then
        local sn = inst.skinname
        if sn ~= nil and M.SKINS[sn] ~= nil then
            return M.SKINS[sn]
        end
    end
    return nil
end

function M.GetBuild(inst, default_build)
    local def = M.GetSkinDef(inst)
    if def ~= nil then
        return def.build
    end
    return default_build or (inst ~= nil and inst.prefab) or ""
end

function M.IsFullHelm(inst)
    local def = M.GetSkinDef(inst)
    if def ~= nil then
        return def.fullhelm == true
    end
    return false
end

function M.GetBaseDisplayName(inst)
    local is_zh = I18N.IsChinese()
    local def = M.GetSkinDef(inst)
    if def ~= nil then
        return is_zh and def.item_name_zh or def.item_name_en
    end
    local binfo = inst ~= nil and M.BASE_INFO[inst.prefab] or nil
    if binfo ~= nil then
        return is_zh and binfo.item_name_zh or binfo.item_name_en
    end
    return inst ~= nil and inst.prefab or ""
end

function M.ApplySkin(inst, skin_name)
    if inst == nil or not inst:IsValid() then
        return
    end
    local def = skin_name ~= nil and M.SKINS[skin_name] or nil
    local base = inst.prefab
    local binfo = M.BASE_INFO[base]
    if binfo == nil then
        return
    end

    local build = def ~= nil and def.build or binfo.build
    local img = def ~= nil and def.img or binfo.img

    if def == nil then
        inst.skinname = nil
        inst.skin_build_name = nil
        inst._skin_build_name = nil
    else
        inst.skinname = skin_name
    end

    -- 同步给客机 displaynamefn，保证皮肤专属品名与等级在客户端一致显示
    if inst._skin_idx ~= nil then
        local idx = 0
        if skin_name == base .. "_forest" then
            idx = 1
        elseif skin_name == base .. "_boss" then
            idx = 2
        end
        inst._skin_idx:set(idx)
    end

    if inst.AnimState ~= nil then
        inst.AnimState:SetBuild(build)
    end
    if inst.components.inventoryitem ~= nil then
        inst.components.inventoryitem.atlasname = resolvefilepath("images/inventoryimages/" .. img .. ".xml")
        inst.components.inventoryitem:ChangeImageName(img)
    end

    -- 如果正穿戴在玩家身上，立即无痕刷新穿戴层（包括露脸帽 <-> 全包头套的无缝切换）
    if inst._RefreshEquippedVisual ~= nil then
        inst:_RefreshEquippedVisual()
    end
end

function M.ClearSkin(inst)
    M.ApplySkin(inst, nil)
end

function M.GetDisplayNameByIdx(prefab, skin_idx)
    local is_zh = I18N.IsChinese()
    local suffix = nil
    if skin_idx == 1 then
        suffix = "_forest"
    elseif skin_idx == 2 then
        suffix = "_boss"
    end
    if suffix ~= nil then
        local def = M.SKINS[prefab .. suffix]
        if def ~= nil then
            return is_zh and def.item_name_zh or def.item_name_en
        end
    end
    local binfo = M.BASE_INFO[prefab]
    if binfo ~= nil then
        return is_zh and binfo.item_name_zh or binfo.item_name_en
    end
    return prefab
end

local _installed = false
function M.Install(env)
    if _installed then
        return
    end
    _installed = true
    local G = env.GLOBAL
    local is_zh = I18N.IsChinese()

    for base, binfo in pairs(M.BASE_INFO) do
        rawset(G, base .. "_clear_fn", M.ClearSkin)
        G.STRINGS.SKIN_NAMES[base .. "_none"] = is_zh and binfo.base_skin_name_zh or binfo.base_skin_name_en
    end

    -- 保持固定皮肤顺序：默认(暖冬) -> 森系发芽 -> 墨镜大佬
    local ordered_skins = {
        "senhai_hat_forest",
        "senhai_hat_boss",
        "senhai_shirt_forest",
        "senhai_shirt_boss",
    }
    for _, skin_name in ipairs(ordered_skins) do
        local def = M.SKINS[skin_name]
        G.PREFAB_SKINS[def.base] = G.PREFAB_SKINS[def.base] or {}
        local exists = false
        for _, s in ipairs(G.PREFAB_SKINS[def.base]) do
            if s == skin_name then
                exists = true
                break
            end
        end
        if not exists then
            table.insert(G.PREFAB_SKINS[def.base], skin_name)
        end
        G.PREFAB_SKINS_IDS[def.base] = G.PREFAB_SKINS_IDS[def.base] or {}
        G.PREFAB_SKINS_IDS[def.base][skin_name] = #G.PREFAB_SKINS[def.base]

        G.STRINGS.SKIN_NAMES[skin_name] = is_zh and def.name_zh or def.name_en
        G.STRINGS.SKIN_DESCRIPTIONS[skin_name] = is_zh and def.desc_zh or def.desc_en
    end

    -- 所有权免费放行（仅放行本模组 4 款皮肤，绝不影响官方或其他 Mod 皮肤）
    local mt = G.getmetatable(G.TheInventory)
    if mt ~= nil and mt.__index ~= nil then
        local idx = mt.__index

        local old_check = idx.CheckOwnership
        if old_check ~= nil then
            idx.CheckOwnership = function(self, name, ...)
                if M.SKINS[name] ~= nil then
                    return true
                end
                return old_check(self, name, ...)
            end
        end

        local old_check_latest = idx.CheckOwnershipGetLatest
        if old_check_latest ~= nil then
            idx.CheckOwnershipGetLatest = function(self, name, ...)
                if M.SKINS[name] ~= nil then
                    return true, 0
                end
                return old_check_latest(self, name, ...)
            end
        end

        local old_client = idx.CheckClientOwnership
        if old_client ~= nil then
            idx.CheckClientOwnership = function(self, userid, name, ...)
                if M.SKINS[name] ~= nil then
                    return true
                end
                return old_client(self, userid, name, ...)
            end
        end
    end

    local old_val = rawget(G, "ValidateRecipeSkinRequest")
    if old_val ~= nil then
        G.ValidateRecipeSkinRequest = function(user_id, prefab_name, skin, ...)
            if skin ~= nil and M.SKINS[skin] ~= nil and M.SKINS[skin].base == prefab_name then
                return skin
            end
            return old_val(user_id, prefab_name, skin, ...)
        end
    end

    local old_bfi = rawget(G, "GetBuildForItem")
    if old_bfi ~= nil then
        G.GetBuildForItem = function(name, ...)
            if M.SKINS[name] ~= nil then
                return M.SKINS[name].build
            end
            return old_bfi(name, ...)
        end
    end

    local old_ico = rawget(G, "GetSkinInvIconName")
    if old_ico ~= nil then
        G.GetSkinInvIconName = function(item_type, ...)
            if M.SKINS[item_type] ~= nil then
                return M.SKINS[item_type].img
            end
            return old_ico(item_type, ...)
        end
    end

    -- 清洁扫把 ReskinEntity 拦截（原地无损循环切换 暖冬 -> 森系 -> 墨镜，完整保留等级/经验/耐久）
    local sim_mt = G.getmetatable(G.TheSim)
    if sim_mt ~= nil and sim_mt.__index ~= nil then
        local sidx = sim_mt.__index
        local old_reskin = sidx.ReskinEntity
        if old_reskin ~= nil then
            sidx.ReskinEntity = function(self, guid, oldskin, newskin, skin_id, userid, ...)
                local ent = G.Ents[guid]
                if ent ~= nil and M.BASE_INFO[ent.prefab] ~= nil then
                    if newskin == nil or newskin == "" or newskin == ent.prefab .. "_none" then
                        ent.skinname = nil
                        ent.skin_id = 0
                        M.ClearSkin(ent)
                        return
                    elseif M.SKINS[newskin] ~= nil and M.SKINS[newskin].base == ent.prefab then
                        ent.skinname = newskin
                        ent.skin_id = skin_id or 0
                        M.ApplySkin(ent, newskin)
                        return
                    end
                end
                return old_reskin(self, guid, oldskin, newskin, skin_id, userid, ...)
            end
        end
    end

    -- SpawnPrefab 拦截：支持制作栏带皮肤生成 + 防 T 键直接刷皮肤预制体崩服
    local old_spawn = rawget(G, "SpawnPrefab")
    if old_spawn ~= nil then
        G.SpawnPrefab = function(name, skin, skin_id, creator, ...)
            local def_by_name = name ~= nil and M.SKINS[name] or nil
            if def_by_name ~= nil then
                local inst = old_spawn(def_by_name.base, nil, nil, creator, ...)
                if inst ~= nil and inst:IsValid() then
                    inst.skinname = name
                    inst.skin_id = skin_id or 0
                    M.ApplySkin(inst, name)
                end
                return inst
            end
            local def_by_skin = skin ~= nil and M.SKINS[skin] or nil
            if def_by_skin ~= nil and def_by_skin.base == name then
                local inst = old_spawn(name, nil, nil, creator, ...)
                if inst ~= nil and inst:IsValid() then
                    inst.skinname = skin
                    inst.skin_id = skin_id or 0
                    M.ApplySkin(inst, skin)
                end
                return inst
            end
            return old_spawn(name, skin, skin_id, creator, ...)
        end
    end
end

return M
