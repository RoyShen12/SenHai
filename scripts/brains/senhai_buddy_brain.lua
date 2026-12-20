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

local TELEPORT_DIST_SQ = 26 * 26
local MAX_CHASE_TIME = 6
local MAX_CHASE_DIST = 16
local MIN_BUDDY_SEP = 1.65
local MIN_BUDDY_SEP_SQ = MIN_BUDDY_SEP * MIN_BUDDY_SEP
local MIN_FOLLOW_DIST = 1.6
local MAX_FOLLOW_DIST = 6.8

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
    return 2.4 + ((slot - 1) % 3) * 0.9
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
        local tx = px + math.cos(ang) * 2.4
        local tz = pz + math.sin(ang) * 2.4
        local odx, odz = tx - ox, tz - oz
        if (odx * odx + odz * odz) <= 36.0
            and TheWorld.Map:IsPassableAtPoint(tx, iy, tz)
            and IsClearOfPeers(inst, tx, tz, MIN_BUDDY_SEP_SQ * 0.85)
        then
            return Vector3(tx, iy, tz)
        end
    end
    return nil
end

--- 持续完整走完的防重叠轻挪节点（保持 RUNNING 直到真正走到目标点，外加 4.5s 冷却，彻底杜绝与 Wander 打架抽搐！）
local StepAsideFromPeers = Class(BehaviourNode, function(self, inst)
    BehaviourNode._ctor(self, "StepAsideFromPeers")
    self.inst = inst
    self.dest = nil
    self.start_time = 0
    self.next_allowed = 0
end)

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
    elseif self.status == RUNNING then
        if self.dest == nil or (now - self.start_time) > 2.2 then
            self.inst.components.locomotor:Stop()
            self.dest = nil
            self.next_allowed = now + 4.5
            self.status = SUCCESS
            return
        end
        local dsq = self.inst:GetDistanceSqToPoint(self.dest.x, self.dest.y, self.dest.z)
        if dsq <= 0.36 then
            self.inst.components.locomotor:Stop()
            self.dest = nil
            self.next_allowed = now + 4.5
            self.status = SUCCESS
        else
            self.inst.components.locomotor:GoToPoint(self.dest, nil, false)
        end
    end
end

local function ShouldTeleportToOwner(inst)
    local owner = GetOwner(inst)
    if owner == nil then
        return false
    end
    return inst:GetDistanceSqToInst(owner) > TELEPORT_DIST_SQ
end

local function TeleportToOwner(inst)
    local owner = GetOwner(inst)
    if owner == nil then
        return
    end
    local ox, oy, oz = owner.Transform:GetWorldPosition()
    local base_ang = math.random() * PI * 2
    local placed = false
    for _, deg_off in ipairs({ 0, 45, -45, 90, -90, 135, -135, 180 }) do
        local ang = base_ang + deg_off * DEGREES
        local dist = 2.0 + math.random() * 1.4
        local tx, tz = ox + math.cos(ang) * dist, oz + math.sin(ang) * dist
        if TheWorld.Map:IsPassableAtPoint(tx, oy, tz) and IsClearOfPeers(inst, tx, tz, MIN_BUDDY_SEP_SQ) then
            inst.Transform:SetPosition(tx, oy, tz)
            placed = true
            break
        end
    end
    if not placed then
        inst.Transform:SetPosition(ox, oy, oz)
    end
    inst.components.combat:SetTarget(nil)
    local fx = SpawnPrefab("small_puff")
    if fx ~= nil then
        fx.Transform:SetPosition(inst.Transform:GetWorldPosition())
        fx.Transform:SetScale(0.65, 0.65, 0.65)
    end
end

local SenHaiBuddyBrain = Class(Brain, function(self, inst)
    Brain._ctor(self, inst)
end)

function SenHaiBuddyBrain:OnStart()
    local root = PriorityNode({
        IfNode(function() return ShouldTeleportToOwner(self.inst) end, "TeleportToOwner",
            ActionNode(function() TeleportToOwner(self.inst) end)),

        WhileNode(function()
            return self.inst._buddy_kind ~= "spider_healer"
                and self.inst.components.combat.target ~= nil
                and GetOwner(self.inst) ~= nil
                and self.inst:GetDistanceSqToInst(GetOwner(self.inst)) < (MAX_CHASE_DIST * MAX_CHASE_DIST)
        end, "AssistCombat",
            ChaseAndAttack(self.inst, MAX_CHASE_TIME, MAX_CHASE_DIST)),

        Follow(self.inst, GetOwner, MIN_FOLLOW_DIST, GetTargetFollowDist, MAX_FOLLOW_DIST),

        StepAsideFromPeers(self.inst),

        Wander(self.inst, GetOwnerPos, 5.5, {
            minwalktime = 0.9,
            randwalktime = 0.8,
            minwaittime = 4.0,
            randwaittime = 3.5,
        }),
    }, 0.30)

    self.bt = BT(self.inst, root)
end

return SenHaiBuddyBrain
