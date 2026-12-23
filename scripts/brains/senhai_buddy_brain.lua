require("behaviours/chaseandattack")
require("behaviours/follow")
require("behaviours/wander")

local Brain = _G.Brain
local BT = _G.BT
local BehaviourNode = _G.BehaviourNode
local PriorityNode = _G.PriorityNode
local IfNode = _G.IfNode
local WhileNode = _G.WhileNode
local ActionNode = _G.ActionNode
local ChaseAndAttack = _G.ChaseAndAttack
local Follow = _G.Follow
local Wander = _G.Wander
local READY = _G.READY
local RUNNING = _G.RUNNING
local SUCCESS = _G.SUCCESS
local FAILED = _G.FAILED

local TELEPORT_DIST_SQ = 20 * 20
local MAX_CHASE_TIME = 8
local MAX_CHASE_DIST = 16
local MIN_BUDDY_SEP = 1.65
local MIN_BUDDY_SEP_SQ = MIN_BUDDY_SEP * MIN_BUDDY_SEP
-- 关键防卡死：MIN_FOLLOW_DIST 设为 0，彻底禁用原版 Follow 的直线盲退 BACKOFF（极易把猪灵顶死在水湾/墙角/地形边缘）
local MIN_FOLLOW_DIST = 0
local MAX_FOLLOW_DIST = 4.8

local function GetOwner(inst)
    local owner = inst._senhai_owner
    if owner ~= nil and owner:IsValid() and not owner:HasTag("playerghost") then
        return owner
    end
    return nil
end

local function GetOwnerPos(inst)
    local owner = GetOwner(inst)
    return owner ~= nil and owner:GetPosition() or inst:GetPosition()
end

local function GetTargetFollowDist(inst)
    local slot = inst._buddy_slot or 1
    return 2.0 + ((slot - 1) % 3) * 0.7
end

local function GetPeerBuddies(inst)
    local staff = inst._senhai_staff
    if staff ~= nil and staff:IsValid() and staff._buddies ~= nil then
        return staff._buddies
    end
    return nil
end

local function IsClearOfPeers(inst, x, z, min_sep_sq)
    local peers = GetPeerBuddies(inst)
    if peers == nil then
        return true
    end
    for _, peer in ipairs(peers) do
        if peer ~= nil and peer ~= inst and peer:IsValid() then
            local px, _, pz = peer.Transform:GetWorldPosition()
            local dx, dz = x - px, z - pz
            if (dx * dx + dz * dz) < min_sep_sq then
                return false
            end
        end
    end
    return true
end

local function FindStepAsideTarget(inst)
    local peers = GetPeerBuddies(inst)
    local owner = GetOwner(inst)
    if peers == nil or owner == nil then
        return nil
    end

    local ix, iy, iz = inst.Transform:GetWorldPosition()
    local ox, _, oz = owner.Transform:GetWorldPosition()
    local closest_peer = nil
    local closest_dsq = MIN_BUDDY_SEP_SQ

    for _, peer in ipairs(peers) do
        if peer ~= nil and peer ~= inst and peer:IsValid()
            and peer.components.health ~= nil and not peer.components.health:IsDead()
            and (inst.GUID > peer.GUID)
        then
            local px, _, pz = peer.Transform:GetWorldPosition()
            local dx, dz = ix - px, iz - pz
            local dsq = dx * dx + dz * dz
            if dsq < closest_dsq then
                closest_dsq = dsq
                closest_peer = peer
            end
        end
    end

    if closest_peer == nil then
        return nil
    end

    local px, _, pz = closest_peer.Transform:GetWorldPosition()
    local away_ang = math.atan2(iz - pz, ix - px)
    if closest_dsq < 0.01 then
        away_ang = math.random() * PI * 2
    end
    for _, deg_off in ipairs({ 0, 40, -40, 85, -85, 130, -130 }) do
        local ang = away_ang + deg_off * DEGREES
        local tx = px + math.cos(ang) * 2.2
        local tz = pz + math.sin(ang) * 2.2
        local odx, odz = tx - ox, tz - oz
        if (odx * odx + odz * odz) <= 25.0
            and TheWorld.Map:IsPassableAtPoint(tx, iy, tz)
            and IsClearOfPeers(inst, tx, tz, MIN_BUDDY_SEP_SQ * 0.85)
        then
            return Vector3(tx, iy, tz)
        end
    end
    return nil
end

