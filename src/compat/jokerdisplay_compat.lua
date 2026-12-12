local BM = Balatromon

local jd_mod =
    SMODS
    and SMODS.Mods
    and SMODS.Mods['JokerDisplay']

if not (
    jd_mod
    and jd_mod.can_load
    and JokerDisplay
    and JokerDisplay.Definitions
) then
    return
end

if BM._jokerdisplay_compat_loaded then
    return
end

BM._jokerdisplay_compat_loaded = true

local JD = JokerDisplay

local HAND_NAMES = {
    'Flush Five',
    'Flush House',
    'Five of a Kind',
    'Straight Flush',
    'Four of a Kind',
    'Full House',
    'Three of a Kind',
    'Two Pair',
    'Straight',
    'Flush',
    'Pair',
    'High Card',
}

local function fmt(value)
    if type(value) ~= 'number' then
        return tostring(value or '')
    end

    if math.abs(value - math.floor(value)) < 0.000001 then
        return tostring(math.floor(value))
    end

    local text = string.format('%.2f', value)
    text = text:gsub('0+$', '')
    text = text:gsub('%.$', '')
    return text
end


local function is_x_form(card)
    return BM.has_x_antibody and BM.has_x_antibody(card)
        and not (BM.is_natural_x and BM.is_natural_x(card)) or false
end

local function strip_joker_text(text)
    text = tostring(text or '')
    text = text:gsub('{[^}]-}', '')
    text = text:gsub('#%d+#', '[Target]')
    return text
end

