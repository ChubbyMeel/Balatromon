local BM = Balatromon
local H = BM.effect_handlers
local attributes = {'Data', 'Vaccine', 'Virus', 'Free'}
local count_fields = {
    Data = 'data_count',
    Vaccine = 'vaccine_count',
    Virus = 'virus_count',
    Free = 'free_count'
}

local function merge_effects(a, b)
    if not a then return b end
    if not b then return a end
    local result = {}
    for key, value in pairs(a) do result[key] = value end
    for key, value in pairs(b) do
        if key == 'mult' or key == 'chips' or key == 'dollars' then
            result[key] = (result[key] or 0) + value
        elseif key == 'xmult' or key == 'xchips' then
            result[key] = (result[key] or 1) * value
        elseif key ~= 'message' or not result.message then
            result[key] = value
        end
    end
    return result
end



local function used_attribute(context, attribute)
    return context.using_consumeable
        and not context.blueprint
        and BM.get_attributed_consumable_attribute(context.consumeable) == attribute
end

local function curimon_effect(card, context)
    if not (context.end_of_round and context.main_eval and not context.blueprint) then return end
    local index = BM.joker_index(card)
    local left = index and index > 1 and G.jokers.cards[index - 1]
    if not BM.is_digimon(left) then return end
    local attribute = BM.get_attribute(left)
    if attribute == 'None' then return end
    if BM.create_attributed_consumable('Planet', attribute, 'curimon_' .. tostring(card.sort_id or 0), card) then
        return {message = attribute .. ' Planet!', colour = G.C.SECONDARY_SET.Planet}
    end
end

local function gurimon_effect(card, context)
    if not (context.end_of_round and context.main_eval and not context.blueprint) then return end
    if BM.big(G.GAME.dollars or 0) <= BM.big(G.GAME.interest_cap or 25) then return end
    if BM.create_attributed_consumable('Tarot', nil, 'gurimon_' .. tostring(card.sort_id or 0), card) then
        return {message = 'Attributed Tarot!', colour = G.C.SECONDARY_SET.Tarot}
    end
end

