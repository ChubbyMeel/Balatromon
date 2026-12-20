local BM = Balatromon
BM.effect_handlers = BM.effect_handlers or {}
local H = BM.effect_handlers

local function simple_mult(n) return function(card, context) if context.joker_main then return {mult=n} end end end
local function simple_chips(n) return function(card, context) if context.joker_main then return {chips=n} end end end
local function hand_mult(hand,n) return function(card,context) if context.joker_main and BM.contains_hand(context,hand) then return {mult=n} end end end
local function hand_chips(hand,n) return function(card,context) if context.joker_main and BM.contains_hand(context,hand) then return {chips=n} end end end
BM.round_money = {
    relemon = function() return 4 end,
    viximon = function() return 5 end,
    kyubimon = function(card) return card.ability.extra.payout or 10 end,
    mushroomon = function(card) return card.ability.extra.round_money or 0 end,
    hagurumon = function() return BM.unique_planets_used() end,
    flarerizamon = function(card) local _, money = BM.flarerizamon_rates(card); return money * BM.unique_planets_used() end
}

function BM.get_round_money(slug, card)
    if card.debuff or card.ability.extra.permanently_disabled or BM.is_tired(card) then return end
    local dollars = BM.round_money[slug](card)
    if dollars > 0 then return dollars end
end

local function bm_enhancements(card)
    if not card then
        return {}
    end

    if SMODS.get_enhancements then
        return SMODS.get_enhancements(card) or {}
    end

    local center = card.config and card.config.center

    if center and center.key and center.key ~= 'c_base' then
        return {
            [center.key] = true
        }
    end

    return {}
end

local function bm_is_enhanced(card)
    return next(
        bm_enhancements(card)
    ) ~= nil
end

local function bm_same_enhancement(a, b)
    local first =
        bm_enhancements(a)

    local second =
        bm_enhancements(b)

    for key in pairs(first) do
        if second[key] then
            return true
        end
    end

    return false
end

local function bm_card_effects_have_retrigger(effects)
    for _, effect in ipairs(
        effects or {}
    ) do
        if type(effect) == 'table'
        and tonumber(effect.repetitions)
        and effect.repetitions > 0 then
            return true
        end
    end

    return false
end

function BM.unique_planets_used()
    local count = 0

    for _, usage in pairs(
        G
        and G.GAME
        and G.GAME.consumeable_usage
        or {}
    ) do
        if usage.set == 'Planet' then
            count = count + 1
        end
    end

    return count
end

function BM.total_planets_used()
    local count = 0
    for _, usage in pairs(G and G.GAME and G.GAME.consumeable_usage or {}) do
        if usage.set == 'Planet' then count = count + (usage.count or 1) end
    end
    return count
end

function BM.flarerizamon_rates(card)
    local solar, haguru = false, false
    for _, slug in ipairs(BM.get_inherited(card)) do
        if slug == 'solarmon' then solar = true end
        if slug == 'hagurumon' then haguru = true end
    end
    if solar and haguru then return 0, 0 end
    if solar then return 0, 3 end
    if haguru then return 7, 0 end
    return 4, 1
end

BM.planet_hand_aliases = BM.planet_hand_aliases or {}

function BM.planet_key_for_hand(hand_name)
    hand_name = BM.planet_hand_aliases[hand_name] or hand_name
    if not hand_name then return nil end

    for key, center in pairs(G.P_CENTERS or {}) do
        if center.set == 'Planet'
        and center.config
        and center.config.hand_type == hand_name then
            return center.key or key
        end
    end

    return nil
end

function BM.add_planet_for_hand(hand_name, key_append, source)
    local edition = BM.negative_creation_edition(source)
    if not G.consumeables
    or (not edition and not BM.has_room(G.consumeables)) then
        return nil
    end

    local key = BM.planet_key_for_hand(hand_name)

    if not key then
        return nil
    end

    return SMODS.add_card {
        set = 'Planet',
        area = G.consumeables,
        key = key,
        edition = edition,
        key_append = key_append or 'balatromon_planet_hand'
    }
end

local function is_planet_consumable(card)
    local center =
        card
        and card.config
        and card.config.center

    return center
        and center.set == 'Planet'
end

local function count_held_planets()
    local count = 0

    for _, held in ipairs(
        G.consumeables
        and G.consumeables.cards
        or {}
    ) do
        if is_planet_consumable(held) then
            count = count + 1
        end
    end

    return count
end

local function single_to(enh)
    return function(card,context)
        if context.before and context.main_eval and #context.full_hand == 1 and not context.blueprint then
            BM.set_enhancement(context.full_hand[1], enh)
            return {message='Changed!'}
        end
    end
end
local function boss_negative_tarot(key,count)
    return function(card,context)
        if context.end_of_round and context.main_eval and BM.is_boss() and not context.blueprint then
            local made=0
            for _=1,count do if BM.add_consumable('Tarot',key,'e_negative') then made=made+1 end end
            if made>0 then return {message='Created!'} end
        end
    end
end

H.botamon = simple_mult(2)
H.koromon = simple_mult(4)
H.agumon = simple_mult(8)
H.greymon = simple_mult(16)
H.metalgreymon = function(card,context) if context.joker_main then return {xmult=3} end end
H.skullgreymon = function(card,context)
    local e=card.ability.extra; e.xmult=e.xmult or 1
    if context.remove_playing_cards and not context.blueprint then
        local n=#(context.removed or {}); if n>0 then e.xmult=e.xmult+0.25*n; return {message='XMult Up!'} end
    end
    if context.joker_main then return {xmult=e.xmult} end
end
H.tyrannomon = function(card,context)
    local e=card.ability.extra
    BM.ensure_target(card,'target_suit',BM.deck_suits(),'tyrannomon_suit')
    if context.end_of_round and context.main_eval and not context.blueprint then BM.reroll_target(card,'target_suit',BM.deck_suits(),'tyrannomon_suit'); return BM.target_change_return(card,'Target: '..tostring(e.target_suit),(G.C.SUITS and G.C.SUITS[e.target_suit]) or G.C.FILTER) end
    if context.joker_main and BM.contains_suit(context.scoring_hand,e.target_suit) then return {xmult=2.5} end
end
H.numemon = function(card, context)
    local e = card.ability.extra

    e.xmult = e.xmult or 2
    e.xmult_loss = e.xmult_loss or 0.01

    if context.discard
    and not context.blueprint then
        SMODS.scale_card(card, {
            ref_table = e,
            ref_value = 'xmult',
            scalar_value = 'xmult_loss',

            operation = function(
                ref_table,
                ref_value,
                initial,
                change
            )
                ref_table[ref_value] =
                    math.max(
                        0,
                        initial - change
                    )
            end,

            message_key = 'a_xmult',
            message_colour = G.C.RED
        })

        return
    end

    if context.joker_main then
        return {
            xmult = e.xmult
        }
    end
end
H.garbagemon = function(card,context)
    local e=card.ability.extra; e.round_xmult=e.round_xmult or 1
    e.target_rank=BM.ensure_shared_target('garbagemon_rank',BM.deck_ranks(),'garbage_rank')
    if context.end_of_round and context.main_eval and not context.blueprint then e.round_xmult=BM.reset_mult(card,e.round_xmult,1); e.target_rank=BM.reroll_shared_target('garbagemon_rank',BM.deck_ranks(),'garbage_rank'); return BM.target_change_return(card,'Target: '..BM.rank_name(e.target_rank),G.C.ATTENTION) end
    if context.discard and BM.card_has_rank(context.other_card,e.target_rank) and not context.blueprint then e.round_xmult=e.round_xmult+0.75; return {message='XMult Up!'} end
    if context.joker_main then return {xmult=e.round_xmult} end
end
H.wargreymon = function(card,context)
    local e=card.ability.extra
    e.xmult=e.xmult or 1
    e.seen=e.seen or {}

    e.target_rank, e.target_suit = BM.ensure_shared_card_target(
        'wargreymon_card',
        'wargrey_card'
    )

    if context.end_of_round
    and context.main_eval
    and not context.blueprint then
        e.seen={}

        e.target_rank, e.target_suit = BM.reroll_shared_card_target(
            'wargreymon_card',
            'wargrey_card'
        )

        return BM.target_change_return(
            card,
            'Target: '
                ..BM.rank_name(e.target_rank)
                ..' of '
                ..tostring(e.target_suit),
            G.C.ATTENTION
        )
    end

    if context.individual
    and context.cardarea==G.play
    and BM.card_matches_target(
        context.other_card,
        e.target_rank,
        e.target_suit
    )
    and not context.blueprint then
        local id=tostring(
            context.other_card.playing_card
            or context.other_card.sort_id
        )

        if not e.seen[id] then
            e.seen[id]=true
            e.xmult=e.xmult+0.5

            return {
                message='XMult Up!'
            }
        end
    end

    if context.joker_main then
        return {
            xmult=e.xmult
        }
    end
end
H.machinedramon = function(card,context)
    local e=card.ability.extra; e.xmult=e.xmult or 1
    e.target_rank,e.target_suit=BM.ensure_shared_card_target('machinedramon_card','machine_card')
    if context.end_of_round and context.main_eval and not context.blueprint then e.target_rank,e.target_suit=BM.reroll_shared_card_target('machinedramon_card','machine_card'); return BM.target_change_return(card,'Target: '..BM.rank_name(e.target_rank)..' of '..tostring(e.target_suit),G.C.ATTENTION) end
    if context.end_of_round and context.individual and context.cardarea==G.hand and BM.card_matches_target(context.other_card,e.target_rank,e.target_suit) and not context.blueprint then e.xmult=e.xmult+0.5; return {message='XMult Up!'} end
    if context.joker_main then return {xmult=e.xmult} end
end
H.blackwargreymon = function(card,context)
    local e=card.ability.extra; e.xmult=e.xmult or 1
    if context.remove_playing_cards and not context.blueprint then local n=#(context.removed or {}); if n>0 then e.xmult=e.xmult+0.5*n; return {message='XMult Up!'} end end
    if context.joker_main then return {xmult=e.xmult} end
end
H.jyarimon = hand_mult('Two Pair',8)
H.gigimon = hand_mult('Pair',10)
H.guilmon = function(card,context)
    if context.joker_main and (BM.contains_hand(context,'Flush') or BM.contains_hand(context,'Pair')) then return {mult=16} end
end
H.growlmon = function(card,context)
    if not context.joker_main then return end
    if BM.contains_hand(context,'Four of a Kind') or BM.contains_hand(context,'Flush') then return {mult=23} end
    if context.scoring_name=='Pair' then return {mult=18} end
end
H.monochromon = function(card,context)
    if context.joker_main then
        local c,r=BM.highest_card(context.scoring_hand,false)
        if c then if not context.blueprint then BM.set_enhancement(c,'m_gold') end; return {mult=r*2} end
    end
end
H.wargrowlmon = function(card,context)
    local e=card.ability.extra; e.mult=math.max(20,e.mult or 20); BM.ensure_target(card,'target_hand',BM.HANDS,'wargrowl_hand')
    if context.end_of_round and context.main_eval and not context.blueprint then BM.reroll_target(card,'target_hand',BM.HANDS,'wargrowl_hand'); return BM.target_change_return(card,'Target: '..tostring(e.target_hand),G.C.ATTENTION) end
    if context.before and context.main_eval and context.scoring_name==e.target_hand and not context.blueprint then e.mult=e.mult+10; return {message='+10 Mult'} end
    if context.joker_main then return {mult=e.mult} end
end
H.megadramon = function(card,context)
    if context.before and context.main_eval and not context.blueprint then
        local c,r=BM.highest_card(context.full_hand,true); if not c then return end
        BM.set_enhancement(c,'m_steel')
        for _,h in ipairs(G.hand.cards or {}) do if BM.card_has_rank(h,r) then BM.set_enhancement(h,'m_steel') end end
        return {message='Steel!'}
    end
end
H.gigadramon = function(card,context)
    if context.individual and context.cardarea == G.hand and not context.end_of_round then
        local lowest, rank = BM.lowest_card(G.hand.cards)
        if lowest == context.other_card then
            if lowest.debuff then return {message = localize('k_debuffed'), colour = G.C.RED} end
            return {h_mult = rank * 3}
        end
    end
end
H.mammothmon = function(card,context) if context.joker_main and BM.all_four_suits(context.scoring_hand) then return {dollars=20,chips=50,xmult=2} end end
H.triceramon = function(card,context)
    local e=card.ability.extra
    BM.ensure_target(card,'target_hand',BM.HANDS,'tricera_hand')
    if context.joker_main and BM.contains_hand(context,e.target_hand) then return {xmult=4} end
    if context.after and context.main_eval and not context.blueprint then
        BM.reroll_target(card,'target_hand',BM.HANDS,'tricera_hand')
        return BM.target_change_return(card,'Target: '..tostring(e.target_hand),G.C.ATTENTION)
    end
end