local function display_effect_text(slug, card, fallback)
    if is_x_form(card)
    and BM.x_antibody_tooltips
    and BM.x_antibody_tooltips[slug]
    and type(BM.x_antibody_tooltips[slug].text) == 'table' then
        local parts = {}

        for _, line in ipairs(
            BM.x_antibody_tooltips[slug].text
        ) do
            parts[#parts + 1] =
                strip_joker_text(line)
        end

        return table.concat(parts, ' ')
    end

    return fallback or ''
end

local function safe_extra(card)
    return card
        and card.ability
        and type(card.ability.extra) == 'table'
        and card.ability.extra
        or {}
end

local function rank_name(rank)
    if rank == nil then
        return nil
    end

    if BM.rank_name then
        return BM.rank_name(rank)
    end

    return tostring(rank)
end

local function rank_of(card)
    if not card then
        return nil
    end

    if SMODS.has_no_rank(card) then
        return nil
    end

    if BM.get_rank then
        return BM.get_rank(card)
    end

    if card.get_id then
        return card:get_id()
    end
end

local function hand_contains(poker_hands, hand)
    return poker_hands
        and poker_hands[hand]
        and next(poker_hands[hand]) ~= nil
end

local function card_has_rank(card, rank)
    if BM.card_has_rank then
        return BM.card_has_rank(card, rank)
    end

    return rank_of(card) == rank
end

local function card_has_suit(card, suit)
    if BM.card_has_suit then
        return BM.card_has_suit(card, suit)
    end

    return card
        and card.is_suit
        and card:is_suit(suit)
end

local function card_matches_target(card, rank, suit)
    if BM.card_matches_target then
        return BM.card_matches_target(card, rank, suit)
    end

    return card_has_rank(card, rank)
        and card_has_suit(card, suit)
end

local function is_face(card)
    if BM.is_face then
        return BM.is_face(card)
    end

    return card
        and card.is_face
        and card:is_face()
end

local function has_enhancement(card, key)
    if BM.has_enhancement then
        return BM.has_enhancement(card, key)
    end

    return card
        and card.config
        and card.config.center
        and card.config.center.key == key
end

local function count_cards(cards, predicate, held)
    local count = 0

    for _, playing_card in ipairs(cards or {}) do
        if not playing_card.debuff
        and predicate(playing_card) then
            local triggers = 1

            if JD.calculate_card_triggers then
                triggers = JD.calculate_card_triggers(
                    playing_card,
                    held and nil or cards,
                    held == true
                )
            end

            count = count + triggers
        end
    end

    return count
end

local function count_held_planets()
    local count = 0

    for _, held in ipairs(
        G.consumeables
        and G.consumeables.cards
        or {}
    ) do
        local center =
            held
            and held.config
            and held.config.center

        if center and center.set == 'Planet' then
            count = count + 1
        end
    end

    return count
end

local function current_hand()
    local text, poker_hands, scoring_hand =
        JD.evaluate_hand()

    return text,
        poker_hands or {},
        scoring_hand or {}
end

local function output()
    return {
        mult = 0,
        chips = 0,
        xmult = 1,
        xchips = 1,
        emult = 1,
        emult_chips = 1,
        dollars = 0,
    }
end

local function static_condition_active(
    effect,
    e,
    poker_hands,
    scoring_hand
)
    if not effect or effect == '' then
        return true
    end

    local lower = effect:lower()

    if effect:find('[Rank]', 1, true)
    and (
        lower:find('played hand contains', 1, true)
        or lower:find('hand played contains', 1, true)
    ) then
        if not e.target_rank then
            return false
        end

        local found = false

        for _, playing_card in ipairs(scoring_hand) do
            if card_has_rank(
                playing_card,
                e.target_rank
            ) then
                found = true
                break
            end
        end

        if not found then
            return false
        end
    end

    if effect:find('[Suit]', 1, true)
    and lower:find('played hand contains', 1, true) then
        if not e.target_suit then
            return false
        end

        local found = false

        for _, playing_card in ipairs(scoring_hand) do
            if card_has_suit(
                playing_card,
                e.target_suit
            ) then
                found = true
                break
            end
        end

        if not found then
            return false
        end
    end

    if effect:find('[poker hand]', 1, true)
    and (
        lower:find('played hand contains', 1, true)
        or lower:find('if played hand', 1, true)
    ) then
        if not e.target_hand
        or not hand_contains(
            poker_hands,
            e.target_hand
        ) then
            return false
        end
    end

    if (
        lower:find('if played hand contains', 1, true)
        or lower:find('if hand played contains', 1, true)
    )
    and effect:find('[Target]', 1, true) then
        if e.target_hand then
            if not hand_contains(
                poker_hands,
                e.target_hand
            ) then
                return false
            end

        elseif e.target_rank
        and e.target_suit then
            local found = false

            for _, playing_card
                in ipairs(scoring_hand) do
                if card_matches_target(
                    playing_card,
                    e.target_rank,
                    e.target_suit
                ) then
                    found = true
                    break
                end
            end

            if not found then
                return false
            end

        elseif e.target_rank then
            local found = false

            for _, playing_card
                in ipairs(scoring_hand) do
                if card_has_rank(
                    playing_card,
                    e.target_rank
                ) then
                    found = true
                    break
                end
            end

            if not found then
                return false
            end

        elseif e.target_suit then
            local found = false

            for _, playing_card
                in ipairs(scoring_hand) do
                if card_has_suit(
                    playing_card,
                    e.target_suit
                ) then
                    found = true
                    break
                end
            end

            if not found then
                return false
            end
        end
    end

    if lower:find('if played hand contains', 1, true)
    or lower:find('if hand played contains', 1, true) then
        for _, hand in ipairs(HAND_NAMES) do
            if effect:find(hand, 1, true) then
                return hand_contains(
                    poker_hands,
                    hand
                )
            end
        end
    end

    return true
end

local function apply_static_effect(
    effect,
    e,
    poker_hands,
    scoring_hand,
    out
)
    if not static_condition_active(
        effect,
        e,
        poker_hands,
        scoring_hand
    ) then
        return
    end

    local n

    n = effect:match('^%+(%d+%.?%d*) Mult')
    if n then
        out.mult = tonumber(n) or 0
    end

    n = effect:match('^%+(%d+%.?%d*) Chips')
    if n then
        out.chips = tonumber(n) or 0
    end

    n = effect:match('^X(%d+%.?%d*) Mult')
    if n then
        out.xmult = tonumber(n) or 1
    end

    n = effect:match('^X(%d+%.?%d*) Chips')
    if n then
        out.xchips = tonumber(n) or 1
    end

    n = effect:match('^%^(%d+%.?%d*) Mult')
    if n then
        out.emult = tonumber(n) or 1
    end

    n = effect:match('^Earn %$(%d+%.?%d*)')
        or effect:match('^%$(%d+%.?%d*)')

    if n then
        out.dollars = tonumber(n) or 0
    end
end

local STORED = {
    mult = {
        'knightmon', 'guilmon', 'wargrowlmon',
        'monochromon', 'gigadramon', 'kuramon', 'tsumemon',
        'keramon', 'palmon', 'solarmon', 'flarerizamon',
        'turuiemon', 'wendigomon', 'ginryumon', 'dorimon',
        'dorumon', 'dorugamon',
    },
    chips = {
        'tsunomon', 'gabumon', 'garurumon', 'leomon',
        'weregarurumon', 'loaderleomon', 'crabmon',
        'ikkakumon', 'zudomon', 'marinebullmon',
        'lalamon', 'kausgammamon',
    },
    xmult = {
        'skullgreymon', 'numemon', 'machinedramon',
        'wargreymon', 'blackwargreymon', 'gallantmon',
        'magnaangemon', 'seraphimon', 'angewomon',
        'myotismon', 'piedmon', 'hiandromon',
        'raremon', 'bakemon', 'phantomon', 'pumpkinmon',
        'puppetmon', 'togemon',
        'meramon', 'bluemeramon', 'canoweissmon',
        'regulusmon', 'hisyaryumon', 'dorugreymon',
    },
    xchips = {
        'gabumon_naked', 'metalgarurumon', 'heavyleomon',
        'saberleomon', 'omegamon',
    },
    emult = {'ouryumon', 'dorugoramon', 'omegamon', 'deathmeramon', 'gankoomon'},
}

local FIELD = {}
for kind, slugs in pairs(STORED) do
    for _, slug in ipairs(slugs) do
        FIELD[slug] = FIELD[slug] or {}
        FIELD[slug][kind] = true
    end
end

local function apply_stored_values(slug, e, out, x_form)
    if x_form then
        local fields = {
            gabumon = {'xchips', 'x_gabumon_chips'},
            garurumon = {'xchips', 'x_garurumon_chips'},
            leomon = {'xchips', 'x_leomon_chips'},
            weregarurumon = {'xchips', 'x_weregarurumon_chips'},
            metalgarurumon = {'emult_chips', 'x_metalgarurumon_echips'},
            angewomon = {'emult', 'x_angewomon_emult'},
            wargrowlmon = {'xmult', 'x_antibody_wargrowl_xmult'},
        }
        local field = fields[slug]
        if field and type(e[field[2]]) == 'number' then
            out[field[1]] = e[field[2]]
        end
        return
    end

    local fields = FIELD[slug]
    if fields then
        for kind in pairs(fields) do
            if type(e[kind]) == 'number' then
                out[kind] = e[kind]
            end
        end
    end

    if slug == 'garbagemon' then
        out.xmult = e.round_xmult or 1
    elseif slug == 'gulusgammamon' then
        out.mult = e.virus_mult or 0
    elseif slug == 'betelgammamon' then
        out.mult = e.vaccine_mult or 0
    elseif slug == 'kausgammamon' then
        out.chips = e.data_chips or 0
    elseif slug == 'siriusmon' or slug == 'proximamon' then
        out.xmult = 1
    end
end

local function per_card_predicate(effect, e)
    local lower = (effect or ''):lower()

    if lower:find('heart and spade', 1, true) then
        return function(c)
            return card_has_suit(c, 'Hearts')
                or card_has_suit(c, 'Spades')
        end
    end

    if lower:find('diamond and club', 1, true) then
        return function(c)
            return card_has_suit(c, 'Diamonds')
                or card_has_suit(c, 'Clubs')
        end
    end

    if lower:find('kings and queens', 1, true) then
        return function(c)
            return card_has_rank(c, 13)
                or card_has_rank(c, 12)
        end
    end

    if lower:find('face card', 1, true)
    and lower:find("ace", 1, true)
    and lower:find("2", 1, true) then
        return function(c)
            return is_face(c)
                or card_has_rank(c, 14)
                or card_has_rank(c, 2)
        end
    end

    if lower:find('face card', 1, true) then
        return is_face
    end

    if lower:find('stone card', 1, true) then
        return function(c)
            return has_enhancement(c, 'm_stone')
        end
    end

    if lower:find('lucky card', 1, true) then
        return function(c)
            return has_enhancement(c, 'm_lucky')
        end
    end

    if lower:find('gold card', 1, true) then
        return function(c)
            return has_enhancement(c, 'm_gold')
        end
    end

    if effect:find('[rank] of [suit]', 1, true)
    or effect:find('[Rank] of [Suit]', 1, true) then
        return function(c)
            return e.target_rank
                and e.target_suit
                and card_matches_target(
                    c,
                    e.target_rank,
                    e.target_suit
                )
        end
    end

    if effect:find('[suit]', 1, true)
    or effect:find('[Suit]', 1, true) then
        return function(c)
            return e.target_suit
                and card_has_suit(
                    c,
                    e.target_suit
                )
        end
    end
end

local function apply_per_card_effect(
    effect,
    e,
    scoring_hand,
    out
)
    local lower = (effect or ''):lower()

    if not (
        lower:find('each played', 1, true)
        or lower:find('every face', 1, true)
        or lower:find('played card with', 1, true)
        or lower:find('played face cards', 1, true)
        or lower:find('played kings and queens', 1, true)
    ) then
        return
    end

    local predicate =
        per_card_predicate(effect, e)

    if not predicate then
        return
    end

    local count =
        count_cards(
            scoring_hand,
            predicate,
            false
        )

    local n = effect:match('[Gg]ives? %+(%d+%.?%d*) Mult')
    if n then
        out.mult = count * (tonumber(n) or 0)
    end

    n = effect:match('[Gg]ives? %+(%d+%.?%d*) Chips')
    if n then
        out.chips = count * (tonumber(n) or 0)
    end

    n = effect:match('[Gg]ives? %$(%d+%.?%d*)')
    if n then
        out.dollars = count * (tonumber(n) or 0)
    end

    n = effect:match('[Gg]ives? X(%d+%.?%d*) Mult')
    if n then
        out.xmult = (tonumber(n) or 1) ^ count
    end
end

local SPECIAL = {}
local SPECIAL_X = {}

local function matching(scoring, test)
    return count_cards(scoring, test, false)
end

local function suit(s)
    return function(c) return card_has_suit(c, s) end
end

local function boost(scoring, test, amt)
    return amt ^ matching(scoring, test)
end

SPECIAL.triceramon = function(card, e, scoring, out, hands)
    out.xmult = hand_contains(hands, e.target_hand) and 4 or 1
end

SPECIAL.seraphimon = function(card, e, scoring, out)
    out.xmult = (e.xmult or 1) * (e.lucky_money_hit and 2 or 1)
end

SPECIAL.gabumon = function(card, e, scoring, out)
    local numbered = false
    out.chips = e.chips or 0
    for _, c in ipairs(scoring) do
        if is_face(c) and numbered then
            out.chips = out.chips + 8
            break
        elseif not is_face(c) then
            numbered = true
        end
    end
end

SPECIAL.garurumon = function(card, e, scoring, out)
    out.chips = e.chips or 0
    for _, c in ipairs(scoring) do
        if is_face(c) then
            out.chips = out.chips + 10
            break
        end
    end
end

SPECIAL.leomon = function(card, e, scoring, out, hands)
    out.chips = (e.chips or 0) + (e._elecmon_release or 0)
    if hand_contains(hands, e.target_hand) then
        out.chips = out.chips + 15
    end
end

SPECIAL.elecmon = function(card, e, scoring, out)
    out.chips = e._elecmon_release or 0
end

SPECIAL.grapleomon = function(card, e, scoring, out)
    out.chips = e._grapleomon_release or 0
end

SPECIAL.saberleomon = function(card, e, scoring, out)
    out.xchips = e._saberleomon_release or 1
end

local function jd_signal(c)
    return has_enhancement(c, 'm_' .. BM.PREFIX .. '_signal')
end

SPECIAL.birdramon = function(card, e, scoring, out)
    out.xmult = e.xmult or 1
end
SPECIAL.garudamon = SPECIAL.birdramon
SPECIAL.phoenixmon = SPECIAL.birdramon
SPECIAL.grizzlymon = function(card, e, scoring, out)
    out.xchips = e.xchips or 1
    SPECIAL.bearmon(card, e, scoring, out)
end
SPECIAL.greatgrizzlymon = SPECIAL.grizzlymon
SPECIAL.callismon = SPECIAL.grizzlymon
SPECIAL.aquilamon = function(card, e, scoring, out)
    local n = 0
    for _, c in ipairs(G.hand and G.hand.cards or {}) do
        if jd_signal(c) then n = n + 1 end
    end
    out.mult = 0
    for _, c in ipairs(scoring) do
        if jd_signal(c) then out.mult = out.mult + 4 * math.max(0, n - 1) end
    end
end
SPECIAL.valkyrimon = function(card, e, scoring, out)
    out.xmult = boost(scoring, jd_signal, 2)
end
SPECIAL.yukimibotamon = function(card, e, scoring, out)
    out.chips = 30 * matching(scoring, function(c)
        return has_enhancement(c, 'm_glass')
    end)
end

local function gold(c)
    return has_enhancement(c, 'm_gold')
end

SPECIAL.zubaeagermon = function(card, e, scoring, out)
    out.dollars = 4 * matching(scoring, gold)
end

SPECIAL.duramon = function(card, e, scoring, out)
    out.dollars = 6 * matching(scoring, gold)
end

SPECIAL.durandamon = function(card, e, scoring, out)
    local n = matching(scoring, gold)
    out.dollars = 6 * n
    out.xmult = 1.5 ^ n
end

SPECIAL.ragnaloardmon = function(card, e, scoring, out)
    local n = matching(scoring, gold)
    out.dollars = 8 * n
    out.xmult = 3 ^ n
end

SPECIAL_X.gabumon = function(card, e, scoring, out)
    out.xchips = e.x_gabumon_chips or 1
end

SPECIAL_X.garurumon = function(card, e, scoring, out)
    out.xchips = e.x_garurumon_chips or e.x_gabumon_chips or 1
end

SPECIAL_X.leomon = function(card, e, scoring, out)
    out.xchips = e.x_leomon_chips or e.x_gabumon_chips or 1
end

SPECIAL_X.weregarurumon = function(card, e, scoring, out)
    out.xchips = e.x_weregarurumon_chips or e.x_garurumon_chips or 1
end

SPECIAL_X.metalgarurumon = function(card, e, scoring, out)
    out.emult_chips = e.x_metalgarurumon_echips or (1 + math.max(0, (e.xchips or 1) - 1) / 10)
end

SPECIAL.monochromon = function(card, e, scoring, out)
    local highest = nil

    for _, playing_card in ipairs(scoring) do
        local rank = rank_of(playing_card)
        if rank and (not highest or rank > highest) then
            highest = rank
        end
    end

    out.mult = highest and highest * 2 or 0
end

SPECIAL.gigadramon = function(card, e, scoring, out)
    local lowest, rank = BM.lowest_card(G.hand and G.hand.cards)
    out.mult = lowest and not lowest.debuff and rank * 3 or 0
end

SPECIAL.mammothmon = function(card, e, scoring, out)
    if BM.all_four_suits
    and BM.all_four_suits(scoring) then
        out.chips = 50
        out.xmult = 2
        out.dollars = 20
    else
        out.chips = 0
        out.xmult = 1
        out.dollars = 0
    end
end

SPECIAL.tsunomon = function(card, e, scoring, out)
    out.chips = 90 - 5 * (e.discards or 0)
end

SPECIAL.madleomon =
function(card, e, scoring, out)
    out.chips =
        1000
        - 100 * (
            G.hand
            and G.hand.config
            and G.hand.config.card_limit
            or 0
        )
end

SPECIAL.ikkakumon = function(card, e, scoring, out)
    local count = 0
    for _, c in ipairs(G.hand and G.hand.highlighted or {}) do
        if BM.is_unenhanced and BM.is_unenhanced(c) then
            count = count + 1
        end
    end
    out.chips = 13 * count
end

SPECIAL.seadramon = function(card, e, scoring, out)
    out.chips = 30 * count_cards(
        scoring,
        is_face,
        false
    )
end

SPECIAL.hydramon = function(card, e, scoring, out)
    out.chips = 25 * (BM.count_deck_enhancement and BM.count_deck_enhancement('m_stone') or 0)
    out.mult = 20 * count_cards(scoring, function(c)
        return has_enhancement(c, 'm_stone')
    end, false)
end

SPECIAL.poyomon = function(card, e, scoring, out)
    out.mult = 2 * count_cards(
        scoring,
        function(c)
            return has_enhancement(c, 'm_lucky')
        end,
        false
    )
end

SPECIAL.gargomon = function(card, e, scoring, out)
    out.mult = 5 * count_cards(
        scoring,
        function(c)
            return is_face(c)
                or card_has_rank(c, 14)
                or card_has_rank(c, 2)
        end,
        false
    )
end

SPECIAL.aoibotamamon = function(card, e, scoring, out)
    local ranks = {}
    for _, c in ipairs(G.hand and G.hand.highlighted or scoring) do
        local rank = rank_of(c)
        if rank then ranks[rank] = true end
    end
    out.mult = 0
    for _ in pairs(ranks) do out.mult = out.mult + 1 end
end
SPECIAL.wanyamon = function(card, e, scoring, out)
    SPECIAL.aoibotamamon(card, e, scoring, out)
    out.mult = out.mult * 2
end

SPECIAL.bearmon = function(card, e, scoring, out)
    local total = 0

    for i = 2, #scoring do
        local rank = rank_of(scoring[i])

        if rank and not scoring[i].debuff then
            local gained = 0

            for j = 1, i - 1 do
                local left_rank = rank_of(scoring[j])

                if left_rank then
                    gained = gained
                        + math.abs(rank - left_rank)
                end
            end

            if gained > 0 then
                local triggers = 1

                if JD.calculate_card_triggers then
                    triggers = JD.calculate_card_triggers(
                        scoring[i],
                        scoring,
                        false
                    )
                end

                total = total + gained * triggers
            end
        end
    end

    out.mult = total
end


SPECIAL.taomon = function(card, e, scoring, out)
    out.xmult = BM.cash_mult(15)
end

SPECIAL.sakuyamon = function(card, e, scoring, out)
    out.xmult = BM.cash_mult(10)
end

SPECIAL_X.numemon = function(card, e, scoring, out)
    out.xmult = 2 + 0.01 * (e.x_numemon_discards or 0)
end

SPECIAL.kuramon = function(card, e, scoring, out)
    out.mult = BM.count_owned_jokers
        and BM.count_owned_jokers() * 3
        or 0
end

SPECIAL.tsumemon = function(card, e, scoring, out)
    out.mult = BM.sum_other_joker_sell_value
        and BM.sum_other_joker_sell_value(card)
        or 0
end

SPECIAL.keramon = function(card, e, scoring, out)
    out.mult = BM.kuramon_empty_slots(true) * 8
end

SPECIAL.raremon = function(card, e, scoring, out)
    out.xmult = BM.raremon_xmult
        and BM.raremon_xmult()
        or 1
end

SPECIAL.bakemon = function(card, e, scoring, out)
    out.xmult = BM.kuramon_empty_slots(true) * 0.5
end

SPECIAL.phantomon = function(card, e, scoring, out)
    out.xmult = BM.kuramon_empty_slots(true)
end

SPECIAL.pumpkinmon = function(card, e, scoring, out)
    out.xmult = BM.kuramon_empty_slots(true, true)
end

SPECIAL.palmon = function(card, e, scoring, out)
    out.mult = 6 * (
        BM.count_food and BM.count_food() or 0
    )
end

SPECIAL.lalamon = function(card, e, scoring, out)
    out.chips = 60 * (
        BM.count_food and BM.count_food() or 0
    )
end

SPECIAL.togemon = function(card, e, scoring, out)
    out.xmult = 1 + 0.75 * (
        BM.count_food and BM.count_food() or 0
    )
end

SPECIAL.vikemon = function(card, e, scoring, out)
    out.chips = 1100
end
SPECIAL.gigimon = function(card, e, scoring, out, hands)
    out.mult = (hand_contains(hands, 'Flush') or hand_contains(hands, 'Pair')) and 16 or 0
end

SPECIAL.mushroomon = function(card, e, scoring, out)
    out.dollars = 2 * (
        BM.count_food and BM.count_food() or 0
    )
end

SPECIAL.solarmon = function(card, e, scoring, out)
    out.mult = 4 * (
        BM.unique_planets_used
        and BM.unique_planets_used()
        or 0
    )
end

SPECIAL.hagurumon = function(card, e, scoring, out)
    out.dollars = BM.unique_planets_used
        and BM.unique_planets_used()
        or 0
end

SPECIAL.choromon = function(card, e, scoring, out)
    out.chips = 3 * BM.total_planets_used()
end

SPECIAL.flarerizamon = function(card, e, scoring, out)
    local mult, money = BM.flarerizamon_rates(card)
    local count = BM.unique_planets_used()
    out.mult = mult * count
    out.dollars = money * count
end

SPECIAL.lavogaritamon = function(card, e, scoring, out)
    out.mult, out.chips, out.xmult, out.dollars = 0, 0, 1, 0
end

SPECIAL.vorvomon = function(card, e, scoring, out)
    out.mult = 0
    for _, playing_card in ipairs(scoring) do
        if BM.card_has_suit(playing_card, e.target_suit) then out.mult = out.mult + 4 * (JD.calculate_card_triggers and JD.calculate_card_triggers(playing_card, scoring, false) or 1) end
    end
end

SPECIAL.volcanicdramon = function(card, e, scoring, out)
    out.xmult = 1
    for _, playing_card in ipairs(scoring) do
        if BM.card_has_suit(playing_card, e.target_suit) then out.xmult = out.xmult * 2 ^ (JD.calculate_card_triggers and JD.calculate_card_triggers(playing_card, scoring, false) or 1) end
    end
end

SPECIAL.tortomon = function(card, e, scoring, out)
    local count = 0

    for _, playing_card in ipairs(scoring) do
        if playing_card.seal then
            count = count
                + (
                    JD.calculate_card_triggers
                    and JD.calculate_card_triggers(
                        playing_card,
                        scoring,
                        false
                    )
                    or 1
                )
        end
    end

    for _, held in ipairs(
        G.hand and G.hand.cards or {}
    ) do
        if held.seal
        and not held.highlighted then
            count = count
                + (
                    JD.calculate_card_triggers
                    and JD.calculate_card_triggers(
                        held,
                        nil,
                        true
                    )
                    or 1
                )
        end
    end

    out.xmult = 1.25 ^ count
end


SPECIAL_X.monochromon =
function(card, e, scoring, out)
    local highest = nil

    for _, playing_card in ipairs(scoring) do
        local rank = rank_of(playing_card)

        if rank
        and (
            not highest
            or rank > highest
        ) then
            highest = rank
        end
    end

    out.mult = highest and highest * 2 or 0
end

SPECIAL_X.gallantmon =
function(card, e, scoring, out)
    local previous =
        type(e.previous_form_value) == 'number'
        and e.previous_form_value
        or 3

    out.xmult = 1
    out.emult = previous / 3
end

SPECIAL_X.magnadramon =
function(card, e, scoring, out)
    local count = count_cards(
        scoring,
        function(c)
            return has_enhancement(c, 'm_glass')
        end,
        false
    )

    out.xmult = 3 ^ count
end



local function consumables(filter)
    local n = 0
    for _, c in ipairs(G.consumeables and G.consumeables.cards or {}) do
        if not filter or filter(c) then n = n + 1 end
    end
    return n
end

local function x_used()
    return G.GAME and G.GAME.balatromon_x_used or 0
end

SPECIAL.dorimon = function(card, e, scoring, out)
    out.mult = e.mult or 3
end

SPECIAL.dorumon = function(card, e, scoring, out)
    out.mult = 5 * x_used()
end

SPECIAL.dorugamon = function(card, e, scoring, out)
    out.mult = 10 * x_used()
end

SPECIAL.dorugreymon = function(card, e, scoring, out)
    out.xmult = 1 + 0.3 * x_used()
end

SPECIAL.dorugoramon = function(card, e, scoring, out)
    out.emult = 1 + 0.03 * x_used()
end

SPECIAL.alphamon_ouryuken = function(card, e, scoring, out)
    out.emult = 1 + 0.03 * x_used()
    out.emult_chips = 1.05 ^ consumables()
end

SPECIAL.fusamon = function(card, e, scoring, out)
    out.mult = e.mult or 0
end

SPECIAL.bowmon = SPECIAL.fusamon
SPECIAL.loogamon = SPECIAL.fusamon
SPECIAL.loogarmon = SPECIAL.fusamon

SPECIAL.soloogarmon = function(card, e, scoring, out)
    out.xmult = e.solo_xmult or 1
end

SPECIAL.helloogarmon = function(card, e, scoring, out)
    out.xmult = e.hello_xmult or 1
end

SPECIAL.fenrirloogamon = function(card, e, scoring, out)
    out.xmult = (e.solo_xmult or 1) * (e.hello_xmult or 1)
end

local function pulse_count(hand)
    return hand and G.GAME and G.GAME.hands and G.GAME.hands[hand]
        and G.GAME.hands[hand].played or 0
end

local function pulse_low(cards)
    local low
    for _, played in ipairs(cards or {}) do
        local rank = rank_of(played)
        if rank and (not low or rank < low) then low = rank end
    end
    return low
end

SPECIAL.dokimon = function(card, e, scoring, out)
    out.chips = 22
end

SPECIAL.bibimon = function(card, e, scoring, out)
    out.chips = e.chips or 0
    if JD.evaluate_hand() == 'High Card' then out.chips = out.chips + 2 * #scoring end
end

SPECIAL.pulsemon = function(card, e, scoring, out)
    out.chips = 3 * pulse_count(JD.evaluate_hand())
end

SPECIAL.runnermon = function(card, e, scoring, out, hands)
    out.chips = (e.chips or 0) + (hand_contains(hands, 'Straight') and 20 or 0)
end

SPECIAL.bulkmon = function(card, e, scoring, out)
    out.xchips = math.max(1, pulse_count(JD.evaluate_hand()))
end

SPECIAL.exermon = function(card, e, scoring, out)
    out.chips = (e.chips or 0) + (JD.evaluate_hand() == 'Two Pair' and 13 or 0)
end

SPECIAL.namakemon = function(card, e, scoring, out, hands)
    out.chips = (e.chips or 0) + (hand_contains(hands, 'Flush') and 10 or 0)
end

SPECIAL.pistmon = function(card, e, scoring, out, hands)
    local amount = (pulse_low(scoring) or 0) > 8 and 42 or 21
    out.chips = (e.chips or 0) + (hand_contains(hands, 'Straight') and amount or 0)
end

SPECIAL.footmon = function(card, e, scoring, out)
    local low = pulse_low(G.hand and G.hand.cards)
    out.xchips = (e.xchips or 1) + (low == 2 and 0.1 or 0)
end

SPECIAL.boutmon = function(card, e, scoring, out)
    out.xchips = math.max(1, 2 * pulse_count(JD.evaluate_hand()))
end

SPECIAL.climbmon = function(card, e, scoring, out, hands)
    out.xmult = (e.xmult or 1) + (hand_contains(hands, 'Pair') and 0.1 or 0)
end

SPECIAL.tempomon = function(card, e, scoring, out)
    out.xchips = 1 + 0.2 * count_cards(scoring, function() return true end, false)
end

SPECIAL.archillesmon = function(card, e, scoring, out, hands)
    local twos = count_cards(scoring, function(c) return card_has_rank(c, 2) end, false)
    if twos > 0 then
        out.xchips = (e.xchips or 1) + twos * 0.2
    else
        SPECIAL.pistmon(card, e, scoring, out, hands)
    end
end

SPECIAL.shroudmon = function(card, e, scoring, out)
    local hand = JD.evaluate_hand()
    out.emult_chips = 1 + 0.05 * ((e.plays and e.plays[hand] or 0) + 1)
end

SPECIAL.kazuchimon = function(card, e, scoring, out)
    local hand = JD.evaluate_hand()
    local n = pulse_count(hand)
    for name, data in pairs(G.GAME.hands or {}) do
        if name ~= hand and (data.played or 0) > n then
            out.xchips = math.max(1, 2 * n)
            return
        end
    end
end

SPECIAL.shivamon = function(card, e, scoring, out, hands)
    out.xmult = (e.xmult or 1) + (hand_contains(hands, 'Pair') and 0.2 or 0)
end

SPECIAL.fenrirloogamon_takemikazuchi = function(card, e, scoring, out)
    out.emult = e.emult or 1
    out.emult_chips = e.echips or 1
end

SPECIAL.fufumon = function(card, e, scoring, out)
    out.mult = 2 * consumables(function(c)
        local center = c.config and c.config.center
        return center and (center.set == 'Tarot' or center.set == 'Planet')
    end)
end

SPECIAL.kyokyomon = function(card, e, scoring, out)
    out.mult = 3 * consumables()
end

SPECIAL.ryudamon = function(card, e, scoring, out)
    out.mult = 5 * consumables(function(c)
        return not BM.is_food_card(c)
    end)
end

SPECIAL.gulusgammamon = function(card, e, scoring, out)
    out.mult = e.virus_mult or 0
end

SPECIAL.betelgammamon = function(card, e, scoring, out)
    out.mult = e.vaccine_mult or 0
end

SPECIAL.kausgammamon = function(card, e, scoring, out)
    out.chips = e.data_chips or 0
end

SPECIAL.canoweissmon = function(card, e, scoring, out)
    out.xmult = e.vaccine_xmult or 1
end

SPECIAL.regulusmon = function(card, e, scoring, out)
    out.xmult = e.virus_xmult or 1
end

SPECIAL.siriusmon = function(card, e, scoring, out)
    local vaccine, data = BM.siriusmon_rates(BM.gammamon_route(e))
    out.xmult = vaccine > 0 and (e.vaccine_xmult or 1) or 1
    out.chips = data > 0 and (e.data_chips or 0) or 0
end
SPECIAL.proximamon = function(card, e, scoring, out)
    if BM.proximamon_applies(card, 'siriusmon') then
        out.xmult = e.vaccine_xmult or 1
        out.chips = e.data_chips or 0
    end
end

SPECIAL.ginryumon = function(card, e, scoring, out)
    out.mult = e.mult or 0
end

SPECIAL.hisyaryumon = function(card, e, scoring, out)
    out.xmult = e.xmult or 1
end

SPECIAL.ouryumon = function(card, e, scoring, out)
    out.emult = e.emult or 1
end

SPECIAL.myotismon = function(card, e, scoring, out)
    local n = BM.count_deck_enhancement and BM.count_deck_enhancement('m_steel') or 0
    out.xmult = 1 + 0.25 * n
end

SPECIAL.malomyotismon = SPECIAL.myotismon
SPECIAL.piedmon = function(card, e, scoring, out)
    SPECIAL.myotismon(card, e, scoring, out)
    out.xmult = (e.xmult or 1) * out.xmult
end

SPECIAL.marinebullmon = function(card, e, scoring, out)
    out.chips = 25 * (BM.count_deck_enhancement and BM.count_deck_enhancement('m_stone') or 0)
end

SPECIAL.metalseadramon = function(card, e, scoring, out)
    out.chips = 50 * #scoring
end

SPECIAL.megaseadramon = function(card, e, scoring, out)
    out.chips = 30 * count_cards(scoring, is_face, false)
end

SPECIAL.gomamon = function(card, e, scoring, out, hands)
    out.chips = (hand_contains(hands, 'Flush') and 80 or 0)
        + (hand_contains(hands, 'Pair') and 80 or 0)
end

SPECIAL.crabmon = function(card, e, scoring, out, hands)
    out.chips = (hand_contains(hands, 'Straight') or hand_contains(hands, 'Three of a Kind')) and 200 or 0
end

SPECIAL.zudomon = function(card, e, scoring, out, hands)
    SPECIAL.gomamon(card, e, scoring, out, hands)
    local total = out.chips
    SPECIAL.crabmon(card, e, scoring, out, hands)
    total = total + out.chips
    SPECIAL.ikkakumon(card, e, scoring, out)
    out.chips = total + out.chips + (G.GAME and G.GAME.blind and G.GAME.blind.triggered and 100 or 0)
end

SPECIAL.guilmon = function(card, e, scoring, out, hands)
    out.mult = (hand_contains(hands, 'Flush') or hand_contains(hands, 'Pair')) and 16 or 0
end

SPECIAL.growlmon = function(card, e, scoring, out, hands)
    local name = JD.evaluate_hand()
    if hand_contains(hands, 'Four of a Kind') or hand_contains(hands, 'Flush') then
        out.mult = 23
    elseif name == 'Pair' then
        out.mult = 18
    else
        out.mult = 0
    end
end

SPECIAL.bukamon = function(card, e, scoring, out, hands)
    out.chips = hand_contains(hands, 'Pair') and 100 or 0
end

SPECIAL.pichimon = function(card, e, scoring, out, hands)
    out.chips = hand_contains(hands, 'Three of a Kind') and 70 or 0
end

SPECIAL.turuiemon = function(card, e, scoring, out)
    out.mult = e.mult or 0
end

SPECIAL.wendigomon = SPECIAL.turuiemon

SPECIAL.antylamon = function(card, e, scoring, out)
    out.xmult = e._antylamon_alignment == 'good' and (e.good_xmult or 1) or (e.evil_xmult or 1)
end

SPECIAL.omegamon = function(card, e, scoring, out)
    out.emult = e.emult or 1
    out.xchips = e.xchips or 1
end

SPECIAL.gallantmon_crimson_mode = function(card, e, scoring, out)
    out.emult = e.emult or 5 / 3
end

SPECIAL_X.agumon = function(card, e, scoring, out)
    out.xmult = 2
end

SPECIAL_X.greymon = function(card, e, scoring, out)
    local found = false
    for _, c in ipairs(scoring) do
        if e.target_rank and card_has_rank(c, e.target_rank) then found = true break end
    end
    out.emult = found and 1.3 or 1
end

SPECIAL_X.metalgreymon = function(card, e, scoring, out)
    out.emult = 1.5
end

SPECIAL_X.tyrannomon = function(card, e, scoring, out)
    local found = false
    for _, c in ipairs(scoring) do
        if e.target_suit and card_has_suit(c, e.target_suit) then found = true break end
    end
    out.emult = found and 1.3 or 1
end

SPECIAL_X.wargreymon = function(card, e, scoring, out)
    out.xmult = 1
    out.emult = e.x_wargreymon_emult or (1 + math.max(0, (e.xmult or 1) - 1) / 10)
end

SPECIAL_X.blackwargreymon = function(card, e, scoring, out)
    out.xmult = 1
    out.emult = e.x_blackwargreymon_emult or (1 + math.max(0, (e.xmult or 1) - 1) / 10)
end

SPECIAL_X.gallantmon = function(card, e, scoring, out)
    out.xmult = 1
    out.emult = e.x_gallantmon_emult or (1 + math.max(0, (BM.gallantmon_current_xmult and BM.gallantmon_current_xmult(card) or 1) - 1) / 10)
end

SPECIAL_X.keramon = function(card, e, scoring, out)
    out.mult = 0
    out.xmult = (BM.empty_joker_slots and BM.empty_joker_slots({keramon = true}) or 0) * 2
end

SPECIAL_X.palmon = function(card, e, scoring, out)
    out.mult = 0
    out.xmult = 1 + 0.25 * (BM.count_food and BM.count_food() or 0)
end

SPECIAL_X.togemon = function(card, e, scoring, out)
    out.xmult = 1
    out.emult = 1 + 0.1 * (BM.count_food and BM.count_food() or 0)
end

SPECIAL_X.lillymon = SPECIAL_X.togemon
SPECIAL_X.rosemon = SPECIAL_X.togemon

SPECIAL_X.myotismon = function(card, e, scoring, out)
    out.xmult = 1
    out.emult = 1 + 0.05 * (BM.count_deck_enhancement and BM.count_deck_enhancement('m_steel') or 0)
end

SPECIAL_X.gomamon = function(card, e, scoring, out)
    out.chips = 0
    out.xchips = 1
    for _, c in ipairs(scoring) do
        if e.target_suit and card_has_suit(c, e.target_suit) then
            out.xchips = 2
            break
        end
    end
end

SPECIAL_X.crabmon = function(card, e, scoring, out)
    out.chips = 0
    out.xchips = 1
    for _, c in ipairs(scoring) do
        if e.target_rank and card_has_rank(c, e.target_rank) then
            out.xchips = 2
            break
        end
    end
end

SPECIAL_X.seadramon = function(card, e, scoring, out)
    out.chips = 0
    out.xchips = 1.5 ^ count_cards(scoring, is_face, false)
end

SPECIAL_X.megaseadramon = function(card, e, scoring, out)
    out.chips = 0
end

SPECIAL_X.omegamon = function(card, e, scoring, out)
    out.xchips = 1
    out.emult = 1
    for _, c in ipairs(scoring) do
        if card_matches_target(c, e.target_rank, e.target_suit) then
            out.emult = out.emult * 1.15
        end
    end
end

SPECIAL_X.lopmon = function(card, e, scoring, out)
    out.xchips = e._lopmon_xchips_hand or 1
end

SPECIAL_X.guilmon = function(card, e, scoring, out, hands)
    out.mult = 0
    out.xmult = hand_contains(hands, 'Flush') and 3 or 1
end

SPECIAL_X.growlmon = function(card, e, scoring, out, hands)
    out.mult = 0
    out.xmult = hand_contains(hands, 'Four of a Kind') and 5 or 1
end

SPECIAL_X.wargrowlmon = function(card, e, scoring, out)
    out.mult = 0
    out.xmult = e.x_antibody_wargrowl_xmult or 1
end


local function target_detail(e, slug)
    local parts = {}

    if e.target_rank and e.target_suit then
        parts[#parts + 1] =
            'Target: '
            .. tostring(rank_name(e.target_rank))
            .. ' of '
            .. tostring(e.target_suit)
    elseif e.target_rank then
        parts[#parts + 1] =
            'Target: '
            .. tostring(rank_name(e.target_rank))
    elseif e.target_suit then
        parts[#parts + 1] =
            'Target: '
            .. tostring(e.target_suit)
    end

    if e.target_hand then
        parts[#parts + 1] =
            'Hand: '
            .. tostring(e.target_hand)
    end

    if type(e.stored_chips) == 'number'
    and e.stored_chips ~= 0 then
        parts[#parts + 1] =
            'Stored: +'
            .. fmt(e.stored_chips)
            .. ' Chips'
    end

    if type(e.stored_xchips) == 'number'
    and e.stored_xchips ~= 1
    and e.stored_xchips ~= 0 then
        parts[#parts + 1] =
            'Stored: X'
            .. fmt(e.stored_xchips)
            .. ' Chips'
    end

    if (slug == 'dorumon' or slug == 'dorugamon' or slug == 'dorugreymon' or slug == 'dorugoramon' or slug == 'alphamon_ouryuken') then
        parts[#parts + 1] = 'X-Antibodies used: ' .. tostring(x_used())
    end

    if slug == 'garudamon' and e.mode == 1 then
        parts[#parts + 1] = 'Bloodstone: 1 in 2 per Heart'
    elseif slug == 'raidramon' then
        parts[#parts + 1] = 'X1.25 Chips: 1 in 2 per matching card'
    end

    if type(e.active) == 'boolean' then
        parts[#parts + 1] = e.active and 'Active' or 'Inactive'
    end

    if type(e.sell_rounds) == 'number'
    and e.sell_rounds > 0 then
        parts[#parts + 1] =
            'Sell timer: '
            .. tostring(e.sell_rounds)
            .. ' rounds'
    end

    if type(e.suit_count) == 'number'
    and e.suit_count > 0 then
        parts[#parts + 1] =
            'Progress: '
            .. tostring(e.suit_count)
            .. '/7'
    end

    return table.concat(parts, ' | ')
end

local function care_text(card, e)
    local hunger_max = BM.get_hunger_max
        and BM.get_hunger_max()
        or 5

    local bond_max = BM.get_bond_max
        and BM.get_bond_max(card)
        or 5

    local text =
        'H '
        .. tostring(e.hunger or 1)
        .. '/'
        .. tostring(hunger_max)
        .. '  B '
        .. tostring(e.bond or 0)
        .. '/'
        .. tostring(bond_max)
        .. '  C '
        .. tostring(e.care_mistakes or 0)
        .. '/3'

    if e.permanently_disabled then
        text = text .. '  STARVED'
    end

    return text
end

local function render_values(card, out)
    local values = card.joker_display_values

    values.bm_chips_text =
        out.chips ~= 0
        and ((BM.big(out.chips) > BM.big(0) and '+' or '') .. fmt(out.chips) .. ' Chips  ')
        or ''

    values.bm_mult_text =
        out.mult ~= 0
        and ((BM.big(out.mult) > BM.big(0) and '+' or '') .. fmt(out.mult) .. ' Mult  ')
        or ''

    values.bm_xmult_text =
        out.xmult ~= 1
        and ('X' .. fmt(out.xmult) .. ' Mult  ')
        or ''

    values.bm_xchips_text =
        out.xchips ~= 1
        and ('X' .. fmt(out.xchips) .. ' Chips  ')
        or ''

    values.bm_emult_text =
        out.emult ~= 1
        and ('^' .. fmt(out.emult) .. ' Mult  ')
        or ''

    values.bm_emult_chips_text =
        out.emult_chips ~= 1
        and ('^' .. fmt(out.emult_chips) .. ' Chips  ')
        or ''

    values.bm_money_text =
        out.dollars ~= 0
        and ('$' .. fmt(out.dollars))
        or ''
end

local function calculate_display(slug, card)
    local e = safe_extra(card)
    local def = BM.joker_defs
        and BM.joker_defs[slug]
        or {}

    local x_form = is_x_form(card)

    local effect = display_effect_text(
        slug,
        card,
        def.effect or ''
    )

    local _, poker_hands, scoring_hand =
        current_hand()

    local out = output()

    apply_static_effect(
        effect,
        e,
        poker_hands,
        scoring_hand,
        out
    )

    apply_stored_values(
        slug,
        e,
        out,
        x_form
    )

    apply_per_card_effect(
        effect,
        e,
        scoring_hand,
        out
    )

    local special

    if x_form then
        special = SPECIAL_X[slug]
    else
        special = SPECIAL[slug]
    end

    if special then
        special(
            card,
            e,
            scoring_hand,
            out,
            poker_hands
        )
    end

    if e.permanently_disabled or card.debuff or (BM.is_tired and BM.is_tired(card)) then
        out = output()
    end
    render_values(card, out)

    card.joker_display_values.bm_detail =
        target_detail(e, slug)

    card.joker_display_values.bm_care =
        care_text(card, e)
end

local RETRIGGER = {}

local function joker_triggers(card)
    return JD.calculate_joker_triggers
        and JD.calculate_joker_triggers(card)
        or 1
end

RETRIGGER.parrotmon = function(c, hand, held, joker)
    return not held and jd_signal(c) and 2 * joker_triggers(joker) or 0
end
RETRIGGER.greatgrizzlymon = function(c, hand, held, joker)
    if held or not hand then return 0 end
    local rank = rank_of(c)
    if not rank then return 0 end
    for _, other in ipairs(hand) do
        if rank_of(other) == rank then
            return c == other and joker_triggers(joker) or 0
        end
    end
    return 0
end
RETRIGGER.callismon = RETRIGGER.greatgrizzlymon

RETRIGGER.chibomon = function(
    playing_card,
    scoring_hand,
    held_in_hand,
    joker_card
)
    if held_in_hand
    or not scoring_hand
    or #scoring_hand == 0 then
        return 0
    end

    return playing_card == scoring_hand[#scoring_hand]
        and joker_triggers(joker_card)
        or 0
end

RETRIGGER.demiveemon = function(
    playing_card,
    scoring_hand,
    held_in_hand,
    joker_card
)
    if held_in_hand
    or not scoring_hand
    or #scoring_hand == 0 then
        return 0
    end

    return playing_card == scoring_hand[1]
        and joker_triggers(joker_card)
        or 0
end

RETRIGGER.veemon = function(
    playing_card,
    scoring_hand,
    held_in_hand,
    joker_card
)
    if held_in_hand
    or not scoring_hand
    or #scoring_hand == 0 then
        return 0
    end

    return playing_card == scoring_hand[1]
        and 2 * joker_triggers(joker_card)
        or 0
end

RETRIGGER.exveemon = function(
    playing_card,
    scoring_hand,
    held_in_hand,
    joker_card
)
    if held_in_hand then
        return 0
    end

    return is_face(playing_card)
        and joker_triggers(joker_card)
        or 0
end

RETRIGGER.paildramon = function(
    playing_card,
    scoring_hand,
    held_in_hand,
    joker_card
)
    if held_in_hand then
        return 0
    end

    return (
        G.GAME
        and G.GAME.current_round
        and (G.GAME.current_round.hands_left or 0) == 0
    )
        and 2 * joker_triggers(joker_card)
        or 0
end

RETRIGGER.imperialdramon_dragon_mode = function(
    playing_card,
    scoring_hand,
    held_in_hand,
    joker_card
)
    return held_in_hand
        and joker_triggers(joker_card)
        or 0
end

RETRIGGER.imperialdramon_fighter_mode = function(
    playing_card,
    scoring_hand,
    held_in_hand,
    joker_card
)
    return not held_in_hand
        and 2 * joker_triggers(joker_card)
        or 0
end

local function rank_retrigger(ranks, repetitions)
    return function(
        playing_card,
        scoring_hand,
        held_in_hand,
        joker_card
    )
        if held_in_hand then
            return 0
        end

        for _, rank in ipairs(ranks) do
            if card_has_rank(
                playing_card,
                rank
            ) then
                return repetitions
                    * joker_triggers(joker_card)
            end
        end

        return 0
    end
end

RETRIGGER.leafmon = rank_retrigger({9}, 1)
RETRIGGER.minomon = rank_retrigger({7, 4}, 1)
RETRIGGER.wormmon = rank_retrigger({3, 4, 5}, 1)
RETRIGGER.stingmon = rank_retrigger({2, 3, 4, 5, 10}, 2)

RETRIGGER.dinobeemon = function(
    playing_card,
    scoring_hand,
    held_in_hand,
    joker_card
)
    if held_in_hand then
        return 0
    end

    return (
        G.GAME
        and G.GAME.current_round
        and (G.GAME.current_round.hands_played or 0) == 0
    )
        and joker_triggers(joker_card)
        or 0
end

local function enhanced(card)
    if BM.is_unenhanced then return not BM.is_unenhanced(card) end
    local center = card.config and card.config.center
    return center and center.key and center.key ~= 'c_base'
end

local function same_enhancement(a, b)
    local left = SMODS.get_enhancements and SMODS.get_enhancements(a) or {}
    local right = SMODS.get_enhancements and SMODS.get_enhancements(b) or {}
    for key in pairs(left) do
        if right[key] then return true end
    end
    if not SMODS.get_enhancements then
        return a.config and b.config and a.config.center == b.config.center
    end
    return false
end

RETRIGGER.ankiromon = function(c, hand, held, joker)
    return not held and c.seal == 'Red' and joker_triggers(joker) or 0
end

RETRIGGER.veedramon = function(c, hand, held, joker)
    if held or not hand or #hand == 0 then return 0 end
    return (c == hand[1] or c == hand[#hand]) and enhanced(c)
        and 2 * joker_triggers(joker) or 0
end

local function veedramon_retrigger(c, hand, held, joker)
    if held or not hand or not hand[1] or not enhanced(hand[1]) then return 0 end
    return same_enhancement(hand[1], c) and 2 * joker_triggers(joker) or 0
end

RETRIGGER.aeroveedramon = veedramon_retrigger
RETRIGGER.ultraforceveedramon = veedramon_retrigger
RETRIGGER.imperialdramon_paladin_mode = function(c, hand, held, joker)
    return (held and 1 or 2) * joker_triggers(joker)
end

local function x_joker_retrigger(other, joker)
    return other and other ~= joker and BM.is_digimon(other)
        and BM.has_x_antibody(other) and joker_triggers(joker) or 0
end

local JOKER_RETRIGGER = {
    grademon = function(other, joker)
        local i = BM.joker_index(joker)
        return i and i > 1 and other == G.jokers.cards[i - 1]
            and x_joker_retrigger(other, joker) or 0
    end,
    alphamon = x_joker_retrigger,
    alphamon_ouryuken = function(other, joker)
        if G.consumeables and #G.consumeables.cards > 0 then return 0 end
        return x_joker_retrigger(other, joker)
    end,
}

local BLUEPRINT = {}

BLUEPRINT.gekkomon = function(card)
    if not G.jokers then
        return nil
    end

    for i, joker in ipairs(G.jokers.cards or {}) do
        if joker == card then
            return G.jokers.cards[i + 1]
        end
    end
end

BLUEPRINT.troopmon = function(card)
    local first =
        G.jokers
        and G.jokers.cards
        and G.jokers.cards[1]

    if first ~= card then
        return first
    end
end

local function digitamamon_retrigger(
    triggered_card,
    joker_card
)
    local last =
        G.jokers
        and G.jokers.cards
        and G.jokers.cards[#G.jokers.cards]

    if triggered_card
    and triggered_card == last
    and triggered_card ~= joker_card then
        return 2 * joker_triggers(joker_card)
    end

    return 0
end

local function make_definition(slug)
    local definition = {
        text = {
            {
                ref_table = 'card.joker_display_values',
                ref_value = 'bm_chips_text',
                colour = G.C.CHIPS,
            },
            {
                ref_table = 'card.joker_display_values',
                ref_value = 'bm_mult_text',
                colour = G.C.MULT,
            },
            {
                ref_table = 'card.joker_display_values',
                ref_value = 'bm_xmult_text',
                colour = G.C.MULT,
            },
            {
                ref_table = 'card.joker_display_values',
                ref_value = 'bm_xchips_text',
                colour = G.C.CHIPS,
            },
            {
                ref_table = 'card.joker_display_values',
                ref_value = 'bm_emult_text',
                colour = G.C.PURPLE,
            },
            {
                ref_table = 'card.joker_display_values',
                ref_value = 'bm_emult_chips_text',
                colour = G.C.CHIPS,
            },
            {
                ref_table = 'card.joker_display_values',
                ref_value = 'bm_money_text',
                colour = G.C.GOLD,
            },
        },

        reminder_text = {
            {
                ref_table = 'card.joker_display_values',
                ref_value = 'bm_care',
                colour = G.C.UI.TEXT_INACTIVE,
                scale = 0.3,
            },
        },

        extra = {
            {
                {
                    ref_table = 'card.joker_display_values',
                    ref_value = 'bm_detail',
                },
            },
        },

        extra_config = {
            colour = G.C.UI.TEXT_INACTIVE,
            scale = 0.3,
        },

        calc_function = function(card)
            calculate_display(slug, card)
        end,
    }

    if RETRIGGER[slug] then
        definition.retrigger_function =
            RETRIGGER[slug]
    end

    if BLUEPRINT[slug] then
        definition.get_blueprint_joker =
            BLUEPRINT[slug]
    end

    if slug == 'digitamamon' then
        definition.retrigger_joker_function = digitamamon_retrigger
    elseif JOKER_RETRIGGER[slug] then
        definition.retrigger_joker_function = JOKER_RETRIGGER[slug]
    end

    return definition
end

for slug in pairs(BM.joker_defs or {}) do
    local key = BM.center_key(slug)

    if key then
        JD.Definitions[key] =
            make_definition(slug)
    end
end