function BM.gammamon_effect(card, context, e)
    e = e or card.ability.extra
    if context.post_trigger and context.other_card ~= card and BM.is_digimon(context.other_card) and not context.blueprint then
        local attribute = BM.get_attribute(context.other_card)
        local field = count_fields[attribute]
        if field then
            e[field] = (e[field] or 0) + 1
            return {message = attribute .. ' +1', colour = G.C.ATTENTION}
        end
    end
    if not (context.end_of_round and context.main_eval and not context.blueprint) then return end
    local highest = 0
    for _, attribute in ipairs(attributes) do
        highest = math.max(highest, e[count_fields[attribute]] or 0)
    end
    if highest == 0 then return end
    local tied = {}
    for _, attribute in ipairs(attributes) do
        if (e[count_fields[attribute]] or 0) == highest then tied[#tied + 1] = attribute end
    end
    local seed = 'gammamon_' .. tostring(card.sort_id or 0) .. '_' .. tostring(G.GAME.round or 0)
    local attribute = BM.random_element(tied, seed .. '_attribute')
    if BM.create_attributed_consumable(nil, attribute, seed, card) then
        return {message = attribute .. ' Consumable!', colour = G.C.ATTENTION}
    end
end

local function gulusgammamon_effect(card, context)
    local e = card.ability.extra
    if used_attribute(context, 'Virus') then
        e.virus_mult = (e.virus_mult or 0) + 7
        return {message = '+7 Mult', colour = G.C.MULT}
    end
    if context.joker_main and (e.virus_mult or 0) > 0 then return {mult = e.virus_mult} end
end

local function betelgammamon_effect(card, context)
    local e = card.ability.extra
    if used_attribute(context, 'Vaccine') then
        e.vaccine_mult = (e.vaccine_mult or 0) + 3
        return {message = '+3 Mult', colour = G.C.MULT}
    end
    if context.joker_main and (e.vaccine_mult or 0) > 0 then return {mult = e.vaccine_mult} end
end

local function kausgammamon_effect(card, context)
    local e = card.ability.extra
    if used_attribute(context, 'Data') then
        e.data_chips = (e.data_chips or 0) + 15
        return {message = '+15 Chips', colour = G.C.CHIPS}
    end
    if context.joker_main and (e.data_chips or 0) > 0 then return {chips = e.data_chips} end
end

local function wezengammamon_effect(card, context)
    if not used_attribute(context, 'Free') then return end
    local tarot = BM.add_consumable('Tarot', nil, nil, card)
    if not tarot then return end
    BM.clear_attributed_consumable(tarot)
    return {message = 'Tarot!', colour = G.C.SECONDARY_SET.Tarot}
end

local function canoweissmon_effect(card, context)
    local e = card.ability.extra
    if used_attribute(context, 'Vaccine') then
        e.vaccine_xmult = (e.vaccine_xmult or 1) + 0.25
        return {message = '+X0.25 Mult', colour = G.C.MULT}
    end
    if context.joker_main then return {xmult = e.vaccine_xmult or 1} end
end

local function regulusmon_effect(card, context)
    local e = card.ability.extra
    if used_attribute(context, 'Virus') then
        e.virus_xmult = (e.virus_xmult or 1) + 0.3
        return {message = '+X0.3 Mult', colour = G.C.MULT}
    end
    if context.joker_main then return {xmult = e.virus_xmult or 1} end
end

H.curimon = curimon_effect
H.gurimon = gurimon_effect
H.gammamon = BM.gammamon_effect
H.gulusgammamon = gulusgammamon_effect
H.betelgammamon = betelgammamon_effect
H.kausgammamon = kausgammamon_effect
H.wezengammamon = wezengammamon_effect
H.canoweissmon = canoweissmon_effect
H.regulusmon = regulusmon_effect

function BM.gammamon_route(e)
    for _, slug in ipairs(e.evolution_history or {}) do
        if slug == 'betelgammamon' or slug == 'kausgammamon' or slug == 'wezengammamon' then return slug end
    end
end

function BM.siriusmon_rates(route)
    if route == 'betelgammamon' then return 0, 30, 2 end
    if route == 'kausgammamon' then return 0.5, 0, 2 end
    if route == 'wezengammamon' then return 0.5, 30, 0 end
    return 0.25, 15, 1
end

function BM.siriusmon_effect(card, context, e, route)
    local vaccine, data, free = BM.siriusmon_rates(route)
    if vaccine > 0 and used_attribute(context, 'Vaccine') then
        e.vaccine_xmult = (e.vaccine_xmult or 1) + vaccine
        return {message = '+X' .. vaccine .. ' Mult', colour = G.C.MULT}
    end
    if data > 0 and used_attribute(context, 'Data') then
        e.data_chips = (e.data_chips or 0) + data
        return {message = '+' .. data .. ' Chips', colour = G.C.CHIPS}
    end
    if free > 0 and used_attribute(context, 'Free') then
        local made = 0
        for i = 1, free do
            local tarot = BM.add_consumable('Tarot', nil, nil, card)
            if not tarot then break end
            BM.clear_attributed_consumable(tarot)
            made = made + 1
        end
        if made > 0 then return {message = 'Tarot!', colour = G.C.SECONDARY_SET.Tarot} end
    end
    if context.joker_main then
        return {xmult = vaccine > 0 and (e.vaccine_xmult or 1) or 1, chips = data > 0 and (e.data_chips or 0) or 0}
    end
end

function BM.proximamon_applies(card, slug)
    for _, ancestor in ipairs(BM.get_inherited(card)) do
        if ancestor == slug then return false end
    end
    return true
end

H.siriusmon = function(card, context)
    local e = card.ability.extra
    return BM.siriusmon_effect(card, context, e, BM.gammamon_route(e))
end

H.proximamon = function(card, context)
    if BM.proximamon_applies(card, 'siriusmon') then return BM.siriusmon_effect(card, context, card.ability.extra) end
end

local function create_tarot_or_planet(card, seed)
    local edition = BM.negative_creation_edition(card)
    if not G.consumeables or (not edition and not BM.has_room(G.consumeables)) then return end
    local set = BM.random_element({'Tarot', 'Planet'}, seed .. ':' .. tostring(G.GAME and G.GAME.hands_played or 0) .. ':' .. tostring(card.sort_id or 0))
    if BM.add_consumable(set, nil, edition) then return {message = set .. '!', colour = G.C.SECONDARY_SET[set]} end
end

local function has_attributed_consumable()
    for _, held in ipairs(G.consumeables and G.consumeables.cards or {}) do
        local attribute = BM.get_attribute(held)
        if attribute and attribute ~= 'None' then return true end
    end
    return false
end

H.pyonmon = function(card, context)
    if context.end_of_round and context.main_eval and not context.game_over and not context.blueprint and not context.retrigger_joker and has_attributed_consumable() then
        return create_tarot_or_planet(card, 'pyonmon')
    end
end

H.bosamon = function(card, context)
    if context.after and context.main_eval and not context.blueprint and not context.retrigger_joker and G.GAME.blind and G.GAME.blind.chips and BM.big(G.GAME.chips) >= BM.big(G.GAME.blind.chips) * BM.big(0.5) then
        return create_tarot_or_planet(card, 'bosamon')
    end
end

H.angoramon = function(card, context)
    if context.after and context.main_eval and not context.blueprint and not context.retrigger_joker and BM.big(G.GAME.dollars or 0) <= BM.big(0) then
        return create_tarot_or_planet(card, 'angoramon')
    end
end

function BM.symbareangoramon_effect(card, context, limit)
    if context.after and context.main_eval and not context.blueprint and not context.retrigger_joker and BM.big(G.GAME.dollars or 0) <= BM.big(limit) then
        return create_tarot_or_planet(card, 'symbareangoramon')
    end
end

H.symbareangoramon = function(card, context) return BM.symbareangoramon_effect(card, context, 4) end

H.lamortmon = function(card, context)
    if context.end_of_round and context.main_eval and context.game_over and not context.blueprint and not context.retrigger_joker and G.GAME.blind and G.GAME.blind.chips and BM.big(G.GAME.blind.chips) > BM.big(0) and BM.big(G.GAME.chips) >= BM.big(G.GAME.blind.chips) * BM.big(0.15) then
        G.E_MANAGER:add_event(Event({
            trigger = 'after',
            delay = 0.1,
            func = function()
                if card and not card.REMOVED then card:start_dissolve() end
                return true
            end
        }))
        return {saved = true, message = 'Saved!', colour = G.C.RED}
    end
end

H.diarbbitmon = function(card, context)
    local result = H.wezengammamon(card, context)
    if context.using_consumeable and context.consumeable and not context.blueprint and not context.retrigger_joker and SMODS.pseudorandom_probability(card, 'diarbbitmon_copy', 1, 3) then
        local target = context.consumeable
        local copy = copy_card(target)
        copy:set_edition({negative = true}, true)
        local attribute = BM.get_attributed_consumable_attribute(target)
        if attribute then BM.set_attributed_consumable(copy, attribute) end
        copy:add_to_deck()
        G.consumeables:emplace(copy)
        return merge_effects(result, {message = 'Copied!'})
    end
    return result
end

local function left_of(card)
    local i = BM.joker_index(card)
    return i and G.jokers and G.jokers.cards[i - 1]
end

local function boss_active()
    local blind = G.GAME and G.GAME.blind
    return blind and blind.boss and not blind.disabled
end

local function tesla_guard(card)
    if BM.get_card_slug(card) == 'teslajellymon' then return true end
    for _, slug in ipairs(BM.get_inherited(card)) do
        if slug == 'teslajellymon' then return true end
    end
    return false
end

function BM.care_guarded(target)
    for _, card in ipairs(G.jokers and G.jokers.cards or {}) do
        if BM.is_active_digimon(card) and left_of(card) == target and tesla_guard(card) then return true end
    end
    return false
end

function BM.prevent_boss_debuff(target)
    if not boss_active() then return false end

    if target.playing_card then
        local guarded = false
        for _, card in ipairs(G.jokers and G.jokers.cards or {}) do
            if BM.is_active_digimon(card) then
                local slug = BM.get_card_slug(card)
                if slug == 'jellymon_hidden' then
                    card.ability.extra.protected = true
                    guarded = true
                elseif slug == 'puyomon' and card.ability.extra.guard_id == target.playing_card then
                    guarded = true
                end
            end
        end
        if guarded then BM.note_card_protected(target) end
        return guarded
    end

    if not BM.is_digimon(target) then return false end

    for _, card in ipairs(G.jokers and G.jokers.cards or {}) do
        if BM.is_active_digimon(card) then
            local slug = BM.get_card_slug(card)
            local left = left_of(card)
            if (slug == 'jellymon_unfurl' and (target == card or target == left)) or (target == left and tesla_guard(card)) then
                BM.note_card_protected(target)
                return true
            end
        end
    end
    return false
end

local function swap_jelly(card)
    local center = G.P_CENTERS[BM.center_key('jellymon_unfurl')]
    if not center then return end

    local old = copy_table(card.ability.extra or {})
    local value = card.ability.extra_value or 0
    old.protected = nil

    BM.on_remove(card, 'jellymon_hidden')
    card:set_ability(center, nil, true)
    card.ability.extra_value = value
    for k, v in pairs(old) do card.ability.extra[k] = v end
    BM.on_add(card, 'jellymon_unfurl')
    card:set_cost()
    card:juice_up(1.2, 0.8)
end

H.puyomon = function(card, context)
    if not ((context.hand_drawn or context.first_hand_drawn) and context.main_eval and not context.blueprint) then return end
    local e = card.ability.extra
    e.guard_id = nil
    if not boss_active() or not G.hand or #G.hand.cards == 0 then return end

    local round = G.GAME.current_round or {}
    local target = BM.random_element(G.hand.cards, 'puyomon_' .. tostring(card.sort_id or 0) .. '_' .. tostring(round.hands_played or 0) .. '_' .. tostring(round.discards_used or 0))
    if not target then return end

    e.guard_id = target.playing_card
    SMODS.recalc_debuff(target)
    return {message = 'Protected!', colour = G.C.GREEN}
end

H.puyoyomon = function(card, context)
    if not (context.selling_self and not context.blueprint) then return end
    local changed = false
    for _, target in ipairs(G.playing_cards or {}) do
        if target.debuff then
            target:set_debuff(false)
            changed = true
        end
    end
    if changed then return {message = 'Enabled!', colour = G.C.GREEN} end
end

H.jellymon_hidden = function(card, context)
    local e = card.ability.extra
    if context.end_of_round and context.main_eval and not context.blueprint and e.protected then
        e.protected = false
        G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.15, func = function()
            if card and not card.REMOVED and BM.get_card_slug(card) == 'jellymon_hidden' then swap_jelly(card) end
            return true
        end}))
        return {message = 'Unfurl!', colour = G.C.ATTENTION}
    end