local GABUMON_NAKED_TAROT_EFFECTS = {
    c_magician = {kind = 'enhancement', key = 'm_lucky'},
    c_empress = {kind = 'enhancement', key = 'm_mult'},
    c_heirophant = {kind = 'enhancement', key = 'm_bonus'},
    c_lovers = {kind = 'enhancement', key = 'm_wild'},
    c_chariot = {kind = 'enhancement', key = 'm_steel'},
    c_justice = {kind = 'enhancement', key = 'm_glass'},
    c_devil = {kind = 'enhancement', key = 'm_gold'},
    c_tower = {kind = 'enhancement', key = 'm_stone'},
    c_star = {kind = 'suit', suit = 'Diamonds'},
    c_moon = {kind = 'suit', suit = 'Clubs'},
    c_sun = {kind = 'suit', suit = 'Hearts'},
    c_world = {kind = 'suit', suit = 'Spades'},
    c_strength = {kind = 'strength'},
    c_death = {kind = 'death'},
    c_hanged_man = {kind = 'destroy'},
}

local GABUMON_NAKED_NEXT_RANK = {
    ['2'] = '3',
    ['3'] = '4',
    ['4'] = '5',
    ['5'] = '6',
    ['6'] = '7',
    ['7'] = '8',
    ['8'] = '9',
    ['9'] = '10',
    ['10'] = 'Jack',
    Jack = 'Queen',
    Queen = 'King',
    King = 'Ace',
    Ace = '2',
}

function BM.track_last_tarot(card)
    local center =
        card
        and card.config
        and card.config.center

    if G
    and G.GAME
    and center
    and center.set == 'Tarot' then
        G.GAME.balatromon_last_tarot =
            center.key
    end
end

function BM.gabumon_naked_tarot_info()
    local key =
        G
        and G.GAME
        and G.GAME.balatromon_last_tarot

    local center =
        key
        and G.P_CENTERS
        and G.P_CENTERS[key]

    local name = 'None'

    if center then
        local ok, localized =
            pcall(
                localize,
                {
                    type = 'name_text',
                    set = center.set,
                    key = key
                }
            )

        if ok
        and localized then
            name = localized
        elseif center.name then
            name = center.name
        end
    end

    local compatible =
        key
        and GABUMON_NAKED_TAROT_EFFECTS[key]
        ~= nil

    local status =
        key
        and (
            compatible
            and 'Compatible'
            or 'Incompatible'
        )
        or 'None'

    local colour =
        compatible
        and G.C.GREEN
        or (
            key
            and G.C.RED
            or (
                G.C.UI
                and G.C.UI.TEXT_INACTIVE
                or G.C.WHITE
            )
        )

    return name, status, colour, key
end

local function gabumon_naked_strip(card)
    if not card
    or BM.is_unenhanced(card)
    or not G.P_CENTERS
    or not G.P_CENTERS.c_base then
        return false
    end

    card:set_ability(
        G.P_CENTERS.c_base,
        nil,
        true
    )

    if card.juice_up then
        card:juice_up(
            0.5,
            0.4
        )
    end

    return true
end

local function gabumon_naked_snapshot(card)
    if not card then
        return nil
    end

    local center =
        card.config
        and card.config.center

    return {
        suit =
            card.base
            and card.base.suit,
        rank =
            card.base
            and card.base.value,
        center_key =
            center
            and center.key
            or 'c_base'
    }
end

local function gabumon_naked_apply_tarot(cards, effect, snapshots)
    if not effect then
        return
    end

    if effect.kind == 'enhancement' then
        for _, played in ipairs(cards) do
            BM.set_enhancement(
                played,
                effect.key
            )
        end

    elseif effect.kind == 'suit' then
        for _, played in ipairs(cards) do
            local rank =
                played.base
                and played.base.value

            SMODS.change_base(
                played,
                effect.suit,
                rank
            )

            if played.juice_up then
                played:juice_up(
                    0.5,
                    0.4
                )
            end
        end

    elseif effect.kind == 'strength' then
        for _, played in ipairs(cards) do
            local current =
                played.base
                and played.base.value

            local next_rank =
                current
                and GABUMON_NAKED_NEXT_RANK[current]

            if next_rank then
                SMODS.change_base(
                    played,
                    played.base
                        and played.base.suit,
                    next_rank
                )

                if played.juice_up then
                    played:juice_up(
                        0.5,
                        0.4
                    )
                end
            end
        end

    elseif effect.kind == 'death' then
        for i = #cards, 2, -1 do
            local played =
                cards[i]

            local source =
                snapshots
                and snapshots[i - 1]

            if played
            and source
            and source.suit
            and source.rank then
                SMODS.change_base(
                    played,
                    source.suit,
                    source.rank
                )

                local center =
                    source.center_key
                    and G.P_CENTERS
                    and G.P_CENTERS[
                        source.center_key
                    ]

                if center then
                    played:set_ability(
                        center,
                        nil,
                        true
                    )
                end

                if played.juice_up then
                    played:juice_up(
                        0.5,
                        0.4
                    )
                end
            end
        end
    end
end

local function current_scoring_mult()
    local param =
        SMODS.Scoring_Parameters
        and SMODS.Scoring_Parameters.mult

    return param
        and param.current
        or mult
        or 0
end

function BM.gallantmon_current_xmult(card)
    local e =
        card
        and card.ability
        and card.ability.extra
        or {}

    if type(
        e.inherited_gallantmon_value
    ) == 'number' then
        return
            e.inherited_gallantmon_value
            / 3
    end

    return 5
end

H.gallantmon = function(card, context)
    if context.joker_main then
        return {
            xmult =
                BM.gallantmon_current_xmult(
                    card
                )
        }
    end
end

H.gallantmon_crimson_mode =
function(card, context)
    local e =
        card.ability.extra

    e.emult =
        e.emult
        or (5 / 3)

    if context.individual
    and context.cardarea == G.play then
        local current =
            current_scoring_mult()

        if current ~= 0 then
            return {
                mult = current
            }
        end
    end

    if context.joker_main then
        BM.emult(
            card,
            e.emult
        )
    end
end
H.cotsucomon = function(card,context) BM.apply_blind_reduction(card,context,0.05,false) end
H.kakkinmon = function(card,context) BM.apply_blind_reduction(card,context,0.15,false) end
H.ludomon = function(card,context) BM.apply_blind_reduction(card,context,0.25,false) end
H.tialudomon = function(card,context) BM.apply_blind_reduction(card,context,0.30,true) end
H.raijiludomon = function(card,context) BM.apply_blind_reduction(card,context,0.50,true) end
H.knightmon = function(card,context)
    local e=card.ability.extra; e.mult=e.mult or 0
    if context.after and context.main_eval and not context.blueprint and not SMODS.last_hand_oneshot then local gain=BM.inherit_gain(card,6); e.mult=e.mult+gain; return {message='+'..gain..' Mult'} end
    if context.joker_main and e.mult~=0 then return {mult=e.mult} end
end
H.bryweludramon = function(card,context)
    H.raijiludomon(card,context)
    if context.setting_blind
    and context.main_eval
    and BM.is_boss()
    and G.GAME.blind.disable
    and not context.blueprint then
        G.GAME.blind:disable()
        return {message='Boss Disabled!'}
    end
end

H.ragnaloardmon = function(card, context)
    local bryweludramon =
        H.bryweludramon(
            card,
            context
        )

    if bryweludramon then
        return bryweludramon
    end

    if context.individual
    and context.cardarea == G.play
    and BM.has_enhancement(
        context.other_card,
        'm_gold'
    ) then
        return {
            dollars = 8,
            xmult = 3
        }
    end
end
H.punimon = simple_chips(20)
H.tsunomon = function(card,context)
    local e=card.ability.extra; e.discards=e.discards or 0
    if context.setting_blind and context.main_eval and not context.blueprint then e.discards=0 end
    if context.pre_discard and context.main_eval and not context.blueprint then e.discards=e.discards+1 end
    if context.joker_main then return {chips=90-5*e.discards} end
end
H.gabumon = function(card,context)
    local e=card.ability.extra; e.chips=e.chips or 0
    if context.before and context.main_eval and not context.blueprint then
        local numbered=false; local good=false
        for _,c in ipairs(context.scoring_hand or {}) do if BM.is_face(c) and numbered then good=true break elseif not BM.is_face(c) then numbered=true end end
        if good then e.chips=e.chips+8; return {message='+8 Chips'} end
    end
    if context.joker_main and e.chips~=0 then return {chips=e.chips} end
end

H.gabumon_naked = function(card, context)
    local e =
        card.ability.extra

    e.xchips =
        e.xchips
        or 1

    local key =
        G
        and G.GAME
        and G.GAME.balatromon_last_tarot

    local tarot_effect =
        key
        and GABUMON_NAKED_TAROT_EFFECTS[key]

    if context.before
    and context.main_eval
    and not context.blueprint
    and tarot_effect then
        local cards =
            context.full_hand
            or {}

        local snapshots = {}

        if tarot_effect.kind == 'death' then
            for i, played in ipairs(cards) do
                snapshots[i] =
                    gabumon_naked_snapshot(
                        played
                    )
            end
        end

        local stripped = 0

        for _, played in ipairs(cards) do
            if gabumon_naked_strip(
                played
            ) then
                stripped =
                    stripped + 1
            end
        end

        if tarot_effect.kind
            ~= 'destroy' then
            gabumon_naked_apply_tarot(
                cards,
                tarot_effect,
                snapshots
            )
        end

        if stripped > 0 then
            e.xchips =
                e.xchips
                + BM.inherit_gain(card, 0.15 * stripped)

            return {
                message =
                    'XChips Up!',
                colour =
                    G.C.CHIPS
            }
        end
    end

    if context.destroying_card
    and not context.blueprint
    and tarot_effect
    and tarot_effect.kind
        == 'destroy' then
        return true
    end

    if context.joker_main
    and e.xchips ~= 1 then
        return {
            xchips =
                e.xchips
        }
    end
end

H.garurumon = function(card,context)
    local e=card.ability.extra; e.chips=e.chips or 0
    if context.before and context.main_eval and not context.blueprint then for _,c in ipairs(context.scoring_hand or {}) do if BM.is_face(c) then local gain=BM.inherit_gain(card,10); e.chips=e.chips+gain; return {message='+'..gain..' Chips'} end end end
    if context.joker_main and e.chips~=0 then return {chips=e.chips} end
end
H.leomon = function(card, context)
    local inherited = H.elecmon(card, context)
    local e = card.ability.extra
    e.chips = e.chips or 0
    BM.ensure_target(card, 'target_hand', BM.HANDS, 'leomon_hand')

    if context.end_of_round and context.main_eval and not context.blueprint then
        BM.reroll_target(card, 'target_hand', BM.HANDS, 'leomon_hand')
        return BM.target_change_return(card, 'Target: ' .. tostring(e.target_hand), G.C.ATTENTION)
    end

    if context.before and context.main_eval and BM.contains_hand(context, e.target_hand) and not context.blueprint then
        local gain = BM.inherit_gain(card, 15)
        e.chips = e.chips + gain
        return {message = '+' .. gain .. ' Chips'}
    end

    if context.joker_main then
        local chips = e.chips + (inherited and inherited.chips or 0)
        if chips ~= 0 then return {chips = chips} end
    end

    return inherited
end
H.madleomon = function(card, context)
    local e = card.ability.extra

    if context.joker_main then
        return {
            chips =
                1000
                - 100 * (
                    G.hand
                    and G.hand.config
                    and G.hand.config.card_limit
                    or 0
                )
        }
    end
end
H.weregarurumon = function(card,context)
    local e=card.ability.extra; e.chips=e.chips or 0; e.target_rank=BM.ensure_shared_target('weregarurumon_rank',BM.deck_ranks(),'weregaruru_rank')
    if context.end_of_round and context.main_eval and not context.blueprint then e.target_rank=BM.reroll_shared_target('weregarurumon_rank',BM.deck_ranks(),'weregaruru_rank'); return BM.target_change_return(card,'Target: '..BM.rank_name(e.target_rank),G.C.ATTENTION) end
    if context.discard and BM.card_has_rank(context.other_card,e.target_rank) and not context.blueprint then local gain=BM.inherit_gain(card,20); e.chips=e.chips+gain; return {message='+'..gain..' Chips'} end
    if context.joker_main and e.chips~=0 then return {chips=e.chips} end
end
H.loaderleomon = function(card,context)
    local e=card.ability.extra; e.chips=e.chips or 0; e.target_hand=BM.ensure_shared_target('loaderleomon_hand',BM.HANDS,'loader_hand')
    if context.end_of_round and context.main_eval and not context.blueprint then e.target_hand=BM.reroll_shared_target('loaderleomon_hand',BM.HANDS,'loader_hand'); return BM.target_change_return(card,'Target: '..tostring(e.target_hand),G.C.ATTENTION) end
    if context.pre_discard and context.main_eval and not context.blueprint then local h=BM.get_poker_hand_name(G.hand.highlighted); if h==e.target_hand then local gain=BM.inherit_gain(card,50); e.chips=e.chips+gain; return {message='+'..gain..' Chips'} end end
    if context.joker_main and e.chips~=0 then return {chips=e.chips} end
