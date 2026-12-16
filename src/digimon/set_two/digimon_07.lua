local BM = Balatromon
local atlas = 'Joker_2nd'

BM.register_digimon({
    slug = 'dokimon',
    glitch = true,
    name = 'Dokimon',
    stage = 'Fresh',
    evolves_to = 'Bibimon',
    atlas = atlas,
    pos = {x = 8, y = 4},
    extra = {min_chips = 4, max_chips = 40},
    text = {},
    effect = '+4 to +40 Chips'
})

BM.register_digimon({
    slug = 'bibimon',
    name = 'Bibimon',
    stage = 'In-Training',
    evolves_to = 'Pulsemon',
    atlas = atlas,
    pos = {x = 9, y = 4},
    extra = {chips = 0},
    text = {
        'Gain {C:chips}+2{} Chips for each card scored',
        'in a {C:attention}High Card{} hand this run',
        '{C:inactive}(Currently {C:chips}+#4#{} {C:inactive}Chips){}'
    },
    dynamic_vars = function(card, e)
        return {e.chips or 0}
    end,
    effect = 'Gain +2 Chips for each scored High Card this run'
})

BM.register_digimon({
    slug = 'pulsemon',
    inherit = {'Gives {C:chips}+#1#{} Chips', '{C:inactive}(Triple the most-played hand at Digivolution){}'},
    name = 'Pulsemon',
    stage = 'Rookie',
    evolves_to = 'Runnermon, Bulkmon, Exermon, Namakemon',
    atlas = atlas,
    pos = {x = 0, y = 5},
    text = {
        'Gives {C:chips}+3{} Chips for each time',
        'the played {C:attention}poker hand{} has been',
        'played this run'
    },
    effect = '+3 Chips per play of the current poker hand this run'
})

BM.register_digimon({
    slug = 'runnermon',
    inherit = {'Gives {C:chips}+#1#{} Chips'},
    name = 'Runnermon',
    stage = 'Champion',
    evolves_to = 'Pistmon, Footmon',
    atlas = atlas,
    pos = {x = 1, y = 5},
    extra = {chips = 0},
    text = {
        'Gain {C:chips}+20{} Chips whenever',
        'a {C:attention}Straight{} is played',
        '{C:inactive}(Currently {C:chips}+#4#{} {C:inactive}Chips){}'
    },
    dynamic_vars = function(card, e)
        return {e.chips or 0}
    end,
    effect = 'Gain +20 Chips every Straight'
})

BM.register_digimon({
    slug = 'bulkmon',
    name = 'Bulkmon',
    stage = 'Champion',
    evolves_to = 'Boutmon, Divemon',
    atlas = atlas,
    pos = {x = 2, y = 5},
    text = {
        'Gives {X:chips,C:white}X1{} Chips for each',
        'time the played {C:attention}poker hand{}',
        'has been played this run'
    },
    effect = 'XChips equal to times the current poker hand was played this run'
})

BM.register_digimon({
    slug = 'exermon',
    inherit = {'Gives {C:chips}+#1#{} Chips'},
    name = 'Exermon',
    stage = 'Champion',
    evolves_to = 'Climbmon',
    atlas = atlas,
    pos = {x = 3, y = 5},
    extra = {chips = 0},
    text = {
        'Gain {C:chips}+13{} Chips whenever',
        'a {C:attention}Two Pair{} is played',
        '{C:inactive}(Currently {C:chips}+#4#{} {C:inactive}Chips){}'
    },
    dynamic_vars = function(card, e)
        return {e.chips or 0}
    end,
    effect = 'Gain +13 Chips each Two Pair'
})

BM.register_digimon({
    slug = 'namakemon',
    inherit = {'Gives {C:chips}+#1#{} Chips'},
    name = 'Namakemon',
    stage = 'Champion',
    evolves_to = 'Tempomon',
    atlas = atlas,
    pos = {x = 4, y = 5},
    extra = {chips = 0},
    text = {
        'Gain {C:chips}+10{} Chips whenever',
        'a {C:attention}Flush{} is played',
        '{C:inactive}(Currently {C:chips}+#4#{} {C:inactive}Chips){}'
    },
    dynamic_vars = function(card, e)
        return {e.chips or 0}
    end,
    effect = 'Gain +10 Chips each Flush'
})

