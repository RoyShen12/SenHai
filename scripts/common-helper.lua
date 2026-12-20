local Helper = {}

function Helper.SafeSay(player, text)
    if player ~= nil and player:IsValid() and player.components ~= nil and player.components.talker ~= nil and text ~= nil and text ~= "" then
        player.components.talker:Say(text)
    end
end

function Helper.ResetLight(inst, intensity, falloff, radius)
    if inst == nil or not inst:IsValid() or inst.Light == nil then
        return
    end
    inst.Light:SetIntensity(intensity or 0.74)
    inst.Light:SetColour(255 / 255, 238 / 255, 208 / 255)
    inst.Light:SetFalloff(falloff or 0.40)
    inst.Light:SetRadius(radius or 3.0)
    inst.Light:Enable(true)
end

--- 安全兼容外部成就 Mod（判空防崩）
function Helper.GainExternalExp(player, amount, target)
    if player == nil or not player:IsValid() or amount == nil or amount <= 0 then
        return
    end
    local am = player.components ~= nil and player.components.achievementmanager or nil
    if am ~= nil and am.sumexp ~= nil then
        local mult = (target ~= nil and target:IsValid() and target:HasTag("epic")) and 3 or 1
        local talker = player.components.talker
        local old_say = talker ~= nil and talker.Say or nil
        if talker ~= nil then
            talker.Say = function() end
        end
        pcall(function()
            am:sumexp(player, amount * mult)
        end)
        if talker ~= nil and old_say ~= nil then
            talker.Say = old_say
        end
    end
end

--- 安全减速（硬性限制在 0.30 ~ 1.0，绝不产生负移速）
function Helper.SlowDownTarget(attacker, target, slow_rate, duration)
    if attacker == nil or target == nil or not attacker:IsValid() or not target:IsValid() then
        return
    end
    if target.components == nil or target.components.locomotor == nil then
        return
    end
    if target.components.health ~= nil and target.components.health:IsDead() then
        return
    end

    local rate = math.max(0.0, math.min(0.70, slow_rate or 0.15))
    if target:HasTag("epic") then
        rate = rate * 0.33
    end
    local mult = math.max(0.30, 1.0 - rate)
    local dur = math.max(0.5, math.min(6.0, duration or 1.5))

    target.components.locomotor:SetExternalSpeedMultiplier(target, "senhai_slow", mult)
    if target._senhai_slow_task ~= nil then
        target._senhai_slow_task:Cancel()
        target._senhai_slow_task = nil
    end
    target._senhai_slow_task = target:DoTaskInTime(dur, function(ent)
        ent._senhai_slow_task = nil
        if ent:IsValid() and ent.components ~= nil and ent.components.locomotor ~= nil then
            ent.components.locomotor:RemoveExternalSpeedMultiplier(ent, "senhai_slow")
        end
    end)
end

--- 安全外部移速激励（绝不篡改 locomotor.runspeed/walkspeed，支持刷新持续时间）
function Helper.BoostPlayerSpeed(player, speed_mult, duration)
    if player == nil or not player:IsValid() or player.components == nil or player.components.locomotor == nil then
        return
    end
    local mult = math.max(1.02, math.min(1.35, speed_mult or 1.15))
    local dur = math.max(0.3, math.min(5.0, duration or 1.5))

    player.components.locomotor:SetExternalSpeedMultiplier(player, "senhai_storm_boost", mult)
    if player._senhai_boost_task ~= nil then
        player._senhai_boost_task:Cancel()
        player._senhai_boost_task = nil
    end
    player._senhai_boost_task = player:DoTaskInTime(dur, function(ent)
        ent._senhai_boost_task = nil
        if ent:IsValid() and ent.components ~= nil and ent.components.locomotor ~= nil then
            ent.components.locomotor:RemoveExternalSpeedMultiplier(ent, "senhai_storm_boost")
        end
    end)
end