end
H.metalgarurumon = function(card,context)
    local e=card.ability.extra; e.xchips=e.xchips or 1; e.seen=e.seen or {}; e.target_rank,e.target_suit=BM.ensure_shared_card_target('metalgarurumon_card','metalgaruru_card')
    if context.end_of_round and context.main_eval and not context.blueprint then e.seen={}; e.target_rank,e.target_suit=BM.reroll_shared_card_target('metalgarurumon_card','metalgaruru_card'); return BM.target_change_return(card,'Target: '..BM.rank_name(e.target_rank)..' of '..tostring(e.target_suit),G.C.ATTENTION) end
    if context.individual and context.cardarea==G.play and BM.card_matches_target(context.other_card,e.target_rank,e.target_suit) and not context.blueprint then local id=tostring(context.other_card.playing_card or context.other_card.sort_id); if not e.seen[id] then e.seen[id]=true; e.xchips=e.xchips+BM.inherit_gain(card,0.5); return {message='XChips Up!'} end end
    if context.joker_main then return {xchips=e.xchips} end
end
H.heavyleomon = function(card, context)
    local e = card.ability.extra
    e.xchips = e.xchips or 1

    if context.poker_hand_changed
    and context.new_level
    and context.old_level
    and context.new_level > context.old_level
    and not context.blueprint
    and BM.is_least_played_hand(context.scoring_name) then
        e.xchips = e.xchips + BM.inherit_gain(card, 0.3)

        return {
            message = 'XChips Up!'
        }
    end

    if context.joker_main then
        return {
            xchips = e.xchips
        }
    end
end
H.monzaemon = function(card,context) if context.setting_blind and context.main_eval and not context.blueprint and BM.add_consumable('Tarot', nil, nil, card) then return {message='Tarot!'} end end
H.warumonzaemon = function(card,context) if context.end_of_round and context.main_eval and not context.blueprint then local n=BM.add_food(2, card); if n>0 then return {message='Food!'} end end end
H.polarbearmon = function(card, context)
end
H.pichimon = hand_chips('Three of a Kind',70)
H.bukamon = hand_chips('Pair',100)
H.gomamon = function(card,context)
    if not context.joker_main then return end
    local chips=0
    if BM.contains_hand(context,'Flush') then chips=chips+80 end
    if BM.contains_hand(context,'Pair') then chips=chips+80 end
    if chips>0 then return {chips=chips} end
end
H.crabmon = function(card,context)
    if context.joker_main and (BM.contains_hand(context,'Straight') or BM.contains_hand(context,'Three of a Kind')) then return {chips=200} end
end
H.ikkakumon = function(card,context) if context.joker_main then local n=0; for _,c in ipairs(context.full_hand or {}) do if BM.is_unenhanced(c) then n=n+1 end end; if n>0 then return {chips=13*n} end end end
H.shellmon = function(card,context) if context.setting_blind and context.main_eval and not context.blueprint then BM.add_playing_card{area=G.deck, enhancement='m_stone'}; return {message='Stone Card!'} end end
H.seadramon = function(card,context) if context.individual and context.cardarea==G.play and BM.is_face(context.other_card) then return {chips=30} end end
H.zudomon = function(card, context)
    if context.joker_main then return {chips = 200} end
    if context.after and context.main_eval and SMODS.last_hand_score and BM.big(G.GAME.chips) + BM.big(SMODS.last_hand_score) >= BM.big(G.GAME.blind.chips) then return {dollars = 8} end
end

H.marinebullmon = function(card,context) if context.joker_main then local n=BM.count_deck_enhancement('m_stone'); if n>0 then return {chips=25*n} end end end
H.megaseadramon = function(card,context) if context.individual and context.cardarea==G.play and BM.is_face(context.other_card) and not context.blueprint then context.other_card.ability.perma_bonus=(context.other_card.ability.perma_bonus or 0)+40; return {chips=40,message='+40 Permanent Chips'} end end
H.vikemon = simple_chips(1100)
H.hydramon = function(card,context)
    local inherited=H.marinebullmon(card,context)
    if context.individual and context.cardarea==G.play and BM.has_enhancement(context.other_card,'m_stone') then return {mult=20} end
    return inherited
end
H.metalseadramon = function(card,context) if context.individual and context.cardarea==G.play and not context.blueprint then context.other_card.ability.perma_bonus=(context.other_card.ability.perma_bonus or 0)+50; return {chips=50,message='+50 Permanent Chips'} end end
H.poyomon = function(card,context) if context.individual and context.cardarea==G.play and BM.has_enhancement(context.other_card,'m_lucky') then return {mult=2} end end
H.tokomon = boss_negative_tarot('c_magician',1)
H.patamon = single_to('m_lucky')
H.angemon = function(card,context)
    if context.before and context.main_eval and not context.blueprint then
        for _,c in ipairs(context.full_hand or {}) do if BM.card_has_rank(c,7) then BM.set_enhancement(c,'m_lucky') end end
        return {message='Lucky!'}
    end
end
H.pegasusmon = function(card, context)
    if context.mod_probability then
        return {
            numerator = context.numerator * 2
        }
    end
end

H.nefertimon = function(card, context)
    if context.mod_probability then
        return {
            numerator = context.numerator * 0.5
        }
    end
end
H.magnaangemon = function(card,context)
    local e=card.ability.extra; e.xmult=e.xmult or 1
    if context.pseudorandom_result and context.result and context.trigger_obj and SMODS.is_playing_card(context.trigger_obj) and BM.has_enhancement(context.trigger_obj,'m_lucky') and not context.blueprint then e.xmult=e.xmult+0.3; return {message='XMult Up!'} end
    if context.joker_main then return {xmult=e.xmult} end
end
H.seraphimon = function(card,context)
    local e=card.ability.extra
    if context.before and context.main_eval and not context.blueprint then e.lucky_money_hit=false end
    if context.pseudorandom_result and context.result and context.trigger_obj and SMODS.is_playing_card(context.trigger_obj) and BM.has_enhancement(context.trigger_obj,'m_lucky') then
        local id=string.lower(tostring(context.identifier or '')); if id:find('money') or id:find('dollar') then e.lucky_money_hit=true end
    end
    if context.joker_main and e.lucky_money_hit then return {xmult=2} end
end
H.yukimibotamon = function(card,context) if context.individual and context.cardarea==G.play and BM.has_enhancement(context.other_card,'m_glass') then return {chips=30} end end
H.nyaromon = boss_negative_tarot('c_justice',2)
H.salamon = single_to('m_glass')
H.gatomon = function(card,context)
    if context.before and context.main_eval and not context.blueprint then
        for _,c in ipairs(context.full_hand or {}) do if BM.is_face(c) then BM.set_enhancement(c,'m_glass') end end
        return {message='Changed!'}
    end
end
H.angewomon = function(card,context)
    local e=card.ability.extra; e.xmult=e.xmult or 1
    if context.remove_playing_cards and not context.blueprint then local n=0; for _,c in ipairs(context.removed or {}) do if BM.has_enhancement(c,'m_glass') then n=n+1 end end; if n>0 then e.xmult=e.xmult+0.69*n; return {message='XMult Up!'} end end
    if context.joker_main then return {xmult=e.xmult} end
end
H.magnadramon = function(card,context)
    if context.individual and context.cardarea==G.play and BM.has_enhancement(context.other_card,'m_glass') and (BM.shivamon_guarantees(context.other_card) or SMODS.pseudorandom_probability(card,'magnadramon',1,2)) then return {xmult=3} end
end
H.pagumon = boss_negative_tarot('c_chariot',2)
H.demidevimon = single_to('m_steel')
H.devimon = function(card,context)
    if (context.hand_drawn or context.first_hand_drawn) and context.main_eval and not context.blueprint then
        local changed=false; for _,c in ipairs(G.hand.cards or {}) do if BM.card_has_rank(c,14) or BM.card_has_rank(c,2) then changed=BM.set_enhancement(c,'m_steel') or changed end end
        if changed then return {message='Steel!'} end
    end
end
H.ladydevimon = function(card,context) if context.discard and BM.has_enhancement(context.other_card,'m_steel') then return {dollars=3} end end
H.myotismon = function(card,context) if context.joker_main then local n=BM.count_deck_enhancement('m_steel'); if n>0 then return {xmult=1+0.25*n} end end end
H.malomyotismon = function(card, context)
    if context.individual
    and context.cardarea == G.hand
    and not context.end_of_round
    and not context.playing_card_end_of_round
    and BM.card_has_rank(context.other_card, 13) then
        return {
            xmult = 2
        }
    end
end
H.piedmon = function(card,context)
    local e=card.ability.extra; e.xmult=e.xmult or 1
    if context.remove_playing_cards and not context.blueprint then local n=0; for _,c in ipairs(context.removed or {}) do if BM.is_face(c) then n=n+1 end end; if n>0 then e.xmult=e.xmult+1.5*n; return {message='XMult Up!'} end end
    if context.joker_main then return {xmult=e.xmult} end
end
H.sakumon = single_to('m_gold')
H.sakuttomon = boss_negative_tarot('c_devil',1)
H.zubamon = function(card,context) if context.before and context.main_eval and not context.blueprint then local ch=false; for _,c in ipairs(context.full_hand or {}) do if BM.is_face(c) then ch=BM.set_enhancement(c,'m_gold') or ch end end; if ch then return {message='Gold!'} end end end
H.zubaeagermon = function(card,context) if context.individual and context.cardarea==G.play and BM.has_enhancement(context.other_card,'m_gold') then return {dollars=4} end end
H.duramon = function(card,context) if context.individual and context.cardarea==G.play and BM.has_enhancement(context.other_card,'m_gold') then return {dollars=6} end end
H.durandamon = function(card,context) if context.individual and context.cardarea==G.play and BM.has_enhancement(context.other_card,'m_gold') then return {dollars=6,xmult=1.5} end end
H.kimeramon = function(card,context)
    if context.before and context.main_eval and not context.blueprint and (G.GAME.current_round.hands_played or 0)==0 and #context.full_hand==1 then
        SMODS.copy_card(context.full_hand[1],{area=G.hand}); return {message='Copied!'}
    end
end
H.apocalymon = function(card,context)
    if context.before and context.main_eval and not context.blueprint and (G.GAME.current_round.hands_played or 0)==0 and #context.scoring_hand==5 then
        SMODS.destroy_cards(context.scoring_hand); return {dollars=20,message='Destroyed!'}
    end
