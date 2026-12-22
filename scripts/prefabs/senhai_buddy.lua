local Helper = require("common-helper")
local I18N = require("senhai_i18n")
local CoinDrops = require("senhai_coin_drops")
local Brain = require("brains/senhai_buddy_brain")

local KIND_DEFS = {
    spider = {
        speed = 6.2,
        range = 2.0,
        period = 1.15,
        hp_mult = 1.0,
        dmg_mult = 1.0,
        armor_bonus = 0.05,
        fire_ice_immune = true,
        shadow_w = 1.65,
        shadow_h = 0.65,
    },
    spider_hider = {
        speed = 5.4,
        range = 2.0,
        period = 1.35,
        hp_mult = 1.55,
        dmg_mult = 0.85,
        armor_bonus = 0.28,
        taunt = true,
        shadow_w = 1.80,
        shadow_h = 0.72,
    },
    spider_spitter = {
        speed = 5.6,
        range = 6.8,
        period = 1.45,
        hp_mult = 0.85,
        dmg_mult = 1.05,
        ranged_web = true,
        shadow_w = 1.65,
        shadow_h = 0.65,
    },
    spider_warrior = {
        speed = 6.4,
        range = 2.3,
        period = 1.0,
        hp_mult = 1.25,
        dmg_mult = 1.30,
        armor_bonus = 0.08,
        shadow_w = 1.75,
        shadow_h = 0.68,
    },
    spider_healer = {
        speed = 6.4,
        range = 2.0,
        period = 1.6,
        hp_mult = 1.20,
        dmg_mult = 0.50,
        armor_bonus = 0.15,
        is_healer = true,
        shadow_w = 1.45,
        shadow_h = 0.56,
    },
    spider_dropper = {
        speed = 6.0,
        range = 2.1,
        period = 1.15,
        hp_mult = 0.95,
        dmg_mult = 1.10,
        poison = true,
        shadow_w = 1.68,
        shadow_h = 0.66,
    },
    hound = {
        speed = 7.4,
        range = 2.2,
        period = 1.0,
        hp_mult = 1.05,
        dmg_mult = 1.15,
        speed_aura = true,
        shadow_w = 1.80,
        shadow_h = 0.74,
    },
    icehound = {
        speed = 7.0,
        range = 2.2,
        period = 1.15,
        hp_mult = 1.10,
        dmg_mult = 1.05,
        frost = true,
        shadow_w = 1.80,
        shadow_h = 0.74,
    },
    tallbird = {
        speed = 6.4,
        range = 2.6,
        period = 1.35,
        hp_mult = 1.30,
        dmg_mult = 1.15,
        aoe_sweep = true,
        shadow_w = 1.55,
        shadow_h = 0.62,
    },
}

local function KeepTargetFn(inst, target)
    local owner = inst._senhai_owner
    if owner == nil or not owner:IsValid() then
        return false
    end
    if not Helper.IsValidHostileTarget(owner, target) then
        return false
    end
    return inst:GetDistanceSqToInst(owner) <= 18 * 18
        and target:GetDistanceSqToInst(owner) <= 20 * 20
end

local function RetargetFn(inst)
    local owner = inst._senhai_owner
    if owner == nil or not owner:IsValid() or inst._buddy_kind == "spider_healer" then
        return nil
    end
    -- 灵敏安全护主策略：
    -- 只要周围 16 格内有敌对生物对主人产生仇恨、攻击同伴，或正是主人正在攻击的目标，优先锁最近威胁主动迎战！
    -- 对未起仇恨的基地中立生物（牛、猪人等）绝不乱惹。
    local ox, oy, oz = owner.Transform:GetWorldPosition()
    local ents = TheSim:FindEntities(ox, oy, oz, 16, { "_combat", "_health" }, { "FX", "NOCLICK", "INLIMBO", "playerghost", "senhai_buddy" })
    local best = nil
    local best_dsq = math.huge
    local owner_target = (owner.components.combat ~= nil and owner.components.combat.target) or nil

    for _, v in ipairs(ents) do
        if v:IsValid() and v.components ~= nil and v.components.combat ~= nil then
            local vt = v.components.combat.target
            local hates_us = (vt == owner) or (vt ~= nil and vt:IsValid() and vt:HasTag("senhai_buddy"))
            local owner_hitting = (owner_target == v)
            if (hates_us or owner_hitting) and Helper.IsValidHostileTarget(owner, v) then
                local dsq = inst:GetDistanceSqToInst(v)
                if dsq < best_dsq then
                    best_dsq = dsq
                    best = v
                end
            end
        end
    end
    return best
