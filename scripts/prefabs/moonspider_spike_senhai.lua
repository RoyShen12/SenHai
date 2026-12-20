local Helper = require("common-helper")

local aoe_assets = {
    Asset("ANIM", "anim/senhai_aoe_pillar.zip"),
}

local impact_assets = {
    Asset("ANIM", "anim/senhai_impact_fx.zip"),
}

local function KeepTargetFn()
    return false
end

-- 移除旧版的 "shadow" 和 "flying" 排除，让猪猪圣光柱 AOE 可命中影怪、暗影裂隙生物以及龙蝇/蜂后/天体等飞行 Boss
local RETARGET_MUST_TAGS = { "_combat", "_health" }
local RETARGET_CANT_TAGS = {
    "FX",
    "NOCLICK",
    "DECOR",
    "INLIMBO",
    "playerghost",
    "senhai_buddy",
}

local function DoAttack(inst)
    local attacker = (inst.spider ~= nil and inst.spider:IsValid()) and inst.spider or inst
    local aoe_damage = (inst.components.combat ~= nil and inst.components.combat.defaultdamage) or 16
    local planar_dmg = inst.planar_damage or 0
    local attack_radius = inst.attack_radius or 2.0

    local spdmg = planar_dmg > 0 and { planar = planar_dmg } or nil

    local x, y, z = inst.Transform:GetWorldPosition()
    local ents = TheSim:FindEntities(x, y, z, attack_radius + 2.5, RETARGET_MUST_TAGS, RETARGET_CANT_TAGS)

    for _, v in ipairs(ents) do
        if Helper.IsValidHostileTarget(attacker, v) then
            local range = attack_radius + v:GetPhysicsRadius(0.5)
            if v:GetDistanceSqToPoint(x, y, z) < range * range and inst.components.combat:CanTarget(v) then
                v.components.combat:GetAttacked(attacker, aoe_damage, inst, nil, spdmg)
                if attacker ~= nil and attacker:IsValid() and attacker.components ~= nil and attacker.components.combat ~= nil then
                    local weapon = attacker.components.combat:GetWeapon()
                    if weapon ~= nil and weapon.exp_from_hit ~= nil then
                        Helper.GainExternalExp(attacker, weapon.exp_from_hit * 0.25, v)
                    end
                end
            end
        end
    end
end

local function KillSpike(inst)
    if inst.killed then
        return
    end
    inst.killed = true
    if inst.attack_task ~= nil then
        inst.attack_task:Cancel()
        inst.attack_task = nil
    end
    if inst.lifespan_task ~= nil then
        inst.lifespan_task:Cancel()
        inst.lifespan_task = nil
    end
    if inst:IsValid() then
        inst:Remove()
    end
end

local function StartBurst(inst)
    inst.attack_task = nil
    if inst.killed or not inst:IsValid() then
        return
    end

    -- 圣光柱冲天 + 飞天圣光小猪虚影腾空 + 白羽绯红花瓣爆发！
    inst.AnimState:PlayAnimation("burst", false)
    inst.SoundEmitter:PlaySound("dontstarve/common/staff_star_create")

    -- 爆发瞬间单次结算高额范围物理 + 位面伤害
    DoAttack(inst)

    inst:ListenForEvent("animover", KillSpike)
    -- 兜底防残留
    inst.lifespan_task = inst:DoTaskInTime(0.95, KillSpike)
end

local function SetOwner(inst, owner)
    inst.spider = owner
end

local function aoe_fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    inst.AnimState:SetBank("senhai_aoe_pillar")
    inst.AnimState:SetBuild("senhai_aoe_pillar")
    inst.AnimState:PlayAnimation("charge_pre", false)
    inst.AnimState:PushAnimation("charge_loop", true)
    inst.AnimState:SetLightOverride(0.75)
    inst.AnimState:SetFinalOffset(2)

    inst:AddTag("FX")
    inst:AddTag("NOCLICK")
    inst:AddTag("notarget")
    inst:AddTag("groundspike")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false
    inst.attack_radius = 2.0
    inst.planar_damage = 0
    inst.latency = 0.55

    inst:AddComponent("combat")
    inst.components.combat:SetKeepTargetFunction(KeepTargetFn)

    inst.KillSpike = KillSpike
    inst.SetOwner = SetOwner

    -- 地面红金猪猪星阵聚能 0.36~0.52s 后冲天爆发（清脆利落且预告充分）
    inst.attack_task = inst:DoTaskInTime(0.36 + math.random() * 0.14, StartBurst)

    return inst
end

-- 定稿 B：四翼红金猪头法阵命中炸开 FX（独立短时爆裂，绝不拖慢攻速！）
local function impact_fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    inst.AnimState:SetBank("senhai_impact_fx")
    inst.AnimState:SetBuild("senhai_impact_fx")
    inst.AnimState:PlayAnimation("burst", false)
    inst.AnimState:SetLightOverride(0.85)
    inst.AnimState:SetFinalOffset(3)

    inst:AddTag("FX")
    inst:AddTag("NOCLICK")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false
    inst:ListenForEvent("animover", inst.Remove)
    inst:DoTaskInTime(0.8, inst.Remove)

    return inst
end

return Prefab("moonspider_spike_senhai", aoe_fn, aoe_assets),
    Prefab("senhai_impact_fx", impact_fn, impact_assets)
