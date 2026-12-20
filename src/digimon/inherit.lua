local BM = Balatromon
BM.inherit_handlers = BM.inherit_handlers or {}
local H = BM.inherit_handlers

H.koromon = {
    shop_cost = function(card)
        if BM.tamer_card_in_lineage(card, 'botamon') then return 1 end
    end
}

H.agumon = {
    calculate = function(card, context)
        if context.joker_main then return {mult = 2 * G.GAME.current_round.hands_left} end
    end
}

H.greymon = {
    calculate = function(card, context)
        if context.joker_main then return {mult = 15} end
    end
}

H.metalgreymon = {
    base = function(card, field, initial)
        local slug = BM.get_card_slug(card)
        if field == 'xmult' and (slug == 'wargreymon' or slug == 'machinedramon') then return 3 end
        if field == 'x_wargreymon_emult' and slug == 'wargreymon' then return 1.2 end
        return initial
    end
}

H.tyrannomon = {
    order = 'after',
    calculate = function(card, context)
        if context.joker_main and not context.blueprint then return {xmult = 1.5} end
    end
}

H.tsunomon = {
    calculate = function(card, context)
        if context.joker_main then return {chips = 30 * G.GAME.current_round.discards_left} end
    end
}

H.gabumon = {
    upgrade = function(card)
        local count = 0
        for _, other in ipairs(G.jokers.cards) do
            if other ~= card and BM.tamer_card_in_lineage(other, 'punimon') then count = count + 1 end
        end
        return count
    end
}

H.elecmon = {
    calculate = function(card, context)
        if context.joker_main then return {xchips = 0.5 * G.GAME.current_round.discards_left} end
    end
}

H.grapleomon = {
    upgrade = function(card) return 0.5 end
}

H.leomon = {
    care_save = function(card)
        local e = card.ability.extra
        BM.set_care_value(card, 'hunger', 1)
        BM.set_care_value(card, 'care_mistakes', 0)
        e.care_crisis = nil
        BM.thrash(card, 'leomon')
        BM.care_animation(card, 'Protected!', G.C.GREEN)
        return true
    end
}

H.madleomon = {
    calculate = function(card, context)
        if context.joker_main then return {chips = 100 * math.max(0, 8 - G.hand.config.card_limit)} end
    end
}

H.weregarurumon = {
    base = function(card, field, initial)
        if BM.get_card_slug(card) == 'metalgarurumon' then
            if field == 'xchips' then return 3 end
            if field == 'x_metalgarurumon_echips' then return 1.2 end
        end
        return initial
    end
}

H.bancholeomon = {calculate = BM.effect_handlers.bancholeomon}

H.gigimon = {food = 1}

H.growlmon = {
    calculate = function(card, context)
        if context.joker_main then return {mult = G.GAME.hands[context.scoring_name].played} end
    end
}

H.monochromon = {wild = 1}

H.megadramon = {
    calculate = function(card, context)
        if context.repetition and context.cardarea == G.hand and not context.end_of_round and BM.has_enhancement(context.other_card, 'm_steel') and not context.other_card.debuff and SMODS.pseudorandom_probability(card, 'inherit_megadramon', 1, 3) then return {repetitions = 1} end
    end
}

H.gigadramon = {calculate = BM.effect_handlers.gigadramon}

H.mammothmon = {calculate = BM.effect_handlers.mammothmon}

H.triceramon = {
    base = function(card, field, initial)
        if field == 'xmult' or field == 'xchips' then return math.max(initial, 2) end
        if field == 'x_wargreymon_emult' or field == 'x_blackwargreymon_emult' then return math.max(initial, 1.1) end
        return initial
    end
}

H.ludomon = {
    calculate = function(card, context, state) BM.apply_blind_reduction(card, context, 0.05, true, state) end
}

H.tialudomon = {calculate = H.ludomon.calculate}

H.knightmon = {
    calculate = function(card, context)
        if context.joker_main then return {xmult = 2} end
    end
}

H.sakuttomon = {calculate = BM.effect_handlers.sakuttomon}

