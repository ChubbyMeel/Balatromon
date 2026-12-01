local BM = Balatromon
BM.inherit_handlers = BM.inherit_handlers or {}
local H = BM.inherit_handlers

H.koromon = {
    shop_cost = function(card)
        if BM.tamer_card_in_lineage(card, 'botamon') then return 1 end
    end
}

H.agumon = {
    calculate = function(card, context)
        if context.joker_main then return {mult = 2 * G.GAME.current_round.hands_left} end
    end
}

H.greymon = {
    calculate = function(card, context)
        if context.joker_main then return {mult = 15} end
    end
}

H.metalgreymon = {
    base = function(card, field, initial)
        local slug = BM.get_card_slug(card)
        if field == 'xmult' and (slug == 'wargreymon' or slug == 'machinedramon') then return 3 end
        if field == 'x_wargreymon_emult' and slug == 'wargreymon' then return 1.2 end
        return initial
    end
}

H.tyrannomon = {
    order = 'after',
    calculate = function(card, context)
        if context.joker_main and not context.blueprint then return {xmult = 1.5} end
    end
}

H.tsunomon = {
    calculate = function(card, context)
        if context.joker_main then return {chips = 30 * G.GAME.current_round.discards_left} end
    end
}

H.gabumon = {
    upgrade = function(card)
        local count = 0
        for _, other in ipairs(G.jokers.cards) do
            if other ~= card and BM.tamer_card_in_lineage(other, 'punimon') then count = count + 1 end
        end
        return count
    end
}

H.leomon = {
    care_save = function(card)
        local e = card.ability.extra
        e.hunger = 1
        e.care_mistakes = 0
        e.care_crisis = nil
        BM.thrash(card, 'leomon')
        BM.care_animation(card, 'Protected!', G.C.GREEN)
        return true
    end
}

H.madleomon = {
    calculate = function(card, context)
        if context.joker_main then return {chips = 100 * math.max(0, 8 - G.hand.config.card_limit)} end
    end
}

H.weregarurumon = {
    base = function(card, field, initial)
        if BM.get_card_slug(card) == 'metalgarurumon' then
            if field == 'xchips' then return 3 end
            if field == 'x_metalgarurumon_echips' then return 1.2 end
        end
        return initial
    end
}
