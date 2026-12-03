-- DefineSprite_1408 uses random(n) in [0,n), inclusive comparisons, and separate
-- strike and recovery frames. Keep the handbook calculation independent of live rolls.
local Special = require("Enums.GeneralData.Special")

local TowerBattle = {}

local function round(value)
    return math.floor(value + 0.5)
end

local function randomBelow(limit)
    return math.random(0, limit - 1)
end

local function physical(attack, defense, threshold)
    if defense - attack > threshold then
        return 0
    end
    return math.max(1, attack - defense)
end

function TowerBattle.Stats(enemy, player, handbook)
    local id = assert(math.tointeger(tonumber(enemy.ID:match("%d+$"))))
    local m = enemy.attributes
    local p = player.attributes
    local attack, defense = m.ATK, m.DEF
    local specials = m.special
    local timingDamage = specials[Special.TimingBattle]
    local hard = specials[Special.Hard] ~= nil
    if specials[Special.Compete] ~= nil then
        attack = math.max(attack, p.ATK)
    elseif timingDamage ~= nil then
        attack = p.ATK + timingDamage
    end
    local handbookDefense
    if hard then
        -- The Flash handbook compares Hard to hero DEF, while combat compares it to ATK.
        handbookDefense = math.max(defense, p.DEF)
        defense = math.max(defense, p.ATK)
    elseif specials[Special.CharmWeakness] ~= nil and p.BETTER_DF == 1 then
        defense = math.max(0, defense - round(p.DEF / 3))
    end
    return {
        id = id,
        hp = m.MAXHP,
        attack = attack,
        defense = handbook and handbookDefense or defense,
        handbookDefense = handbookDefense or defense,
        miss = m.MISS,
        crit = m.CRIT,
        hits = timingDamage ~= nil and m.TIMING_HITS or specials[Special.MultiHit] or 1,
        style = m.ATTACK_STYLE,
        poison = specials[Special.Poisoning] or -1,
        weak = specials[Special.Weaken] or -1,
        magic = specials[Special.Magic] ~= nil,
        hard = hard,
        timingDamage = timingDamage,
        counterImmune = specials[Special.CounterImmune] ~= nil,
        armorBreakImmune = specials[Special.ArmorBreakImmune] ~= nil
    }
end

function TowerBattle.CounterDamage(m, p)
    local hit = m.magic and m.attack or physical(m.attack, p.DEF, p.NEAR_DF)
    return hit * m.hits
end

-- Ordinary hits only. The hero strikes first and the killing round has no retaliation.
function TowerBattle.Estimate(enemy, player)
    local m = TowerBattle.Stats(enemy, player, false)
    local p = player.attributes
    local perRound = physical(p.ATK, m.defense, p.NEAR_AT) * p.HITS
    if perRound == 0 then
        return nil, m, nil
    end
    local rounds = math.max(0, math.ceil(m.hp / perRound) - 1)
    if rounds > 0 and m.timingDamage ~= nil then
        return nil, m, rounds
    end
    return rounds * TowerBattle.CounterDamage(m, p), m, rounds
end

function TowerBattle.New(enemy, player)
    local p = player.attributes
    return {
        monster = TowerBattle.Stats(enemy, player, false),
        player = player,
        hp = p.HP,
        attack = p.ATK,
        defense = p.DEF,
        miss = p.MISS,
        remaining = p.HITS,
        heroTurn = true,
        energy = 0,
        phase = "hit",
        status = p.STATUS
    }
end

local function heroHit(s, roll)
    local m, p = s.monster, s.player.attributes
    if m.miss >= roll(100) then
        return "miss", 2
    end
    local defense = m.defense
    if p.KING / 3 >= roll(100) and p.KING == 30 and not m.armorBreakImmune then
        s.pierce = true
        defense = defense - round(defense / 1.3)
    end
    local amount = physical(s.attack, defense, p.NEAR_AT)
    if amount == 0 then
        return "hit", 14
    end
    if p.BRAVE * 5 >= roll(100) and p.BRAVE == 3 and s.defense < m.attack and not m.hard then
        s.charge = true
        amount = amount + round(s.defense / 4)
    end
    local critical = p.CRIT >= roll(100)
    m.hp = math.max(0, m.hp - amount * (critical and 2 or 1))
    return critical and "critical" or "hit", p.ATTACK_STYLE
end

local function retaliate(s, strength)
    local m = s.monster
    local amount = physical(m.attack, s.defense, s.player.attributes.NEAR_DF)
    local counter, cost, threshold
    if strength == 10 then
        counter, cost = round(amount / 2), amount
    elseif strength == 20 then
        counter, cost = amount, round(amount / 2)
    elseif strength == 30 and not m.counterImmune then
        counter, cost, threshold = round(m.attack / 3), round(amount / 3), round(m.attack / 2)
    else
        return
    end
    if m.hp <= (threshold or counter) then
        m.hp = 0
    else
        s.hp = s.hp - cost
        m.hp = m.hp - counter
    end
