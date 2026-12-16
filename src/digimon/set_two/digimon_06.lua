local BM = Balatromon
local atlas = 'Joker_2nd'

BM.register_digimon({
    slug = 'fusamon',
    name = 'Fusamon',
    stage = 'Fresh',
    evolves_to = 'Bowmon',
    atlas = atlas,
    pos = {x = 1, y = 4},
    natural_x = true,
    extra = {mult = 0},
    text = {
        'Gain {C:mult}+2{} to {C:mult}+3{} Mult when a',
        '{C:tarot}Tarot{} card is used',
        'Resets at end of round',
        '{C:inactive}(Currently {C:mult}+#4#{} {C:inactive}Mult){}'
    },
    dynamic_vars = function(card, e)
        return {tonumber(string.format('%.2f', e.mult or 0))}
    end,
    inherit = {'Keep {C:attention}1/8{} of accumulated', '{C:mult}+Mult{} or {X:mult,C:white}XMult{} gains after reset'},
    effect = 'Gain +2 to +3 Mult when a Tarot is used. Reset at end of round'
})

BM.register_digimon({
    slug = 'bowmon',
    name = 'Bowmon',
    stage = 'In-Training',
    evolves_to = 'Loogamon',
    atlas = atlas,
    pos = {x = 2, y = 4},
    natural_x = true,
    extra = {mult = 0, rounds = 0},
    text = {
        'Gain {C:mult}+3{} to {C:mult}+5{} Mult when a',
        '{C:tarot}Tarot{} or {C:attention}Digi Item{} is used',
        'Resets every {C:attention}2{} rounds',
        '{C:inactive}(Currently {C:mult}+#4#{} {C:inactive}Mult){}'
    },
    dynamic_vars = function(card, e)
        return {tonumber(string.format('%.2f', e.mult or 0))}
    end,
    inherit = {'Keep {C:attention}1/8{} of accumulated', '{C:mult}+Mult{} or {X:mult,C:white}XMult{} gains after reset'},
    effect = 'Gain +3 to +5 Mult when a Tarot or Digi Item is used. Reset every 2 rounds'
})

BM.register_digimon({
    slug = 'loogamon',
    name = 'Loogamon',
    stage = 'Rookie',
    evolves_to = 'Loogarmon',
    atlas = atlas,
    pos = {x = 3, y = 4},
    natural_x = true,
    extra = {mult = 0},
    text = {
        'Gain {C:mult}+6{} to {C:mult}+10{} Mult when',
        'a {C:attention}consumable{} is used',
        'Resets after defeating a {C:attention}Boss Blind{}',
        '{C:inactive}(Currently {C:mult}+#4#{} {C:inactive}Mult){}'
    },
    dynamic_vars = function(card, e)
        return {tonumber(string.format('%.2f', e.mult or 0))}
    end,
    inherit = {'Keep {C:attention}1/8{} of accumulated', '{C:mult}+Mult{} or {X:mult,C:white}XMult{} gains after reset'},
    effect = 'Gain +6 to +10 Mult when a consumable is used. Reset after defeating a Boss Blind'
})

BM.register_digimon({
    slug = 'loogarmon',
    name = 'Loogarmon',
    stage = 'Champion',
    evolves_to = 'Soloogarmon, Helloogarmon',
    atlas = atlas,
    pos = {x = 4, y = 4},
    natural_x = true,
    extra = {mult = 0},
    text = {
        'Gain {C:mult}+20{} Mult when a',
        '{C:attention}consumable{} is sold or used',
        'Resets at end of round',
        '{C:inactive}(Currently {C:mult}+#4#{} {C:inactive}Mult){}'
    },
    dynamic_vars = function(card, e)
        return {tonumber(string.format('%.2f', e.mult or 0))}
    end,
    inherit = {'Keep {C:attention}1/8{} of accumulated', '{C:mult}+Mult{} or {X:mult,C:white}XMult{} gains after reset'},
    effect = 'Gain +20 Mult when a consumable is sold or used. Reset at end of round'
})

