local BM = Balatromon
local H = BM.inherit_handlers

H.gurimon = {calculate = BM.effect_handlers.gurimon}
H.gammamon = {
    on_evolve = function(card, s, old)
        s.data_count, s.vaccine_count, s.virus_count, s.free_count = old.data_count or 0, old.vaccine_count or 0, old.virus_count or 0, old.free_count or 0
    end,
    on_return = function(card, s)
        local e = card.ability.extra
        e.data_count, e.vaccine_count, e.virus_count, e.free_count = s.data_count or 0, s.vaccine_count or 0, s.virus_count or 0, s.free_count or 0
    end,
    calculate = function(card, context, s) return BM.gammamon_effect(card, context, s) end,
    loc_vars = function(card, s) return {s.data_count or 0, s.vaccine_count or 0, s.virus_count or 0, s.free_count or 0} end,
    preview_text = {'When another {C:attention}Digimon{} triggers,', 'increase its Attribute counter.', 'At end of round, create a consumable', 'matching the highest Attribute counter'}
}

local function attributed_usage(attribute, rate, field)
    local function amount() return (field == 'xmult' and 1 or 0) + rate * BM.attributed_consumables_used(attribute) end
    return {
        calculate = function(card, context)
            if context.joker_main then return {[field] = amount()} end
        end,
        loc_vars = function() return {amount()} end,
        preview_text = {(field == 'xmult' and '{X:mult,C:white}X' or field == 'chips' and '{C:chips}+' or '{C:mult}+') .. rate .. '{} ' .. (field == 'chips' and 'Chips' or 'Mult') .. ' per {C:attention}' .. attribute .. '{} attributed', 'consumable used this run'}
    }
end

H.gulusgammamon = attributed_usage('Virus', 5, 'mult')
H.betelgammamon = attributed_usage('Vaccine', 5, 'mult')
H.kausgammamon = attributed_usage('Data', 15, 'chips')
H.wezengammamon = {calculate = function(card, context)
    if context.using_consumeable and not context.blueprint and BM.get_attributed_consumable_attribute(context.consumeable) == 'Free' then
        local tarot = BM.add_consumable('Tarot', nil, 'e_negative')
        if tarot then
            BM.clear_attributed_consumable(tarot)
            return {message = 'Tarot!', colour = G.C.SECONDARY_SET.Tarot}
        end
    end
end}
H.canoweissmon = attributed_usage('Vaccine', 0.3, 'xmult')
H.regulusmon = attributed_usage('Virus', 0.35, 'xmult')
H.siriusmon = {
    on_evolve = function(card, s, old)
        s.route = BM.gammamon_route(old)
        s.vaccine_xmult, s.data_chips = old.vaccine_xmult or 1, old.data_chips or 0
    end,
    on_return = function(card, s)
        card.ability.extra.vaccine_xmult, card.ability.extra.data_chips = s.vaccine_xmult or 1, s.data_chips or 0
    end,
    calculate = function(card, context, s) return BM.siriusmon_effect(card, context, s, s.route) end,
    loc_vars = function(card, s)
        local vaccine, data, free = BM.siriusmon_rates(s.route)
        return {vaccine, data, free, vaccine > 0 and (s.vaccine_xmult or 1) or 1, data > 0 and (s.data_chips or 0) or 0}
    end,
    preview_text = {'Apply the missing Gammamon branch effects', 'with upgraded values if evolved from one'}
}
H.arcturusmon = {on_add = function() BM.queue_attributed_refresh() end}

H.pyonmon = {negative_creation = 5}
H.bosamon = {negative_creation = 5}
H.angoramon = {negative_creation = 5}
H.symbareangoramon = {calculate = function(card, context) return BM.symbareangoramon_effect(card, context, 6) end}
H.lamortmon = {calculate = BM.effect_handlers.lamortmon}