end

local function enemyPhysical(s, roll)
    local m, p = s.monster, s.player.attributes
    if p.KING > 1 and p.KING / 2 >= roll(100) then
        s.charge = true
        retaliate(s, p.KING)
        return "rebound", 2
    end
    local doubled = p.KING / 2 >= roll(100) and (p.KING == 30 or p.KING == 20)
    s.charge = doubled
    local defense = s.defense * (doubled and 2 or 1)
    local amount = physical(m.attack, defense, p.NEAR_DF)
    if amount == 0 then
        if 15 >= roll(100) then
            if m.defense < s.attack and not (doubled and p.KING == 30) then
                -- re_start's class-specific movie ends by setting monshp to zero.
                return "finisher", 10
            end
            -- The empty AVM branch leaves monstimes unchanged.
            s.remaining = s.remaining + 1
            return nil
        end
        local frame = 14
        if p.BRAVE >= 1 then
            frame = 91
        elseif p.INTTER >= 1 then
            frame = 78
        elseif p.KING >= 1 then
            frame = 84
        end
        return "hit", frame
    end
    if p.INTTER - 70 >= roll(100) and (p.INTTER == 100 or p.INTTER == 80) then
        s.charge = true
        s.energy = s.energy + roll(30)
        amount = amount - 50
    end
    local critical = m.crit >= roll(100)
    local dealt = amount * (critical and 2 or 1)
    if dealt >= s.hp then
        -- A killing blow does not consume a monster swing if the cross revives the hero.
        s.remaining = s.remaining + 1
        s.hp = 0
    else
        s.hp = s.hp - dealt
    end
    return critical and "critical" or "hit", m.style
end

local function enemyHit(s, roll)
    local m, p = s.monster, s.player.attributes
    if m.timingDamage ~= nil then
        -- The timing challenge repeats until a successful counter removes the monster's last HP.
        s.remaining = s.remaining + 1
        return "timing", 97
    end
    if s.miss >= roll(100) then
        if p.INTTER > 1 and p.INTTER >= roll(100) then
            if p.INTTER == 60 or p.INTTER == 80 or p.INTTER == 100 then
                s.hp = s.hp + round(m.attack / 5) + (s.hp < 300 and (p.INTTER - 40) * 5 or 0)
            end
            return "heal", 2
        end
        return "miss", 2
    end
    if m.magic then
        local amount = m.attack
        if p.INTTER - 80 >= roll(100) and p.INTTER == 100 then
            s.charge = true
            s.energy = s.energy + amount + roll(20)
            amount = amount - 100
        end
        local critical = m.crit >= roll(100)
        local dealt = amount * (critical and 2 or 1)
        if dealt >= s.hp then
            s.remaining = s.remaining + 1
            s.hp = 0
        else
            s.hp = s.hp - dealt
        end
        return critical and "critical" or "hit", m.style
    end
    local effect, style = enemyPhysical(s, roll)
    if m.poison >= roll(99) + 1 and s.status == 0 then
        s.status = 1
    end
    if m.weak >= roll(99) + 1 and s.status == 0 then
        s.status = 3
    end
    return effect, style
end

function TowerBattle.Strike(s, roll)
    roll = roll or randomBelow
    s.charge, s.pierce = false, false
    local effect, style
    if s.heroTurn then
        effect, style = heroHit(s, roll)
    else
        effect, style = enemyHit(s, roll)
    end
    s.remaining = s.remaining - 1
    return effect, style
end

function TowerBattle.AfterStrike(s)
    if s.monster.hp == 0 then
        return "victory"
    end
    local revived = false
    if s.hp <= 0 then
        if s.player:getAttr("LIFE") <= 0 then
            return "dead"
        end
        s.player:addAttr("LIFE", -1)
        s.hp = 2000
        revived = true
    end
    if s.remaining == 0 then
        s.heroTurn = not s.heroTurn
        s.remaining = s.heroTurn and s.player.attributes.HITS or s.monster.hits
    end
    return "hit", revived
end

function TowerBattle.Settle(s, outcome)
    local p = s.player
    p:setAttr("STATUS", s.status)
    -- Hits, healing, absorbed energy and revival HP belong to this encounter.
    -- Non-HP results (including statuses and a spent cross) retain their SWF rules.
    if outcome == "retreat" then
        return
    elseif outcome == "dead" then
        p:setAttr("HP", 0)
    else
        p:setAttr("HP", s.hp + s.energy)
        if s.status == 3 then
            for _, pair in ipairs({ { "ATK", "LOST_AT" }, { "DEF", "LOST_DF" }, { "MISS", "LOST_MISS" } }) do
                local value = p:getAttr(pair[1])
                p:addAttr(pair[2], value - round(value / 2))
                p:addAttr(pair[1], -p:getAttr(pair[2]))
            end
            p:setAttr("STATUS", 2)
        end
    end
end

return TowerBattle
