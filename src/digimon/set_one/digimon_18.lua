local BM = Balatromon

BM.register_digimon({
    slug = 'aoibotamamon',
    name = 'AoiBotamamon',
    stage = 'Fresh',
    evolves_to = 'Wanyamon',
    pos = {x = 2, y = 17},
    text = {
        'Gives {C:mult}+1{} Mult for each distinct',
        'rank played',
    },
    effect = 'Gives +1 Mult per distinct rank played'
})

BM.register_digimon({
    slug = 'wanyamon',
    name = 'Wanyamon',
    stage = 'In-Training',
    evolves_to = 'Bearmon',
    pos = {x = 3, y = 17},
    text = {
        'Gives {C:mult}+2{} Mult for each distinct',
        'rank played',
    },
    effect = 'Gives +2 Mult per distinct rank played'
})

BM.register_digimon({
    slug = 'bearmon',
    name = 'Bearmon',
    stage = 'Rookie',
    evolves_to = 'Grizzlymon, Garurumon, Leomon, MadLeomon',
    pos = {x = 4, y = 17},
    text = {
        'Each played card gives {C:mult}Mult{} equal to the',
        'sum of its rank differences from scoring cards to its left',
    },
    effect = 'Each played card gives Mult equal to the sum of its rank differences from scoring cards to its left'
})

BM.register_digimon({
    slug = 'grizzlymon',
    name = 'Grizzlymon',
    stage = 'Champion',
    evolves_to = 'GreatGrizzlymon, LoaderLeomon',
    pos = {x = 5, y = 17},
    extra = {xchips = 1},
    digimon_tooltips = {'bearmon'},
    dynamic_vars = function(card, e)
        local sum = card and BM.ensure_target(card, 'target_sum', {4, 5, 6, 7, 8, 9, 10}, 'grizzly_sum') or e.target_sum
        return {sum or '?', e.xchips or 1}
    end,
    text = {
        'If 2 played ranks add up to {C:attention}#4#{},',
        'gain {X:chips,C:white}X0.5{} Chips',
        '{C:inactive}(Currently {X:chips,C:white}X#5#{C:inactive} Chips){}',
        'Also applies {C:attention}Bearmon{}',
    },
    effect = 'If two played ranks sum to a target (4-10), gain X0.5 Chips. Applies Bearmon'
})

BM.register_digimon({
    slug = 'greatgrizzlymon',
    name = 'GreatGrizzlymon',
    stage = 'Ultimate',
    evolves_to = 'Callismon',
    pos = {x = 6, y = 17},
    extra = {xchips = 1},
    digimon_tooltips = {'grizzlymon'},
    text = {
        'Retrigger the first scored card of each rank',
        'Also applies {C:attention}Grizzlymon{}',
    },
    effect = 'Retrigger the first scored card of each rank; applies Grizzlymon'
})

BM.register_digimon({
    slug = 'callismon',
    name = 'Callismon',
    stage = 'Mega',
    evolves_to = '-',
    pos = {x = 7, y = 17},
    extra = {xchips = 1},
    digimon_tooltips = {'greatgrizzlymon'},
    text = {
        'After scoring, rescore the hand repeatedly,',
        'removing the last card each time until one remains',
        'Also applies {C:attention}GreatGrizzlymon{}',
    },
    effect = 'Rescore the hand repeatedly while omitting the last card; applies GreatGrizzlymon'
})

