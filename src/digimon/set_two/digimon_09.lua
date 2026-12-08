local BM = Balatromon

BM.register_digimon({
    slug = 'missimon',
    name = 'Missimon',
    stage = 'In-Training',
    evolves_to = 'Commandramon',
    pos = {x = 3, y = 18},
    blueprint_compat = false,
    text = {
        '{C:attention}D-Brigade{} Digimon do not take up',
        '{C:attention}Joker{} slots',
    },
    inherit = {'{C:attention}D-Brigade{} Digimon do not take up {C:attention}Joker{} slots'},
    effect = 'D-Brigade Digimon ignore the Joker slot limit'
})
