local BM = Balatromon
local atlas = 'Joker_2nd'

BM.register_digimon({
    slug = 'choromon',
    name = 'Choromon',
    stage = 'Fresh',
    evolves_to = 'Missimon, DemiMeramon',
    pos = {x = 2, y = 18},
    text = {
        '{C:chips}+3{} Chips for each {C:planet}Planet{} card',
        'used this run',
        '{C:inactive}(Currently {C:chips}+#4#{C:inactive} Chips){}',
    },
    dynamic_vars = function() return {3 * BM.total_planets_used()} end,
    inherit = {'{C:chips}+3{} Chips for each {C:planet}Planet{} card used this run', '{C:inactive}(Currently {C:chips}+#1#{C:inactive} Chips){}'},
    effect = '+3 Chips for each Planet card used this run'
})

BM.register_digimon({
    slug = 'mokumon',
    name = 'Mokumon',
    stage = 'Fresh',
    attribute = 'None',
    evolves_to = 'DemiMeramon',
    atlas = atlas,
    pos = {x = 1, y = 7},
    text = {
        'Create the {C:planet}Planet{} card of the first',
        'played poker hand of a {C:attention}Boss Blind{}',
        '{C:inactive}(Must have room){}',
    },
    effect = 'Create the Planet card of the first played poker hand of a Boss Blind'
})

BM.register_digimon({
    slug = 'demimeramon',
    name = 'DemiMeramon',
    stage = 'In-Training',
    attribute = 'None',
    evolves_to = 'Candlemon, Solarmon, Hagurumon',
    atlas = atlas,
    pos = {x = 2, y = 7},
    text = {
        'When a poker hand is upgraded to',
        'an {C:attention}even numbered level{}, upgrade it again',
    },
    inherit = {'When a poker hand is upgraded to', 'an {C:attention}even numbered level{}, upgrade it again'},
    effect = 'When a poker hand is upgraded to an even numbered level, upgrade it again'
})

BM.register_digimon({
    slug = 'candlemon',
    name = 'Candlemon',
    stage = 'Rookie',
    attribute = 'Data',
    evolves_to = 'Meramon',
    atlas = atlas,
    pos = {x = 3, y = 7},
    blueprint_compat = false,
    text = {
        'Create a random {C:planet}Planet{} card',
        'when a {C:planet}Planet{} card is used',
        '{C:inactive}(Once per round, must have room){}',
    },
    inherit = {'Create a random {C:planet}Planet{} card', 'when a {C:planet}Planet{} card is used', '{C:inactive}(Once per round, must have room){}'},
    effect = 'Create a random Planet card when a Planet card is used, once per round'
})

BM.register_digimon({
    slug = 'solarmon',
    name = 'Solarmon',
    stage = 'Rookie',
    evolves_to = 'Meramon, Flarerizamon',
    pos = {x = 4, y = 18},
    text = {
        '{C:mult}+4{} Mult for each unique {C:planet}Planet{} card',
        'used this run',
        '{C:inactive}(Currently {C:mult}+#4#{C:inactive} Mult){}',
    },
    dynamic_vars = function()
        return {
            4 * BM.unique_planets_used()
        }
    end,
    inherit = {'{C:mult}+4{} Mult for each unique {C:planet}Planet{} card used this run', '{C:inactive}(Currently {C:mult}+#1#{C:inactive} Mult){}'},
    effect = '+4 Mult for each unique Planet card used this run'
})

BM.register_digimon({
    slug = 'hagurumon',
    name = 'Hagurumon',
    stage = 'Rookie',
    evolves_to = 'Meramon, Flarerizamon, Hi-Commandramon',
    pos = {x = 5, y = 18},
    text = {
        'Earn {C:money}$1{} at end of round for each unique',
        '{C:planet}Planet{} card used this run',
        '{C:inactive}(Currently {C:money}$#4#{C:inactive}){}',
    },
    dynamic_vars = function()
        return {
            BM.unique_planets_used()
        }
    end,
    inherit = {'Earn {C:money}$1{} at end of round for each unique {C:planet}Planet{} card used this run', '{C:inactive}(Currently {C:money}$#1#{C:inactive}){}'},
    effect = '$1 at end of round for each unique Planet card used this run'
})

