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