end

local function OnBuddyAttacked(inst, data)
    local attacker = data ~= nil and data.attacker or nil
    local owner = inst._senhai_owner
    if attacker == nil or not attacker:IsValid() or owner == nil or not owner:IsValid() then
        return
    end
    if not Helper.IsValidHostileTarget(owner, attacker) then
        return
    end
    if inst._buddy_kind ~= "spider_healer" and inst.components.combat ~= nil then
        inst.components.combat:SetTarget(attacker)
    end
    -- 呼叫同队战斗猪猪灵一起集火帮打
    local staff = inst._senhai_staff
    if staff ~= nil and staff:IsValid() and staff._buddies ~= nil then
        for _, peer in ipairs(staff._buddies) do
            if peer ~= nil and peer ~= inst and peer:IsValid()
                and peer._buddy_kind ~= "spider_healer"
                and peer.components.health ~= nil and not peer.components.health:IsDead()
                and peer.components.combat ~= nil
                and (peer.components.combat.target == nil or not peer.components.combat.target:IsValid())
            then
                peer.components.combat:SetTarget(attacker)
            end
        end
    end
end

local function DoHealerPulse(inst)
    local owner = inst._senhai_owner
    if owner == nil or not owner:IsValid() or inst.components.health:IsDead() then
        return
    end
    local heal_amt = inst._heal_amount or 12
    local healed_any = false
    local ix, iy, iz = inst.Transform:GetWorldPosition()

    -- 治疗附近 9 格内所有受伤玩家（与原版 1.35x 治疗光圈视觉范围严丝合缝，安全避开旺达 oldager）
    for _, player in ipairs(AllPlayers) do
        if player ~= nil and player:IsValid()
            and not player:HasTag("playerghost")
            and player.components ~= nil
            and player.components.health ~= nil
            and not player.components.health:IsDead()
            and player.components.oldager == nil
            and player:GetDistanceSqToPoint(ix, iy, iz) <= 9 * 9
        then
            if player.components.health:IsHurt() then
                player.components.health:DoDelta(heal_amt, false, "senhai_buddy_healer")
                healed_any = true
                local fx = SpawnPrefab("spider_heal_target_fx")
                if fx ~= nil then
                    fx.Transform:SetNoFaced()
                    fx.Transform:SetPosition(player.Transform:GetWorldPosition())
                end
            end
            -- 给主人短暂 +10% 增伤鼓励光环（3 秒，严格判空）
            if player == owner and player.components.combat ~= nil then
                player.components.combat.externaldamagemultipliers:SetModifier(inst, 1.10, "senhai_healer_buff")
                player:DoTaskInTime(3.0, function(p)
                    if p:IsValid() and p.components ~= nil and p.components.combat ~= nil then
                        p.components.combat.externaldamagemultipliers:RemoveModifier(inst, "senhai_healer_buff")
                    end
                end)
            end
        end
    end

    -- 同步治疗同队其他受伤猪猪灵，并附带清晰治疗光效
    local staff = inst._senhai_staff
    if staff ~= nil and staff:IsValid() and staff._buddies ~= nil then
        for _, buddy in ipairs(staff._buddies) do
            if buddy ~= nil and buddy:IsValid() and buddy.components.health ~= nil
                and not buddy.components.health:IsDead() and buddy.components.health:IsHurt()
            then
                buddy.components.health:DoDelta(heal_amt * 2.5, false, "senhai_buddy_healer")
                healed_any = true
                local bfx = SpawnPrefab("spider_heal_target_fx")
                if bfx ~= nil then
                    bfx.Transform:SetNoFaced()
                    bfx.Transform:SetPosition(buddy.Transform:GetWorldPosition())
                end
            end
        end
    end

    if healed_any then
        -- 采用原版治疗蜘蛛同款 1.35x 标准比例（地圈 + 奶雾环），与 9 格实际奶范围严丝合缝，绝不遮满屏幕
        local scale = 1.35
        local gfx = SpawnPrefab("spider_heal_ground_fx")
        if gfx ~= nil then
            gfx.Transform:SetNoFaced()
            gfx.Transform:SetPosition(ix, iy, iz)
            gfx.Transform:SetScale(scale, scale, scale)
        end
        local cfx = SpawnPrefab("spider_heal_fx")
        if cfx ~= nil then
            cfx.Transform:SetNoFaced()
            cfx.Transform:SetPosition(ix, iy, iz)
            cfx.Transform:SetScale(scale, scale, scale)
        end
        if inst.sg ~= nil and not inst.sg:HasStateTag("busy") then
            inst.AnimState:PlayAnimation("attack", false)
            inst.AnimState:PushAnimation("idle", true)
        end
        Helper.SafeSay(inst, I18N.Get().HEAL_SHOUT)
    end