end
H.chibomon = function(card,context) if context.repetition and context.cardarea==G.play and context.scoring_hand and context.other_card==context.scoring_hand[#context.scoring_hand] then return {repetitions=1} end end
H.demiveemon = function(card,context) if context.repetition and context.cardarea==G.play and context.scoring_hand and context.other_card==context.scoring_hand[1] then return {repetitions=1} end end
H.veemon = function(card,context) if context.repetition and context.cardarea==G.play and context.scoring_hand and context.other_card==context.scoring_hand[1] then return {repetitions=2} end end
H.exveemon = function(card,context) if context.repetition and context.cardarea==G.play and BM.is_face(context.other_card) then return {repetitions=1} end end
H.flamedramon = function(card,context) if context.before and context.main_eval and SMODS.pseudorandom_probability(card,'flamedramon',1,3) then return {level_up=1, message=localize('k_level_up_ex')} end end
H.paildramon = function(card,context) if context.repetition and context.cardarea==G.play and (G.GAME.current_round.hands_left or 0)==0 then return {repetitions=2} end end
H.wingdramon = function(card,context)
    local e=card.ability.extra
    if context.setting_blind and context.main_eval and not context.blueprint then e.used_discard_upgrade=false end
    if context.pre_discard and context.main_eval and not e.used_discard_upgrade and not context.blueprint then local h=BM.get_poker_hand_name(G.hand.highlighted); if h then e.used_discard_upgrade=true; SMODS.upgrade_poker_hands{hands=h,level_up=1,from=card}; return {message='Hand Upgraded!'} end end
end
H.imperialdramon_dragon_mode = function(card,context) if context.repetition and context.cardarea==G.hand then return {repetitions=1} end end
H.imperialdramon_fighter_mode = function(card,context) if context.repetition and context.cardarea==G.play then return {repetitions=2} end end
H.gekkomon = function(card, context)
    local other = BM.copy_target(card, 'gekkomon')
    if other and other ~= card then return SMODS.blueprint_effect(card, other, context) end
end
H.troopmon = function(card, context)
    local other = BM.copy_target(card, 'troopmon')
    if other and other ~= card then return SMODS.blueprint_effect(card, other, context) end
end
H.digitamamon = function(card, context)
    local other = BM.copy_target(card, 'digitamamon')
    if context.retrigger_joker_check and other and other ~= card and context.other_card == other and not context.retrigger_joker then
        return {repetitions = 2}
    end
end
H.espimon = function(card, context)
    local e = card.ability.extra
    e.sell_rounds = e.sell_rounds or 0

    if context.end_of_round
    and context.main_eval
    and not context.blueprint then
        e.sell_rounds = e.sell_rounds + 1

        if e.sell_rounds >= 2 then
            return {
                message = 'Ready to Sell!'
            }
        end
    end

    if context.selling_self
    and e.sell_rounds >= 2
    and not context.blueprint then
        local jokers = {}

        for i = 1, #G.jokers.cards do
            if G.jokers.cards[i] ~= card then
                jokers[#jokers + 1] = G.jokers.cards[i]
            end
        end

        if #jokers > 0 then
            if #G.jokers.cards <= G.jokers.config.card_limit then
                local chosen_joker = pseudorandom_element(
                    jokers,
                    pseudoseed('espimon_copy')
                )

                local copy = copy_card(
                    chosen_joker,
                    nil,
                    nil,
                    nil,
                    chosen_joker.edition
                    and chosen_joker.edition.negative
                )

                copy:add_to_deck()
                G.jokers:emplace(copy)

                return {
                    message = 'Duplicated!'
                }
            else
                return {
                    message = 'No Room!'
                }
            end
        else
            return {
                message = 'No Other Jokers!'
            }
        end
    end
end
H.hoverespimon = function(card, context)
    local e = card.ability.extra
    e.sell_rounds = e.sell_rounds or 0

    if context.end_of_round
    and context.main_eval
    and not context.blueprint then
        e.sell_rounds = e.sell_rounds + 1

        if e.sell_rounds >= 3 then
            return {
                message = 'Ready to Sell!'
            }
        end
    end

    if context.selling_self
    and e.sell_rounds >= 3
    and not context.blueprint then
        local target = nil

        for i = 1, #G.jokers.cards do
            if G.jokers.cards[i] ~= card then
                target = G.jokers.cards[i]
                break
            end
        end

        if target then
            if #G.jokers.cards <= G.jokers.config.card_limit then
                local copy = copy_card(target)

                copy:add_to_deck()
                G.jokers:emplace(copy)

                return {
                    message = 'Duplicated!'
                }
            else
                return {
                    message = 'No Room!'
                }
            end
        else
            return {
                message = 'No Other Jokers!'
            }
        end
    end
end
H.renamon = function(card,context)
    local e=card.ability.extra; e.target_rank=BM.ensure_shared_target('renamon_family_rank',BM.deck_ranks(),'renamon_rank')
    if context.end_of_round and context.main_eval and not context.blueprint then e.target_rank=BM.reroll_shared_target('renamon_family_rank',BM.deck_ranks(),'renamon_rank'); return BM.target_change_return(card,'Target: '..BM.rank_name(e.target_rank),G.C.ATTENTION) end
    if context.discard and BM.card_has_rank(context.other_card,e.target_rank) then return {dollars=3} end
end
H.kyubimon = function(card,context)
    local e=card.ability.extra; e.payout=e.payout or 10
    if context.blind_defeated and BM.is_boss() and not context.blueprint then e.payout=e.payout+2; return {message='Payout Up!'} end
end
H.taomon = function(card,context) if context.joker_main then return {xmult=BM.cash_mult(15)} end end
H.sakuyamon = function(card,context) if context.joker_main then return {xmult=BM.cash_mult(10)} end end
H.zerimon = function(card, context)
    if context.individual
    and context.cardarea == G.hand
    and not context.end_of_round
    and not context.playing_card_end_of_round
    and BM.is_face(context.other_card)
    and SMODS.pseudorandom_probability(
        card,
        'zerimon',
        1,
        2
    ) then

        return {
            dollars = 1
        }
    end
end
H.gummymon = function(card,context) if context.end_of_round and context.main_eval and not context.blueprint then BM.add_sell_value_to_all(1); return {message='+$1 Sell Value'} end end
H.terriermon = function(card, context)
    local played = context.other_card
    if context.individual and context.cardarea == G.play and (BM.card_has_rank(played, 8) or BM.card_has_rank(played, 10) or BM.card_has_rank(played, 11)) and SMODS.pseudorandom_probability(card, 'terriermon', 1, 4) and not context.blueprint then
        if BM.add_consumable('Tarot', nil, nil, card) then return {message = 'Tarot!'} end
    end
end

H.gargomon = function(card, context)
    local played = context.other_card
    if context.individual and context.cardarea == G.play and (BM.is_face(played) or BM.card_has_rank(played, 14) or BM.card_has_rank(played, 2)) then return {mult = 5} end
end

H.guardromon = function(card, context)
    if context.first_hand_drawn and context.main_eval and not context.blueprint then
        local seal = SMODS.poll_seal{key = 'guardromon_seal', guaranteed = true}
        BM.add_playing_card{area = G.hand, seal = seal}
        return {message = 'Card Added!'}
    end
end

H.machmon = function() end

H.rapidmon = function(card, context, s)
    local e = s or card.ability.extra

    if context.setting_blind and context.main_eval and not context.blueprint then
        e.discard_used = false
    end

    if context.discard and not e.discard_used and not context.blueprint then
        e.discard_used = true
        if context.full_hand and #context.full_hand == 1 then
            return {remove = true, dollars = 3}
        end
    end
end

H.andromon = function() end

H.tankdromon = function(card, context)
    if context.end_of_round and context.main_eval and not context.blueprint then
        local money = 0
        local purple = 0

        for _, held in ipairs(G.hand.cards or {}) do
            if held.seal == 'Gold' then
                money = money + 3
            elseif held.seal == 'Purple' then
                purple = purple + 1
            end
        end

        for _ = 1, purple do BM.add_consumable('Tarot', nil, nil, card) end
        if money > 0 or purple > 0 then return {dollars = money, message = 'Seals Activated!'} end
    end
end

H.santa_agumon = function(card, context)
    if not context.ending_shop or context.blueprint or context.retrigger_joker or not BM.is_active_digimon(card) then return end
    local i = BM.joker_index(card)
    local left = i and G.jokers.cards[i - 1]
    if not BM.is_digimon(left) or BM.get_card_slug(left) == 'cookie' or left.REMOVED or left.getting_sliced or left.ability.eternal then return end
    local value = 2 * left.sell_cost
    BM.on_remove(left, BM.get_card_slug(left))
    SMODS.debuff_card(left, false, 'balatromon_hunger')
    left._bm_suppress_on_add = true
    left:set_ability(G.P_CENTERS[BM.center_key('cookie')], nil, true)
    left._bm_suppress_on_add = nil
    left.ability.extra = {cookie_value = value}
    left.ability.extra_value = 0
    left.ability.perishable = nil
    left.ability.perish_tally = nil
    BM.on_add(left, 'cookie')
    BM.restore_normal_digimon_sprite(left)
    SMODS.recalc_debuff(left)
    left:set_cost()
    G.jokers:handle_card_limit()
    BM.invalidate_optimiser('jokers')
    BM.care_animation(left, 'Cookie!', G.C.ATTENTION)
    return {message = 'Cookie!'}
end

H.megagargomon = function(card, context)
    if context.ending_shop then
        local candidates = BM.get_copyable_consumables()
        if #candidates == 0 then return end

        G.E_MANAGER:add_event(Event({
            func = function()
                local target = pseudorandom_element(candidates, pseudoseed('megagargomon'))
                local copy = copy_card(target)
                copy:set_edition({negative = true}, true)
                copy:add_to_deck()
                G.consumeables:emplace(copy)
                return true
            end
        }))

        return {message = 'Copied!'}
    end
end

H.hiandromon = function(card,context)
    local e=card.ability.extra; e.xmult=e.xmult or 1; e.suit_count=e.suit_count or 0; BM.ensure_target(card,'target_suit',BM.deck_suits(),'hiandro_suit')
    if context.end_of_round and context.main_eval and not context.blueprint then e.suit_count=0; BM.reroll_target(card,'target_suit',BM.deck_suits(),'hiandro_suit'); return BM.target_change_return(card,'Target: '..tostring(e.target_suit),(G.C.SUITS and G.C.SUITS[e.target_suit]) or G.C.FILTER) end
    if context.discard and BM.card_has_suit(context.other_card,e.target_suit) and not context.blueprint then e.suit_count=e.suit_count+1; if e.suit_count>=7 then local n=math.floor(e.suit_count/7); e.suit_count=e.suit_count%7; e.xmult=e.xmult+n; return {message='XMult Up!'} end end
    if context.joker_main then return {xmult=e.xmult} end
end
local function signal_card(c)
    return BM.has_enhancement(c, 'm_' .. BM.PREFIX .. '_signal')
end

local function drawn_cards(context)
    return context.hand_drawn or context.other_drawn
end

local function signal_gains(card, context, amount, rank)
    local e = card.ability.extra
    local drawn = drawn_cards(context)
    if drawn and context.main_eval and not context.blueprint and not context.retrigger_joker then
        local n = 0
        for _, c in ipairs(drawn) do
            if signal_card(c) or (rank and BM.card_has_rank(c, rank)) then n = n + 1 end
        end
        if n > 0 then
            e.xmult = (e.xmult or 1) + amount * n
            return {message = 'XMult Up!', colour = G.C.MULT}
        end
    end
    if context.joker_main then return {xmult = e.xmult or 1} end
end

H.pururumon = function() end
H.poromon = function() end
H.hawkmon = function(card, context)
    if context.individual and context.cardarea == G.play and context.other_card
    and not context.blueprint and not signal_card(context.other_card)
    and SMODS.pseudorandom_probability(card, 'hawkmon_signal', 1, 10) then
        BM.set_enhancement(context.other_card, 'm_' .. BM.PREFIX .. '_signal')
        return {message = 'Signal!', colour = G.C.BLUE}
    end
end
H.biyomon = function(card, context)
    local drawn = context.hand_drawn
    if not (drawn and context.main_eval and not context.blueprint and not context.retrigger_joker) then return end
    local ranks = {}
    for _, c in ipairs(drawn) do
        local rank = signal_card(c) and BM.get_rank(c)
        if rank and next(ranks) and not ranks[rank] then
            ease_hands_played(1)
            return {message = '+1 Hand'}
        end
        if rank then ranks[rank] = true end
    end
end
H.birdramon = function(card, context)
    return signal_gains(card, context, 0.01)
end
H.aquilamon = function(card, context)
    if not (context.individual and context.cardarea == G.play and signal_card(context.other_card)) then return end
    local n = 0
    for _, c in ipairs(context.full_hand or {}) do
        if c ~= context.other_card and signal_card(c) then n = n + 1 end
    end
    for _, c in ipairs(G.hand and G.hand.cards or {}) do
        if signal_card(c) then n = n + 1 end
    end
    if n > 0 then return {mult = 4 * n} end
end
H.halsemon = function(card, context)
    if context.discard and signal_card(context.other_card) and not context.blueprint and not context.retrigger_joker then
        ease_discard(1)
        return {message = '+1 Discard'}
    end
end
H.garudamon = function(card, context)
    return signal_gains(card, context, 0.2)
end
H.parrotmon = function(card, context)
    if context.repetition and context.cardarea == G.play and signal_card(context.other_card) then
        return {repetitions = 2}
    end
end
H.hippogryphonmon = function(card, context)
    if not (context.first_hand_drawn and context.main_eval and not context.blueprint and not context.retrigger_joker) then return end
    local targets = {}
    for _, c in ipairs(G.deck and G.deck.cards or {}) do
        if signal_card(c) then targets[#targets + 1] = c end
        if #targets == 2 then break end
    end
    if #targets == 0 then return end
    local payout = 0
    for i, c in ipairs(targets) do
        payout = payout + (BM.get_rank(c) or 0)
        draw_card(G.deck, G.hand, i * 100 / #targets, 'up', true, c)
    end
    if payout > 0 then ease_dollars(payout) end
    return {message = 'Signal!'}
end
H.phoenixmon = function(card, context)
    local e = card.ability.extra
    local rank = BM.ensure_target(card, 'target_rank', BM.deck_ranks(), 'phoenix_rank')
    if context.end_of_round and context.main_eval and not context.blueprint and not context.retrigger_joker then
        BM.reroll_target(card, 'target_rank', BM.deck_ranks(), 'phoenix_rank')
        return {message = 'Rank Changed!'}
    end
    return signal_gains(card, context, 0.3, rank)
end
H.valkyrimon = function(card, context)
    if context.individual and context.cardarea == G.play and signal_card(context.other_card) then
        return {xmult = 2}
    end
end
H.akatorimon = function(card,context)
    if context.end_of_round and context.main_eval and not context.blueprint then local pool={}; for _,c in ipairs(G.jokers.cards or {}) do if c~=card and BM.is_digimon(c) then pool[#pool+1]=c end end; for i=1,math.min(3,#pool) do local pick=BM.random_element(pool,'akatorimon'..i); BM.feed(pick,1); for j=#pool,1,-1 do if pool[j]==pick then table.remove(pool,j) break end end end; return {message='Fed!'} end
end
H.kokatorimon = function(card,context) if context.end_of_round and context.main_eval and not context.blueprint then local i=BM.joker_index(card); local t=i and G.jokers.cards[i-1]; if t and BM.is_digimon(t) then BM.feed(t,1); return {message='Fed!'} end end end
H.pinamon = function(card,context) if context.selling_self and not context.blueprint then BM.add_food(1, card) end end
H.kuramon = function(card, context)
    if context.joker_main then
        return {
            mult = BM.count_owned_jokers() * 3
        }
    end
end

H.tsumemon = function(card, context)
    if context.joker_main then
        return {
            mult = BM.sum_other_joker_sell_value(card)
        }
    end
end

function BM.kuramon_empty_slots(exclude_kuramon, exclude_yuramon)
    if not G.jokers then return 0 end
    local occupied, pseudo = 0, 0
    for _, joker in ipairs(G.jokers.cards) do
        local slug = BM.get_card_slug(joker)
        if not (exclude_kuramon and (slug == 'pumpkinmon' or BM.tamer_card_in_lineage(joker, 'kuramon'))) and not (exclude_yuramon and BM.tamer_card_in_lineage(joker, 'yuramon')) then occupied = occupied + 1 end
        if BM.is_active_digimon(joker) then
            for _, ancestor in ipairs(BM.get_inherited(joker)) do pseudo = pseudo + (BM.inherited_defs[ancestor].pseudo_empty or 0) end
        end
    end
    return math.max(0, G.jokers.config.card_limit - occupied) + pseudo
end

H.keramon = function(card, context)
    if context.joker_main then
        local empty = BM.kuramon_empty_slots(true)

        return {
            mult = empty * 8
        }
    end
end

H.raremon = function(card, context)
    if context.joker_main then
        return {
            xmult = BM.raremon_xmult()
        }
    end
end

H.bakemon = function(card, context)
    if context.joker_main then
        local empty = BM.kuramon_empty_slots(true)

        return {
            xmult = empty * 0.5
        }
    end
end

H.phantomon = function(card, context)
    if context.joker_main then
        local empty = BM.kuramon_empty_slots(true)

        return {
            xmult = empty
        }
    end
end

H.pumpkinmon = function(card, context)
    if context.joker_main then
        local empty = BM.kuramon_empty_slots(true, true)

        return {
            xmult = empty
        }
    end
end

H.puppetmon = function(card, context)
    local e = card.ability.extra
    e.xmult = e.xmult or 4

    if context.end_of_round
    and context.main_eval
    and not context.blueprint then
        local empty = BM.kuramon_empty_slots()

        if empty > 0 then
            e.xmult = e.xmult + empty

            return {
                message = 'XMult Up!'
            }
        end
    end

    if context.joker_main then
        return {
            xmult = e.xmult
        }
    end
end

local function has_inherited_effect(slug)
    if not BM.get_inherited or not G.jokers then return false end
    for _, joker in ipairs(G.jokers.cards) do
        if BM.is_digimon(joker) then
            for _, ancestor in ipairs(BM.get_inherited(joker)) do
                if (ancestor == slug or ancestor == 'armor_' .. slug) and BM.is_active_digimon(joker) then return true end
            end
        end
    end
    return false
end

if not BM._shortcut_patched then
    BM._shortcut_patched=true
    local old_shortcut=SMODS.shortcut
    SMODS.shortcut=function(...)
        if SMODS.find_card(BM.center_key('machmon'),true)[1] or has_inherited_effect('machmon') then return true end
        return old_shortcut(...)
    end
end

if not BM._is_suit_patched and Card and Card.is_suit then
    BM._is_suit_patched = true
    local old_is_suit = Card.is_suit

    local function bm_is_suit(card, suit, bypass_debuff, flush_calc)
        if old_is_suit(card, suit, bypass_debuff, flush_calc) then
            return true
        end

        if not BM.is_jogress_card(card) then
            return false
        end

        if card.debuff and not bypass_debuff then
            return false
        end

        for _, identity in ipairs(BM.card_identities(card)) do
            if identity.suit == suit then
                return true
            end
        end

        return false
    end

    Card.is_suit = function(self, suit, bypass_debuff, flush_calc)
        if SMODS.find_card(BM.center_key('andromon'), true)[1] or has_inherited_effect('andromon') then
            if suit == 'Hearts' and bm_is_suit(self, 'Diamonds', bypass_debuff, flush_calc) then return true end
            if suit == 'Diamonds' and bm_is_suit(self, 'Hearts', bypass_debuff, flush_calc) then return true end
            if suit == 'Spades' and bm_is_suit(self, 'Clubs', bypass_debuff, flush_calc) then return true end
            if suit == 'Clubs' and bm_is_suit(self, 'Spades', bypass_debuff, flush_calc) then return true end
        end

        return bm_is_suit(self, suit, bypass_debuff, flush_calc)
    end
end

function BM.run_effect(slug, card, context)
    if context
    and context.check_enhancement then
        return
    end

    if BM.is_tired
    and BM.is_tired(card) then
        return
    end

    local fn =
        H[slug]

    local result

    if fn then
        result =
            fn(
                card,
                context
            )
    end

    if context
    and context.joker_main
    and BM.is_leomon_slug
    and BM.is_leomon_slug(slug)
    and card
    and card.ability
    and card.ability.extra then

        local bonus =
            card.ability.extra
                .bancho_burst_chips
            or 0

        if bonus ~= 0 then
            result =
                result or {}

            result.chips =
                (result.chips or 0)
                + bonus
        end
    end

    return result
end

local function has_active_digimon(slug)
    if not G.jokers then
        return false
    end

    for _, joker in ipairs(G.jokers.cards or {}) do
        local center =
            joker.config
            and joker.config.center

        if center
        and center.key == BM.center_key(slug)
        and not joker.debuff
        and not (
            BM.is_tired
            and BM.is_tired(joker)
        )
        and not (
            joker.ability
            and joker.ability.set == 'Joker'
            and joker.ability.extra
            and joker.ability.extra.disabled
        ) then
            return true
        end
    end

    return false
end

function BM.has_active_polarbearmon()
    return has_active_digimon('polarbearmon')
end

function BM.has_active_skadimon()
    return has_active_digimon('skadimon')
end

function BM.is_polarbearmon_discount_target(card)
    local center =
        card
        and card.config
        and card.config.center

    if not center then
        return false
    end

    if center.set == 'Planet' then
        return true
    end

    if center.set == 'Booster' then
        if center.kind == 'Celestial' then
            return true
        end

        if tostring(center.key):lower():find('celestial') then
            return true
        end

        if card.ability
        and tostring(card.ability.name):lower():find('celestial') then
            return true
        end
    end

    return false
end

function BM.refresh_planet_shop_costs()
    local function refresh(area)
        if not area then
            return
        end

        for _, shop_card in ipairs(area.cards or {}) do
            if shop_card.set_cost then
                shop_card:set_cost()
            end
        end
    end

    refresh(G.shop_jokers)
    refresh(G.shop_vouchers)
    refresh(G.shop_booster)
end

BM.refresh_polarbearmon_shop_costs =
    BM.refresh_planet_shop_costs

function BM.apply_polarbearmon_shop_cost(card)
    if not BM.is_polarbearmon_discount_target(card) then
        return
    end

    local changed = false

    if BM.has_active_skadimon() then
        card.cost = 0
        changed = true
    elseif BM.has_active_polarbearmon() then
        card.cost = math.max(
            0,
            (card.cost or 0) - 2
        )
        changed = true
    end

    if changed then
        card.sell_cost =
            math.max(
                1,
                math.floor(card.cost / 2)
            )
            + (
                card.ability
                and card.ability.extra_value
                or 0
            )

        card.sell_cost_label =
            card.facing == 'back'
            and '?'
            or card.sell_cost
    end
end

local function plant_boss_food(card, context)
    if context.end_of_round
    and context.main_eval
    and BM.is_boss()
    and not context.blueprint then
        local made = BM.add_random_food(
            'plant_food_' .. tostring(card.sort_id or 0)
        )

        if made then
            return {message='Food!'}
        end
    end
end

local function apply_random_bloom(card, seed)
    if not G.hand
    or not G.hand.cards
    or #G.hand.cards == 0 then
        return false
    end

    local target = BM.random_element(
        G.hand.cards,
        seed .. tostring(card.sort_id or 0)
    )

    if not target then
        return false
    end

    target:set_edition(
        'e_' .. BM.PREFIX .. '_bloom',
        true,
        true
    )

    target:juice_up(0.7, 0.5)

    return true
end

local function create_farm_card(with_bloom)
    if not G.deck then
        return nil
    end

    local created = BM.add_playing_card{
        area = G.deck
    }

    if not created then
        return nil
    end

    created:set_seal(
        BM.PREFIX .. '_farm',
        true,
        false
    )

    if with_bloom then
        created:set_edition(
            'e_' .. BM.PREFIX .. '_bloom',
            true,
            true
        )
    end

    return created
end

local function bm_hand_has_rank(
    cards,
    rank
)
    for _, played in ipairs(
        cards or {}
    ) do
        if BM.card_has_rank(
            played,
            rank
        ) then
            return true
        end
    end

    return false
end

local function bm_lopmon_hand(
    cards
)
    return bm_hand_has_rank(
        cards,
        13
    )
    and bm_hand_has_rank(
        cards,
        12
    )
    and bm_hand_has_rank(
        cards,
        10
    )
end

local function bm_cherubimon_effect(
    card,
    context,
    wants_most,
    gain
)
    local e =
        card.ability.extra

    e.emult =
        e.emult or 1

    if context.before
    and context.main_eval
    and not context.blueprint then
        local is_most =
            BM.is_most_played_hand_before_play(
                context.scoring_name
            )

        if is_most == wants_most then
            e.emult =
                e.emult
                + gain

            return {
                message =
                    '^'
                    .. tostring(e.emult)
                    .. ' Mult',

                colour =
                    G.C.MULT
            }
        end
    end

    if context.joker_main then
        BM.emult(
            card,
            e.emult
        )
    end
end

BM.cherubimon_good_effect =
function(
    card,
    context,
    gain
)
    return bm_cherubimon_effect(
        card,
        context,
        true,
        gain
    )
end

BM.cherubimon_evil_effect =
function(
    card,
    context,
    gain
)
    return bm_cherubimon_effect(
        card,
        context,
        false,
        gain
    )
end

H.yuramon = function()
end

H.tanemon = plant_boss_food

H.palmon = function(card, context)
    if context.joker_main then
        local value = 6 * BM.count_food()

        if value > 0 then
            return {
                mult = value
            }
        end
    end
end

H.lalamon = function(card, context)
    if context.joker_main then
        local value = 60 * BM.count_food()

        if value > 0 then
            return {
                chips = value
            }
        end
    end
end

H.mushroomon = function(card, context)
    if context.setting_blind and not context.blueprint then
        card.ability.extra.round_money = 0
    elseif context.end_of_round and context.main_eval and not context.blueprint then
        card.ability.extra.round_money = BM.count_food() * 2
    end
end

H.togemon = function(card, context)
    if context.joker_main then
        return {
            xmult = 1 + 0.75 * BM.count_food()
        }
    end
end

local function lillymon_base_effect(card, context, seed)
    if context.first_hand_drawn
    and context.main_eval
    and not context.blueprint then
        if apply_random_bloom(card, seed) then
            return {
                message = 'Bloom!'
            }
        end
    end

end

H.sunflowmon = function()
end

H.redvegiemon = function()
end

H.woodmon = function(card, context)
    if context.end_of_round
    and context.main_eval
    and not context.blueprint then
        if create_farm_card(false) then
            return {
                message = 'Farm Card!'
            }
        end
    end
end

H.lillymon = function(card, context)
    return lillymon_base_effect(card, context, 'lillymon_bloom_')
end

H.lilamon = function(card, context)
    if context.first_hand_drawn and context.main_eval and not context.blueprint and G.hand and #G.hand.cards > 0 then
        local target = BM.random_element(G.hand.cards, 'lilamon_farm_' .. tostring(card.sort_id or 0))
        if target then
            target:set_seal(BM.PREFIX .. '_farm', true, false)
            target:juice_up(0.7, 0.5)
            return {message = 'Farm Seal!'}
        end
    end
end

H.jagamon = function()
end

H.cherrymon = function(card, context)
    if context.end_of_round
    and context.main_eval
    and not context.blueprint then
        if create_farm_card(true) then
            return {
                message = 'Bloom Farm!'
            }
        end
    end
end

H.rosemon = function(card, context)
    if context.before
    and context.main_eval
    and not context.blueprint
    and (G.GAME.current_round.hands_played or 0) == 0
    and #context.full_hand == 1 then
        local copy = SMODS.copy_card(
            context.full_hand[1],
            {area = G.hand}
        )

        if copy then
            copy:set_seal(
                BM.PREFIX .. '_farm',
                true,
                false
            )

            copy:set_edition(
                'e_' .. BM.PREFIX .. '_bloom',
                true,
                true
            )

            return {
                message = 'Bloom Copy!'
            }
        end
    end

end

function BM.is_digivolution_blocked(card)
    if not G.jokers
    or not BM.is_digimon(card) then
        return false
    end

    local blockers = {}

    for _, joker in ipairs(G.jokers.cards or {}) do
        local slug = BM.get_card_slug(joker)

        local inherited = false
        for _, ancestor in ipairs(BM.get_inherited(joker)) do
            if ancestor == 'woodmon' then inherited = true; break end
        end
        if (slug == 'woodmon' or inherited) and BM.is_active_digimon(joker) then
            blockers[#blockers + 1] = joker
        end
    end

    if #blockers == 0 then
        return false
    end

    for _, blocker in ipairs(blockers) do
        if card == blocker then
            return false
        end

        local index = BM.joker_index(blocker)

        if index
        and G.jokers.cards[index - 1] == card then
            return false
        end
    end

    return true
end

function BM.refresh_sunflowmon_shop_packs()
    if not BM.has_sunflowmon_effect()
    or not G.shop_booster
    or not G.shop_booster.cards then
        return
    end

    local replacements = {}

    for i, card in ipairs(
        G.shop_booster.cards
    ) do
        local key =
            card.config
            and card.config.center
            and card.config.center.key

        local size =
            key
            and BM.digital_pack_size(key)

        if size
        and size ~= 'mega' then
            local mega_key =
                BM.mega_digital_pack_key(
                    key,
                    'sunflowmon_existing_'
                    .. tostring(i)
                )

            if mega_key
            and G.P_CENTERS[mega_key] then
                replacements[
                    #replacements + 1
                ] = {
                    old = card,
                    key = mega_key,

                    booster_pos =
                        card.ability
                        and card.ability.booster_pos
                        or i,

                    couponed =
                        card.ability
                        and card.ability.couponed
                        or false
                }
            end
        end
    end

    for _, replacement in ipairs(
        replacements
    ) do
        local old =
            replacement.old

        if old
        and not old.REMOVED then
            G.shop_booster:remove_card(
                old
            )

            old:remove()

            local center =
                G.P_CENTERS[
                    replacement.key
                ]

            local new_card =
                Card(
                    G.shop_booster.T.x
                        + G.shop_booster.T.w / 2
                        - G.CARD_W * 0.635,

                    G.shop_booster.T.y,

                    G.CARD_W * 1.27,
                    G.CARD_H * 1.27,

                    G.P_CARDS.empty,
                    center,

                    {
                        bypass_discovery_center =
                            true,

                        bypass_discovery_ui =
                            true
                    }
                )

            new_card.ability.booster_pos =
                replacement.booster_pos

            if replacement.couponed then
                new_card.ability.couponed =
                    true

                new_card:set_cost()
            end

            create_shop_card_ui(
                new_card,
                'Booster',
                G.shop_booster
            )

            if G.GAME
            and G.GAME.current_round
            and G.GAME.current_round.used_packs
            and replacement.booster_pos then
                G.GAME.current_round.used_packs[
                    replacement.booster_pos
                ] =
                    replacement.key
            end

            new_card.states.visible =
                false

            G.shop_booster:emplace(
                new_card
            )

            new_card:start_materialize()
        end
    end
end

function BM.refresh_redvegiemon_shop_costs()
    if not G.shop_jokers then
        return
    end

    for _, card in ipairs(G.shop_jokers.cards or {}) do
        if card.set_cost then
            card:set_cost()
        end
    end
end

function BM.on_food_used()
    if not G.consumeables then
        return
    end

    for _, jagamon in ipairs(
        BM.active_digimon('jagamon')
    ) do
        local tower = SMODS.add_card{
            set = 'Tarot',
            area = G.consumeables,
            key = 'c_tower',
            edition = 'e_negative',
            key_append = 'jagamon_tower'
        }

        if tower then
            jagamon:juice_up(0.7, 0.5)

            card_eval_status_text(
                jagamon,
                'extra',
                nil,
                nil,
                nil,
                {
                    message = 'Tower!',
                    colour = G.C.PURPLE
                }
            )
        end
    end
end

function BM.apply_redvegiemon_shop_cost(card)
    if (BM.has_active_digimon('redvegiemon') or has_inherited_effect('redvegiemon'))
    and card.area == G.shop_jokers
    and BM.is_food_card(card) then
        card.cost = 0
    end
end

function BM.has_sunflowmon_effect()
    return BM.has_active_digimon('sunflowmon')
        or has_inherited_effect('sunflowmon')
end

function BM.apply_sunflowmon_shop_cost(card)
    if G.shop_booster and card.area == G.shop_booster and BM.digital_pack_size(card.config.center.key) and has_inherited_effect('sunflowmon') then
        card.cost = math.min(card.cost, 4)
    end
end

local function bm_insect_seed(prefix, card)
    return prefix
        .. ':'
        .. tostring(
            G.GAME
            and G.GAME.hands_played
            or 0
        )
        .. ':'
        .. tostring(
            card
            and card.sort_id
            or 0
        )
end

local function bm_apply_random_seal(
    target,
    seals,
    seed
)
    if not target then
        return false
    end

    local seal =
        BM.random_element(
            seals,
            seed
        )

    if not seal then
        return false
    end

    target:set_seal(
        seal,
        true,
        false
    )

    target:juice_up(
        0.7,
        0.5
    )

    return true
end

local function bm_create_negative_spectral(seed)
    if not G.consumeables then
        return nil
    end

    local created =
        SMODS.create_card {
            set = 'Spectral',
            area = G.consumeables,
            key_append = seed
        }

    if not created then
        return nil
    end

    created:set_edition(
        {negative = true},
        true
    )

    created:add_to_deck()
    G.consumeables:emplace(created)

    return created
end

local function bm_most_played_hand(hand)
    if not hand
    or not G.GAME
    or not G.GAME.hands
    or not G.GAME.hands[hand] then
        return false
    end

    local data =
        G.GAME.hands[hand]

    if data.visible == false then
        return false
    end

    local most = -math.huge

    for _, other in pairs(
        G.GAME.hands
    ) do
        if other.visible ~= false then
            most = math.max(
                most,
                other.played or 0
            )
        end
    end

    return (data.played or 0) == most
end

local function bm_playing_card_id(card)
    if not card then
        return nil
    end

    return tostring(
        card.playing_card
        or card.sort_id
        or card
    )
end

local function bm_rank_retrigger(
    context,
    ranks,
    repetitions
)
    if not (
        context.repetition
        and context.cardarea == G.play
        and context.other_card
        and not context.other_card.debuff
    ) then
        return
    end

    for _, wanted in ipairs(ranks) do
        if BM.card_has_rank(
            context.other_card,
            wanted
        ) then
            return {
                repetitions =
                    repetitions
            }
        end
    end
end

local function bm_twin_effect(card, context)
    if context.before
    and context.main_eval
    and not context.blueprint
    and context.scoring_name == 'Pair'
    and context.scoring_hand
    and context.scoring_hand[1] then

        if bm_apply_random_seal(
            context.scoring_hand[1],
            {
                'Gold',
                'Blue',
                BM.PREFIX .. '_digital'
            },
            bm_insect_seed(
                'twin_seal',
                card
            )
        ) then
            return {
                message = 'Sealed!'
            }
        end
    end
end

H.twins = bm_twin_effect

H.upamon = function(card, context)
    if context.before
    and context.main_eval
    and not context.blueprint
    and context.scoring_name == 'High Card'
    and context.scoring_hand
    and context.scoring_hand[1] then

        if bm_apply_random_seal(
            context.scoring_hand[1],
            {
                'Gold',
                'Gold',
                'Gold',
                BM.PREFIX .. '_farm',
                BM.PREFIX .. '_farm'
            },
            bm_insect_seed(
                'upamon_seal',
                card
            )
        ) then
            return {
                message = 'Sealed!'
            }
        end
    end
end

H.motimon = function(card, context)
    if context.end_of_round and context.individual and context.cardarea == G.hand
    and context.other_card.seal == 'Blue' and not context.other_card.debuff and not context.blueprint then
        return {dollars = 3, card = context.other_card}
    end
end

H.armadillomon = function(card, context)
    if context.individual
    and context.cardarea == G.play
    and context.other_card
    and context.other_card.seal == 'Gold'
    and not context.other_card.debuff
    and SMODS.pseudorandom_probability(card, 'armadillomon_gold', 1, 2) then
        return {
            dollars = 3
        }
    end
end

H.tentomon = function(card, context)
    if context.discard
    and context.other_card
    and context.other_card.seal == 'Purple'
    and not context.other_card.debuff
    and SMODS.pseudorandom_probability(card, 'tentomon_purple', 1, 2) then
        if BM.add_consumable('Tarot', nil, nil, card) then
            return {
                message = 'Purple Seal!'
            }
        end
    end
end

H.ankiromon = function(card, context)
    if context.repetition
    and context.cardarea == G.play
    and context.other_card
    and context.other_card.seal == 'Red'
    and not context.other_card.debuff then
        return {
            repetitions = 1
        }
    end
end

H.digmon = function(card, context)
    local e =
        card.ability.extra

    BM.ensure_target(
        card,
        'target_rank',
        BM.deck_ranks(),
        'digmon_rank'
    )

    BM.ensure_target(
        card,
        'target_hand',
        BM.HANDS,
        'digmon_hand'
    )

    if context.end_of_round
    and context.main_eval
    and not context.blueprint then
        BM.reroll_target(
            card,
            'target_rank',
            BM.deck_ranks(),
            'digmon_rank'
        )

        BM.reroll_target(
            card,
            'target_hand',
            BM.HANDS,
            'digmon_hand'
        )

        return BM.target_change_return(
            card,
            BM.rank_name(
                e.target_rank
            )
            .. ' / '
            .. tostring(
                e.target_hand
            ),
            G.C.ATTENTION
        )
    end

    if context.before
    and context.main_eval
    and BM.contains_hand(
        context,
        e.target_hand
    )
    and BM.contains_rank(
        context.scoring_hand,
        e.target_rank
    ) then
        if BM.add_consumable('Spectral', nil, nil, card) then
            return {
                message = 'Spectral!',
                colour = G.C.PURPLE
            }
        end
    end
end

H.tortomon = function(card, context)
    if context.individual
    and not context.end_of_round
    and not context.playing_card_end_of_round
    and (
        context.cardarea == G.play
        or context.cardarea == G.hand
    )
    and context.other_card
    and context.other_card.seal
    and not context.other_card.debuff then
        return {
            xmult = 1.25
        }
    end
end

H.kabuterimon = function(card, context)
    local e =
        card.ability.extra

    if context.before
    and context.main_eval
    and not context.blueprint
    and (
        G.GAME.current_round.hands_played
        or 0
    ) == 0
    and context.full_hand
    and #context.full_hand == 1
    and BM.card_has_rank(
        context.full_hand[1],
        8
    )
    and BM.has_room(
        G.consumeables
    ) then

        if BM.add_consumable('Spectral', nil, nil, card) then
            e.kabuterimon_destroy_id =
                bm_playing_card_id(
                    context.full_hand[1]
                )

            return {
                message = 'Spectral!',
                colour = G.C.PURPLE
            }
        end
    end

    if context.destroying_card
    and context.cardarea == G.play
    and e.kabuterimon_destroy_id
    and bm_playing_card_id(
        context.destroying_card
    ) == e.kabuterimon_destroy_id then
        e.kabuterimon_destroy_id =
            nil

        return {
            remove = true
        }
    end
end

H.kuwagamon = function(card, context)
    if context.before
    and context.main_eval
    and (
        context.scoring_name
            == 'Straight Flush'
        or context.scoring_name
            == 'Flush Five'
    ) then
        if BM.add_consumable('Spectral', nil, nil, card) then
            return {
                message = 'Spectral!',
                colour = G.C.PURPLE
            }
        end
    end
end

H.megakabuterimon = function(card, context)
    local e =
        card.ability.extra

    e.target_rank = BM.ensure_shared_target(
        'megakabuterimon_rank',
        BM.deck_ranks(),
        'megakabuterimon_rank'
    )

    if context.end_of_round
    and context.main_eval
    and not context.blueprint then
        e.target_rank = BM.reroll_shared_target(
            'megakabuterimon_rank',
            BM.deck_ranks(),
            'megakabuterimon_rank'
        )

        return BM.target_change_return(
            card,
            'Target: '
            .. BM.rank_name(
                e.target_rank
            ),
            G.C.ATTENTION
        )
    end

    if context.destroying_card
    and context.cardarea == G.play
    and not context.blueprint
    and BM.card_has_rank(
        context.destroying_card,
        e.target_rank
    ) then

        local made =
            bm_create_negative_spectral(
                bm_insect_seed(
                    'megakabuterimon',
                    card
                )
            )

        if made then
            return {
                remove = true,
                message = 'Negative Spectral!',
                colour = G.C.PURPLE
            }
        end

        return {
            remove = true
        }
    end
end

H.okuwamon = function(card, context)
    if context.before
    and context.main_eval
    and not context.blueprint
    and bm_most_played_hand(
        context.scoring_name
    )
    and BM.has_room(
        G.consumeables
    ) then

        local made =
            BM.add_consumable('Spectral', nil, nil, card)

        if made then
            for _, played in ipairs(
                context.full_hand or {}
            ) do
                SMODS.debuff_card(
                    played,
                    true,
                    'balatromon_okuwamon'
                )

                played:juice_up(
                    0.5,
                    0.5
                )
            end

            return {
                message = 'Corrupted!',
                colour = G.C.PURPLE
            }
        end
    end
end

H.herculeskabuterimon = function(
    card,
    context
)
    local mega =
        H.megakabuterimon(
            card,
            context
        )

    if mega then
        return mega
    end

    return H.okuwamon(
        card,
        context
    )
end

H.leafmon = function(card, context)
    return bm_rank_retrigger(
        context,
        {9},
        1
    )
end

H.minomon = function(card, context)
    return bm_rank_retrigger(
        context,
        {7, 4},
        1
    )
end

H.wormmon = function(card, context)
    return bm_rank_retrigger(
        context,
        {3, 5},
        1
    )
end

H.stingmon = function(card, context)
    return bm_rank_retrigger(
        context,
        {2, 10},
        2
    )
end

H.dinobeemon = function(card, context)
    if context.repetition
    and context.cardarea == G.play
    and (
        G.GAME.current_round.hands_played
        or 0
    ) == 0 then
        return {
            repetitions = 1
        }
    end
end

local function played_ranks(context)
    local ranks = {}
    for _, c in ipairs(context.full_hand or context.scoring_hand or {}) do
        local rank = not SMODS.has_no_rank(c) and BM.get_rank(c)
        if rank then ranks[rank] = true end
    end
    local n = 0
    for _ in pairs(ranks) do n = n + 1 end
    return n
end

H.aoibotamamon = function(card, context)
    if context.joker_main then return {mult = played_ranks(context)} end
end
H.wanyamon = function(card, context)
    if context.joker_main then return {mult = 2 * played_ranks(context)} end
end

H.bearmon = function(card, context)
    if not (
        context.individual
        and context.cardarea == G.play
        and context.other_card
        and context.scoring_hand
        and not context.other_card.debuff
    ) then
        return
    end

    if SMODS.has_no_rank(context.other_card) then
        return
    end

    local index

    for i, scored in ipairs(context.scoring_hand) do
        if scored == context.other_card then
            index = i
            break
        end
    end

    if not index or index <= 1 then
        return
    end

    local rank = BM.get_rank(context.other_card)

    if not rank then
        return
    end

    local gained = 0

    for i = 1, index - 1 do
        local left_card = context.scoring_hand[i]

        local rankless =
            SMODS.has_no_rank
            and SMODS.has_no_rank(left_card)

        if not rankless then
            local left_rank =
                BM.get_rank(left_card)

            if left_rank then
                gained =
                    gained
                    + math.abs(
                        rank - left_rank
                    )
            end
        end
    end

    if gained > 0 then
        return {
            mult = gained
        }
    end
end

local grizzly_sums = {4, 5, 6, 7, 8, 9, 10}

function BM.grizzlymon_target(card, e)
    return BM.ensure_target(card, 'target_sum', grizzly_sums, e == card.ability.extra and 'grizzly_sum' or 'inherit_grizzly_sum', e)
end

function BM.grizzlymon_effect(card, context, e)
    if context.end_of_round and context.main_eval and not context.blueprint and not context.retrigger_joker then
        BM.reroll_target(card, 'target_sum', grizzly_sums, e == card.ability.extra and 'grizzly_sum' or 'inherit_grizzly_sum', e)
    end
    if context.before and context.main_eval and not context.blueprint and not context.retrigger_joker then
        local target = BM.grizzlymon_target(card, e)
        local played = context.full_hand or {}
        for i = 1, #played - 1 do
            local a = not SMODS.has_no_rank(played[i]) and BM.get_rank(played[i])
            if a then
                for j = i + 1, #played do
                    local b = not SMODS.has_no_rank(played[j]) and BM.get_rank(played[j])
                    if b and a + b == target then
                        e.xchips = (e.xchips or 1) + BM.inherit_gain(card, 0.5)
                        return {message = 'XChips Up!', colour = G.C.CHIPS}
                    end
                end
            end
        end
    end
    if context.joker_main then return {xchips = e.xchips or 1} end
end

H.grizzlymon = function(card, context)
    return BM.grizzlymon_effect(card, context, card.ability.extra)
end

H.greatgrizzlymon = function(card, context)
    if context.repetition and context.cardarea == G.play and context.other_card then
        local rank = not SMODS.has_no_rank(context.other_card) and BM.get_rank(context.other_card)
        if rank then
            for _, c in ipairs(context.scoring_hand or {}) do
                if BM.get_rank(c) == rank then
                    if c == context.other_card then return {repetitions = 1} end
                    break
                end
            end
        end
    end
end

local function bm_callismon_rescore(card, context)
    if not (
        context.final_scoring_step
        and context.scoring_hand
        and #context.scoring_hand > 1
        and not context.balatromon_callismon_rescore
    ) then
        return
    end

    local original = {}

    for i, scored in ipairs(
        context.scoring_hand
    ) do
        original[i] = scored
    end

    card:juice_up(
        0.8,
        0.5
    )

    for last = #original - 1, 1, -1 do
        local prefix = {}

        for i = 1, last do
            prefix[i] = original[i]
        end

        SMODS.calculate_main_scoring(
            {
                cardarea = G.play,
                full_hand =
                    context.full_hand
                    or G.play.cards,

                scoring_hand = prefix,
                scoring_name =
                    context.scoring_name,

                poker_hands =
                    context.poker_hands,

                balatromon_callismon_rescore =
                    true
            },
            prefix
        )
    end
end

H.callismon = function(card, context)
    if context.final_scoring_step then bm_callismon_rescore(card, context) end
end

H.elecmon = function(card, context)
    local e =
        card.ability.extra

    e.stored_chips =
        e.stored_chips or 0

    if context.setting_blind
    and context.main_eval
    and not context.blueprint
    and not context.retrigger_joker then
        local blind =
            context.blind
            or (
                G.GAME
                and G.GAME.blind
            )

        e.elecmon_release_pending =
            blind
            and blind.boss
            and true
            or false

        e._elecmon_release =
            nil
    end

    if context.before
    and context.main_eval
    and not context.blueprint
    and not context.retrigger_joker then
        e._elecmon_release =
            nil

        local gain = BM.inherit_gain(card, 10)
        e.stored_chips = e.stored_chips + gain

        if e.elecmon_release_pending then
            e._elecmon_release =
                e.stored_chips

            e.stored_chips =
                0

            e.elecmon_release_pending =
                false

            return {
                message = 'Released!',
                colour = G.C.CHIPS
            }
        end

        return {
            message = '+' .. gain .. ' Stored',
            colour = G.C.CHIPS
        }
    end

    if context.joker_main
    and e._elecmon_release
    and e._elecmon_release > 0 then
        return {
            chips =
                e._elecmon_release
        }
    end

    if context.after
    and context.main_eval
    and not context.blueprint
    and not context.retrigger_joker then
        e._elecmon_release =
            nil
    end
end

H.grapleomon = function(card, context)
    local e =
        card.ability.extra

    e.stored_chips =
        e.stored_chips or 0

    if context.before
    and context.main_eval
    and not context.blueprint
    and not context.retrigger_joker then
        e._grapleomon_release =
            nil

        local stored = false
        local gain = BM.inherit_gain(card, 60)

        if BM.is_most_played_hand_before_play(
            context.scoring_name
        ) then
            e.stored_chips =
                e.stored_chips + gain

            stored = true
        end

        if BM.joker_index(card) == 1
        and e.stored_chips > 0 then
            e._grapleomon_release =
                e.stored_chips

            e.stored_chips =
                0

            return {
                message = 'Released!',
                colour = G.C.CHIPS
            }
        end

        if stored then
            return {
                message = '+' .. gain .. ' Stored',
                colour = G.C.CHIPS
            }
        end
    end

    if context.joker_main
    and e._grapleomon_release
    and e._grapleomon_release > 0 then
        return {
            chips =
                e._grapleomon_release
        }
    end

    if context.after
    and context.main_eval
    and not context.blueprint
    and not context.retrigger_joker then
        e._grapleomon_release =
            nil
    end
end

H.saberleomon = function(card, context)
    local e =
        card.ability.extra

    e.stored_xchips =
        e.stored_xchips or 1

    if context.before
    and context.main_eval
    and not context.blueprint
    and not context.retrigger_joker then
        e._saberleomon_release =
            nil

        local stored =
            false

        if not BM.is_most_played_hand_before_play(
            context.scoring_name
        ) then
            e.stored_xchips =
                e.stored_xchips * 2 ^ BM.inherit_gain(card, 1)

            stored = true
        end

        if BM.joker_index(card) == 1
        and e.stored_xchips > 1 then
            e._saberleomon_release =
                e.stored_xchips

            e.stored_xchips =
                1

            return {
                message = 'Released!',
                colour = G.C.CHIPS
            }
        end

        if stored then
            return {
                message =
                    'X'
                    .. tostring(
                        e.stored_xchips
                    )
                    .. ' Stored',

                colour =
                    G.C.CHIPS
            }
        end
    end

    if context.joker_main
    and e._saberleomon_release
    and e._saberleomon_release > 1 then
        return {
            xchips =
                e._saberleomon_release
        }
    end

    if context.after
    and context.main_eval
    and not context.blueprint
    and not context.retrigger_joker then
        e._saberleomon_release =
            nil
    end
end

H.skadimon = function(card, context)
end

H.choromon = function(card, context)
    if context.joker_main then return {chips = 3 * BM.total_planets_used()} end
end

H.mokumon = function(card, context)
    if context.before and context.main_eval and BM.is_boss() and (G.GAME.current_round.hands_played or 0) == 0 then
        if BM.add_planet_for_hand(context.scoring_name, 'mokumon_' .. tostring(card.sort_id or 0), card) then return {message = 'Created!', colour = G.C.ATTENTION} end
    end
end

local function hand_upgraded(context)
    return context.poker_hand_changed and context.scoring_name and type(context.old_level) == 'number' and type(context.new_level) == 'number' and context.new_level > context.old_level
end

local demi_leveling
H.demimeramon = function(card, context)
    if hand_upgraded(context) and context.new_level % 2 == 0 and not demi_leveling then
        local hand = context.scoring_name
        local source = context.blueprint_card or card
        return {message = 'Again!', colour = G.C.ATTENTION, func = function()
            demi_leveling = true
            SMODS.upgrade_poker_hands{hands = hand, level_up = 1, from = source}
            demi_leveling = nil
        end}
    end
end

function BM.candlemon_effect(card, context, e)
    if not (context.using_consumeable and is_planet_consumable(context.consumeable) and not context.blueprint and not context.retrigger_joker) then return end
    local round = G.GAME.round or 0
    if e.candlemon_round == round then return end
    e.candlemon_round = round
    G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0, func = function()
        if BM.add_consumable('Planet', nil, nil, card) then
            card_eval_status_text(card, 'extra', nil, nil, nil, {message = 'Created!', colour = G.C.ATTENTION})
        elseif e.candlemon_round == round then
            e.candlemon_round = nil
        end
        return true
    end}))
end

H.candlemon = function(card, context) return BM.candlemon_effect(card, context, card.ability.extra) end

H.deathmeramon = function(card, context)
    local e = card.ability.extra
    if hand_upgraded(context) and not context.blueprint and not context.retrigger_joker then
        e.hand_upgrades = (e.hand_upgrades or 0) + 1
        if e.hand_upgrades >= 2 then
            e.hand_upgrades = e.hand_upgrades - 2
            e.emult = (e.emult or 1) + BM.inherit_gain(card, 0.01)
            return {message = '^Mult Up!', colour = G.C.MULT}
        end
    end
    if context.joker_main then BM.emult(card, e.emult or 1) end
end

H.gankoomon = function(card, context)
    local e = card.ability.extra
    if hand_upgraded(context) and not context.blueprint and not context.retrigger_joker then
        e.emult = (e.emult or 1) + BM.inherit_gain(card, 0.02)
        return {message = '^Mult Up!', colour = G.C.MULT}
    end
    if context.joker_main then BM.emult(card, e.emult or 1) end
end

H.solarmon = function(card, context)
    if context.joker_main then
        local mult =
            4 * BM.unique_planets_used()

        if mult > 0 then
            return {
                mult = mult
            }
        end
    end
end

H.meramon = function(card, context)
    local e = card.ability.extra
    e.xmult = e.xmult or 1

    if context.using_consumeable
    and is_planet_consumable(context.consumeable)
    and not context.blueprint then

        e.xmult = e.xmult + 0.1

        return {
            message = 'XMult Up!',
            colour = G.C.MULT
        }
    end

    if context.joker_main then
        return {
            xmult = e.xmult
        }
    end
end

H.flarerizamon = function(card, context)
    if context.joker_main then
        local rate = BM.flarerizamon_rates(card)
        local mult = rate * BM.unique_planets_used()
        if mult > 0 then return {mult = mult} end
    end
end

H.bluemeramon = function(card, context)
    local e = card.ability.extra
    e.xmult = e.xmult or 1

    if context.using_consumeable
    and is_planet_consumable(context.consumeable)
    and not context.blueprint then

        e.xmult = e.xmult + 0.36

        return {
            message = 'XMult Up!',
            colour = G.C.MULT
        }
    end

    if context.joker_main then
        return {
            xmult = e.xmult
        }
    end
end

function BM.lavogaritamon_draw(card, context)
    if not (context.before and context.main_eval and not context.blueprint and not context.retrigger_joker) then return end
    local n = 0
    for _, c in ipairs(context.full_hand or {}) do
        if BM.has_enhancement(c, 'm_wild') then n = n + 1 end
    end
    if n == 0 then return end
    local pool = {}
    for _, c in ipairs(G.deck and G.deck.cards or {}) do
        if not c._bm_signal_reserved then pool[#pool + 1] = c end
    end
    n = math.min(n, #pool)
    for i = 1, n do
        local chosen = BM.random_element(pool, 'lavogaritamon_' .. tostring(card.sort_id or 0) .. '_' .. tostring(i))
        for j, c in ipairs(pool) do
            if c == chosen then table.remove(pool, j) break end
        end
        chosen._bm_signal_reserved = true
        draw_card(G.deck, G.hand, i * 100 / n, 'up', true, chosen)
        local target = chosen
        G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.25, func = function()
            target._bm_signal_reserved = nil
            BM._signal_pending_draws = math.max(0, (BM._signal_pending_draws or 0) - 1)
            return true
        end}))
    end
    BM._signal_pending_draws = (BM._signal_pending_draws or 0) + n
    if n > 0 then return {message = 'Draw ' .. n .. '!'} end
end

H.lavogaritamon = function(card, context)
    if not (context.individual and context.cardarea == G.play and context.other_card and not context.other_card.debuff and BM.has_enhancement(context.other_card, 'm_wild')) then return end
    local key = BM.random_element({'j_bloodstone', 'j_rough_gem', 'j_onyx_agate', 'j_arrowhead'}, 'lavogaritamon_effect_' .. tostring(card.sort_id or 0))
    local e = G.P_CENTERS[key].config.extra
    if key == 'j_bloodstone' then
        if SMODS.pseudorandom_probability(card, 'lavogaritamon_bloodstone', 1, e.odds) then return {xmult = e.Xmult} end
    elseif key == 'j_rough_gem' then
        return {dollars = e}
    elseif key == 'j_onyx_agate' then
        return {mult = e}
    else
        return {chips = e}
    end
end

H.omegamon = function(card, context)
    local e = card.ability.extra

    e.emult = e.emult or 1
    e.xchips = e.xchips or 1

    e.target_rank,
    e.target_suit =
        BM.ensure_shared_card_target(
            'omegamon_card',
            'omegamon_card'
        )

    if context.individual
    and context.cardarea == G.play
    and BM.card_matches_target(
        context.other_card,
        e.target_rank,
        e.target_suit
    )
    and not context.blueprint then
        e.emult =
            e.emult + BM.inherit_gain(card, 0.15)

        e.xchips =
            e.xchips + BM.inherit_gain(card, 1)

        return {
            message = 'Power Up!',
            colour = G.C.ATTENTION
        }
    end

    if context.joker_main then
        BM.emult(
            card,
            e.emult
        )

        return {
            xchips = e.xchips
        }
    end

    if context.end_of_round
    and context.main_eval
    and not context.blueprint then
        e.target_rank,
        e.target_suit =
            BM.reroll_shared_card_target(
                'omegamon_card',
                'omegamon_card'
            )

        return BM.target_change_return(
            card,
            'Target: '
                .. BM.rank_name(e.target_rank)
                .. ' of '
                .. tostring(e.target_suit),
            G.C.ATTENTION
        )
    end
end

H.magnamon = function(card, context)
    if not context.repetition then
        return
    end

    if context.cardarea ~= G.play
    and context.cardarea ~= G.hand then
        return
    end

    context.balatromon_magnamon_sources =
        context.balatromon_magnamon_sources
        or {}

    context.balatromon_magnamon_sources[
        #context.balatromon_magnamon_sources + 1
    ] =
        context.blueprint_card
        or card
end

H.raidramon = function(card, context)
    local e = card.ability.extra

    BM.ensure_target(
        card,
        'target_suit',
        BM.deck_suits(),
        'raidramon_suit'
    )

    if context.individual
    and context.cardarea == G.play
    and BM.card_has_suit(
        context.other_card,
        e.target_suit
    )
    and SMODS.pseudorandom_probability(
        card,
        'raidramon',
        1,
        2
    ) then
        return {
            xchips = 1.25
        }
    end

    if context.end_of_round
    and context.main_eval
    and not context.blueprint then
        BM.reroll_target(
            card,
            'target_suit',
            BM.deck_suits(),
            'raidramon_suit'
        )

        return BM.target_change_return(
            card,
            'Target: '
                .. tostring(
                    e.target_suit
                ),
            (
                G.C.SUITS
                and G.C.SUITS[e.target_suit]
            )
            or G.C.FILTER
        )
    end
end

H.veedramon = function(card, context)
    if not (
        context.repetition
        and context.cardarea == G.play
        and context.scoring_hand
        and context.other_card
    ) then
        return
    end

    local first =
        context.scoring_hand[1]

    local last =
        context.scoring_hand[
            #context.scoring_hand
        ]

    if (
        context.other_card == first
        or context.other_card == last
    )
    and bm_is_enhanced(
        context.other_card
    ) then
        return {
            repetitions = 2
        }
    end
end

H.aeroveedramon = function(card, context)
    if not (
        context.repetition
        and context.cardarea == G.play
        and context.scoring_hand
        and context.scoring_hand[1]
        and context.other_card
    ) then
        return
    end

    local first =
        context.scoring_hand[1]

    if bm_is_enhanced(first)
    and bm_same_enhancement(
        first,
        context.other_card
    ) then
        return {
            repetitions = 2
        }
    end
end

H.ultraforceveedramon = function(card, context)
    if context.individual
    and context.cardarea == G.hand
    and not context.end_of_round
    and not context.playing_card_end_of_round then
        if pseudorandom(
            'ultraforce_hand_'
            .. tostring(
                context.other_card.playing_card
                or context.other_card.sort_id
                or 0
            )
        ) < 0.5 then
            return {
                xmult = 2
            }
        end

        return {
            dollars = 2
        }
    end

    if context.individual
    and context.cardarea == G.play
    and SMODS.pseudorandom_probability(
        card,
        'ultraforce_scoring',
        1,
        3
    ) then
        if pseudorandom(
            'ultraforce_reward_'
            .. tostring(
                context.other_card.playing_card
                or context.other_card.sort_id
                or 0
            )
        ) < 0.5 then
            return {
                xmult = 2
            }
        end

        return {
            mult = 20
        }
    end
end

H.imperialdramon_paladin_mode =
function(card, context)
    if context.repetition
    and context.cardarea == G.play then
        return {
            repetitions = 2
        }
    end

    if context.repetition
    and context.cardarea == G.hand then
        return {
            repetitions = 1
        }
    end
end

H.bancholeomon =
function(card, context)
    if not context then
        return
    end

    if context.end_of_round
    and context.cardarea == G.jokers
    and context.main_eval
    and context.beat_boss
    and not context.blueprint
    and not context.retrigger_joker then

        local ante =
            G.GAME
            and G.GAME.round_resets
            and G.GAME.round_resets.ante
            or 0

        local seed =
            'bancholeomon_'
            .. tostring(ante)
            .. '_'
            .. tostring(
                card.sort_id or 0
            )

        local recruit = false
        if BM.get_card_slug(card) == 'chaosmon' then
            for _, slug in ipairs(card.ability.extra.evolution_history or {}) do
                if slug == 'bancholeomon' then recruit = true; break end
            end
        end
        BM.queue_bancholeomon_spawn(card, seed, recruit)
    end
end

H.bancholeomon_burst_mode =
function(card, context)
    if not context then
        return
    end

    if context.end_of_round
    and context.cardarea == G.jokers
    and context.main_eval
    and not context.blueprint
    and not context.retrigger_joker then

        local grown =
            BM.apply_bancho_burst_growth(
                card
            )

        if grown > 0 then
            return {
                message = 'Burst!',
                colour = G.C.ATTENTION
            }
        end
    end
end

H.conomon =
function(card, context)
    if context.individual
    and context.cardarea == G.play
    and context.other_card
    and BM.is_face(
        context.other_card
    )
    and SMODS.pseudorandom_probability(
        card,
        'conomon_face',
        1,
        2
    ) then
        return {
            dollars = 2
        }
    end
end

H.kokomon =
function(card, context)
    local conomon =
        H.conomon(
            card,
            context
        )

    if conomon then
        return conomon
    end

    if context.end_of_round
    and context.main_eval
    and not context.blueprint then
        card.ability.extra_value =
            (
                card.ability.extra_value
                or 0
            )
            + 3

        if card.set_cost then
            card:set_cost()
        end

        return {
            message =
                '+$3 Sell Value',

            colour =
                G.C.MONEY
        }
    end
end

H.lopmon =
function(card, context)
    local e =
        card.ability.extra

    if context.before
    and context.main_eval
    and not context.blueprint then
        e._lopmon_successes =
            0

        if not bm_lopmon_hand(
            context.full_hand
        ) then
            return
        end

        local planet =
            false

        local spectral =
            false

        if SMODS.pseudorandom_probability(card, 'lopmon_planet', 1, 3) then
            local created = BM.add_consumable('Planet', nil, nil, card)

            if created then
                planet = true

                e._lopmon_successes = e._lopmon_successes + 1
            end
        end

        if SMODS.pseudorandom_probability(card, 'lopmon_spectral', 1, 5) then
            local created = BM.add_consumable('Spectral', nil, nil, card)

            if created then
                spectral = true

                e._lopmon_successes = e._lopmon_successes + 1
            end
        end

        if planet
        and spectral then
            return {
                message =
                    'Planet + Spectral!',

                colour =
                    G.C.PURPLE
            }

        elseif planet then
            return {
                message =
                    'Planet!',

                colour =
                    G.C.SECONDARY_SET.Planet
            }

        elseif spectral then
            return {
                message =
                    'Spectral!',

                colour =
                    G.C.PURPLE
            }
        end
    end
end

H.turuiemon =
function(card, context, inherited)
    local e = inherited or card.ability.extra

    e.mult =
        e.mult or 0

    if context.before and context.main_eval and not context.blueprint then
        local qualifies = BM.is_most_played_hand_before_play(context.scoring_name)

        if qualifies then
            e.mult = e.mult + 10

            return {
                message =
                    '+' .. tostring(
                        e.mult
                    ) .. ' Mult',

                colour =
                    G.C.MULT
            }
        end

        if e.mult ~= 0 then
            e.mult = BM.reset_mult(card, e.mult, 0)

            return {
                message =
                    'Reset!',

                colour =
                    G.C.RED
            }
        end
    end

    if context.joker_main and e.mult > 0 then
        return {
            mult = e.mult
        }
    end
end

H.wendigomon =
function(card, context, inherited)
    local e = inherited or card.ability.extra

    e.mult =
        e.mult or 0

    if context.before
    and context.main_eval
    and not context.blueprint then
        local qualifies =
            not BM.is_most_played_hand_before_play(
                context.scoring_name
            )

        if qualifies then
            e.mult =
                e.mult + 15

            return {
                message =
                    '+' .. tostring(
                        e.mult
                    ) .. ' Mult',

                colour =
                    G.C.MULT
            }
        end

        if e.mult ~= 0 then
            e.mult = BM.reset_mult(card, e.mult, 0)

            return {
                message =
                    'Reset!',

                colour =
                    G.C.RED
            }
        end
    end

    if context.joker_main
    and e.mult > 0 then
        return {
            mult =
                e.mult
        }
    end
end

H.antylamon =
function(card, context)
    local e =
        card.ability.extra

    e.good_xmult =
        e.good_xmult or 1

    e.evil_xmult =
        e.evil_xmult or 1

    if context.before
    and context.main_eval
    and not context.blueprint then
        local is_good =
            BM.is_most_played_hand_before_play(
                context.scoring_name
            )

        e._antylamon_alignment =
            is_good
            and 'good'
            or 'evil'

        if is_good then
            e.good_xmult =
                e.good_xmult
                + 0.2

            return {
                message =
                    'Good X'
                    .. tostring(
                        e.good_xmult
                    ),

                colour =
                    G.C.GREEN
            }
        end

        e.evil_xmult =
            e.evil_xmult
            + 0.75

        return {
            message =
                'Evil X'
                .. tostring(
                    e.evil_xmult
                ),

            colour =
                G.C.PURPLE
        }
    end

    if context.joker_main then
        if e._antylamon_alignment
            == 'good' then
            return {
                xmult =
                    e.good_xmult
            }
        end

        return {
            xmult =
                e.evil_xmult
        }
    end
end

H.cherubimon_good =
function(card, context)
    return BM.cherubimon_good_effect(
        card,
        context,
        0.01
    )
end

H.cherubimon_evil =
function(card, context)
    return BM.cherubimon_evil_effect(
        card,
        context,
        0.03
    )
end