--- 持续完整走完的防重叠轻挪节点（带 OnStop 清理 + 0.15s 节流，杜绝与 Follow/Wander 抢控抽搐）
local StepAsideFromPeers = Class(BehaviourNode, function(self, inst)
    BehaviourNode._ctor(self, "StepAsideFromPeers")
    self.inst = inst
    self.dest = nil
    self.start_time = 0
    self.next_allowed = 0
end)

function StepAsideFromPeers:OnStop()
    self.dest = nil
    if self.inst ~= nil and self.inst:IsValid() and self.inst.components.locomotor ~= nil then
        self.inst.components.locomotor:Stop()
    end
end

function StepAsideFromPeers:Visit()
    local now = GetTime()
    if self.status == READY then
        if now < self.next_allowed then
            self.status = FAILED
            return
        end
        local dest = FindStepAsideTarget(self.inst)
        if dest == nil then
            self.status = FAILED
            return
        end
        self.dest = dest
        self.start_time = now
        self.status = RUNNING
        self.inst.components.locomotor:GoToPoint(self.dest, nil, false)
        self:Sleep(0.15)
    elseif self.status == RUNNING then
        if self.dest == nil or (now - self.start_time) > 2.0 then
            self.inst.components.locomotor:Stop()
            self.dest = nil
            self.next_allowed = now + 4.5
            self.status = SUCCESS
            return
        end
        local dsq = self.inst:GetDistanceSqToPoint(self.dest.x, self.dest.y, self.dest.z)
        if dsq <= 0.42 then
            self.inst.components.locomotor:Stop()
            self.dest = nil
            self.next_allowed = now + 4.5
            self.status = SUCCESS
        else
            self.inst.components.locomotor:GoToPoint(self.dest, nil, false)
            self:Sleep(0.15)
        end
    end
end

local function ShouldTeleportToOwner(inst)
    local owner = GetOwner(inst)
    if owner == nil then
        return false
    end
    if inst:GetDistanceSqToInst(owner) > TELEPORT_DIST_SQ then
        return true
    end
    -- 主人上船/下船或跨岛不同平台且距离较远时，立刻闪现归队，避免卡死岸边
    if inst:GetCurrentPlatform() ~= owner:GetCurrentPlatform() and inst:GetDistanceSqToInst(owner) > 64 then
        return true
    end
    return false
end

local function TeleportToOwner(inst, keep_combat_target)
    if inst.TeleportToOwnerSafe ~= nil then
        inst:TeleportToOwnerSafe(keep_combat_target)
        return
    end
    local owner = GetOwner(inst)
    if owner == nil then
        return
    end
    local ox, oy, oz = owner.Transform:GetWorldPosition()
    inst.Transform:SetPosition(ox, oy, oz)
    if not keep_combat_target and inst.components.combat ~= nil then
        inst.components.combat:SetTarget(nil)
    end
end

local function ShouldWalkInChase(inst)
    -- 吐网叽居为远程（6.8 格），用 walk 标志让原版 ChaseAndAttack 严格按 CalcAttackRangeSq 停步输出，绝不强行顶怪贴脸卡住
    return inst._buddy_kind == "spider_spitter"
end

local SenHaiBuddyBrain = Class(Brain, function(self, inst)
    Brain._ctor(self, inst)
end)

function SenHaiBuddyBrain:OnStart()
    local root = PriorityNode({
        IfNode(function() return ShouldTeleportToOwner(self.inst) end, "TeleportToOwner",
            ActionNode(function() TeleportToOwner(self.inst, false) end)),

        WhileNode(function()
            return self.inst._buddy_kind ~= "spider_healer"
                and self.inst.components.combat.target ~= nil
                and GetOwner(self.inst) ~= nil
                and self.inst:GetDistanceSqToInst(GetOwner(self.inst)) < (MAX_CHASE_DIST * MAX_CHASE_DIST)
        end, "AssistCombat",
            ChaseAndAttack(self.inst, MAX_CHASE_TIME, MAX_CHASE_DIST, nil, nil, ShouldWalkInChase)),

        Follow(self.inst, GetOwner, MIN_FOLLOW_DIST, GetTargetFollowDist, MAX_FOLLOW_DIST),

        StepAsideFromPeers(self.inst),

        Wander(self.inst, GetOwnerPos, 4.2, {
            minwalktime = 0.8,
            randwalktime = 0.7,
            minwaittime = 3.0,
            randwaittime = 2.5,
        }),
    }, 0.25)

    self.bt = BT(self.inst, root)
end

return SenHaiBuddyBrain