end

local function DoHiderTaunt(inst)
    local owner = inst._senhai_owner
    if owner == nil or not owner:IsValid() or inst.components.health == nil or inst.components.health:IsDead() then
        return
    end
    local ix, iy, iz = inst.Transform:GetWorldPosition()
    local ox, oy, oz = owner.Transform:GetWorldPosition()
    -- 同时扫描龟壳猪灵自身与主人周围 12 格，只拉“已仇恨我方”或“主人正在打”的敌对目标，绝不误惹中立生物
    local candidates = {}
    local seen = {}
    local function CollectNear(x, y, z)
        local ents = TheSim:FindEntities(x, y, z, 12, { "_combat", "_health" }, { "FX", "NOCLICK", "INLIMBO", "playerghost", "senhai_buddy", "notaunt", "bird" })
        for _, v in ipairs(ents) do
            if v ~= nil and v:IsValid() and not seen[v] then
                seen[v] = true
                table.insert(candidates, v)
            end
        end
    end
    CollectNear(ix, iy, iz)
    CollectNear(ox, oy, oz)

    local owner_target = (owner.components ~= nil and owner.components.combat ~= nil) and owner.components.combat.target or nil
    local taunted_any = false
    for _, v in ipairs(candidates) do
        if v.components ~= nil and v.components.combat ~= nil
            and v.components.health ~= nil and not v.components.health:IsDead()
            and v.components.combat:CanTarget(inst)
        then
            local vt = v.components.combat.target
            local chasing_ally = (vt ~= nil and vt:IsValid() and (vt:HasTag("player") or (vt:HasTag("senhai_buddy") and vt ~= inst)))
            local owner_fighting = (owner_target == v)
            if (chasing_ally or owner_fighting) and Helper.IsValidHostileTarget(owner, v) then
                v.components.combat:SetTarget(inst)
                taunted_any = true
                local tfx = SpawnPrefab("battlesong_instant_taunt_fx")
                if tfx ~= nil then
                    tfx.Transform:SetPosition(v.Transform:GetWorldPosition())
                end
                if inst.components.combat ~= nil and (inst.components.combat.target == nil or not inst.components.combat.target:IsValid()) then
                    inst.components.combat:SetTarget(v)
                end
            end
        end
    end

    if taunted_any then
        -- 嘲讽成功：播出一圈护盾震荡波 + 龟缩动作 + 3 秒额外坚壳护体减伤（总减伤上限 85%）
        local rfx = SpawnPrefab("groundpound_fx")
        if rfx ~= nil then
            rfx.Transform:SetPosition(ix, 0, iz)
            rfx.Transform:SetScale(0.85, 0.85, 0.85)
        end
        if inst.components.health ~= nil and inst.components.health.externalabsorbmodifiers ~= nil then
            local base_armor = inst._base_armor or 0.45
            local extra = math.max(0, math.min(0.85 - base_armor, 0.15))
            if extra > 0 then
                inst.components.health.externalabsorbmodifiers:SetModifier(inst, extra, "senhai_hider_taunt")
                inst:DoTaskInTime(3.0, function(ent)
                    if ent:IsValid() and ent.components ~= nil and ent.components.health ~= nil
                        and ent.components.health.externalabsorbmodifiers ~= nil
                    then
                        ent.components.health.externalabsorbmodifiers:RemoveModifier(ent, "senhai_hider_taunt")
                    end
                end)
            end
        end
        if inst.sg ~= nil and not inst.sg:HasStateTag("busy") then
            inst.AnimState:PlayAnimation("attack", false)
            inst.AnimState:PushAnimation("idle", true)
        end
        local now = GetTime()
        if inst._last_taunt_say == nil or (now - inst._last_taunt_say) >= 7.0 then
            inst._last_taunt_say = now
            Helper.SafeSay(inst, I18N.Get().TAUNT_SHOUT)
        end
    end