end

H.jellymon_unfurl = function() end
H.teslajellymon = function() end

function BM.thetismon_effect(card, context, odds, key)
    if not (context.end_of_round and context.main_eval and not context.blueprint and not context.retrigger_joker) then return end
    if not SMODS.pseudorandom_probability(card, key, 1, odds) then return end

    local options = {}
    for _, target in ipairs(G.jokers and G.jokers.cards or {}) do
        if BM.is_digimon(target) and target.ability and target.ability.extra and not target.ability.extra.permanently_disabled then
            local e = target.ability.extra
            if (e.care_mistakes or 0) > 0 then options[#options + 1] = {card = target, kind = 'care'} end
            if (e.hunger or 1) > 1 then options[#options + 1] = {card = target, kind = 'hunger'} end
        end
    end

    if #options == 0 then return end
    local pick = BM.random_element(options, (key == 'thetismon_reset' and 'thetismon_pick_' or 'inherit_thetismon_pick_') .. tostring(card.sort_id or 0) .. '_' .. tostring(G.GAME.round or 0))
    if not pick then return end

    local e = pick.card.ability.extra
    if pick.kind == 'care' then
        BM.set_care_value(pick.card, 'care_mistakes', 0)
        e.care_crisis = nil
        BM.care_animation(pick.card, 'Care Reset!', G.C.GREEN)
        return {message = 'Care Reset!', colour = G.C.GREEN}
    end

    BM.set_care_value(pick.card, 'hunger', 1)
    BM.care_animation(pick.card, 'Hunger Reset!', G.C.GREEN)
    return {message = 'Hunger Reset!', colour = G.C.GREEN}
end

H.thetismon = function(card, context)
    return BM.thetismon_effect(card, context, 10, 'thetismon_reset')
end

H.amphimon = function(card, context)
    if context.joker_main then return {xmult = card.ability.extra.xmult or 1} end
end

local function held_consumables(filter)
    local count = 0
    for _, held in ipairs(G.consumeables and G.consumeables.cards or {}) do
        if not filter or filter(held) then count = count + 1 end
    end
    return count
end

local function tarot_or_planet(card)
    local center = card.config and card.config.center
    return center and (center.set == 'Tarot' or center.set == 'Planet')
end

local function non_negative(card)
    return not (card.edition and card.edition.negative)
end

H.fufumon = function(card, context)
    if context.joker_main then
        local count = held_consumables(tarot_or_planet)
        if count > 0 then return {mult = count * 2} end
    end
end

H.kyokyomon = function(card, context)
    if context.joker_main then
        local count = held_consumables()
        if count > 0 then return {mult = count * 3} end
    end
end

H.ryudamon = function(card, context)
    if context.joker_main then
        local count = held_consumables(function(held) return not BM.is_food_card(held) end)
        if count > 0 then return {mult = count * 5} end
    end
end

function BM.ginryumon_effect(card, context, e)
    e.mult = e.mult or 0
    if context.end_of_round and context.main_eval and not context.blueprint then
        local count = held_consumables(non_negative)
        if count > 0 then
            e.mult = e.mult + count * 6
            return {message = '+' .. tostring(count * 6) .. ' Mult', colour = G.C.MULT}
        end
    end
    if context.joker_main and e.mult > 0 then return {mult = e.mult} end
end

H.ginryumon = function(card, context) return BM.ginryumon_effect(card, context, card.ability.extra) end

H.hisyaryumon = function(card, context)
    local e = card.ability.extra
    e.xmult = e.xmult or 1
    if context.end_of_round and context.main_eval and not context.blueprint then
        local total = held_consumables()
        if total == 0 then
            if e.xmult ~= 1 then
                e.xmult = BM.reset_mult(card, e.xmult, 1)
                return {message = 'Reset!', colour = G.C.MULT}
            end
            return
        end
        local count = held_consumables(non_negative)
        if count > 0 then
            e.xmult = e.xmult + 0.4 * count
            return {message = 'X' .. string.format('%.2f', e.xmult) .. ' Mult', colour = G.C.MULT}
        end
    end
    if context.joker_main then return {xmult = e.xmult} end
end

H.ouryumon = function(card, context)
    local e = card.ability.extra
    e.emult = e.emult or 1
    if context.end_of_round and context.main_eval and not context.blueprint then
        local total = held_consumables()
        if total == 0 then
            if e.emult ~= 1 then
                e.emult = 1
                return {message = 'Reset!', colour = G.C.MULT}
            end
            return
        end
        local count = held_consumables(non_negative)
        if count > 0 then
            e.emult = e.emult + 0.04 * count
            return {message = '^' .. string.format('%.2f', e.emult) .. ' Mult', colour = G.C.MULT}
        end
    end
    if context.joker_main then BM.emult(card, e.emult) end
end

local function x_used()
    return G.GAME and G.GAME.balatromon_x_used or 0
end

local exposure_targets = {dorumon = 'raptordramon', dorugamon = 'grademon', dorugreymon = 'alphamon'}

local function exposure_option(card)
    local target = exposure_targets[BM.get_card_slug(card)]
    for _, option in ipairs(BM.get_valid_evolutions(card, 'antibody_exposure')) do
        if option.slug == target then return option end
    end
end

local function expose(card, context)
    if not (context.end_of_round and context.main_eval and not context.blueprint and not context.retrigger_joker and not context.game_over) then return end
    if card._bm_exposure or not BM.is_bond_full(card) then return end
    if not exposure_option(card) then return end
    for _, held in ipairs(G.consumeables and G.consumeables.cards or {}) do
        if held.config.center.key == 'c_' .. BM.PREFIX .. '_x_antibody' and not held._bm_exposure then
            card._bm_exposure = true
            held._bm_exposure = true
            G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.2, func = function()
                card._bm_exposure = nil
                if not card.REMOVED and not held.REMOVED and held.area == G.consumeables then
                    local choice = exposure_option(card)
                    if choice and BM.perform_digivolution(card, choice, 'antibody_exposure') then
                        G.GAME.balatromon_x_used = x_used() + 1
                        G.consumeables:remove_card(held)
                        held:start_dissolve()
                    end
                end
                held._bm_exposure = nil
                return true
            end}))
            return {message = 'Antibody Exposure!', colour = G.C.PURPLE}
        end
    end
end

H.dodomon = function(card, context)
    if context.selling_self and not context.blueprint then
        if BM.add_consumable('DigiItem', 'c_' .. BM.PREFIX .. '_x_antibody', nil, card) then
            return {message = 'X-Antibody!', colour = G.C.PURPLE}
        end
    end
end

H.dorimon = function(card, context)
    if context.joker_main then return {mult = card.ability.extra.mult or 3} end
end

H.dorumon = function(card, context)
    if context.joker_main then return {mult = 5 * x_used()} end
    return expose(card, context)
end

H.dorugamon = function(card, context)
    if context.joker_main then return {mult = 10 * x_used()} end
    return expose(card, context)
end

