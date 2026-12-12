local BM = Balatromon
local atlas = 'Joker_2nd'

BM.register_digimon({
    slug = 'nyokimon',
    name = 'Nyokimon',
    stage = 'Fresh',
    attribute = 'None',
    evolves_to = 'Yokomon',
    atlas = atlas,
    pos = {x = 2, y = 9},
    blueprint_compat = false,
    text = {'Sell during a Blind to copy a random', 'card in your hand with a random', '{C:attention}Signal{} or {C:attention}Wild{} enhancement'},
    effect = 'Sell during a Blind to copy a random held card with a Signal or Wild enhancement'
})

BM.register_digimon({
    slug = 'yokomon',
    name = 'Yokomon',
    stage = 'In-Training',
    attribute = 'None',
    evolves_to = 'Vorvomon, Biyomon',
    atlas = atlas,
    pos = {x = 3, y = 9},
    blueprint_compat = false,
    text = {'If a {C:attention}Signal Card{} draws a', '{C:attention}Wild Card{}, it triggers again'},
    inherit = {'If a {C:attention}Signal Card{} draws a', '{C:attention}Wild Card{}, it triggers again'},
    effect = 'If a Signal Card draws a Wild Card, it triggers again'
})

BM.register_digimon({
    slug = 'vorvomon',
    name = 'Vorvomon',
    stage = 'Rookie',
    attribute = 'Virus',
    evolves_to = 'Lavorvomon',
    atlas = atlas,
    pos = {x = 4, y = 9},
    text = {'Scoring cards of {V:1}#4#{}', 'give {C:mult}+4{} Mult'},
    dynamic_vars = function(card, e)
        local suit = card and card.area and (card.area == G.jokers or card.area == G.shop_jokers or card.area == G.pack_cards) and BM.vorvomon_suit(card, e) or e.target_suit or 'Suit'
        return {suit, colours = {G.C.SUITS[suit] or G.C.FILTER}}
    end,
    inherit = {'Scoring cards of {C:attention}#1#{}', 'give {C:mult}+4{} Mult'},
    effect = 'Scoring cards of a fixed suit give +4 Mult'
})

BM.register_digimon({
    slug = 'lavorvomon',
    name = 'Lavorvomon',
    stage = 'Champion',
    attribute = 'Virus',
    evolves_to = 'Lavogaritamon',
    atlas = atlas,
    pos = {x = 5, y = 9},
    blueprint_compat = false,
    text = {'If played hand is a {C:attention}Pair{},', '{C:green}#4# in #5#{} chance to destroy one', 'scoring card and turn the other Wild'},
    dynamic_vars = function(card)
        local n, d = SMODS.get_probability_vars(card, 1, 2, 'lavorvomon_pair')
        return {n, d}
    end,
    inherit = {'Each scoring card has a {C:green}1 in X{}', 'chance to become {C:attention}Wild{}', '{C:inactive}(X = number of cards played){}'},
    effect = 'If played hand is a Pair, 1 in 2 chance to destroy one scoring card and turn the other Wild'
})

BM.register_digimon({
    slug = 'lavogaritamon',
    name = 'Lavogaritamon',
    stage = 'Ultimate',
    evolves_to = 'Volcanicdramon, HippoGryphonmon',
    pos = {x = 9, y = 18},
    joker_tooltips = {'j_bloodstone', 'j_rough_gem', 'j_onyx_agate', 'j_arrowhead'},
    text = {
        'Each scoring {C:attention}Wild Card{} activates',
        'one random effect of {C:attention}Bloodstone,{}',
        '{C:attention}Rough Gem, Onyx Agate{} or {C:attention}Arrowhead{}',
    },
    inherit = {'Each played {C:attention}Wild Card{} draws', 'an additional random card from the deck'},
    effect = 'Each scoring Wild Card activates one random Bloodstone, Rough Gem, Onyx Agate or Arrowhead effect'
})

BM.register_digimon({
    slug = 'volcanicdramon',
    name = 'Volcanicdramon',
    stage = 'Mega',
    attribute = 'Virus',
    atlas = atlas,
    pos = {x = 6, y = 9},
    text = {'Scoring cards of {V:1}#4#{}', 'give {X:mult,C:white}X2{} Mult', '{C:inactive}(Suit changes at end of round){}'},
    dynamic_vars = function(card, e)
        local suit = card and card.area and (card.area == G.jokers or card.area == G.shop_jokers or card.area == G.pack_cards) and BM.ensure_target(card, 'target_suit', BM.SUITS, 'volcanicdramon_suit') or e.target_suit or 'Suit'
        return {suit, colours = {G.C.SUITS[suit] or G.C.FILTER}}
    end,
    effect = 'Scoring cards of selected suit give X2 Mult; suit changes at end of round'
})