end

local function ApplyPoisonDot(inst, target)
    if target == nil or not target:IsValid() or target.components.health == nil or target.components.health:IsDead() then
        return
    end
    local dmg_per_tick = inst._poison_dmg or 3
    if target._senhai_poison_task ~= nil then
        target._senhai_poison_task:Cancel()
        target._senhai_poison_task = nil
    end
    local ticks_left = 5
    Helper.SafeSay(inst, I18N.Get().POISON_SHOUT)
    target._senhai_poison_task = target:DoPeriodicTask(1.0, function(t)
        ticks_left = ticks_left - 1
        if ticks_left < 0 or not t:IsValid() or t.components.health == nil or t.components.health:IsDead() then
            if t._senhai_poison_task ~= nil then
                t._senhai_poison_task:Cancel()
                t._senhai_poison_task = nil
            end
            return
        end
        t.components.health:DoDelta(-dmg_per_tick, true, "senhai_poison")
        local pfx = SpawnPrefab("disease_puff")
        if pfx ~= nil then
            local tx, ty, tz = t.Transform:GetWorldPosition()
            pfx.Transform:SetPosition(tx, ty + 0.8, tz)
            pfx.Transform:SetScale(1.15, 1.15, 1.15)
        end
    end)
end

local function OnHitOther(inst, data)
    local target = data ~= nil and data.target or nil
    if target == nil or not target:IsValid() then
        return
    end
    CoinDrops.MarkPlayerCombat(target)
    local def = KIND_DEFS[inst._buddy_kind]
    if def == nil then
        return
    end

    -- 龟缩叽居：每次顶撞命中强制稳固敌方仇恨在自己身上
    if def.taunt and target.components ~= nil and target.components.combat ~= nil
        and not target:HasTag("notaunt") and not target:HasTag("bird")
        and target.components.combat:CanTarget(inst)
    then
        target.components.combat:SetTarget(inst)
    end

    -- 白脑壳叽居：30% 几率触发安全剧毒 DOT
    if def.poison and math.random() < 0.30 then
        ApplyPoisonDot(inst, target)
    end

    -- 汪汪冰：攻击附带寒霜减速 + 叠加冰冻值 + 清脆冰晶爆散特效
    if def.frost then
        Helper.SlowDownTarget(inst, target, 0.35, 2.5)
        if target.components.freezable ~= nil then
            target.components.freezable:AddColdness(0.65, 2.0)
        end
        local ifx = SpawnPrefab("fx_ice_pop")
        if ifx ~= nil then
            local tx, ty, tz = target.Transform:GetWorldPosition()
            ifx.Transform:SetPosition(tx, ty + 0.7, tz)
            ifx.Transform:SetScale(1.35, 1.35, 1.35)
        end
    end

    -- 小汪汪：命中时给主人 2 秒轻快 8% 移速激励 + 轻风尘光（2 秒节流不刷屏）
    if def.speed_aura and inst._senhai_owner ~= nil and inst._senhai_owner:IsValid() then
        Helper.BoostPlayerSpeed(inst._senhai_owner, 1.08, 2.0)
        local now = GetTime()
        if inst._last_aura_fx == nil or (now - inst._last_aura_fx) >= 2.0 then
            inst._last_aura_fx = now
            local afx = SpawnPrefab("sand_puff")
            if afx ~= nil then
                afx.Transform:SetPosition(inst._senhai_owner.Transform:GetWorldPosition())
            end
        end
    end

    -- 长腿叽：范围横扫安全小 AOE（带 2.6 格地面冲击尘环特效，范围清晰可见）
    if def.aoe_sweep then
        local owner = inst._senhai_owner
        local tx, ty, tz = target.Transform:GetWorldPosition()
        local rfx = SpawnPrefab("groundpound_fx")
        if rfx ~= nil then
            rfx.Transform:SetPosition(tx, 0, tz)
            rfx.Transform:SetScale(1.15, 1.15, 1.15)
        end
        local ents = TheSim:FindEntities(tx, ty, tz, 2.6, { "_combat", "_health" }, { "FX", "NOCLICK", "INLIMBO", "playerghost", "senhai_buddy" })
        local splash_dmg = (inst.components.combat.defaultdamage or 20) * 0.55
        local splash_planar = (inst._planar_dmg or 0) * 0.55
        local spdmg = splash_planar > 0 and { planar = splash_planar } or nil
        for _, v in ipairs(ents) do
            if v ~= target and Helper.IsValidHostileTarget(owner or inst, v, target) then
                v.components.combat:GetAttacked(inst, splash_dmg, nil, nil, spdmg)
                local sfx = SpawnPrefab("small_puff")
                if sfx ~= nil then
                    sfx.Transform:SetPosition(v.Transform:GetWorldPosition())
                    sfx.Transform:SetScale(0.75, 0.75, 0.75)
                end
            end
        end
    end