BM.register_digimon({
    slug = 'pistmon',
    inherit = {'Gives {C:chips}+#1#{} Chips'},
    name = 'Pistmon',
    stage = 'Ultimate',
    evolves_to = 'Archillesmon',
    atlas = atlas,
    pos = {x = 5, y = 5},
    extra = {chips = 0},
    text = {
        'Gain {C:chips}+21{} Chips each {C:attention}Straight{},',
        'or {C:chips}+42{} if the lowest rank is',
        'higher than {C:attention}8{}',
        '{C:inactive}(Currently {C:chips}+#4#{} {C:inactive}Chips){}'
    },
    dynamic_vars = function(card, e)
        return {e.chips or 0}
    end,
    effect = 'Gain +21 Chips each Straight, +42 when lowest rank is above 8'
})

BM.register_digimon({
    slug = 'footmon',
    name = 'Footmon',
    stage = 'Ultimate',
    evolves_to = 'Archillesmon',
    atlas = atlas,
    pos = {x = 6, y = 5},
    extra = {xchips = 1},
    text = {
        'Gain {X:chips,C:white}X0.1{} Chips when the lowest',
        'rank in your remaining hand is {C:attention}2{}',
        '{C:inactive}(Currently {X:chips,C:white}X#4#{} {C:inactive}Chips){}'
    },
    dynamic_vars = function(card, e)
        return {string.format('%.2f', e.xchips or 1)}
    end,
    effect = 'Gain X0.1 Chips when lowest card held is 2'
})

BM.register_digimon({
    slug = 'boutmon',
    inherit = {'Gives {X:chips,C:white}X2{} Chips for each time', 'the played {C:attention}poker hand{} has been', 'played this run'},
    name = 'Boutmon',
    stage = 'Ultimate',
    evolves_to = 'Kazuchimon, Shroudmon',
    atlas = atlas,
    pos = {x = 7, y = 5},
    text = {
        'Gives {X:chips,C:white}X2{} Chips for each time',
        'the played {C:attention}poker hand{} has been',
        'played this run'
    },
    effect = 'XChips equal to twice times current poker hand was played this run'
})

BM.register_digimon({
    slug = 'divemon',
    name = 'Divemon',
    stage = 'Ultimate',
    evolves_to = 'Surfimon',
    atlas = atlas,
    pos = {x = 8, y = 5},
    text = {
        'When sold, lower Ante by {C:attention}2{}',
        'and create a {C:attention}Fasting Pulsemon{}'
    },
    effect = 'Sell to lower Ante by 2 and create a Fasting Pulsemon'
})

BM.register_digimon({
    slug = 'climbmon',
    name = 'Climbmon',
    stage = 'Ultimate',
    evolves_to = 'Shivamon',
    atlas = atlas,
    pos = {x = 9, y = 5},
    extra = {xmult = 1},
    text = {
        'Gain {X:mult,C:white}X0.1{} Mult when the',
        'played hand contains a {C:attention}Pair{}',
        '{C:inactive}(Currently {X:mult,C:white}X#4#{} {C:inactive}Mult){}'
    },
    dynamic_vars = function(card, e)
        return {string.format('%.2f', e.xmult or 1)}
    end,
    effect = 'Gain X0.1 Mult when hand contains a Pair'
})