H.zubamon = {
    calculate = function(card, context)
        if context.end_of_round and context.main_eval and not context.blueprint then
            local count = 0
            for _, c in ipairs(G.hand.cards) do
                if BM.has_enhancement(c, 'm_gold') then count = count + 1 end
            end
            if count >= 2 then return {dollars = math.floor(count / 2)} end
        end
    end
}

H.duramon = {
    calculate = function(card, context)
        if context.repetition and (context.cardarea == G.play or context.cardarea == G.hand) and BM.has_enhancement(context.other_card, 'm_gold') and not context.other_card.debuff and SMODS.pseudorandom_probability(card, 'inherit_duramon', 1, 3) then return {repetitions = 1} end
    end
}

H.gomamon = {calculate = BM.effect_handlers.gomamon}

H.crabmon = {calculate = BM.effect_handlers.crabmon}

H.ikkakumon = {calculate = BM.effect_handlers.ikkakumon}

H.shellmon = {
    calculate = function(card, context)
        if context.before and context.main_eval and not context.blueprint and not context.retrigger_joker and context.scoring_name == 'High Card' then
            local c = context.scoring_hand[1]
            if BM.set_enhancement(c, 'm_stone') then return {message = 'Stone Card!'} end
        end
    end
}

H.seadramon = {
    calculate = function(card, context)
        if not (context.individual and context.cardarea == G.play and BM.is_face(context.other_card)) then return end
        for _, c in ipairs(context.scoring_hand) do
            if BM.is_face(c) then
                if c == context.other_card then return {xchips = 2} end
                return
            end
        end
    end
}

H.zudomon = {calculate = BM.effect_handlers.zudomon}

H.poyomon = {calculate = BM.effect_handlers.poyomon}

H.tokomon = {calculate = BM.effect_handlers.tokomon}

H.patamon = {
    calculate = function(card, context)
        if not (context.mod_probability and G.play and context.trigger_obj and context.trigger_obj.area == G.play and BM.has_enhancement(context.trigger_obj, 'm_lucky')) then return end
        local id = tostring(context.identifier or ''):lower()
        if not id:find('lucky', 1, true) then return end
        local count = 0
        for _, c in ipairs(G.play.cards) do
            if not c.debuff and BM.has_enhancement(c, 'm_lucky') then count = count + 1 end
        end
        if count > 0 then return {numerator = context.numerator + count} end
    end
}

H.pegasusmon = {calculate = BM.effect_handlers.pegasusmon}

H.magnaangemon = {
    calculate = function(card, context, s)
        if not s.granted then return BM.effect_handlers.magnaangemon(card, context) end
        if context.pseudorandom_result and context.result and context.trigger_obj and SMODS.is_playing_card(context.trigger_obj) and BM.has_enhancement(context.trigger_obj, 'm_lucky') and not context.blueprint then s.xmult = (s.xmult or 1) + 0.3; return {message = 'XMult Up!'} end
        if context.joker_main then return {xmult = s.xmult or 1} end
    end,
    loc_vars = function(card, s) return {s.granted and (s.xmult or 1) or card.ability.extra.xmult or 1} end,
    preview_text = {'Gain {X:mult,C:white}X0.3{} Mult every time a Lucky Card triggers'}
}

H.yukimibotamon = {calculate = BM.effect_handlers.yukimibotamon}

H.nyaromon = {
    calculate = function(card, context)
        if context.end_of_round and context.main_eval and BM.is_boss() and not context.blueprint and BM.add_consumable('Tarot', 'c_justice', 'e_negative') then return {message = 'Created!'} end
    end
}

local glass_triggers = setmetatable({}, {__mode = 'k'})
local glass_hands = setmetatable({}, {__mode = 'kv'})
H.gatomon = {
    calculate = function(card, context)
        if context.before then
            local source = context.blueprint_card or card
            glass_triggers[source] = 0
            glass_hands[source] = context.scoring_hand
        elseif context.after then
            local source = context.blueprint_card or card
            glass_triggers[source] = nil
            glass_hands[source] = nil
        end
    end
}

function BM.install_inherited_glass()
    local get_chip_x_mult = Card.get_chip_x_mult
    function Card:get_chip_x_mult(context, ...)
        local mult = get_chip_x_mult(self, context, ...)
        if context and context.main_scoring and context.cardarea == G.play and context.scoring_hand and mult > 0 and next(glass_triggers) and self.config.center.key == 'm_glass' then
            for source, count in pairs(glass_triggers) do
                if glass_hands[source] == context.scoring_hand and not source.debuff then
                    glass_triggers[source] = count + 1
                    mult = mult + 0.05 * (count + 1)
                end
            end
        end
        return mult
    end