function BM.raptordramon_effect(card, context, e)
    if context.setting_blind and context.main_eval and not context.blueprint and not context.retrigger_joker then
        local blind = context.blind or G.GAME.blind
        if blind and blind.boss then
            e.active = true
            return {message = 'Active!', colour = G.C.PURPLE}
        end
    end
    if context.end_of_round and context.main_eval and not context.blueprint and not context.retrigger_joker and not context.game_over and e.active then
        local pool = {}
        for _, target in ipairs(G.jokers.cards) do
            if BM.is_x_antibody_viable(target) then pool[#pool + 1] = target end
        end
        if #pool == 0 then return end
        local target = BM.random_element(pool, 'raptordramon_' .. tostring(card.sort_id or 0) .. '_' .. tostring(G.GAME.round or 0))
        if BM.apply_x_antibody(target) then
            e.active = false
            return {message = 'X-Antibody!', colour = G.C.PURPLE}
        end
    end
end

H.raptordramon = function(card, context) return BM.raptordramon_effect(card, context, card.ability.extra) end

H.dorugreymon = function(card, context)
    if context.joker_main then return {xmult = 1 + 0.3 * x_used()} end
    return expose(card, context)
end

H.grademon = function(card, context)
    if context.retrigger_joker_check and not context.retrigger_joker then
        local i = BM.joker_index(card)
        if i and i > 1 and context.other_card == G.jokers.cards[i - 1] and BM.is_digimon(context.other_card) and BM.has_x_antibody(context.other_card) then
            return {repetitions = 1}
        end
    end
end

H.dorugoramon = function(card, context)
    if context.joker_main then BM.emult(card, 1 + 0.03 * x_used()) end
end

H.alphamon = function(card, context)
    if context.retrigger_joker_check and context.other_card ~= card and not context.retrigger_joker and BM.is_digimon(context.other_card) and BM.has_x_antibody(context.other_card) then
        return {repetitions = 1}
    end
end

H.alphamon_ouryuken = function(card, context)
    if context.joker_main then
        BM.emult(card, 1 + 0.03 * x_used())
        local count = G.consumeables and #G.consumeables.cards or 0
        if count > 0 then BM.echips(card, 1.05 ^ count) end
    end
    if not (G.consumeables and #G.consumeables.cards > 0) then
        return H.alphamon(card, context)
    end
end

function BM.on_x_antibody_seen(area, card)
    if (area == G.shop_jokers or area == G.pack_cards) and card.config.center.key == 'c_' .. BM.PREFIX .. '_x_antibody' and not card._bm_x_seen then
        card._bm_x_seen = true
        for _, joker in ipairs(G.jokers.cards) do
            if BM.get_card_slug(joker) == 'dorimon' and BM.is_active_digimon(joker) then
                joker.ability.extra.mult = (joker.ability.extra.mult or 3) + 2
                card_eval_status_text(joker, 'extra', nil, nil, nil, {message = '+2 Mult', colour = G.C.MULT})
            end
        end
    end
end

function BM.reset_mult(card, value, base)
    local keep = 0
    for _, slug in ipairs(BM.get_inherited(card)) do
        keep = keep + (BM.inherited_defs[slug].reset_keep or 0)
    end
    return base + ((value or base) - base) * keep
end

local loog_rolls = {
    fusamon = {2, 3},
    bowmon = {3, 4, 5},
    loogamon = {6, 7, 8, 9, 10}
}

local function loog_roll(card, slug)
    return BM.random_element(loog_rolls[slug], slug .. '_' .. tostring(card.sort_id or 0))
end

local function loog_used(context, sets)
    return context.using_consumeable and context.consumeable
        and sets[context.consumeable.config.center.set]
        and not context.blueprint and not context.retrigger_joker
end

local function loog_boss_reset(context)
    return context.blind_defeated and BM.is_boss()
        and not context.blueprint and not context.retrigger_joker
end

H.fusamon = function(card, context)
    local e = card.ability.extra
    if loog_used(context, {Tarot = true}) then
        local n = loog_roll(card, 'fusamon')
        e.mult = (e.mult or 0) + n
        return {message = '+' .. n .. ' Mult', colour = G.C.MULT}
    end
    if context.end_of_round and context.main_eval and not context.blueprint and not context.retrigger_joker then
        e.mult = BM.reset_mult(card, e.mult, 0)
    end
    if context.joker_main then return {mult = e.mult or 0} end
end

H.bowmon = function(card, context)
    local e = card.ability.extra
    if loog_used(context, {Tarot = true, DigiItem = true}) then
        local n = loog_roll(card, 'bowmon')
        e.mult = (e.mult or 0) + n
        return {message = '+' .. n .. ' Mult', colour = G.C.MULT}
    end
    if context.end_of_round and context.main_eval and not context.blueprint and not context.retrigger_joker then
        e.rounds = (e.rounds or 0) + 1
        if e.rounds >= 2 then
            e.mult = BM.reset_mult(card, e.mult, 0)
            e.rounds = 0
        end
    end
    if context.joker_main then return {mult = e.mult or 0} end
end

H.loogamon = function(card, context)
    local e = card.ability.extra
    if context.using_consumeable and not context.blueprint and not context.retrigger_joker then
        local n = loog_roll(card, 'loogamon')
        e.mult = (e.mult or 0) + n
        return {message = '+' .. n .. ' Mult', colour = G.C.MULT}
    end
    if loog_boss_reset(context) then e.mult = BM.reset_mult(card, e.mult, 0) end
    if context.joker_main then return {mult = e.mult or 0} end
end

H.loogarmon = function(card, context)
    local e = card.ability.extra
    if (context.using_consumeable or (context.selling_card and context.card and context.card.area == G.consumeables))
        and not context.blueprint and not context.retrigger_joker then
        e.mult = (e.mult or 0) + 20
        return {message = '+20 Mult', colour = G.C.MULT}
    end
    if context.end_of_round and context.main_eval and not context.blueprint and not context.retrigger_joker then
        e.mult = BM.reset_mult(card, e.mult, 0)
    end
    if context.joker_main then return {mult = e.mult or 0} end
end

H.soloogarmon = function(card, context, inherited)
    local e = inherited or card.ability.extra
    if context.using_consumeable and not context.blueprint and not context.retrigger_joker then
        e.solo_xmult = (e.solo_xmult or 1) + 0.25
        return {message = 'XMult Up!', colour = G.C.MULT}
    end
    if loog_boss_reset(context) then e.solo_xmult = BM.reset_mult(card, e.solo_xmult, 1) end
    if context.joker_main then return {xmult = e.solo_xmult or 1} end
end

H.helloogarmon = function(card, context, inherited)
    local e = inherited or card.ability.extra
    if context.selling_card and not context.blueprint and not context.retrigger_joker then
        e.hello_xmult = (e.hello_xmult or 1) + 0.75
        return {message = 'XMult Up!', colour = G.C.MULT}
    end
    if loog_boss_reset(context) then e.hello_xmult = BM.reset_mult(card, e.hello_xmult, 1) end
    if context.joker_main then return {xmult = e.hello_xmult or 1} end
end

H.fenrirloogamon = function(card, context, inherited)
    local e = inherited or card.ability.extra
    local solo = H.soloogarmon(card, context, e)
    local hello = H.helloogarmon(card, context, e)
    if context.joker_main then
        return {xmult = (e.solo_xmult or 1) * (e.hello_xmult or 1)}
    end
    return solo or hello
end

local function pulse_hand(context)
    local hand = context.scoring_name
    return hand and G.GAME.hands[hand] and G.GAME.hands[hand].played or 0
end

local function pulse_straight(context)
    return BM.contains_hand(context, 'Straight')
end

local function pulse_low(cards)
    local low
    for _, played in ipairs(cards or {}) do
        if not SMODS.has_no_rank(played) then
            local rank = BM.get_rank(played)
            if rank and (not low or rank < low) then low = rank end
        end
    end
    return low
end

local function pulse_spawn(full)
    if not BM.has_room(G.jokers) then return end
    local new = SMODS.add_card{set = 'Joker', key = BM.center_key('pulsemon'), area = G.jokers, key_append = 'pulsemon_reborn'}
    if new then
        new:add_sticker(BM.PREFIX .. '_fasting', true)
        if full then new.ability.extra.bond = BM.get_bond_max(new) end
    end
end

H.dokimon = function(card, context)
    if context.joker_main then
        local round = G.GAME.current_round or {}
        local seed = 'dokimon_' .. tostring(card.sort_id or 0) .. '_' .. tostring(round.hands_played or 0)
        local roll = pseudorandom(pseudoseed(seed), 4, 40)
        return {chips = roll}
    end
end

H.bibimon = function(card, context)
    local e = card.ability.extra
    if context.before and context.main_eval and not context.blueprint and not context.retrigger_joker and context.scoring_name == 'High Card' then
        e.chips = (e.chips or 0) + 2 * #(context.scoring_hand or {})
        return {message = 'Chips Up!', colour = G.C.CHIPS}
    end
    if context.joker_main then return {chips = e.chips or 0} end
end

H.pulsemon = function(card, context)
    if context.joker_main then return {chips = 3 * pulse_hand(context)} end
end

H.runnermon = function(card, context)
    local e = card.ability.extra
    if context.before and context.main_eval and not context.blueprint and not context.retrigger_joker and pulse_straight(context) then
        e.chips = (e.chips or 0) + 20
        return {message = '+20 Chips', colour = G.C.CHIPS}
    end
    if context.joker_main then return {chips = e.chips or 0} end
end

H.bulkmon = function(card, context)
    if context.joker_main then return {xchips = math.max(1, pulse_hand(context))} end
end

H.exermon = function(card, context)
    local e = card.ability.extra
    if context.before and context.main_eval and not context.blueprint and not context.retrigger_joker and context.scoring_name == 'Two Pair' then
        e.chips = (e.chips or 0) + 13
        return {message = '+13 Chips', colour = G.C.CHIPS}
    end
    if context.joker_main then return {chips = e.chips or 0} end
end

H.namakemon = function(card, context)
    local e = card.ability.extra
    if context.before and context.main_eval and not context.blueprint and not context.retrigger_joker and BM.contains_hand(context, 'Flush') then
        e.chips = (e.chips or 0) + 10
        return {message = '+10 Chips', colour = G.C.CHIPS}
    end
    if context.joker_main then return {chips = e.chips or 0} end
end

H.pistmon = function(card, context)
    local e = card.ability.extra
    if context.before and context.main_eval and not context.blueprint and not context.retrigger_joker and pulse_straight(context) then
        local amount = (pulse_low(context.scoring_hand) or 0) > 8 and 42 or 21
        e.chips = (e.chips or 0) + amount
        return {message = '+' .. amount .. ' Chips', colour = G.C.CHIPS}
    end
    if context.joker_main then return {chips = e.chips or 0} end
end

H.footmon = function(card, context)
    local e = card.ability.extra
    if context.joker_main then
        if not context.blueprint and pulse_low(G.hand and G.hand.cards) == 2 then
            e.xchips = (e.xchips or 1) + 0.1
        end
        return {xchips = e.xchips or 1}
    end
end

H.boutmon = function(card, context)
    if context.joker_main then return {xchips = math.max(1, 2 * pulse_hand(context))} end
end

H.divemon = function(card, context)
    if context.selling_self and not context.blueprint then
        ease_ante(-2)
        G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.1, func = function()
            pulse_spawn(false)
            return true
        end}))
    end
