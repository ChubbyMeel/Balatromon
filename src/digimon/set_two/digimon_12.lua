local BM = Balatromon
local atlas = 'Joker_2nd'

BM.register_digimon({
    slug = 'celestiamon',
    name = 'Celestiamon',
    stage = 'Fresh',
    attribute = 'None',
    evolves_to = 'Sunmon, Moonmon',
    atlas = atlas,
    pos = {x = 7, y = 9},
    extra = {chips = 0, mult = 0},
    text = {'Gain {C:chips}+7{} Chips whenever a', '{C:attention}Celestial Pack{} is skipped', 'Gain {C:mult}+1{} Mult whenever an', '{C:attention}Arcana Pack{} is skipped', '{C:inactive}(Currently {C:chips}+#4#{} {C:inactive}Chips and {C:mult}+#5#{} {C:inactive}Mult){}'},
    dynamic_vars = function(card, e) return {e.chips or 0, e.mult or 0} end,
    inherit = {'{C:mult}+#1#{} Mult and {C:chips}+#2#{} Chips'},
    effect = 'Gain +7 Chips per Celestial Pack skipped and +1 Mult per Arcana Pack skipped'
})

BM.register_digimon({
    slug = 'sunmon',
    name = 'Sunmon',
    stage = 'In-Training',
    attribute = 'None',
    evolves_to = 'Coronamon',
    atlas = atlas,
    pos = {x = 8, y = 9},
    extra = {mult = 0},
    text = {'Gain {C:mult}+3{} Mult whenever', 'an {C:attention}Arcana Pack{} is skipped', '{C:inactive}(Currently {C:mult}+#4#{} {C:inactive}Mult){}'},
    dynamic_vars = function(card, e) return {e.mult or 0} end,
    inherit = {'{C:attention}Arcana Packs{} cost {C:money}$1{} less'},
    effect = 'Gain +3 Mult whenever an Arcana Pack is skipped'
})

BM.register_digimon({
    slug = 'moonmon',
    name = 'Moonmon',
    stage = 'In-Training',
    attribute = 'None',
    evolves_to = 'Lunamon',
    atlas = atlas,
    pos = {x = 9, y = 9},
    extra = {chips = 0},
    text = {'Gain {C:chips}+9{} Chips whenever', 'a {C:attention}Celestial Pack{} is skipped', '{C:inactive}(Currently {C:chips}+#4#{} {C:inactive}Chips){}'},
    dynamic_vars = function(card, e) return {e.chips or 0} end,
    inherit = {'{C:attention}Celestial Packs{} cost {C:money}$1{} less'},
    effect = 'Gain +9 Chips whenever a Celestial Pack is skipped'
})

BM.register_digimon({
    slug = 'coronamon',
    name = 'Coronamon',
    stage = 'Rookie',
    attribute = 'Vaccine',
    evolves_to = 'Firamon',
    atlas = atlas,
    pos = {x = 0, y = 10},
    extra = {mult = 0},
    text = {'Gain {C:mult}+4{} Mult whenever', 'a {C:attention}Booster Pack{} is skipped', '{C:inactive}(Currently {C:mult}+#4#{} {C:inactive}Mult){}'},
    dynamic_vars = function(card, e) return {e.mult or 0} end,
    inherit = {'Gain {C:mult}+4{} Mult whenever', 'a {C:attention}Booster Pack{} is skipped', '{C:inactive}(Currently {C:mult}+#1#{} {C:inactive}Mult){}'},
    effect = 'Gain +4 Mult whenever a Booster Pack is skipped'
})

BM.register_digimon({
    slug = 'lunamon',
    name = 'Lunamon',
    stage = 'Rookie',
    attribute = 'Data',
    evolves_to = 'Lekismon',
    atlas = atlas,
    pos = {x = 1, y = 10},
    extra = {chips = 0},
    text = {'Gain {C:chips}+12{} Chips whenever', 'a {C:attention}Booster Pack{} is skipped', '{C:inactive}(Currently {C:chips}+#4#{} {C:inactive}Chips){}'},
    dynamic_vars = function(card, e) return {e.chips or 0} end,
    effect = 'Gain +12 Chips whenever a Booster Pack is skipped'
})

BM.register_digimon({
    slug = 'firamon',
    name = 'Firamon',
    stage = 'Champion',
    attribute = 'Vaccine',
    evolves_to = 'Flaremon',
    atlas = atlas,
    pos = {x = 2, y = 10},
    extra = {xmult = 1},
    text = {'Gain {X:mult,C:white}X0.01{} Mult whenever', 'a {C:attention}Booster Pack{} is skipped', '{C:inactive}(Currently {X:mult,C:white}X#4#{} {C:inactive}Mult){}'},
    dynamic_vars = function(card, e) return {string.format('%.2f', e.xmult or 1)} end,
    effect = 'Gain X0.01 Mult whenever a Booster Pack is skipped'
})