end

H.nefertimon = {
    calculate = function(card, context)
        if context.mod_probability and context.identifier == 'glass' and BM.has_enhancement(context.trigger_obj, 'm_glass') then return {numerator = context.numerator * 0.5} end
    end
}

H.angewomon = {
    calculate = function(card, context, s)
        if not s.granted then return BM.effect_handlers.angewomon(card, context) end
        if context.remove_playing_cards and not context.blueprint then
            local n = 0
            for _, c in ipairs(context.removed or {}) do if BM.has_enhancement(c, 'm_glass') then n = n + 1 end end
            if n > 0 then s.xmult = (s.xmult or 1) + 0.69 * n; return {message = 'XMult Up!'} end
        end
        if context.joker_main then return {xmult = s.xmult or 1} end
    end,
    loc_vars = function(card, s) return {s.granted and (s.xmult or 1) or card.ability.extra.xmult or 1} end,
    preview_text = {'Gain {X:mult,C:white}X0.69{} Mult every time a Glass Card breaks'}
}

H.pagumon = {
    calculate = function(card, context)
        if context.end_of_round and context.main_eval and BM.is_boss() and not context.blueprint and BM.add_consumable('Tarot', 'c_chariot', 'e_negative') then return {message = 'Created!'} end
    end
}

H.demidevimon = {
    calculate = function(card, context)
        if context.repetition and context.cardarea == G.hand and not context.end_of_round and not context.other_card.debuff and BM.has_enhancement(context.other_card, 'm_steel') and SMODS.pseudorandom_probability(card, 'inherit_demidevimon', 1, 2) then return {repetitions = 1} end
    end
}

H.ladydevimon = {calculate = BM.effect_handlers.ladydevimon}

H.myotismon = {
    calculate = BM.effect_handlers.myotismon,
    loc_vars = function(card) return {1 + 0.25 * BM.count_deck_enhancement('m_steel')} end,
    preview_text = {'Each Steel Card in deck gives {X:mult,C:white}X0.25{} Mult'}
}

H.chibomon = {calculate = BM.effect_handlers.chibomon}

H.veemon = {
    calculate = function(card, context)
        if context.repetition and context.cardarea == G.play and context.scoring_hand and context.other_card == context.scoring_hand[1] and not BM.is_face(context.other_card) then return {repetitions = 2} end
    end
}

H.flamedramon = {calculate = BM.effect_handlers.flamedramon}

H.wingdramon = {calculate = function(card, context, s)
    if not s.granted then return BM.effect_handlers.wingdramon(card, context) end
    if context.setting_blind and context.main_eval and not context.blueprint then s.used_discard_upgrade = false end
    if context.pre_discard and context.main_eval and not s.used_discard_upgrade and not context.blueprint then
        local hand = BM.get_poker_hand_name(G.hand.highlighted)
        if hand then s.used_discard_upgrade = true; SMODS.upgrade_poker_hands{hands = hand, level_up = 1, from = card}; return {message = 'Hand Upgraded!'} end
    end
end}

H.leafmon = {calculate = BM.effect_handlers.leafmon}

H.minomon = {calculate = BM.effect_handlers.minomon}

H.wormmon = {calculate = BM.effect_handlers.wormmon}

H.stingmon = {
    retrigger_multiplier = 2,
    calculate = function(card, context)
        if context.repetition and context.cardarea == G.play and context.other_card and not context.other_card.debuff and (BM.card_has_rank(context.other_card, 2) or BM.card_has_rank(context.other_card, 10)) then return {repetitions = 1} end
    end
}

H.dinobeemon = {calculate = BM.effect_handlers.dinobeemon}

H.raidramon = {
    calculate = function(card, context)
        if context.individual and context.cardarea == G.play and SMODS.pseudorandom_probability(card, 'inherit_raidramon', 1, 3) then return {xchips = 1.3} end
    end
}

H.aeroveedramon = {calculate = BM.effect_handlers.aeroveedramon}