end

H.climbmon = function(card, context)
    local e = card.ability.extra
    if context.before and context.main_eval and not context.blueprint and not context.retrigger_joker and BM.contains_hand(context, 'Pair') then
        e.xmult = (e.xmult or 1) + 0.1
        return {message = 'XMult Up!', colour = G.C.MULT}
    end
    if context.joker_main then return {xmult = e.xmult or 1} end
end

H.tempomon = function(card, context, e)
    e = e or card.ability.extra
    if context.before and context.main_eval and not context.blueprint and not context.retrigger_joker then e.triggers = 0 end
    if context.individual and context.cardarea == G.play and not context.blueprint then
        e.triggers = (e.triggers or 0) + 1
    end
    if context.joker_main then return {xchips = 1 + (e.triggers or 0) * 0.2} end
end

H.archillesmon = function(card, context)
    local e = card.ability.extra
    if context.before and context.main_eval and not context.blueprint and not context.retrigger_joker then
        e.has_two = BM.contains_rank(context.full_hand or context.scoring_hand, 2)
        if not e.has_two then return H.pistmon(card, context) end
    end
    if context.individual and context.cardarea == G.play and BM.card_has_rank(context.other_card, 2) and not context.blueprint then
        e.xchips = (e.xchips or 1) + 0.2
        return {message = 'XChips Up!', colour = G.C.CHIPS}
    end
    if context.joker_main then
        if e.has_two then return {xchips = e.xchips or 1} end
        return {chips = e.chips or 0}
    end
end

H.shroudmon = function(card, context)
    local e = card.ability.extra
    if context.before and context.main_eval and not context.blueprint and not context.retrigger_joker then
        e.plays = e.plays or {}
        local hand = context.scoring_name
        e.plays[hand] = (e.plays[hand] or 0) + 1
    end
    if context.joker_main then
        local count = e.plays and e.plays[context.scoring_name] or 0
        BM.echips(card, 1 + count * 0.05)
    end
    if context.end_of_round and context.main_eval and not context.blueprint and not context.retrigger_joker then e.plays = {} end
end

local function pulse_most(hand)
    local count = G.GAME.hands[hand] and G.GAME.hands[hand].played or 0
    for key, data in pairs(G.GAME.hands) do
        if key ~= hand and (data.played or 0) > count then return false end
    end
    return true
end

H.kazuchimon = function(card, context, e)
    e = e or card.ability.extra
    if context.before and context.main_eval and not context.blueprint and not context.retrigger_joker then
        e.most = pulse_most(context.scoring_name)
    end
    if context.before and context.main_eval and e.most and not context.blueprint and not context.retrigger_joker then
        for _, played in ipairs(context.full_hand or {}) do
            played.ability.perma_x_chips = (played.ability.perma_x_chips or 1) + 1
        end
        return {message = 'XChips Up!', colour = G.C.CHIPS}
    end
    if context.joker_main and not e.most then return H.bulkmon(card, context) end
end

H.surfimon = function(card, context)
    if context.selling_self and not context.blueprint then
        ease_ante(-4)
        G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.1, func = function()
            pulse_spawn(true)
            return true
        end}))
    end
end

function BM.shivamon_guarantees(played)
    for _, joker in ipairs(G.jokers.cards) do
        if BM.get_card_slug(joker) == 'shivamon' and BM.is_active_digimon(joker)
            and joker.ability.extra.pairs and joker.ability.extra.pairs[played.playing_card] then
            return true
        end
    end
    return false
end

