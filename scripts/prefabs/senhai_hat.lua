-- 猪猪头套（senhai_hat）：奇魔猪配套成长型头盔防具，支持 I（暖冬默认）/ G（森系发芽）/ H（墨镜大佬全包）3 款免费原生皮肤
local GearCommon = require("senhai_gear_common")
local GearSkins = require("senhai_gear_skins")
local I18N = require("senhai_i18n")

local assets = {
    Asset("ANIM", "anim/senhai_hat.zip"),
    Asset("ANIM", "anim/senhai_hat_forest.zip"),
    Asset("ANIM", "anim/senhai_hat_boss.zip"),
    Asset("ATLAS", "images/inventoryimages/senhai_hat.xml"),
    Asset("IMAGE", "images/inventoryimages/senhai_hat.tex"),
    Asset("ATLAS", "images/inventoryimages/senhai_hat_forest.xml"),
    Asset("IMAGE", "images/inventoryimages/senhai_hat_forest.tex"),
    Asset("ATLAS", "images/inventoryimages/senhai_hat_boss.xml"),
    Asset("IMAGE", "images/inventoryimages/senhai_hat_boss.tex"),
}

local function ClearHatLayers(owner)
    if owner == nil or not owner:IsValid() then
        return
    end
    owner.AnimState:ClearOverrideSymbol("swap_hat")
    owner.AnimState:ClearOverrideSymbol("headbase_hat")
    owner.AnimState:ClearOverrideSymbol("hair")
    owner.AnimState:Hide("HAT")
    owner.AnimState:Hide("HAIR_HAT")
    owner.AnimState:Show("HAIR_NOHAT")
    owner.AnimState:Show("HAIR")

    if owner.isplayer then
        owner.AnimState:Show("HEAD")
        owner.AnimState:Hide("HEAD_HAT")
        owner.AnimState:Hide("HEAD_HAT_NOHELM")
        owner.AnimState:Hide("HEAD_HAT_HELM")
        owner.AnimState:ShowSymbol("face")
        owner.AnimState:ShowSymbol("swap_face")
        owner.AnimState:ShowSymbol("beard")
        owner.AnimState:ShowSymbol("cheeks")
        owner.AnimState:UseHeadHatExchange(false)
    end
end

local function ApplyHatVisual(inst, owner)
    if owner == nil or not owner:IsValid() then
        return
    end
    ClearHatLayers(owner)

    local build = GearSkins.GetBuild(inst, "senhai_hat")
    local is_full = GearSkins.IsFullHelm(inst)

    if is_full and owner.isplayer then
        -- 方案 H（墨镜大佬全包头套）：走原版 fullhelm_onequip 标准，隐藏角色原脸/头发/胡子零穿模
        owner.AnimState:OverrideSymbol("headbase_hat", build, "swap_hat")
        owner.AnimState:Hide("HAT")
        owner.AnimState:Hide("HAIR_HAT")
        owner.AnimState:Hide("HAIR_NOHAT")
        owner.AnimState:Hide("HAIR")
        owner.AnimState:Hide("HEAD")
        owner.AnimState:Show("HEAD_HAT")
        owner.AnimState:Hide("HEAD_HAT_NOHELM")
        owner.AnimState:Show("HEAD_HAT_HELM")
        owner.AnimState:HideSymbol("face")
        owner.AnimState:HideSymbol("swap_face")
        owner.AnimState:HideSymbol("beard")
        owner.AnimState:HideSymbol("cheeks")
        owner.AnimState:UseHeadHatExchange(true)
    else
        -- 方案 I（暖冬毛球）与方案 G（森系发芽）：露脸毛绒头套，保留角色五官与戴帽头发，
        -- 并复用角色脸正后方的 hair 层挂载立体兜帽内衬（hood_inner），全脸型零背景穿帮空洞
        owner.AnimState:OverrideSymbol("swap_hat", build, "swap_hat")
        owner.AnimState:OverrideSymbol("hair", build, "hood_inner")
        owner.AnimState:Show("HAT")
        owner.AnimState:Show("HAIR_HAT")
        owner.AnimState:Hide("HAIR_NOHAT")
        owner.AnimState:Show("HAIR")
        if owner.isplayer then
            owner.AnimState:Hide("HEAD")
            owner.AnimState:Show("HEAD_HAT")
            owner.AnimState:Show("HEAD_HAT_NOHELM")
            owner.AnimState:Hide("HEAD_HAT_HELM")
        end
    end
end

local function RefreshHatStats(inst)
    local lv = inst._level:value()
    local props = GearCommon.CalcHatProps(lv)
    inst._props = props

    local broken = inst.components.armor ~= nil and (inst.components.armor.condition or 0) <= 0
    if inst.components.armor ~= nil then
        local armor = inst.components.armor
        local old_max = armor.maxcondition or props.max_condition
        armor.maxcondition = props.max_condition
        if broken then
            -- 0 耐久休眠态绝不可调用 SetPercent(0)/SetCondition(0)，否则会再次触发 onfinished 导致无限递归崩溃！
            armor.condition = 0
        elseif old_max ~= props.max_condition and old_max > 0 then
            local pct = math.max(0.001, math.min(1, armor.condition / old_max))
            armor:SetPercent(pct)
        end
        armor:SetAbsorption(broken and 0 or props.absorb)
    end

    if inst.components.planardefense ~= nil then
        inst.components.planardefense:SetBaseDefense(broken and 0 or props.planar_def)
    end

    if inst.components.waterproofer ~= nil then
        inst.components.waterproofer:SetEffectiveness(broken and 0 or props.waterproof)
    end

    if inst.components.insulator ~= nil then
        inst.components.insulator:SetInsulation(broken and 0 or props.insulation)
    end

    if inst.components.equippable ~= nil then
        inst.components.equippable.dapperness = broken and 0 or props.dapperness
        -- 移速收归背包与套装统一管理，防止总移速叠乘超 2.0
        inst.components.equippable.walkspeedmult = 1.0
        if inst.components.equippable:IsEquipped() then
            local owner = inst.components.inventoryitem ~= nil and inst.components.inventoryitem.owner or nil
            GearCommon.ApplyDualInsulation(inst, owner, broken and 0 or props.insulation, "senhai_hat_summer")
        end
    end

    GearCommon.SyncExpPercent(inst)
