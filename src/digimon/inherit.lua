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