--- 严格判定是否允许作为友军/召唤物/AOE 的攻击目标（绝不误伤队友、随从、建筑墙体）
function Helper.IsValidHostileTarget(attacker, target, primary_target)
    if target == nil or not target:IsValid() or target:IsInLimbo() then
        return false
    end
    if target == attacker then
        return false
    end
    if target.components == nil or target.components.combat == nil or target.components.health == nil then
        return false
    end
    if target.components.health:IsDead() then
        return false
    end
    if target:HasTag("playerghost") or target:HasTag("wall") or target:HasTag("senhai_buddy") then
        return false
    end
    local prefab = target.prefab or ""
    if string.find(prefab, "wall", 1, true) ~= nil or string.find(prefab, "fence", 1, true) ~= nil then
        return false
    end

    local pvp = TheNet ~= nil and TheNet:GetPVPEnabled() or false
    if not pvp then
        if target:HasTag("player") or target:HasTag("companion") then
            return false
        end
        local leader = target.components.follower ~= nil and target.components.follower.leader or nil
        if leader ~= nil and leader:IsValid() and (leader:HasTag("player") or leader == attacker) then
            return false
        end
    end

    if attacker ~= nil and attacker:IsValid() and attacker.components ~= nil and attacker.components.combat ~= nil then
        if not attacker.components.combat:CanTarget(target) then
            return false
        end
    end

    local is_hostile = target:HasTag("monster")
        or target:HasTag("hostile")
        or target.components.combat.target == attacker
        or (primary_target ~= nil and primary_target:IsValid() and target.prefab == primary_target.prefab)

    return is_hostile
end

--- 红金猪猪圣光柱 AOE 生成（单座巨型大法阵精准落于目标脚下，视觉圈 1:1 等同真实 AOE 范围！）
function Helper.DoSpikeAttack(attacker, center, amount, damage, planar_damage, latency, dithering, attack_radius)
    if attacker == nil or not attacker:IsValid() or center == nil or not center:IsValid() then
        return
    end
    local x, _, z = center.Transform:GetWorldPosition()
    local radius = math.max(2.4, attack_radius or 2.8)
    local pillar = SpawnPrefab("moonspider_spike_senhai")
    if pillar ~= nil then
        pillar.attack_radius = radius
        pillar.planar_damage = planar_damage or 0
        pillar.components.combat:SetDefaultDamage(damage or 24)
        pillar.Transform:SetPosition(x, 0, z)
        -- 620px 源码中地上红金法阵外圈实像素横轴直径约 435px；DST 1.0 世界半径 ≈ 80px（直径 160px）
        -- 精准 1:1 缩放，让地上亮起的红金猪猪法阵外圈边缘就是真实的 AOE 伤害边界！
        local visual_scale = math.max(1.0, (radius * 160.0) / 435.0)
        pillar.Transform:SetScale(visual_scale, visual_scale, visual_scale)
        pillar:SetOwner(attacker)
        pillar.latency = latency or 0.50
    end
end

--- 检查玩家在当前装备栏配置（原版 BODY / 五格 BACK / 六格）下是否还有空余格位
function Helper.HasInventorySpace(owner, min_empty)
    min_empty = min_empty or 2
    if owner == nil or owner.components == nil or owner.components.inventory == nil then
        return false
    end
    local inv = owner.components.inventory
    local empty = 0
    for j = 1, inv:GetNumSlots() do
        if inv:GetItemInSlot(j) == nil then
            empty = empty + 1
            if empty >= min_empty then
                return true
            end
        end
    end

    local overflow = inv:GetOverflowContainer()
    if overflow ~= nil and overflow.GetNumSlots ~= nil then
        for j = 1, overflow:GetNumSlots() do
            if overflow:GetItemInSlot(j) == nil then
                empty = empty + 1
                if empty >= min_empty then
                    return true
                end
            end
        end
    end
    return empty >= min_empty
end

--- 检查玩家是否能装下自动采摘产出的物品（只要有至少 1 个空格，或者包里已有未满堆叠的同类物品即返回 true）
function Helper.CanAcceptProduct(owner, product_prefab)
    if owner == nil or owner.components == nil or owner.components.inventory == nil then
        return false
    end
    if Helper.HasInventorySpace(owner, 1) then
        return true
    end
    if product_prefab == nil then
        return false
    end
    local inv = owner.components.inventory
    local function has_partial_stack(container)
        if container == nil or container.GetNumSlots == nil then
            return false
        end
        for j = 1, container:GetNumSlots() do
            local item = container:GetItemInSlot(j)
            if item ~= nil and item.prefab == product_prefab
                and item.components.stackable ~= nil
                and not item.components.stackable:IsFull()
            then
                return true
            end
        end
        return false
    end
    return has_partial_stack(inv) or has_partial_stack(inv:GetOverflowContainer())
end

return Helper