end

local function ApplyBuddyStats(inst, staff, owner, props)
    inst._senhai_staff = staff
    inst._senhai_owner = owner
    local def = KIND_DEFS[inst._buddy_kind] or KIND_DEFS.spider

    local max_hp = math.max(80, math.floor((props.summon_health or 200) * def.hp_mult + 0.5))
    local dmg = math.max(8, math.floor((props.summon_damage or 20) * def.dmg_mult + 0.5))
    local planar = math.floor((props.summon_planar or 0) * def.dmg_mult + 0.5)
    local armor = math.min(0.80, (props.summon_armor or 0.2) + (def.armor_bonus or 0))
    inst._base_armor = armor

    local hp_pct = inst.components.health:GetPercent()
    inst.components.health:SetMaxHealth(max_hp)
    inst.components.health:SetPercent(hp_pct > 0 and hp_pct or 1)
    inst.components.health:StartRegen(props.summon_regen or 3, 4, false)
    inst.components.health.externalabsorbmodifiers:SetModifier(inst, armor, "senhai_buddy_armor")

    inst.components.combat:SetDefaultDamage(dmg)
    inst._planar_dmg = planar
    if inst.components.planardamage ~= nil then
        inst.components.planardamage:SetBaseDamage(planar)
    end

    inst._heal_amount = props.summon_heal_player or 12
    inst._poison_dmg = props.summon_poison_dmg or 3
end