BM.register_digimon({
    slug = 'soloogarmon',
    name = 'Soloogarmon',
    stage = 'Ultimate',
    evolves_to = 'FenrirLoogamon',
    atlas = atlas,
    pos = {x = 5, y = 4},
    natural_x = true,
    extra = {solo_xmult = 1},
    text = {
        'Gain {X:mult,C:white}X0.25{} Mult when a',
        '{C:attention}consumable{} is used',
        'Resets after defeating a {C:attention}Boss Blind{}',
        '{C:inactive}(Currently {X:mult,C:white}X#4#{} {C:inactive}Mult){}'
    },
    dynamic_vars = function(card, e)
        return {string.format('%.2f', e.solo_xmult or 1)}
    end,
    inherit = {'Keep {C:attention}1/8{} of accumulated', '{C:mult}+Mult{} or {X:mult,C:white}XMult{} gains after reset'},
    effect = 'Gain X0.25 Mult when a consumable is used. Reset after defeating a Boss Blind'
})

BM.register_digimon({
    slug = 'helloogarmon',
    name = 'Helloogarmon',
    stage = 'Ultimate',
    evolves_to = 'FenrirLoogamon',
    atlas = atlas,
    pos = {x = 6, y = 4},
    natural_x = true,
    extra = {hello_xmult = 1},
    text = {
        'Gain {X:mult,C:white}X0.75{} Mult when',
        'any {C:attention}card{} is sold',
        'Resets after defeating a {C:attention}Boss Blind{}',
        '{C:inactive}(Currently {X:mult,C:white}X#4#{} {C:inactive}Mult){}'
    },
    dynamic_vars = function(card, e)
        return {string.format('%.2f', e.hello_xmult or 1)}
    end,
    inherit = {'Keep {C:attention}1/8{} of accumulated', '{C:mult}+Mult{} or {X:mult,C:white}XMult{} gains after reset'},
    effect = 'Gain X0.75 Mult when any card is sold. Reset after defeating a Boss Blind'
})

BM.register_digimon({
    slug = 'fenrirloogamon',
    name = 'FenrirLoogamon',
    stage = 'Mega',
    evolves_to = 'FenrirLoogamon Takemikazuchi',
    atlas = atlas,
    pos = {x = 7, y = 4},
    natural_x = true,
    extra = {solo_xmult = 1, hello_xmult = 1},
    digimon_tooltips = {'soloogarmon', 'helloogarmon'},
    text = {
        'Applies {C:attention}Soloogarmon{} and',
        '{C:attention}Helloogarmon{} effects'
    },
    inherit = {'Applies {C:attention}Soloogarmon{} and', '{C:attention}Helloogarmon{} effects', '{C:inactive}(Currently {X:mult,C:white}X#1#{} {C:inactive}and {X:mult,C:white}X#2#{}{C:inactive}){}'},
    effect = 'Apply Soloogarmon and Helloogarmon'
})

BM.register_digimon({
    slug = 'fenrirloogamon_takemikazuchi',
    name = 'FenrirLoogamon Takemikazuchi',
    stage = 'Beyond',
    evolves_to = '-',
    atlas = atlas,
    pos = {x = 6, y = 6},
    natural_x = true,
    extra = {emult = 1, echips = 1},
    text = {
        'Gain {C:mult}^0.15{} Mult when a consumable is used',
        'Gain {C:chips}^0.1{} Chips when a consumable is sold',
        'Resets every {C:attention}2{} Antes',
        '{C:inactive}(Currently {C:mult}^#4#{} Mult, {C:chips}^#5#{} Chips){}'
    },
    dynamic_vars = function(card, e)
        return {string.format('%.2f', e.emult or 1), string.format('%.2f', e.echips or 1)}
    end,
    effect = 'Gain ^0.15 Mult from consumable use and ^0.1 Chips from consumable sales, reset every 2 Antes'
})
