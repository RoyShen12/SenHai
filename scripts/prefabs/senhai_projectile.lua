local Helper = require("common-helper")

local pig_assets = {
    Asset("ANIM", "anim/senhai_projectile.zip"),
}

local web_assets = {
    Asset("ANIM", "anim/senhai_web_proj.zip"),
}

local pig_prefabs = {
    "senhai_impact_fx",
}

local web_prefabs = {
    "icing_splash_fx_med",
}

local function OnHitPig(inst, owner, target)
    local hx, hy, hz = inst.Transform:GetWorldPosition()
    if target ~= nil and target:IsValid() then
        hx, hy, hz = target.Transform:GetWorldPosition()
    end

    -- 命中瞬间在目标身上炸开超大华丽的定稿 B：四翼红金猪头法阵！独立播放 0.40s，完全不拖慢攻速！
    local fx = SpawnPrefab("senhai_impact_fx")
    if fx ~= nil then
        fx.Transform:SetPosition(hx, hy + 1.25, hz)
        fx.Transform:SetScale(1.32, 1.32, 1.32)
    end

    inst:Remove()
end

local function OnMissPig(inst)
    inst:Remove()
end

local function OnHitWeb(inst, owner, target)
    if target ~= nil and target:IsValid() then
        Helper.SlowDownTarget(owner or inst, target, 0.35, 2.5)
        local fx = SpawnPrefab("icing_splash_fx_med")
        if fx ~= nil then
            fx.Transform:SetPosition(target.Transform:GetWorldPosition())
            fx.Transform:SetScale(1.20, 1.20, 1.20)
        end
    end
    inst:Remove()
end

local function pig_fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)
    RemovePhysicsColliders(inst)

    inst.Transform:SetTwoFaced()
    inst.Transform:SetScale(1.18, 1.18, 1.18)

    inst.AnimState:SetBank("senhai_projectile")
    inst.AnimState:SetBuild("senhai_projectile")
    inst.AnimState:PlayAnimation("spin_loop", true)
    inst.AnimState:SetLightOverride(0.82)
    inst.AnimState:SetFinalOffset(2)

    inst:AddTag("projectile")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false

    -- 极简高速红宝石猪脸魔法球：速度恢复 38，打击爽快干脆不拖攻速！
    inst:AddComponent("projectile")
    inst.components.projectile:SetSpeed(38)
    inst.components.projectile:SetHoming(true)
    inst.components.projectile:SetHitDist(1.1)
    inst.components.projectile:SetLaunchOffset(Vector3(0.45, 1.35, 0))
    inst.components.projectile:SetOnHitFn(OnHitPig)
    inst.components.projectile:SetOnMissFn(OnMissPig)

    inst:DoTaskInTime(2.5, inst.Remove)

    return inst
end

local function web_fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)
    RemovePhysicsColliders(inst)

    inst.Transform:SetTwoFaced()
    inst.AnimState:SetBank("senhai_web_proj")
    inst.AnimState:SetBuild("senhai_web_proj")
    inst.AnimState:PlayAnimation("spin_loop", true)

    inst:AddTag("projectile")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false

    -- 必须挂载 weapon + planardamage，供 DST 原版 Projectile:Hit -> Combat:DoAttack -> CalcDamage 原生结算伤害，彻底防崩！
    inst:AddComponent("weapon")
    inst.components.weapon:SetDamage(20)

    inst:AddComponent("planardamage")
    inst.components.planardamage:SetBaseDamage(0)

    inst:AddComponent("projectile")
    inst.components.projectile:SetSpeed(22)
    inst.components.projectile:SetHoming(true)
    inst.components.projectile:SetHitDist(0.9)
    inst.components.projectile:SetLaunchOffset(Vector3(0.3, 0.7, 0))
    inst.components.projectile:SetOnHitFn(OnHitWeb)
    inst.components.projectile:SetOnMissFn(inst.Remove)

    inst:DoTaskInTime(3.0, inst.Remove)

    return inst
end

return Prefab("senhai_projectile", pig_fn, pig_assets, pig_prefabs),
    Prefab("senhai_web_proj", web_fn, web_assets, web_prefabs)
