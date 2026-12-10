local BM = Balatromon
local atlas = 'Joker_2nd'

BM.register_digimon({
    slug = 'yolkmon',
    name = 'Yolkmon',
    stage = 'Fresh',
    attribute = 'None',
    evolves_to = 'Fluffymon',
    atlas = atlas,
    pos = {x = 6, y = 8},
    blueprint_compat = false,
    text = {'When sold, Digivolve a random', '{C:attention}Fresh{} Digimon'},
    effect = 'When sold, Digivolve a random Fresh Digimon'
})

BM.register_digimon({
    slug = 'fluffymon',
    name = 'Fluffymon',
    stage = 'In-Training',
    attribute = 'None',
    evolves_to = 'Pteromon',
    atlas = atlas,
    pos = {x = 7, y = 8},
    blueprint_compat = false,
    text = {'When sold, Digivolve a random', '{C:attention}In-Training{} Digimon', '{C:inactive}(The Yolkmon line becomes extinct){}'},
    effect = 'When sold, Digivolve a random In-Training Digimon; the Yolkmon line becomes extinct'
})

BM.register_digimon({
    slug = 'pteromon',
    name = 'Pteromon',
    stage = 'Rookie',
    attribute = 'Data',
    evolves_to = 'Galemon',
    atlas = atlas,
    pos = {x = 8, y = 8},
    blueprint_compat = false,
    text = {'When sold, Digivolve a random', '{C:attention}Rookie{} Digimon', '{C:attention}Thrash{} 1 bottom-most inherited effect', 'from the Digimon after Digivolving', '{C:inactive}(The Yolkmon line becomes extinct){}'},
    inherit = {'Thrash {C:attention}1{} fewer inherited effect', 'when using this Digimon\'s sale evolution'},
    effect = 'When sold, Digivolve a random Rookie Digimon and Thrash 1 bottom-most inherited effect; the Yolkmon line becomes extinct'
})

BM.register_digimon({
    slug = 'galemon',
    name = 'Galemon',
    stage = 'Champion',
    attribute = 'Data',
    evolves_to = 'GrandGalemon',
    atlas = atlas,
    pos = {x = 9, y = 8},
    blueprint_compat = false,
    text = {'When sold, Digivolve the leftmost', '{C:attention}Champion{} Digimon', '{C:attention}Thrash{} 2 bottom-most inherited effects', 'from the Digimon after Digivolving', '{C:inactive}(The Yolkmon line becomes extinct){}'},
    inherit = {'Thrash {C:attention}1{} fewer inherited effect', 'when using this Digimon\'s sale evolution'},
    effect = 'When sold, Digivolve the leftmost Champion Digimon and Thrash 2 bottom-most inherited effects; the Yolkmon line becomes extinct'
})

BM.register_digimon({
    slug = 'grandgalemon',
    name = 'GrandGalemon',
    stage = 'Ultimate',
    attribute = 'Data',
    evolves_to = 'Zephagamon',
    atlas = atlas,
    pos = {x = 0, y = 9},
    blueprint_compat = false,
    text = {'When sold, Digivolve the leftmost', '{C:attention}Ultimate{} Digimon', '{C:attention}Thrash{} 3 bottom-most inherited effects', 'from the Digimon after Digivolving', '{C:inactive}(The Yolkmon line becomes extinct){}'},
    inherit = {'Thrash {C:attention}1{} fewer inherited effect', 'when using this Digimon\'s sale evolution'},
    effect = 'When sold, Digivolve the leftmost Ultimate Digimon and Thrash 3 bottom-most inherited effects; the Yolkmon line becomes extinct'
})

BM.register_digimon({
    slug = 'zephagamon',
    name = 'Zephagamon',
    stage = 'Mega',
    attribute = 'Data',
    atlas = atlas,
    pos = {x = 1, y = 9},
    blueprint_compat = false,
    text = {'When sold, Digivolve the leftmost', '{C:attention}Mega{} Digimon', '{C:attention}Thrash{} 3 bottom-most inherited effects', 'from the Digimon after Digivolving', '{C:inactive}(The Yolkmon line becomes extinct){}'},
    effect = 'When sold, Digivolve the leftmost Mega Digimon and Thrash 3 bottom-most inherited effects; the Yolkmon line becomes extinct'
})