BM.register_digimon({
    slug = 'tempomon',
    inherit = {'Gain {X:chips,C:white}X0.2{} Chips for every', 'scoring-card trigger this hand', '{C:inactive}(Currently {X:chips,C:white}X#1#{} {C:inactive}Chips){}'},
    name = 'Tempomon',
    stage = 'Ultimate',
    evolves_to = 'Kazuchimon',
    atlas = atlas,
    pos = {x = 0, y = 6},
    extra = {xchips = 1, triggers = 0},
    text = {
        'Gain {X:chips,C:white}X0.2{} Chips for every',
        'scoring-card trigger this hand',
        '{C:inactive}(Currently {X:chips,C:white}X#4#{} {C:inactive}Chips){}'
    },
    dynamic_vars = function(card, e)
        return {string.format('%.2f', 1 + (e.triggers or 0) * 0.2)}
    end,
    effect = 'Gain X0.2 Chips for each scoring-card trigger'
})

BM.register_digimon({
    slug = 'archillesmon',
    name = 'Archillesmon',
    stage = 'Mega',
    evolves_to = '-',
    digimon_tooltips = {'pistmon'},
    atlas = atlas,
    pos = {x = 1, y = 6},
    extra = {chips = 0, xchips = 1},
    text = {
        'Gain {X:chips,C:white}X0.2{} Chips when a {C:attention}2{} scores',
        'Otherwise, apply {C:attention}Pistmon{}',
        '{C:inactive}(Chips {C:chips}+#4#{C:inactive}, XChips {X:chips,C:white}X#5#{}{C:inactive}){}'
    },
    dynamic_vars = function(card, e)
        return {e.chips or 0, string.format('%.2f', e.xchips or 1)}
    end,
    effect = 'Gain X0.2 Chips for scored 2s; otherwise apply Pistmon'
})

BM.register_digimon({
    slug = 'shroudmon',
    name = 'Shroudmon',
    stage = 'Mega',
    evolves_to = '-',
    atlas = atlas,
    pos = {x = 2, y = 6},
    extra = {plays = {}},
    text = {
        'Gives {C:chips}^1.05{} Chips for each time',
        'the current {C:attention}poker hand{} has been',
        'played this round'
    },
    effect = '^Chips +0.05 per play of current poker hand this round'
})

BM.register_digimon({
    slug = 'kazuchimon',
    inherit = {'When playing your most-played {C:attention}poker hand{},', 'each played card permanently gains {X:chips,C:white}X1{} Chips', 'Otherwise apply {C:attention}Bulkmon{}'},
    name = 'Kazuchimon',
    stage = 'Mega',
    evolves_to = 'FenrirLoogamon Takemikazuchi',
    digimon_tooltips = {'bulkmon'},
    atlas = atlas,
    pos = {x = 3, y = 6},
    text = {
        'When playing your most-played {C:attention}poker hand{},',
        'each played card permanently gains {X:chips,C:white}X1{} Chips',
        'Otherwise apply {C:attention}Bulkmon{}'
    },
    effect = 'Most played hand grants permanent X1 Chips per scored card; otherwise apply Bulkmon'
})

BM.register_digimon({
    slug = 'surfimon',
    name = 'Surfimon',
    stage = 'Mega',
    evolves_to = '-',
    atlas = atlas,
    pos = {x = 4, y = 6},
    text = {
        'When sold, lower Ante by {C:attention}4{}',
        'and create a {C:attention}Fasting Pulsemon{}',
        'with full {C:attention}Bond{}'
    },
    effect = 'Sell to lower Ante by 4 and create full-bond Fasting Pulsemon'
})

BM.register_digimon({
    slug = 'shivamon',
    name = 'Shivamon',
    stage = 'Mega',
    evolves_to = '-',
    atlas = atlas,
    pos = {x = 5, y = 6},
    extra = {xmult = 1},
    text = {
        'Gain {X:mult,C:white}X0.2{} Mult when played hand',
        'contains a {C:attention}Pair{}',
        'The paired cards have guaranteed chances',
        'on their probabilistic effects',
        '{C:inactive}(Currently {X:mult,C:white}X#4#{} {C:inactive}Mult){}'
    },
    dynamic_vars = function(card, e)
        return {string.format('%.2f', e.xmult or 1)}
    end,
    effect = 'Gain X0.2 Mult for a Pair; paired cards guarantee probability rolls'
})