H.puyoyomon = {calculate = BM.effect_handlers.puyoyomon}
H.teslajellymon = {}
H.thetismon = {
    calculate = function(card, context) return BM.thetismon_effect(card, context, 8, 'inherit_thetismon_reset') end,
    loc_vars = function(card)
        local numerator, denominator = SMODS.get_probability_vars(card, 1, 8, 'inherit_thetismon_reset')
        return {numerator, denominator}
    end,
    preview_text = {'{C:green}1 in 8{} chance at end of round to', 'reset a random Digimon\'s', '{C:attention}Hunger{} or {C:attention}Care Mistakes{}'}
}

H.ginryumon = {
    on_evolve = function(card, s, old) s.mult = old.mult or 0 end,
    on_return = function(card, s) card.ability.extra.mult = s.mult or 0 end,
    calculate = function(card, context, s) return BM.ginryumon_effect(card, context, s) end,
    loc_vars = function(card, s) return {s.mult or 0} end,
    preview_text = {'At end of round, gain {C:mult}+6{} Mult for each', 'non-{C:dark_edition}Negative{} consumable held'}
}
H.hisyaryumon = {
    on_evolve = function(card, s, old) s.xmult = old.xmult or 1 end,
    on_return = function(card, s) card.ability.extra.xmult = s.xmult or 1 end,
    calculate = function(card, context, s)
        if context.joker_main then return {xmult = s.xmult or 1} end
    end,
    loc_vars = function(card, s) return {string.format('%.2f', s.xmult or 1)} end,
    preview_text = {'Retain the final {X:mult,C:white}XMult{}', 'of Hisyaryumon before Digivolving'}
}

H.dodomon = {calculate = BM.effect_handlers.dodomon}
H.dorimon = {
    on_evolve = function(card, s, old) s.mult = old.mult or 3 end,
    on_return = function(card, s) card.ability.extra.mult = s.mult or 3 end,
    calculate = function(card, context, s)
        if context.joker_main then return {mult = s.mult or 3} end
    end,
    loc_vars = function(card, s) return {s.mult or 3} end,
    preview_text = {'Retain the final {C:mult}+Mult{}', 'of Dorimon before Digivolving'}
}
H.dorugamon = {
    on_evolve = function(card, s) s.mult = 10 * (G.GAME and G.GAME.balatromon_x_used or 0) end,
    calculate = function(card, context, s)
        if context.joker_main then return {mult = s.mult or 0} end
    end,
    loc_vars = function(card, s) return {s.mult or 0} end,
    preview_text = {'Retain the final {C:mult}+Mult{}', 'of DORUgamon before Digivolving'}
}
H.raptordramon = {
    on_evolve = function(card, s, old) s.active = old.active or false end,
    on_return = function(card, s) card.ability.extra.active = s.active or false end,
    calculate = function(card, context, s) return BM.raptordramon_effect(card, context, s) end,
    loc_vars = function(card, s) return {s.active and 'Active' or 'Inactive'} end,
    preview_text = {'Become {C:attention}active{} when a {C:attention}Boss Blind{} starts', 'While active, give a random viable Digimon', '{C:attention}X-Antibody{} at end of round', 'Become inactive after giving one'}
}
H.dorugreymon = {
    on_evolve = function(card, s) s.xmult = 1 + 0.3 * (G.GAME and G.GAME.balatromon_x_used or 0) end,
    calculate = function(card, context, s)
        if context.joker_main then return {xmult = s.xmult or 1} end
    end,
    loc_vars = function(card, s) return {string.format('%.2f', s.xmult or 1)} end,
    preview_text = {'Retain the final {X:mult,C:white}XMult{}', 'of DORUGreymon before Digivolving'}
}

for _, slug in ipairs({'fusamon', 'bowmon', 'loogamon', 'loogarmon', 'soloogarmon', 'helloogarmon'}) do
    H[slug] = {reset_keep = 1 / 8}
end

H.fenrirloogamon = {
    on_evolve = function(card, s, old)
        s.solo_xmult, s.hello_xmult = old.solo_xmult or 1, old.hello_xmult or 1
    end,
    on_return = function(card, s)
        card.ability.extra.solo_xmult, card.ability.extra.hello_xmult = s.solo_xmult or 1, s.hello_xmult or 1
    end,
    calculate = BM.effect_handlers.fenrirloogamon,
    loc_vars = function(card, s) return {string.format('%.2f', s.solo_xmult or 1), string.format('%.2f', s.hello_xmult or 1)} end,
    preview_text = {'Applies {C:attention}Soloogarmon{} and', '{C:attention}Helloogarmon{} effects'}
}