H.shivamon = function(card, context)
    local e = card.ability.extra
    if context.before and context.main_eval and not context.blueprint and not context.retrigger_joker then
        e.pairs = {}
        for _, pair in ipairs(context.poker_hands and context.poker_hands.Pair or {}) do
            for _, played in ipairs(pair) do e.pairs[played.playing_card] = true end
        end
        if next(e.pairs) then
            e.xmult = (e.xmult or 1) + 0.2
            return {message = 'XMult Up!', colour = G.C.MULT}
        end
    end
    if context.fix_probability and context.from_roll and context.trigger_obj then
        local target = context.trigger_obj
        if target.playing_card and e.pairs and e.pairs[target.playing_card] then
            return {numerator = context.denominator}
        end
    end
    if context.joker_main then return {xmult = e.xmult or 1} end
end

H.fenrirloogamon_takemikazuchi = function(card, context)
    local e = card.ability.extra
    local ante = G.GAME.round_resets.ante
    if not e.ante then e.ante = ante end
    if ante >= e.ante + 2 or ante < e.ante then
        e.emult, e.echips, e.ante = 1, 1, ante
    end
    if context.using_consumeable and not context.blueprint and not context.retrigger_joker then
        e.emult = (e.emult or 1) + 0.15
        return {message = '^Mult Up!', colour = G.C.MULT}
    end
    if context.selling_card and context.card.area == G.consumeables and not context.blueprint and not context.retrigger_joker then
        e.echips = (e.echips or 1) + 0.1
        return {message = '^Chips Up!', colour = G.C.CHIPS}
    end
    if context.joker_main then
        BM.emult(card, e.emult or 1)
        BM.echips(card, e.echips or 1)
    end
end

local stages = {Fresh = 1, ['In-Training'] = 2, Rookie = 3, Champion = 4, Ultimate = 5, Mega = 6, Beyond = 7}

local function neighbours(card)
    for i, joker in ipairs(G.jokers.cards) do
        if joker == card then return G.jokers.cards[i - 1], G.jokers.cards[i + 1] end
    end
end

local function replace_inherited(card, context, level)
    if not context.selling_self or context.blueprint or context.retrigger_joker or not BM.is_active_digimon(card) then return end
    local left, right = neighbours(card)
    if not BM.is_digimon(left) or not BM.is_digimon(right) or right.ability.eternal or right.REMOVED or right.getting_sliced then return end
    local slug = BM.get_card_slug(right)
    local donor_level = stages[BM.get_stage(right)]
    if not donor_level or donor_level > level or not BM.can_grant_inherited(left, slug, right) then return end
    local inherited = BM.get_inherited(left)
    local remove_level = level == 3 and donor_level or level
    local removed
    for i = #inherited, 1, -1 do
        local def = BM.joker_defs[inherited[i]]
        if def and stages[def.stage] == remove_level then removed = inherited[i]; break end
    end
    if not BM.grant_inherited(left, slug, right) then return end
    if removed then BM.thrash(left, removed) end
    right.getting_sliced = true
    G.jokers:remove_card(right)
    right:start_dissolve()
    BM.care_animation(left, 'Inherited!', G.C.ATTENTION)
    return {message = 'Transferred!'}
end

H.gemmon = function(card, context) return replace_inherited(card, context, 3) end
H.liskmon = function(card, context) return replace_inherited(card, context, 4) end
H.reptilimon = function(card, context) return replace_inherited(card, context, 5) end
H.rubeusdramon = function(card, context)
    if not context.selling_self or context.blueprint or context.retrigger_joker or not BM.is_active_digimon(card) then return end
    local left = neighbours(card)
    if not BM.is_digimon(left) then return end
    local pool = {}
    for slug in pairs(BM.inherited_defs) do
        if BM.can_grant_inherited(left, slug) then pool[#pool + 1] = slug end
    end
    if #pool == 0 then return end
    table.sort(pool)
    local slug = BM.random_element(pool, 'rubeusdramon_inherited')
    if BM.grant_inherited(left, slug) then
        BM.care_animation(left, 'Inherited!', G.C.ATTENTION)
        return {message = 'Inherited!'}
    end
end

H.bommon = function(card, context)
    if not context.selling_self or context.blueprint or context.retrigger_joker then return end
    local pool = {}
    for _, joker in ipairs(G.jokers.cards) do
        if joker ~= card and BM.is_digimon(joker) and not BM.is_d_brigade(joker) and not joker.REMOVED and not joker.getting_sliced then pool[#pool + 1] = joker end
    end
    if #pool > 0 then BM.recruit_d_brigade(BM.random_element(pool, 'bommon_recruit')) end
end

H.commandramon = function(card, context)
    if context.joker_main then return {mult = 2 * BM.count_d_brigade()} end
end

H.hi_commandramon = function(card, context)
    if context.joker_main then return {chips = 5 * BM.count_d_brigade()} end
end

function BM.d_brigade_mult(card, context, rate)
    local source = context.blueprint_card or card
    local target = context.other_joker
    if not target or target == source or target.debuff or not BM.is_d_brigade(target) then return end
    local count = 0
    for _, joker in ipairs(G.jokers.cards) do
        if joker ~= source and not joker.debuff and not joker.REMOVED and not joker.getting_sliced and BM.is_d_brigade(joker) then
            if joker == target then return {xmult = 1 + rate / (1 + rate * count), card = target} end
            count = count + 1
        end
    end
end

H.cargodramon = function(card, context) return BM.d_brigade_mult(card, context, 0.25) end
H.brigadramon = function(card, context) return BM.d_brigade_mult(card, context, 0.5) end

H.tankdramon = function(card, context)
    if not (context.end_of_round and context.main_eval and not context.blueprint and not context.retrigger_joker) then return end
    local foods = {'food', 'hefty_food', 'frozen_meal', 'spicy_buffet'}
    for _, joker in ipairs(G.jokers.cards) do
        if BM.is_d_brigade(joker) and not joker.REMOVED and not joker.getting_sliced and BM.has_room(G.consumeables) and SMODS.pseudorandom_probability(card, 'tankdramon_food_' .. tostring(joker.sort_id or 0), 1, 10) then
            local food = BM.random_element(foods, 'tankdramon_food_type')
            SMODS.add_card{set = 'DigiItem', area = G.consumeables, key = 'c_' .. BM.PREFIX .. '_' .. food, edition = BM.negative_creation_edition(card)}
            joker:juice_up()
        end
    end
end

function BM.darkdramon_consume(card)
    local e = card.ability.extra
    if e.darkdramon_consumed or card._bm_darkdramon_pending then return end
    card._bm_darkdramon_pending = true
    G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0, func = function()
        card._bm_darkdramon_pending = nil
        if card.REMOVED or card.area ~= G.jokers or BM.get_card_slug(card) ~= 'darkdramon' or card.ability.extra ~= e or e.darkdramon_consumed then return true end
        e.darkdramon_consumed = true
        local pool = {}
        for _, joker in ipairs(G.jokers.cards) do
            if joker ~= card and BM.is_d_brigade(joker) and not joker.ability.eternal and not joker.REMOVED and not joker.getting_sliced then pool[#pool + 1] = joker end
        end
        for _, joker in ipairs(pool) do
            joker.getting_sliced = true
            G.jokers:remove_card(joker)
            joker:start_dissolve()
            e.xmult = (e.xmult or 1) + 1
        end
        if #pool > 0 then BM.care_animation(card, 'Consumed!', G.C.MULT) end
        return true
    end}))