local function MakeBuddyPrefab(kind)
    local prefab_name = "senhai_buddy_" .. kind
    local def = KIND_DEFS[kind]
    local assets = {
        Asset("ANIM", "anim/" .. prefab_name .. ".zip"),
    }
    local prefabs = {
        "small_puff",
    }
    if def.ranged_web then
        table.insert(prefabs, "senhai_web_proj")
        table.insert(prefabs, "icing_splash_fx_med")
    end
    if def.is_healer then
        table.insert(prefabs, "spider_heal_ground_fx")
        table.insert(prefabs, "spider_heal_target_fx")
    end
    if def.poison then
        table.insert(prefabs, "disease_puff")
    end
    if def.frost then
        table.insert(prefabs, "fx_ice_pop")
    end
    if def.speed_aura then
        table.insert(prefabs, "sand_puff")
    end
    if def.aoe_sweep then
        table.insert(prefabs, "groundpound_fx")
    end
    if def.taunt then
        table.insert(prefabs, "battlesong_instant_taunt_fx")
        table.insert(prefabs, "groundpound_fx")
    end

    local function fn()
        local inst = CreateEntity()

        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddSoundEmitter()
        inst.entity:AddDynamicShadow()
        inst.entity:AddNetwork()

        inst.DynamicShadow:SetSize(def.shadow_w or 1.65, def.shadow_h or 0.65)

        MakeCharacterPhysics(inst, 15, 0.35)
        RemovePhysicsColliders(inst)
        inst.Physics:SetCollisionGroup(COLLISION.CHARACTERS)
        inst.Physics:ClearCollisionMask()
        inst.Physics:CollidesWith(COLLISION.WORLD)

        inst.Transform:SetTwoFaced()

        inst.AnimState:SetBank(prefab_name)
        inst.AnimState:SetBuild(prefab_name)
        inst.AnimState:PlayAnimation("idle", true)

        inst:AddTag("senhai_buddy")
        inst:AddTag("companion")
        inst:AddTag("notraptrigger")
        inst:AddTag("noauradamage")
        inst:AddTag("noblock")
        inst:AddTag("spiderdisguise")
        inst:AddTag("houndfriend")

        inst:AddComponent("talker")
        inst.components.talker.fontsize = 26
        inst.components.talker.font = TALKINGFONT
        inst.components.talker.offset = Vector3(0, -230, 0)

        inst.entity:SetPristine()

        if not TheWorld.ismastersim then
            return inst
        end

        -- 关键防崩设计：persists = false，随武器装备自动召出、卸下或跨洞穴干净消散，零幽灵残留
        inst.persists = false
        inst._buddy_kind = kind

        inst:AddComponent("inspectable")
        inst.components.inspectable:SetDescription(I18N.Get().BUDDY_DESC)

        inst:AddComponent("locomotor")
        inst.components.locomotor.walkspeed = def.speed
        inst.components.locomotor.runspeed = def.speed * 1.15
        inst.components.locomotor:SetTriggersCreep(false)

        inst:AddComponent("health")
        inst.components.health:SetMaxHealth(200)
        if def.fire_ice_immune then
            inst.components.health.fire_damage_scale = 0
        end

        inst:AddComponent("planardamage")
        inst.components.planardamage:SetBaseDamage(0)

        inst:AddComponent("combat")
        inst.components.combat:SetDefaultDamage(20)
        inst.components.combat:SetAttackPeriod(def.period)
        inst.components.combat:SetRange(def.range, def.range + 0.6)
        inst.components.combat:SetKeepTargetFunction(KeepTargetFn)
        inst.components.combat:SetRetargetFunction(0.5, RetargetFn)

        -- 吐网叽居远程发射专属白丝球弹幕（使用白丝球自带 weapon + planardamage 原生结算，绝不触发 combat.lua:891 空 weapon 崩溃！）
        if def.ranged_web then
            inst.DoBuddySpecialAttack = function(self, target)
                if target == nil or not target:IsValid() then
                    return
                end
                local proj = SpawnPrefab("senhai_web_proj")
                if proj ~= nil then
                    proj.Transform:SetPosition(self.Transform:GetWorldPosition())
                    if proj.components.weapon ~= nil then
                        proj.components.weapon:SetDamage(self.components.combat.defaultdamage or 20)
                    end
                    if proj.components.planardamage ~= nil then
                        proj.components.planardamage:SetBaseDamage(self._planar_dmg or 0)
                    end
                    proj.components.projectile:Throw(self, target, self)
                end
            end
        end

        -- 奶妈叽居周期性安全治疗光环
        if def.is_healer then
            inst._heal_task = inst:DoPeriodicTask(8.0, DoHealerPulse, 3.0)
        end

        -- 龟缩叽居周期性护主群嘲（拉走追打主人/队友/其他伙伴的敌对仇恨）
        if def.taunt then
            inst._taunt_task = inst:DoPeriodicTask(3.5, DoHiderTaunt, 1.5)
        end

        inst:ListenForEvent("onhitother", OnHitOther)
        inst:ListenForEvent("attacked", OnBuddyAttacked)

        inst:SetStateGraph("SGsenhai_buddy")
        inst:SetBrain(Brain)

        inst.ApplyBuddyStats = ApplyBuddyStats

        return inst
    end

    return Prefab(prefab_name, fn, assets, prefabs)
end

local results = {}
for kind, _ in pairs(KIND_DEFS) do
    table.insert(results, MakeBuddyPrefab(kind))
end

return unpack(results)