H.pulsemon = {
    earned = function(card, history, index)
        local s = (card.ability.extra.bm_inherited_state or {}).pulsemon
        return not (s and s.excluded) and (history[index + 1] or BM.get_card_slug(card)) ~= 'bulkmon'
    end,
    on_evolve = function(card, s)
        s.excluded = not s.granted and BM.get_card_slug(card) == 'bulkmon'
        local most = 0
        for _, hand in pairs(G.GAME.hands) do most = math.max(most, hand.played or 0) end
        s.chips = s.excluded and 0 or 3 * most
    end,
    calculate = function(card, context, s)
        if context.joker_main then return {chips = s.chips or s.mult or 0} end
    end,
    loc_vars = function(card, s) return {s.chips or s.mult or 0} end,
    preview_text = {'Retain {C:chips}+Chips{} equal to triple the plays', 'of the most-played hand when Digivolving', '{C:inactive}(Except the Bulkmon route){}'}
}

for _, slug in ipairs({'runnermon', 'exermon', 'namakemon', 'pistmon'}) do
    H[slug] = {
        on_evolve = function(card, s, old) s.chips = old.chips or 0 end,
        on_return = function(card, s) card.ability.extra.chips = s.chips or 0 end,
        calculate = function(card, context, s)
            if context.joker_main then return {chips = s.chips or 0} end
        end,
        loc_vars = function(card, s) return {s.chips or 0} end,
        preview_text = {'Retain the final {C:chips}+Chips{} before Digivolving'}
    }
end

H.boutmon = {calculate = BM.effect_handlers.boutmon}
H.tempomon = {
    calculate = BM.effect_handlers.tempomon,
    loc_vars = function(card, s) return {string.format('%.2f', 1 + (s.triggers or 0) * 0.2)} end,
    preview_text = {'Gain {X:chips,C:white}X0.2{} Chips for every', 'scoring-card trigger this hand'}
}
H.kazuchimon = {calculate = BM.effect_handlers.kazuchimon}

H.missimon = {d_brigade = true}

H.commandramon = {calculate = function(card, context)
    if context.joker_main then return {mult = 3 * BM.count_d_brigade()} end
end}
H.sealsdramon = {}
H.hi_commandramon = {calculate = function(card, context)
    if context.joker_main then return {chips = 10 * BM.count_d_brigade()} end
end}
H.brigadramon = {calculate = function(card, context) return BM.d_brigade_mult(card, context, 0.75) end}
H.darkdramon = {
    on_evolve = function(card, s, old) s.xmult = old.xmult or 1 end,
    on_return = function(card, s)
        card.ability.extra.xmult = s.xmult or 1
        card.ability.extra.darkdramon_consumed = true
    end,
    calculate = function(card, context, s)
        if context.joker_main then return {xmult = s.xmult or 1} end
    end,
    loc_vars = function(card, s) return {s.xmult or 1} end,
    preview_text = {'Retain the final {X:mult,C:white}XMult{}', 'of Darkdramon before Digivolving'}
}

H.pteromon = {thrash_reduction = 1}
H.galemon = {thrash_reduction = 1}
H.grandgalemon = {thrash_reduction = 1}