BM.register_digimon({
    slug = 'meramon',
    name = 'Meramon',
    stage = 'Champion',
    evolves_to = 'BlueMeramon, DeathMeramon',
    pos = {x = 6, y = 18},
    extra = {
        xmult = 1
    },
    text = {
        'Gains {X:mult,C:white}X0.1{} Mult whenever a',
        '{C:planet}Planet{} card is used',
        '{C:inactive}(Currently {X:mult,C:white}X#4#{C:inactive} Mult){}',
    },
    dynamic_vars = function(card, e)
        return {
            e.xmult or 1
        }
    end,
    effect = 'Gains X0.1 Mult whenever a Planet card is used'
})

BM.register_digimon({
    slug = 'flarerizamon',
    name = 'Flarerizamon',
    stage = 'Champion',
    evolves_to = '-',
    pos = {x = 7, y = 18},
    text = {
        'Apply the {C:attention}Solarmon{} or {C:attention}Hagurumon{}',
        'effect that is not inherited, upgraded to',
        '{C:mult}+7{} Mult or {C:money}$3{} per unique {C:planet}Planet{} used',
        'If neither is inherited, apply both normally',
        '{C:inactive}(Currently {C:mult}+#4#{C:inactive} Mult and {C:money}$#5#{C:inactive}){}',
    },
    dynamic_vars = function(card)
        local mult, money = BM.flarerizamon_rates(card)
        local count = BM.unique_planets_used()
        return {mult * count, money * count}
    end,
    effect = 'Apply the missing Solarmon or Hagurumon effect at +7 Mult or $3 per unique Planet card used; if neither inherited, apply both normally'
})

BM.register_digimon({
    slug = 'bluemeramon',
    name = 'BlueMeramon',
    stage = 'Ultimate',
    evolves_to = '-',
    pos = {x = 8, y = 18},
    extra = {
        xmult = 1
    },
    text = {
        'Gains {X:mult,C:white}X0.36{} Mult whenever a',
        '{C:planet}Planet{} card is used',
        '{C:inactive}(Currently {X:mult,C:white}X#4#{C:inactive} Mult){}',
        '{C:inactive}(Carries Meramon\'s Mult when Digivolving){}',
    },
    dynamic_vars = function(card, e)
        return {
            e.xmult or 1
        }
    end,
    effect = 'Gains X0.36 Mult whenever a Planet card is used and inherits Meramon current XMult'
})

BM.register_digimon({
    slug = 'lavogaritamon',
    name = 'Lavogaritamon',
    stage = 'Ultimate',
    evolves_to = 'HippoGryphonmon',
    pos = {x = 9, y = 18},
    text = {
        'Each played {C:attention}Wild Card{} draws',
        'an additional random card from the deck',
    },
    effect = 'Each played Wild Card draws an additional random card from the deck'
})


BM.register_digimon({
    slug = 'deathmeramon',
    name = 'DeathMeramon',
    stage = 'Ultimate',
    attribute = 'Data',
    evolves_to = 'Gankoomon',
    atlas = atlas,
    pos = {x = 4, y = 7},
    extra = {emult = 1, hand_upgrades = 0},
    text = {
        'Gain {X:mult,C:white}^0.01{} Mult every 2 times',
        'a poker hand is upgraded',
        '{C:inactive}(Currently {X:mult,C:white}^#4#{C:inactive} Mult, #5#/2 upgrades){}',
    },
    dynamic_vars = function(card, e) return {e.emult or 1, e.hand_upgrades or 0} end,
    effect = 'Gain ^0.01 Mult every 2 times a poker hand is upgraded'
})

BM.register_digimon({
    slug = 'gankoomon',
    name = 'Gankoomon',
    stage = 'Mega',
    attribute = 'Data',
    evolves_to = '-',
    atlas = atlas,
    pos = {x = 5, y = 7},
    extra = {emult = 1},
    text = {
        'Gain {X:mult,C:white}^0.02{} Mult every time',
        'a poker hand is upgraded',
        '{C:inactive}(Currently {X:mult,C:white}^#4#{C:inactive} Mult){}',
    },
    dynamic_vars = function(card, e) return {e.emult or 1} end,
    effect = 'Gain ^0.02 Mult every time a poker hand is upgraded'
})
