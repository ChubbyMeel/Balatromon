local BM = Balatromon
local atlas = 'Joker_2nd'

BM.register_digimon({
    slug = 'bommon',
    name = 'Bommon',
    stage = 'Fresh',
    attribute = 'None',
    evolves_to = 'Missimon',
    atlas = atlas,
    pos = {x = 7, y = 7},
    blueprint_compat = false,
    text = {'Sell this Digimon to make a random', 'other Digimon a {C:attention}D-Brigade{} Digimon'},
    effect = 'Sell to make one random Digimon D-Brigade'
})

BM.register_digimon({
    slug = 'missimon',
    name = 'Missimon',
    stage = 'In-Training',
    evolves_to = 'Commandramon, Troopmon',
    pos = {x = 3, y = 18},
    blueprint_compat = false,
    text = {
        '{C:attention}D-Brigade{} Digimon do not take up',
        '{C:attention}Joker{} slots',
    },
    inherit = {'{C:attention}D-Brigade{} Digimon do not take up {C:attention}Joker{} slots'},
    effect = 'D-Brigade Digimon ignore the Joker slot limit'
})

BM.register_digimon({
    slug = 'commandramon',
    name = 'Commandramon',
    stage = 'Rookie',
    attribute = 'Virus',
    evolves_to = 'Sealsdramon, Hi-Commandramon',
    atlas = atlas,
    pos = {x = 8, y = 7},
    text = {'{C:mult}+2{} Mult for every {C:attention}D-Brigade{}', 'Digimon owned', '{C:inactive}(Currently {C:mult}+#4#{C:inactive} Mult){}'},
    dynamic_vars = function() return {2 * BM.count_d_brigade()} end,
    inherit = {'{C:mult}+3{} Mult for every {C:attention}D-Brigade{} Digimon owned'},
    effect = '+2 Mult for every D-Brigade Digimon owned'
})

BM.register_digimon({
    slug = 'troopmon',
    name = 'Troopmon',
    stage = 'Rookie',
    attribute = 'Data',
    atlas = 'Joker',
    pos = {x = 5, y = 9},
    copy_target = true,
    text = {'Copies the leftmost {C:attention}D-Brigade{}', 'Digimon effect'},
    effect = 'Copies the leftmost D-Brigade Digimon effect'
})

BM.register_digimon({
    slug = 'sealsdramon',
    name = 'Sealsdramon',
    stage = 'Champion',
    attribute = 'Virus',
    evolves_to = 'Tankdramon',
    atlas = atlas,
    pos = {x = 9, y = 7},
    blueprint_compat = false,
    text = {'{C:attention}D-Brigade{} Digimon have a {C:green}1 in 2{}', 'chance to resist becoming hungry'},
    inherit = {'{C:attention}D-Brigade{} Digimon have a {C:green}1 in 2{} chance to resist becoming hungry'},
    effect = 'D-Brigade Digimon have a 1 in 2 chance to resist becoming hungry'
})

BM.register_digimon({
    slug = 'hi_commandramon',
    name = 'Hi-Commandramon',
    stage = 'Champion',
    attribute = 'Virus',
    evolves_to = 'Tankdramon, Cargodramon',
    atlas = atlas,
    pos = {x = 0, y = 8},
    text = {'{C:chips}+5{} Chips for every {C:attention}D-Brigade{}', 'Digimon owned', '{C:inactive}(Currently {C:chips}+#4#{C:inactive} Chips){}'},
    dynamic_vars = function() return {5 * BM.count_d_brigade()} end,
    inherit = {'{C:chips}+10{} Chips for every {C:attention}D-Brigade{} Digimon owned'},
    effect = '+5 Chips for every D-Brigade Digimon owned'
})

BM.register_digimon({
    slug = 'cargodramon',
    name = 'Cargodramon',
    stage = 'Ultimate',
    attribute = 'Virus',
    evolves_to = 'Brigadramon',
    atlas = atlas,
    pos = {x = 1, y = 8},
    text = {'Each other {C:attention}D-Brigade{} Digimon', 'adds {X:mult,C:white}X0.25{} Mult to a shared', 'multiplier when scored', '{C:inactive}(Starts at X1, adds instead of multiplying){}'},
    effect = 'Each other D-Brigade Digimon adds X0.25 Mult to a shared multiplier when scored'
})

BM.register_digimon({
    slug = 'tankdramon',
    name = 'Tankdramon',
    stage = 'Ultimate',
    attribute = 'Virus',
    evolves_to = 'Darkdramon',
    atlas = atlas,
    pos = {x = 2, y = 8},
    blueprint_compat = false,
    text = {'Each {C:attention}D-Brigade{} Digimon has a', '{C:green}1 in 10{} chance to create a random', '{C:attention}Food{} at the end of the round', '{C:inactive}(Must have room){}'},
    effect = 'Each D-Brigade Digimon has a 1 in 10 chance to create a random Food at end of round'
})

BM.register_digimon({
    slug = 'brigadramon',
    name = 'Brigadramon',
    stage = 'Mega',
    attribute = 'Virus',
    evolves_to = 'Chaosmon',
    atlas = atlas,
    pos = {x = 3, y = 8},
    text = {'Each other {C:attention}D-Brigade{} Digimon', 'adds {X:mult,C:white}X0.5{} Mult to a shared', 'multiplier when scored', '{C:inactive}(Starts at X1, adds instead of multiplying){}'},
    inherit = {'Each other {C:attention}D-Brigade{} Digimon', 'adds {X:mult,C:white}X0.75{} Mult to a shared', 'multiplier when scored', '{C:inactive}(Starts at X1, adds instead of multiplying){}'},
    effect = 'Each other D-Brigade Digimon adds X0.5 Mult to a shared multiplier when scored'
})

BM.register_digimon({
    slug = 'darkdramon',
    name = 'Darkdramon',
    stage = 'Mega',
    attribute = 'Virus',
    evolves_to = 'Chaosmon',
    atlas = atlas,
    pos = {x = 4, y = 8},
    extra = {xmult = 1},
    text = {'When bought or Digivolved to, consume', 'all other {C:attention}D-Brigade{} Digimon and gain', '{X:mult,C:white}X1{} Mult for each consumed', '{C:inactive}(Currently {X:mult,C:white}X#4#{C:inactive} Mult){}'},
    dynamic_vars = function(card, e) return {e.xmult or 1} end,
    inherit = {'{X:mult,C:white}X#1#{} Mult'},
    effect = 'Consume all other D-Brigade Digimon when acquired and gain X1 Mult per Digimon consumed'
})

BM.register_digimon({
    slug = 'chaosmon',
    name = 'Chaosmon',
    stage = 'Beyond',
    attribute = 'Vaccine',
    atlas = atlas,
    pos = {x = 5, y = 8},
    blueprint_compat = false,
    text = {'Create a random {C:attention}D-Brigade{}', 'Digimon below {C:attention}Mega{}', 'at the end of the round', '{C:inactive}(Must have room){}'},
    effect = 'Create a random D-Brigade Digimon below Mega at end of round'
})