local function inherit_rank(card, old)
    local ranks = BM.deck_ranks()
    if #ranks == 0 then ranks = BM.RANKS end
    local rank = BM.random_element(ranks, 'inherit_renamon:' .. tostring(card.sort_id or 0) .. ':' .. tostring(G.GAME.round or 0))
    if rank == old and #ranks > 1 then
        for i, value in ipairs(ranks) do if value == old then return ranks[i % #ranks + 1] end end
    end
    return rank
end

H.renamon = {
    on_evolve = function(card, s, old) s.rank = old.target_rank end,
    calculate = function(card, context, s)
        if context.end_of_round and context.main_eval and not context.blueprint then
            s.rank = inherit_rank(card, s.rank)
            return BM.target_change_return(card, 'Target: ' .. BM.rank_name(s.rank), G.C.ATTENTION)
        end
        if context.discard and G.GAME.current_round.discards_used == 0 and s.rank and BM.card_has_rank(context.other_card, s.rank) then return {dollars = 4} end
    end,
    loc_vars = function(card, s) return {BM.rank_name(s.rank)} end,
    preview_text = {'Earn {C:money}$4{} for each discarded {C:attention}[rank]{}', 'on the first discard of each round', '{C:inactive}(Rank changes at end of round){}'}
}

H.kyubimon = {
    on_evolve = function(card, s, old) s.payout = old.payout or 10 end,
    on_return = function(card, s) card.ability.extra.payout = s.payout or 10 end,
    payout = function(card, s) return s.payout or 10 end,
    loc_vars = function(card, s) return {s.payout or 10} end,
    preview_text = {"Earn Kyubimon's final payout", 'at the end of each round'}
}

H.taomon = {
    on_evolve = function(card, s)
        local inherited = card.ability.extra.bm_inherited_state
        s.rank = inherited.renamon and inherited.renamon.rank or inherit_rank(card)
        BM.thrash(card, 'renamon')
    end,
    calculate = function(card, context, s)
        if context.discard and s.rank and BM.card_has_rank(context.other_card, s.rank) then return {dollars = 5} end
    end,
    loc_vars = function(card, s) return {BM.rank_name(s.rank)} end,
    preview_text = {'Thrash Renamon inherited effect', 'Earn {C:money}$5{} for each discarded {C:attention}[rank]{}'}
}

H.zerimon = {calculate = BM.effect_handlers.zerimon}

H.terriermon = {calculate = BM.effect_handlers.terriermon}

H.gargomon = {
    calculate = function(card, context)
        local played = context.other_card
        if context.individual and context.cardarea == G.play and (BM.is_face(played) or BM.card_has_rank(played, 14) or BM.card_has_rank(played, 2)) then return {mult = 3} end
    end
}

H.guardromon = {
    calculate = function(card, context)
        if context.after and context.main_eval and not context.blueprint and not BM.contains_hand(context, 'Straight') then
            local seal = SMODS.poll_seal{key = 'inherit_guardromon_seal', guaranteed = true}
            BM.add_playing_card{area = G.hand, seal = seal}
            return {message = 'Card Added!'}
        end
    end
}

H.machmon = {}

H.rapidmon = {
    calculate = function(card, context, s)
        if context.discard and G.GAME.current_round.discards_used ~= 0 then return end
        return BM.effect_handlers.rapidmon(card, context, s)
    end
}

H.andromon = {}

H.tankdromon = {calculate = BM.effect_handlers.tankdromon}

local armor_line = {'zerimon', 'gummymon', 'terriermon', 'gargomon', 'guardromon', 'machmon', 'rapidmon', 'andromon', 'tankdromon', 'tankdramon', 'loaderleomon'}

local armor_text = {
    zerimon = {'Each face card held in hand has a {C:green}#1# in #2#{}', 'chance to give {C:money}$1{}'},
    gummymon = {'Add {C:money}$1{} sell value to all Jokers and', 'Consumables at end of round'},
    terriermon = {'Scored 8, 10 or Jack has a {C:green}#1# in #2#{}', 'chance to create a Tarot'},
    gargomon = {'Scored face cards, Aces and 2s give {C:mult}+5{} Mult'},
    guardromon = {'When the round begins, add a random', 'playing card with a random seal to hand'},
    machmon = {'Allows Straights with gaps of 1 rank'},
    rapidmon = {'If the first discard of the round has only 1 card,', 'destroy it and earn {C:money}$3{}'},
    andromon = {'Hearts and Diamonds count as the same suit,', 'as do Spades and Clubs'},
    tankdromon = {'Activate Purple and Gold Seals held in hand', 'at the end of the round'},
    tankdramon = {'Each D-Brigade Digimon has a {C:green}#1# in #2#{} chance', 'to create a random Food at end of round'},
    loaderleomon = {'Gain {C:chips}+50{} Chips when {C:attention}#1#{} is discarded', '{C:inactive}(Changes each round; Currently {C:chips}+#2#{} Chips){}'}
}

local function straight_gap(context)
    if not BM.contains_hand(context, 'Straight') then return false end
    local cards = context.poker_hands.Straight[1]
    local ranks = {}
    for _, c in ipairs(cards) do ranks[#ranks + 1] = c:get_id() end
    table.sort(ranks)
    local function consecutive()
        for i = 2, #ranks do if ranks[i] ~= ranks[i - 1] + 1 then return false end end
        return true
    end
    if consecutive() then return false end
    if ranks[#ranks] == 14 then
        ranks[#ranks] = 1
        table.sort(ranks)
        if consecutive() then return false end
    end
    return true
end

local function mixed_flush(context)
    if not BM.contains_hand(context, 'Flush') then return false end
    local cards = context.poker_hands.Flush[1]
    local native, group
    for _, c in ipairs(cards) do
        if not BM.has_enhancement(c, 'm_wild') then
            local suit = c.base.suit
            local colour = (suit == 'Hearts' or suit == 'Diamonds') and 'red' or 'black'
            if group and group ~= colour then return false end
            group = colour
            if native and native ~= suit then native = 'mixed' else native = suit end
        end
    end
    return native == 'mixed'
end

local function armor_effect(slug, card, context, s)
    if slug == 'machmon' or slug == 'andromon' then
        if context.before and context.main_eval and not context.blueprint and not context.retrigger_joker then
            if (slug == 'machmon' and straight_gap(context)) or (slug == 'andromon' and mixed_flush(context)) then
                return {dollars = 2}
            end
        end
        return
    end
    local result
    if slug == 'tankdramon' then
        if not (context.end_of_round and context.main_eval and not context.blueprint and not context.retrigger_joker) then return end
        local before = #G.consumeables.cards
        BM.effect_handlers.tankdramon(card, context)
        local made = #G.consumeables.cards - before
        if made > 0 then return {dollars = 2 * made, message = 'Food!'} end
        return
    elseif slug == 'tankdromon' then
        result = BM.effect_handlers.tankdromon(card, context)
    elseif slug == 'rapidmon' then
        result = BM.effect_handlers.rapidmon(card, context, s)
    elseif slug == 'loaderleomon' then
        s.chips = s.chips or 0
        s.target_hand = BM.ensure_shared_target('loaderleomon_hand', BM.HANDS, 'loader_hand')
        if context.end_of_round and context.main_eval and not context.blueprint then
            s.target_hand = BM.reroll_shared_target('loaderleomon_hand', BM.HANDS, 'loader_hand')
            return BM.target_change_return(card, 'Target: ' .. s.target_hand, G.C.ATTENTION)
        end
        if context.pre_discard and context.main_eval and not context.blueprint and BM.get_poker_hand_name(G.hand.highlighted) == s.target_hand then
            local gain = BM.inherit_gain(card, 50)
            s.chips = s.chips + gain
            result = {message = '+' .. gain .. ' Chips'}
        end
        if context.joker_main and s.chips > 0 then result = {chips = s.chips} end
    else
        result = BM.effect_handlers[slug](card, context)
    end
    if result then result.dollars = (result.dollars or 0) + 2 end
    return result
end

for _, source in ipairs(armor_line) do
    local slug = source
    local def = {
        source = slug,
        armor_only = true,
        text = armor_text[slug],
        calculate = function(card, context, s) return armor_effect(slug, card, context, s) end
    }
    if slug == 'zerimon' then def.loc_vars = function(card) return {SMODS.get_probability_vars(card, 1, 2, 'zerimon')} end end
    if slug == 'terriermon' then def.loc_vars = function(card) return {SMODS.get_probability_vars(card, 1, 4, 'terriermon')} end end
    if slug == 'tankdramon' then def.loc_vars = function(card) return {SMODS.get_probability_vars(card, 1, 10, 'tankdramon_food')} end end
    if slug == 'loaderleomon' then def.loc_vars = function(card, s) return {s.target_hand or BM.ensure_shared_target('loaderleomon_hand', BM.HANDS, 'loader_hand') or 'High Card', s.chips or 0} end end
    BM.inherited_defs['armor_' .. slug] = def
end

function BM.initialize_rapidmon_armor(card)
    local e = card.ability.extra
    if e.armor_initialized then return end
    local inherited = {}
    for _, ancestor in ipairs(BM.get_inherited(card)) do inherited[#inherited + 1] = ancestor end
    for _, ancestor in ipairs(inherited) do BM.thrash(card, ancestor) end
    e.bm_inherited_state = {}
    e.bm_granted_inherited = {}
    for _, ancestor in ipairs(armor_line) do e.bm_granted_inherited[#e.bm_granted_inherited + 1] = 'armor_' .. ancestor end
    e.armor_initialized = true
    BM.invalidate_optimiser('jokers')
end

H.conomon = {
    calculate = BM.effect_handlers.conomon,
    loc_vars = function(card) return {SMODS.get_probability_vars(card, 1, 2, 'conomon_face')} end,
    preview_text = {'Each played {C:attention}face card{} has a', '{C:green}1 in 2{} chance to give {C:money}$2{}'}
}

H.lopmon = {
    calculate = function(card, context)
        if not (context.before and context.main_eval and not context.blueprint) then return end
        local king, queen, ten
        for _, played in ipairs(context.full_hand or {}) do
            if BM.card_has_rank(played, 13) then king = true end
            if BM.card_has_rank(played, 12) then queen = true end
            if BM.card_has_rank(played, 10) then ten = true end
        end
        if king and (queen or ten) and SMODS.pseudorandom_probability(card, 'inherit_lopmon_spectral', 1, 2) and BM.add_consumable('Spectral', nil, nil, card) then return {message = 'Spectral!', colour = G.C.PURPLE} end
    end,
    loc_vars = function(card) return {SMODS.get_probability_vars(card, 1, 2, 'inherit_lopmon_spectral')} end,
    preview_text = {'If played hand contains a {C:attention}King{}', 'and a {C:attention}Queen{} or {C:attention}10{},', '{C:green}1 in 2{} chance to create a random', '{C:spectral}Spectral{} card', '{C:inactive}(Must have room){}'}
}

H.turuiemon = {
    on_evolve = function(card, s, old) s.mult = old.mult or 0 end,
    calculate = BM.effect_handlers.turuiemon,
    loc_vars = function(card, s) return {s.mult or 0} end,
    preview_text = {'Gain {C:mult}+10{} Mult for consecutive', '{C:attention}most played{} poker hands', 'Resets when the streak is broken'}
}

H.wendigomon = {
    on_evolve = function(card, s, old) s.mult = old.mult or 0 end,
    calculate = BM.effect_handlers.wendigomon,
    loc_vars = function(card, s) return {s.mult or 0} end,
    preview_text = {'Gain {C:mult}+15{} Mult for consecutive hands', 'that are {C:attention}not{} most played poker hands', 'Resets when the streak is broken'}
}

local function antylamon_inherited_value(card, s)
    if s.xmult then return s.xmult, s.alignment end
    local e = card.ability.extra
    for i, slug in ipairs(e.evolution_history or {}) do
        if slug == 'antylamon' then
            local alignment = BM.antylamon_route(e.evolution_history, i)
            if alignment then
                local bank = e.bm_progress and e.bm_progress.bank
                local saved = bank and bank[alignment .. '_xmult']
                return 1 + (saved and saved.gain or 0), alignment
            end
        end
    end
    return 1
end

H.antylamon = {
    available = function(history, index) return BM.antylamon_route(history, index) ~= nil end,
    on_evolve = function(card, s, old)
        local history = card.ability.extra.evolution_history
        s.alignment = BM.antylamon_route(history, #history)
        if s.alignment then s.xmult = old[s.alignment .. '_xmult'] or 1 end
    end,
    calculate = function(card, context, s)
        if context.joker_main then
            local value, alignment = antylamon_inherited_value(card, s)
            if alignment then return {xmult = value} end
        end
    end,
    loc_vars = function(card, s)
        local value, alignment = antylamon_inherited_value(card, s)
        return {value, alignment == 'evil' and 'Evil' or 'Good'}
    end,
    preview_text = {'Retain the final {C:green}Good{} or {C:purple}Evil{} stat', 'as {X:mult,C:white}XMult{} depending on the', 'previous Digivolution route'}
}

H.poromon = {}

H.hawkmon = {signal_unlimited = true}

H.biyomon = {calculate = BM.effect_handlers.biyomon}

H.aquilamon = {calculate = BM.effect_handlers.aquilamon}

H.halsemon = {calculate = BM.effect_handlers.halsemon}

H.parrotmon = {calculate = BM.effect_handlers.parrotmon}

H.hippogryphonmon = {calculate = BM.effect_handlers.hippogryphonmon}

H.tsumemon = {pseudo_empty = 1}

H.keramon = {pseudo_empty = 1}

H.bakemon = {pseudo_empty = 1}

H.phantomon = {calculate = BM.effect_handlers.phantomon}

H.pumpkinmon = {calculate = BM.effect_handlers.pumpkinmon}

H.tanemon = {calculate = BM.effect_handlers.tanemon}

H.palmon = {
    calculate = function(card, context)
        if context.joker_main then return {mult = 2 * (card.ability.extra.food_fed or 0)} end
    end,
    loc_vars = function(card) return {2 * (card.ability.extra.food_fed or 0)} end,
    preview_text = {'{C:mult}+2{} Mult for every {C:attention}Food Item{}', 'fed to this Digimon'}
}

H.lalamon = {
    calculate = function(card, context)
        if context.joker_main then return {chips = 50 * (card.ability.extra.food_fed or 0)} end
    end,
    loc_vars = function(card) return {50 * (card.ability.extra.food_fed or 0)} end,
    preview_text = {'{C:chips}+50{} Chips for every {C:attention}Food Item{}', 'fed to this Digimon'}
}

H.mushroomon = {
    payout = function(card) return 2 * (card.ability.extra.food_fed or 0) end,
    loc_vars = function(card) return {2 * (card.ability.extra.food_fed or 0)} end,
    preview_text = {'Earn {C:money}$2{} at end of round for every', '{C:attention}Food Item{} fed to this Digimon'}
}

H.togemon = {calculate = BM.effect_handlers.togemon, loc_vars = function(card) return {1 + 0.75 * BM.count_food()} end, preview_text = {'Each {C:attention}Food Item{} held gives', '{X:mult,C:white}X0.75{} Mult'}}

local function refresh_plant_shop()
    G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0, func = function()
        BM.refresh_sunflowmon_shop_packs()
        BM.refresh_planet_shop_costs()
        return true
    end}))
end

H.sunflowmon = {on_add = refresh_plant_shop, on_remove = refresh_plant_shop}

H.redvegiemon = {on_add = refresh_plant_shop, on_remove = refresh_plant_shop}

H.woodmon = {calculate = BM.effect_handlers.woodmon}

H.motimon = {calculate = BM.effect_handlers.motimon}

H.armadillomon = {
    calculate = function(card, context)
        if context.individual and context.cardarea == G.play and context.other_card and context.other_card.seal == 'Gold' and not context.other_card.debuff then return {dollars = 3} end
    end
}

H.tentomon = {
    calculate = function(card, context)
        if context.discard and context.other_card and context.other_card.seal == 'Purple' and not context.other_card.debuff and BM.add_consumable('Tarot', nil, nil, card) then return {message = 'Purple Seal!'} end
    end
}

H.ankiromon = {calculate = BM.effect_handlers.ankiromon}

H.tortomon = {
    calculate = function(card, context)
        if context.individual and not context.end_of_round and not context.playing_card_end_of_round and (context.cardarea == G.play or context.cardarea == G.hand) and context.other_card and context.other_card.seal and not context.other_card.debuff then return {xmult = 1.7} end
    end
}

H.bearmon = {calculate = BM.effect_handlers.bearmon}

H.grizzlymon = {
    on_evolve = function(card, s, old)
        s.target_sum = old.target_sum
        s.xchips = old.xchips or 1
    end,
    on_return = function(card, s)
        local e = card.ability.extra
        e.target_sum = s.target_sum
        e.xchips = s.xchips or 1
    end,
    calculate = function(card, context, s) return BM.grizzlymon_effect(card, context, s) end,
    loc_vars = function(card, s) return {BM.grizzlymon_target(card, s), s.xchips or 1} end,
    preview_text = {'If 2 played ranks add up to {C:attention}[number]{},', 'gain {X:chips,C:white}X0.5{} Chips', '{C:inactive}(Number changes at end of round){}'}
}

H.greatgrizzlymon = {calculate = BM.effect_handlers.greatgrizzlymon}

H.choromon = {
    calculate = BM.effect_handlers.choromon,
    loc_vars = function() return {3 * BM.total_planets_used()} end,
    preview_text = {'{C:chips}+3{} Chips for each {C:planet}Planet{} card used this run'}
}

H.demimeramon = {calculate = BM.effect_handlers.demimeramon}

H.candlemon = {
    on_evolve = function(card, s, old) s.candlemon_round = old.candlemon_round end,
    on_return = function(card, s) card.ability.extra.candlemon_round = s.candlemon_round end,
    calculate = function(card, context, s) return BM.candlemon_effect(card, context, s) end
}

H.solarmon = {
    calculate = BM.effect_handlers.solarmon,
    loc_vars = function() return {4 * BM.unique_planets_used()} end,
    preview_text = {'{C:mult}+4{} Mult for each unique {C:planet}Planet{} card used this run'}
}

H.hagurumon = {
    payout = function() return BM.unique_planets_used() end,
    loc_vars = function() return {BM.unique_planets_used()} end,
    preview_text = {'Earn {C:money}$1{} at end of round for each unique {C:planet}Planet{} card used this run'}
}

function BM.signal_ignores_hand_size()
    for _, joker in ipairs(G.jokers and G.jokers.cards or {}) do
        if BM.is_active_digimon(joker) then
            for _, slug in ipairs(BM.get_inherited(joker)) do
                if BM.inherited_defs[slug].signal_unlimited then return true end
            end
        end
    end
    return false
end

function BM.inherit_food(card, amount)
    for _, slug in ipairs(BM.get_inherited(card)) do amount = amount + (BM.inherited_defs[slug].food or 0) end
    return amount
end

function BM.install_inherited_suits()
    local is_suit = Card.is_suit
    local evaluate = evaluate_poker_hand
    local wild
    local function wild_cards(hand)
        local count = 0
        if G.jokers then
            for _, joker in ipairs(G.jokers.cards) do
                if BM.is_active_digimon(joker) then
                    for _, slug in ipairs(BM.get_inherited(joker)) do count = count + (BM.inherited_defs[slug].wild or 0) end
                end
            end
        end
        if count == 0 then return false end
        local cards = {}
        local seen, duplicates = {}, {}
        for _, card in ipairs(hand) do
            local identity = BM.native_card_identity(card)
            if identity and not card.debuff then
                local suit = identity.suit
                if seen[suit] then
                    local all = true
                    for _, s in ipairs(BM.SUITS) do if not is_suit(card, s) then all = false; break end end
                    if not all then duplicates[#duplicates + 1] = card end
                end
                seen[suit] = true
            end
        end
        for i = #duplicates, math.max(1, #duplicates - count + 1), -1 do cards[duplicates[i]] = true end
        return cards
    end
    function Card:is_suit(suit, ...)
        if is_suit(self, suit, ...) then return true end
        if self.debuff then return false end
        if wild ~= nil then return wild and wild[self] == true or false end
        if G.play and self.area == G.play then
            local cards = wild_cards(G.play.cards)
            return cards and cards[self] == true or false
        end
        return false
    end
    evaluate_poker_hand = function(hand)
        local previous = wild
        wild = wild_cards(hand)
        local result = evaluate(hand)
        wild = previous
        return result
    end
end