end

local function OnEquip(inst, owner)
    RefreshHatStats(inst)
    ApplyHatVisual(inst, owner)
    local props = inst._props or GearCommon.CalcHatProps(inst._level:value())
    local broken = inst.components.armor ~= nil and (inst.components.armor.condition or 0) <= 0
    GearCommon.ApplyDualInsulation(inst, owner, broken and 0 or props.insulation, "senhai_hat_summer")
    GearCommon.RefreshPlayerSetBonus(owner)
end

local function OnUnequip(inst, owner)
    ClearHatLayers(owner)
    GearCommon.ClearDualInsulation(inst, owner, "senhai_hat_summer")
    GearCommon.RefreshPlayerSetBonus(owner)
end

local function RefreshEquippedVisual(inst)
    if inst.components.equippable ~= nil and inst.components.equippable:IsEquipped() then
        local owner = inst.components.inventoryitem ~= nil and inst.components.inventoryitem.owner or nil
        if owner ~= nil and owner:IsValid() then
            ApplyHatVisual(inst, owner)
        end
    end
end

local function GetInspectDesc(inst)
    local i18n = I18N.Get()
    local lv = inst._level:value()
    local props = inst._props or GearCommon.CalcHatProps(lv)
    local req = GearCommon.GetLevelUpRequirement(lv + 1)
    local pct = inst._exp_pct:value()
    local cur_hp = inst.components.armor ~= nil and math.floor(inst.components.armor.condition) or 0
    local max_hp = inst.components.armor ~= nil and math.floor(inst.components.armor.maxcondition) or props.max_condition
    return string.format(
        i18n.HAT_INSPECT_FMT,
        lv, math.floor(inst.exp or 0), req, pct,
        cur_hp, max_hp,
        props.absorb * 100, props.planar_def,
        props.waterproof * 100, props.insulation,
        props.dapperness * 60
    )
end

local function OnSave(inst, data)
    data.level = inst._level:value()
    data.exp = inst.exp or 0
    if inst.skinname ~= nil and GearSkins.SKINS[inst.skinname] ~= nil then
        data.senhai_skin = inst.skinname
    end
end

local function OnLoad(inst, data)
    if data ~= nil then
        if data.level ~= nil then
            inst._level:set(math.max(0, math.min(GearCommon.MAX_LEVEL, math.floor(data.level))))
        end
        if data.exp ~= nil then
            inst.exp = math.max(0, data.exp)
        end
        if data.senhai_skin ~= nil and GearSkins.SKINS[data.senhai_skin] ~= nil then
            GearSkins.ApplySkin(inst, data.senhai_skin)
        else
            GearSkins.ClearSkin(inst)
        end
    end
    RefreshHatStats(inst)
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank("senhai_hat")
    inst.AnimState:SetBuild("senhai_hat")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("hat")
    inst:AddTag("waterproofer")
    inst:AddTag("senhai_gear")
    inst:AddTag("senhai_hat")

    MakeInventoryFloatable(inst, "small", 0.1, 0.8)

    -- 严格在 SetPristine 前声明所有 netvar
    inst._level = net_ushortint(inst.GUID, "senhai_hat._level")
    inst._exp_pct = net_byte(inst.GUID, "senhai_hat._exp_pct")
    inst._skin_idx = net_tinybyte(inst.GUID, "senhai_hat._skin_idx")
    inst._level:set(0)
    inst._exp_pct:set(0)
    inst._skin_idx:set(0)

    inst.displaynamefn = GearCommon.MakeDisplayNameFn("senhai_hat")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.exp = 0
    inst._RefreshEquippedVisual = RefreshEquippedVisual
    inst._RefreshStats = RefreshHatStats

    inst:AddComponent("inspectable")
    inst.components.inspectable.getspecialdescription = GetInspectDesc

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.atlasname = resolvefilepath("images/inventoryimages/senhai_hat.xml")
    inst.components.inventoryitem.imagename = "senhai_hat"

    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = EQUIPSLOTS.HEAD
    inst.components.equippable:SetOnEquip(OnEquip)
    inst.components.equippable:SetOnUnequip(OnUnequip)

    local init_props = GearCommon.CalcHatProps(0)
    inst:AddComponent("armor")
    inst.components.armor:InitCondition(init_props.max_condition, init_props.absorb)
    GearCommon.MakeIndestructibleArmor(inst, RefreshHatStats)

    inst:AddComponent("planardefense")
    inst.components.planardefense:SetBaseDefense(0)

    inst:AddComponent("waterproofer")
    inst.components.waterproofer:SetEffectiveness(init_props.waterproof)

    inst:AddComponent("insulator")
    inst.components.insulator:SetInsulation(init_props.insulation)

    GearCommon.AttachFeeding(inst, RefreshHatStats)

    MakeHauntableLaunch(inst)

    inst.OnSave = OnSave
    inst.OnLoad = OnLoad

    RefreshHatStats(inst)
    return inst
end

return Prefab("senhai_hat", fn, assets)