end

H.darkdramon = function(card, context)
    if context.joker_main then return {xmult = card.ability.extra.xmult or 1} end
end

H.chaosmon = function(card, context)
    if not (context.end_of_round and context.main_eval and not context.blueprint and not context.retrigger_joker) then return end
    G.jokers:handle_card_limit()
    local room = BM.has_room(G.jokers) or BM.d_brigade_slots_active()
    local pool = {}
    for slug in pairs(BM.d_brigade) do
        local def = BM.joker_defs[slug]
        if def and (def.stage == 'Fresh' or def.stage == 'In-Training' or def.stage == 'Rookie' or def.stage == 'Champion' or def.stage == 'Ultimate' or def.stage == 'Rare') then pool[#pool + 1] = slug end
    end
    if #pool == 0 then return end
    table.sort(pool)
    local slug = BM.random_element(pool, 'chaosmon_d_brigade')
    if not room and slug ~= 'missimon' then return end
    SMODS.add_card{set = 'Joker', area = G.jokers, key = BM.center_key(slug), key_append = 'chaosmon_d_brigade'}
    return {message = 'D-Brigade!'}
end

local yolkmon_line = {'yolkmon', 'fluffymon', 'pteromon', 'galemon', 'grandgalemon', 'zephagamon'}

local function extinct_yolkmon()
    G.GAME.balatromon_extinct = G.GAME.balatromon_extinct or {}
    G.GAME.banned_keys = G.GAME.banned_keys or {}
    for _, slug in ipairs(yolkmon_line) do
        local key = BM.center_key(slug)
        G.GAME.balatromon_extinct[key] = true
        G.GAME.banned_keys[key] = true
    end
end

local function sold_evolution(card, context, stage, count, leftmost, extinct)
    if not context.selling_self or context.blueprint or context.retrigger_joker or not BM.is_active_digimon(card) then return end
    local device = stage == 'Mega' and 'golden_digivice' or 'evolution_card'
    local opts = {ignore_bond = true}
    local pool = {}
    for _, joker in ipairs(G.jokers.cards) do
        if joker ~= card and not joker.REMOVED and not joker.getting_sliced and BM.get_stage(joker) == stage then
            local options = {}
            for _, option in ipairs(BM.get_valid_evolutions(joker, device, opts)) do
                local rank = stages[option.stage] or (option.stage == 'Rare' and 4 or 0)
                if not option.is_dedigivolution and not option.same_form and rank > stages[stage] then options[#options + 1] = option end
            end
            if #options > 0 then
                pool[#pool + 1] = {card = joker, options = options}
                if leftmost then break end
            end
        end
    end
    for _, slug in ipairs(BM.get_inherited(card)) do
        count = count - (BM.inherited_defs[slug].thrash_reduction or 0)
    end
    local target = leftmost and pool[1] or (#pool > 0 and BM.random_element(pool, 'yolkmon_target_' .. stage))
    local evolved
    if target then
        local option = BM.random_element(target.options, 'yolkmon_evolution_' .. stage)
        evolved = BM.perform_digivolution(target.card, option, device, opts)
        if evolved then
            for i = 1, math.max(0, count) do
                local slug = BM.get_inherited(target.card)[1]
                if not slug or not BM.thrash(target.card, slug) then break end
            end
        end
    end
    if extinct then extinct_yolkmon() end
    if evolved then return {message = 'Digivolved!', colour = G.C.GREEN} end
    if extinct then return {message = 'Extinct!', colour = G.C.ATTENTION} end
end

H.yolkmon = function(card, context) return sold_evolution(card, context, 'Fresh', 0, false, false) end
H.fluffymon = function(card, context) return sold_evolution(card, context, 'In-Training', 0, false, true) end
H.pteromon = function(card, context) return sold_evolution(card, context, 'Rookie', 1, false, true) end
H.galemon = function(card, context) return sold_evolution(card, context, 'Champion', 2, true, true) end
H.grandgalemon = function(card, context) return sold_evolution(card, context, 'Ultimate', 3, true, true) end
H.zephagamon = function(card, context) return sold_evolution(card, context, 'Mega', 3, true, true) end

H.nyokimon = function(card, context)
    if not (context.selling_self and not context.blueprint and not context.retrigger_joker and G.STATE == G.STATES.SELECTING_HAND and #G.hand.cards > 0) then return end
    local target = BM.random_element(G.hand.cards, 'nyokimon_copy')
    local copy = SMODS.copy_card(target, {area = G.hand})
    if copy then
        BM.set_enhancement(copy, BM.random_element({'m_' .. BM.PREFIX .. '_signal', 'm_wild'}, 'nyokimon_enhancement'))
        return {message = 'Copied!'}
    end
end

function BM.yokomon_active()
    for _, joker in ipairs(G.jokers and G.jokers.cards or {}) do
        if BM.is_active_digimon(joker) then
            if BM.get_card_slug(joker) == 'yokomon' then return true end
            for _, slug in ipairs(BM.get_inherited(joker)) do
                if slug == 'yokomon' then return true end
            end
        end
    end
    return false
end

function BM.vorvomon_suit(card, e)
    e.target_suit = e.target_suit or BM.random_element(BM.SUITS, 'vorvomon_suit_' .. tostring(card.sort_id or 0))
    return e.target_suit
end

function BM.vorvomon_effect(card, context, e)
    if context.individual and context.cardarea == G.play and context.other_card and not context.other_card.debuff and BM.card_has_suit(context.other_card, BM.vorvomon_suit(card, e)) then
        return {mult = 4}
    end
end

H.vorvomon = function(card, context) return BM.vorvomon_effect(card, context, card.ability.extra) end

H.lavorvomon = function(card, context)
    local e = card.ability.extra
    if context.blueprint or context.retrigger_joker then return end
    if context.before and context.main_eval then
        e.lavorvomon_destroy = nil
        local pair = context.poker_hands and context.poker_hands.Pair and context.poker_hands.Pair[1] or context.scoring_hand
        if context.scoring_name == 'Pair' and pair and #pair == 2 and SMODS.pseudorandom_probability(card, 'lavorvomon_pair', 1, 2) then
            local target = BM.random_element(pair, 'lavorvomon_destroy')
            local other = target == pair[1] and pair[2] or pair[1]
            e.lavorvomon_destroy = target.playing_card or target.sort_id
            BM.set_enhancement(other, 'm_wild')
            return {message = 'Wild!'}
        end
    end
    local target = context.destroy_card or context.destroying_card
    if target and e.lavorvomon_destroy and (target.playing_card or target.sort_id) == e.lavorvomon_destroy then
        e.lavorvomon_destroy = nil
        return {remove = true}
    end
end

H.volcanicdramon = function(card, context)
    local e = card.ability.extra
    local suit = BM.ensure_target(card, 'target_suit', BM.SUITS, 'volcanicdramon_suit')
    if context.end_of_round and context.main_eval and not context.blueprint and not context.retrigger_joker then
        BM.reroll_target(card, 'target_suit', BM.SUITS, 'volcanicdramon_suit')
        return BM.target_change_return(card, 'Suit changed!', G.C.ATTENTION)
    end
    if context.individual and context.cardarea == G.play and context.other_card and not context.other_card.debuff and BM.card_has_suit(context.other_card, suit) then return {xmult = 2} end
end

function BM.booster_kind(card)
    local center = card and card.config and card.config.center
    if not center or center.set ~= 'Booster' then return end
    if center.kind then return center.kind end
    local key = center.key or ''
    if key:match('^p_arcana_') then return 'Arcana' end
    if key:match('^p_celestial_') then return 'Celestial' end
end

local function skipped_pack(context, kind)
    return context.skipping_booster and (not kind or context.bm_pack_kind == kind or BM.booster_kind(context.card) == kind)
end

function BM.pack_scaling(card, context, e, field, rate, opening, kind)
    local base = (field == 'mult' or field == 'chips') and 0 or 1
    if not context.blueprint and not context.retrigger_joker and (opening and context.open_booster or not opening and skipped_pack(context, kind)) then
        e[field] = (e[field] or base) + BM.inherit_gain(card, rate)
        return {message = 'Upgrade!', colour = (field == 'chips' or field == 'xchips') and G.C.CHIPS or G.C.MULT}
    end
    if context.joker_main then return {[field] = e[field] or base} end
end

H.celestiamon = function(card, context)
    local e = card.ability.extra
    if not context.blueprint and not context.retrigger_joker then
        if skipped_pack(context, 'Celestial') then
            e.chips = (e.chips or 0) + BM.inherit_gain(card, 7)
            return {message = '+7 Chips', colour = G.C.CHIPS}
        elseif skipped_pack(context, 'Arcana') then
            e.mult = (e.mult or 0) + BM.inherit_gain(card, 1)
            return {message = '+1 Mult', colour = G.C.MULT}
        end
    end
    if context.joker_main then return {chips = e.chips or 0, mult = e.mult or 0} end
end

H.sunmon = function(card, context) return BM.pack_scaling(card, context, card.ability.extra, 'mult', 3, false, 'Arcana') end
H.moonmon = function(card, context) return BM.pack_scaling(card, context, card.ability.extra, 'chips', 9, false, 'Celestial') end
H.coronamon = function(card, context) return BM.pack_scaling(card, context, card.ability.extra, 'mult', 4, false) end
H.lunamon = function(card, context) return BM.pack_scaling(card, context, card.ability.extra, 'chips', 12, false) end
H.firamon = function(card, context) return BM.pack_scaling(card, context, card.ability.extra, 'xmult', 0.01, false) end
H.lekismon = function(card, context) return BM.pack_scaling(card, context, card.ability.extra, 'chips', 18, true) end
H.flaremon = function(card, context) return BM.pack_scaling(card, context, card.ability.extra, 'xmult', 0.04, false) end
H.crescemon = function(card, context) return BM.pack_scaling(card, context, card.ability.extra, 'chips', 30, true) end
H.apollomon = function(card, context) return BM.pack_scaling(card, context, card.ability.extra, 'xmult', 0.1, false) end
H.dianamon = function(card, context) return BM.pack_scaling(card, context, card.ability.extra, 'xchips', 0.08, true) end
H.gracenovamon = function(card, context)
    local e = card.ability.extra
    if context.open_booster and not context.blueprint and not context.retrigger_joker then
        e.emult = (e.emult or 1) + BM.inherit_gain(card, 0.01)
        e.xchips = (e.xchips or 1) + BM.inherit_gain(card, 0.1)
        return {message = 'Upgrade!', colour = G.C.MULT}
    end
    if context.joker_main then
        BM.emult(card, e.emult or 1)
        return {xchips = e.xchips or 1}
    end
end

function BM.copy_digimon_effect(card, target, context, times)
    if target == card or not BM.is_active_digimon(target) or target.REMOVED or target.getting_sliced or not target.config.center.blueprint_compat then return end
    local results = {}
    for i = 1, times or 1 do
        local result = SMODS.blueprint_effect(card, target, context)
        if result then results[#results + 1] = result end
    end
    if #results == 1 then return results[1] end
    if #results > 1 then return SMODS.merge_effects(results) end
end

function BM.copy_probability_mutable(card)
    for _, slug in ipairs(BM.get_inherited(card)) do if slug == 'kekkomon' then return true end end
    return false
end

function BM.copy_probability_vars(card, odds, slug)
    if BM.copy_probability_mutable(card) then return {SMODS.get_probability_vars(card, 1, odds, slug .. '_copy')} end
    return {1, odds}
end

local copy_hands = setmetatable({}, {__mode = 'k'})
local function chance_copy(card, context, slug, odds)
    local scoring = context.before or context.after or context.scoring_hand or context.joker_main or context.individual or context.repetition or context.other_joker or context.destroying_card
    if not scoring or context.end_of_round then return end
    local hand = tostring(G.GAME.round or 0) .. ':' .. tostring(G.GAME.hands_played or G.GAME.current_round.hands_played or 0)
    local state = copy_hands[card]
    if context.before and not context.retrigger_joker and (not state or state.hand ~= hand or state.slug ~= slug) then
        state = {hand = hand, slug = slug}
        copy_hands[card] = state
        local seed = slug .. '_copy'
        local success
        if BM.copy_probability_mutable(card) then success = SMODS.pseudorandom_probability(card, seed, 1, odds)
        else success = pseudorandom(pseudoseed(seed)) < 1 / odds end
        if success then
            if slug == 'kekkomon' then
                local pool = {}
                for _, other in ipairs(G.jokers.cards) do
                    if other ~= card and BM.is_digimon(other) and not other.REMOVED and not other.getting_sliced then pool[#pool + 1] = other end
                end
                if #pool > 0 then state.target = BM.random_element(pool, 'kekkomon_copy_target') end
            else
                state.target = BM.copy_target(card, slug)
            end
        end
    end
    if state and state.hand == hand and state.slug == slug and state.target then return BM.copy_digimon_effect(card, state.target, context) end
end

H.kekkomon = function(card, context) return chance_copy(card, context, 'kekkomon', 4) end
H.gekkomon = function(card, context) return chance_copy(card, context, 'gekkomon', 6) end
H.snakemon = function(card, context) return chance_copy(card, context, 'snakemon', 6) end
H.armalizamon = function(card, context) return chance_copy(card, context, 'armalizamon', 4) end
H.vipermon = function(card, context) return chance_copy(card, context, 'vipermon', 4) end
H.monarchlizamon = function(card, context) return chance_copy(card, context, 'monarchlizamon', 2) end
H.heliosboamon = function(card, context) return chance_copy(card, context, 'heliosboamon', 2) end

H.troopmon = function(card, context) return BM.copy_digimon_effect(card, BM.copy_target(card, 'troopmon'), context) end
H.atratusmon = function(card, context) return BM.copy_digimon_effect(card, BM.copy_target(card, 'atratusmon'), context) end
H.albatusmon = function(card, context) return BM.copy_digimon_effect(card, BM.copy_target(card, 'albatusmon'), context) end

function BM.volvemon_route(card)
    for i = #(card.ability.extra.evolution_history or {}), 1, -1 do
        local slug = card.ability.extra.evolution_history[i]
        if slug == 'atratusmon' or slug == 'albatusmon' then return slug end
    end
end

H.volvemon = function(card, context)
    local route = BM.volvemon_route(card)
    if route == 'atratusmon' then return H.albatusmon(card, context) end
    if route == 'albatusmon' then return H.atratusmon(card, context) end
    local right, left = H.atratusmon(card, context), H.albatusmon(card, context)
    if right and left then return SMODS.merge_effects({right, left}) end
    return right or left
end