H.yokomon = {}
H.vorvomon = {
    on_evolve = function(card, s, old) s.target_suit = old.target_suit or BM.vorvomon_suit(card, s) end,
    on_return = function(card, s) card.ability.extra.target_suit = s.target_suit end,
    calculate = function(card, context, s) return BM.vorvomon_effect(card, context, s) end,
    loc_vars = function(card, s) return {BM.vorvomon_suit(card, s)} end,
    preview_text = {'Scoring cards of a fixed {C:attention}Suit{}', 'give {C:mult}+4{} Mult'}
}
H.lavorvomon = {calculate = function(card, context)
    if context.individual and context.cardarea == G.play and not context.blueprint and not context.retrigger_joker and context.other_card and not context.other_card.debuff and not BM.has_enhancement(context.other_card, 'm_wild') and context.full_hand and #context.full_hand > 0 and SMODS.pseudorandom_probability(card, 'inherit_lavorvomon', 1, #context.full_hand) then
        BM.set_enhancement(context.other_card, 'm_wild')
        return {message = 'Wild!'}
    end
end}
H.lavogaritamon = {calculate = BM.lavogaritamon_draw}

H.celestiamon = {
    on_evolve = function(card, s, old) s.mult, s.chips = old.mult or 0, old.chips or 0 end,
    on_return = function(card, s) card.ability.extra.mult, card.ability.extra.chips = s.mult or 0, s.chips or 0 end,
    calculate = function(card, context, s)
        if context.joker_main then return {mult = s.mult or 0, chips = s.chips or 0} end
    end,
    loc_vars = function(card, s) return {s.mult or 0, s.chips or 0} end,
    preview_text = {'Retain the final {C:mult}+Mult{} and', '{C:chips}+Chips{} before Digivolving'}
}

H.sunmon = {shop_cost = function(card)
    if G.shop_booster and card.area == G.shop_booster and BM.booster_kind(card) == 'Arcana' then return 1 end
end}
H.moonmon = {shop_cost = function(card)
    if G.shop_booster and card.area == G.shop_booster and BM.booster_kind(card) == 'Celestial' then return 1 end
end}

H.coronamon = {
    on_evolve = function(card, s, old) s.mult = old.mult or 0 end,
    on_return = function(card, s) card.ability.extra.mult = s.mult or 0 end,
    calculate = function(card, context, s) return BM.pack_scaling(card, context, s, 'mult', 4, false) end,
    loc_vars = function(card, s) return {s.mult or 0} end,
    preview_text = {'Gain {C:mult}+4{} Mult whenever', 'a {C:attention}Booster Pack{} is skipped'}
}
H.crescemon = {
    on_evolve = function(card, s, old) s.chips = old.chips or 0 end,
    on_return = function(card, s) card.ability.extra.chips = s.chips or 0 end,
    calculate = function(card, context, s) return BM.pack_scaling(card, context, s, 'chips', 30, true) end,
    loc_vars = function(card, s) return {s.chips or 0} end,
    preview_text = {'Gain {C:chips}+30{} Chips whenever', 'a {C:attention}Booster Pack{} is opened'}
}
H.apollomon = {
    calculate = function(card, context, s) return BM.pack_scaling(card, context, s, 'xmult', 0.08, true) end,
    loc_vars = function(card, s) return {string.format('%.2f', s.xmult or 1)} end,
    preview_text = {'Gain {X:mult,C:white}X0.08{} Mult whenever', 'a {C:attention}Booster Pack{} is opened'}
}

H.kekkomon = {}

H.atratusmon = {
    calculate = function(card, context)
        local times = BM.get_card_slug(card) == 'volvemon' and BM.volvemon_route(card) == 'atratusmon' and 2 or 1
        return BM.copy_digimon_effect(card, BM.copy_target(card, 'atratusmon'), context, times)
    end,
    loc_vars = function(card) return {BM.get_card_slug(card) == 'volvemon' and BM.volvemon_route(card) == 'atratusmon' and 2 or 1} end,
    preview_text = {'Copies the Digimon to the right'}
}

H.albatusmon = {
    calculate = function(card, context)
        local times = BM.get_card_slug(card) == 'volvemon' and BM.volvemon_route(card) == 'albatusmon' and 2 or 1
        return BM.copy_digimon_effect(card, BM.copy_target(card, 'albatusmon'), context, times)
    end,
    loc_vars = function(card) return {BM.get_card_slug(card) == 'volvemon' and BM.volvemon_route(card) == 'albatusmon' and 2 or 1} end,
    preview_text = {'Copies the leftmost Digimon'}
}
