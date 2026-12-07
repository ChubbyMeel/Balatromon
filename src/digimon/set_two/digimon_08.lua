local BM = Balatromon
local atlas = 'Joker_2nd'

BM.register_digimon({
    slug = 'gemmon',
    name = 'Gemmon',
    stage = 'Rookie',
    attribute = 'Vaccine',
    evolves_to = 'Liskmon',
    atlas = atlas,
    pos = {x = 7, y = 6},
    blueprint_compat = false,
    text = {
        'When sold, consume the {C:attention}Rookie{},',
        '{C:attention}In-Training{} or {C:attention}Fresh{} Digimon to the right',
        'and grant its inherited effect to the left Digimon',
        '{C:inactive}(Thrash an inherited effect of the same stage if present){}'
    },
    effect = 'When sold, consume the Rookie or below Digimon to the right to replace a same-stage inherited effect on the Digimon to the left'
})

BM.register_digimon({
    slug = 'liskmon',
    name = 'Liskmon',
    stage = 'Champion',
    attribute = 'Vaccine',
    evolves_to = 'Reptilimon',
    atlas = atlas,
    pos = {x = 8, y = 6},
    blueprint_compat = false,
    text = {
        'When sold, consume the {C:attention}Champion{} or',
        'below Digimon to the right and grant its',
        'inherited effect to the Digimon to the left',
        '{C:inactive}(Thrash a Champion inherited effect if present){}'
    },
    effect = 'When sold, consume a Champion or below Digimon to the right to replace a Champion inherited effect on the Digimon to the left'
})

BM.register_digimon({
    slug = 'reptilimon',
    name = 'Reptilimon',
    stage = 'Ultimate',
    attribute = 'Vaccine',
    evolves_to = 'Rubeusdramon',
    atlas = atlas,
    pos = {x = 9, y = 6},
    blueprint_compat = false,
    text = {
        'When sold, consume the {C:attention}Ultimate{} or',
        'below Digimon to the right and grant its',
        'inherited effect to the Digimon to the left',
        '{C:inactive}(Thrash an Ultimate inherited effect if present){}'
    },
    effect = 'When sold, consume an Ultimate or below Digimon to the right to replace an Ultimate inherited effect on the Digimon to the left'
})

BM.register_digimon({
    slug = 'rubeusdramon',
    name = 'Rubeusdramon',
    stage = 'Mega',
    attribute = 'Vaccine',
    atlas = atlas,
    pos = {x = 0, y = 7},
    blueprint_compat = false,
    text = {
        'When sold, grant a random additional',
        '{C:attention}inherited effect{} to the Digimon to the left'
    },
    effect = 'Grant a random additional inherited effect to the Digimon to the left when sold'
})