BM.register_digimon({
    slug = 'lekismon',
    name = 'Lekismon',
    stage = 'Champion',
    attribute = 'Data',
    evolves_to = 'Crescemon',
    atlas = atlas,
    pos = {x = 3, y = 10},
    extra = {chips = 0},
    text = {'Gain {C:chips}+18{} Chips whenever', 'a {C:attention}Booster Pack{} is opened', '{C:inactive}(Currently {C:chips}+#4#{} {C:inactive}Chips){}'},
    dynamic_vars = function(card, e) return {e.chips or 0} end,
    effect = 'Gain +18 Chips whenever a Booster Pack is opened'
})

BM.register_digimon({
    slug = 'flaremon',
    name = 'Flaremon',
    stage = 'Ultimate',
    attribute = 'Vaccine',
    evolves_to = 'Apollomon',
    atlas = atlas,
    pos = {x = 4, y = 10},
    extra = {xmult = 1},
    text = {'Gain {X:mult,C:white}X0.04{} Mult whenever', 'a {C:attention}Booster Pack{} is skipped', '{C:inactive}(Currently {X:mult,C:white}X#4#{} {C:inactive}Mult){}'},
    dynamic_vars = function(card, e) return {string.format('%.2f', e.xmult or 1)} end,
    effect = 'Gain X0.04 Mult whenever a Booster Pack is skipped'
})

BM.register_digimon({
    slug = 'crescemon',
    name = 'Crescemon',
    stage = 'Ultimate',
    attribute = 'Data',
    evolves_to = 'Dianamon',
    atlas = atlas,
    pos = {x = 5, y = 10},
    extra = {chips = 0},
    text = {'Gain {C:chips}+30{} Chips whenever', 'a {C:attention}Booster Pack{} is opened', '{C:inactive}(Currently {C:chips}+#4#{} {C:inactive}Chips){}'},
    dynamic_vars = function(card, e) return {e.chips or 0} end,
    inherit = {'Gain {C:chips}+30{} Chips whenever', 'a {C:attention}Booster Pack{} is opened', '{C:inactive}(Currently {C:chips}+#1#{} {C:inactive}Chips){}'},
    effect = 'Gain +30 Chips whenever a Booster Pack is opened'
})

BM.register_digimon({
    slug = 'apollomon',
    name = 'Apollomon',
    stage = 'Mega',
    attribute = 'Vaccine',
    evolves_to = 'GraceNovamon',
    atlas = atlas,
    pos = {x = 6, y = 10},
    extra = {xmult = 1},
    text = {'Gain {X:mult,C:white}X0.1{} Mult whenever', 'a {C:attention}Booster Pack{} is skipped', '{C:inactive}(Currently {X:mult,C:white}X#4#{} {C:inactive}Mult){}'},
    dynamic_vars = function(card, e) return {string.format('%.2f', e.xmult or 1)} end,
    inherit = {'Gain {X:mult,C:white}X0.08{} Mult whenever', 'a {C:attention}Booster Pack{} is opened', '{C:inactive}(Currently {X:mult,C:white}X#1#{} {C:inactive}Mult){}'},
    effect = 'Gain X0.1 Mult whenever a Booster Pack is skipped'
})

BM.register_digimon({
    slug = 'dianamon',
    name = 'Dianamon',
    stage = 'Mega',
    attribute = 'Data',
    evolves_to = 'GraceNovamon',
    atlas = atlas,
    pos = {x = 7, y = 10},
    extra = {xchips = 1},
    text = {'Gain {X:chips,C:white}X0.08{} Chips whenever', 'a {C:attention}Booster Pack{} is opened', '{C:inactive}(Currently {X:chips,C:white}X#4#{} {C:inactive}Chips){}'},
    dynamic_vars = function(card, e) return {string.format('%.2f', e.xchips or 1)} end,
    effect = 'Gain X0.08 Chips whenever a Booster Pack is opened'
})

BM.register_digimon({
    slug = 'gracenovamon',
    name = 'GraceNovamon',
    stage = 'Beyond',
    attribute = 'Vaccine',
    atlas = atlas,
    pos = {x = 8, y = 10},
    extra = {emult = 1, xchips = 1},
    text = {'Gain {X:mult,C:white}^0.01{} Mult and', '{X:chips,C:white}X0.1{} Chips whenever', 'a {C:attention}Booster Pack{} is opened', '{C:inactive}(Currently {X:mult,C:white}^#4#{} {C:inactive}Mult and', '{X:chips,C:white}X#5#{} {C:inactive}Chips){}'},
    dynamic_vars = function(card, e) return {string.format('%.2f', e.emult or 1), string.format('%.2f', e.xchips or 1)} end,
    effect = 'Gain ^0.01 Mult and X0.1 Chips whenever a Booster Pack is opened'
})
