local BM = Balatromon
local atlas = 'Joker_2nd'

BM.register_digimon({
    slug = 'kekomon',
    name = 'Kekomon',
    stage = 'Fresh',
    attribute = 'None',
    evolves_to = 'Kekkomon',
    atlas = atlas,
    pos = {x = 2, y = 11},
    shop_weight = 1,
    blueprint_compat = false,
    text = {'While owned, Digimon of this line', 'may appear in the shop'},
    effect = 'While owned, Digimon of this line may appear in the shop'
})

BM.register_digimon({
    slug = 'kekkomon',
    name = 'Kekkomon',
    stage = 'In-Training',
    attribute = 'None',
    evolves_to = 'Gekkomon, Snakemon',
    atlas = atlas,
    pos = {x = 3, y = 11},
    text = {'{C:green}#4# in #5#{} chance each hand to copy', 'a random Digimon', '{C:inactive}#6#{}'},
    dynamic_vars = function(card)
        local vars = BM.copy_probability_vars(card, 4, 'kekkomon')
        vars[3] = BM.copy_probability_mutable(card) and '' or '(Immune to probability changes)'
        return vars
    end,
    inherit = {'Copy chances are no longer', 'immune to probability changes'},
    effect = '1 in 4 chance each hand to copy a random Digimon, immune to probability changes'
})

BM.register_digimon({
    slug = 'gekkomon',
    name = 'Gekkomon',
    stage = 'Rookie',
    attribute = 'Data',
    evolves_to = 'Armalizamon',
    atlas = 'Joker',
    pos = {x = 4, y = 9},
    text = {'{C:green}#4# in #5#{} chance each hand to copy', 'the Digimon to the right', '{C:inactive}#6#{}'},
    dynamic_vars = function(card)
        local vars = BM.copy_probability_vars(card, 6, 'gekkomon')
        vars[3] = BM.copy_probability_mutable(card) and '' or '(Immune to probability changes)'
        return vars
    end,
    copy_target = true,
    effect = '1 in 6 chance each hand to copy the Digimon to the right, immune to probability changes'
})

BM.register_digimon({
    slug = 'snakemon',
    name = 'Snakemon',
    stage = 'Rookie',
    attribute = 'Virus',
    evolves_to = 'Vipermon',
    atlas = atlas,
    pos = {x = 4, y = 11},
    text = {'{C:green}#4# in #5#{} chance each hand to copy', 'the leftmost Digimon', '{C:inactive}#6#{}'},
    dynamic_vars = function(card)
        local vars = BM.copy_probability_vars(card, 6, 'snakemon')
        vars[3] = BM.copy_probability_mutable(card) and '' or '(Immune to probability changes)'
        return vars
    end,
    copy_target = true,
    effect = '1 in 6 chance each hand to copy the leftmost Digimon, immune to probability changes'
})

BM.register_digimon({
    slug = 'armalizamon',
    name = 'Armalizamon',
    stage = 'Champion',
    attribute = 'Data',
    evolves_to = 'MonarchLizamon',
    atlas = atlas,
    pos = {x = 5, y = 11},
    text = {'{C:green}#4# in #5#{} chance each hand to copy', 'the Digimon to the right', '{C:inactive}#6#{}'},
    dynamic_vars = function(card)
        local vars = BM.copy_probability_vars(card, 4, 'armalizamon')
        vars[3] = BM.copy_probability_mutable(card) and '' or '(Immune to probability changes)'
        return vars
    end,
    copy_target = true,
    effect = '1 in 4 chance each hand to copy the Digimon to the right, immune to probability changes'
})

BM.register_digimon({
    slug = 'vipermon',
    name = 'Vipermon',
    stage = 'Champion',
    attribute = 'Virus',
    evolves_to = 'HeliosBoamon',
    atlas = atlas,
    pos = {x = 6, y = 11},
    text = {'{C:green}#4# in #5#{} chance each hand to copy', 'the leftmost Digimon', '{C:inactive}#6#{}'},
    dynamic_vars = function(card)
        local vars = BM.copy_probability_vars(card, 4, 'vipermon')
        vars[3] = BM.copy_probability_mutable(card) and '' or '(Immune to probability changes)'
        return vars
    end,
    copy_target = true,
    effect = '1 in 4 chance each hand to copy the leftmost Digimon, immune to probability changes'
})

BM.register_digimon({
    slug = 'monarchlizamon',
    name = 'MonarchLizamon',
    stage = 'Ultimate',
    attribute = 'Data',
    evolves_to = 'Atratusmon',
    atlas = atlas,
    pos = {x = 7, y = 11},
    text = {'{C:green}#4# in #5#{} chance each hand to copy', 'the Digimon to the right', '{C:inactive}#6#{}'},
    dynamic_vars = function(card)
        local vars = BM.copy_probability_vars(card, 2, 'monarchlizamon')
        vars[3] = BM.copy_probability_mutable(card) and '' or '(Immune to probability changes)'
        return vars
    end,
    copy_target = true,
    effect = '1 in 2 chance each hand to copy the Digimon to the right, immune to probability changes'
})

BM.register_digimon({
    slug = 'heliosboamon',
    name = 'HeliosBoamon',
    stage = 'Ultimate',
    attribute = 'Virus',
    evolves_to = 'Albatusmon',
    atlas = atlas,
    pos = {x = 8, y = 11},
    text = {'{C:green}#4# in #5#{} chance each hand to copy', 'the leftmost Digimon', '{C:inactive}#6#{}'},
    dynamic_vars = function(card)
        local vars = BM.copy_probability_vars(card, 2, 'heliosboamon')
        vars[3] = BM.copy_probability_mutable(card) and '' or '(Immune to probability changes)'
        return vars
    end,
    copy_target = true,
    effect = '1 in 2 chance each hand to copy the leftmost Digimon, immune to probability changes'
})

BM.register_digimon({
    slug = 'atratusmon',
    name = 'Atratusmon',
    stage = 'Mega',
    attribute = 'Data',
    evolves_to = 'Volvemon',
    atlas = atlas,
    pos = {x = 9, y = 11},
    shop_weight = 1,
    copy_target = true,
    text = {'Copies the Digimon to the right'},
    inherit = {'Copies the Digimon to the right', '{C:inactive}(#1# time(s)){}'},
    effect = 'Copies the Digimon to the right'
})

BM.register_digimon({
    slug = 'albatusmon',
    name = 'Albatusmon',
    stage = 'Mega',
    attribute = 'Virus',
    evolves_to = 'Volvemon',
    atlas = atlas,
    pos = {x = 0, y = 12},
    shop_weight = 1,
    copy_target = true,
    text = {'Copies the leftmost Digimon'},
    inherit = {'Copies the leftmost Digimon', '{C:inactive}(#1# time(s)){}'},
    effect = 'Copies the leftmost Digimon'
})

BM.register_digimon({
    slug = 'volvemon',
    name = 'Volvemon',
    stage = 'Beyond',
    attribute = 'Free',
    evolves_to = '-',
    atlas = atlas,
    pos = {x = 1, y = 12},
    shop_weight = 1,
    copy_target = true,
    text = {'Copies the Digimon to the right and', 'the leftmost Digimon', 'Copy the Digimon matching its inherited', 'Mega direction an additional time'},
    effect = 'Copies both directions; doubles the inherited Mega direction when evolved'
})
