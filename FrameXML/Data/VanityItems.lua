VANITY_ITEMS = {}
VANITY_SPELL_REFERENCE = {}
VANITY_CONTENT_REFERENCE = {}
SEASONAL_SHOWCASE_REWARD = {}

for _, data in ipairs(C_VanityCollection.GetAllItems()) do
    if data.itemid then
        VANITY_ITEMS[data.itemid] = data

        if data.spCost > 0 then
            data.group = bit.bor(data.group, Enum.VanityCategory.Seasonal)
        end

        if bit.contains(data.flags, Enum.VanityFlags.SeasonalShowcase) then
            SEASONAL_SHOWCASE_REWARD[data.itemid] = data
        end

        if data.learnedSpell and data.learnedSpell > 0 then
            VANITY_SPELL_REFERENCE[data.learnedSpell] = data.itemid
        end

        for _, itemId in ipairs(data.contentsPreview) do
            VANITY_CONTENT_REFERENCE[itemId] = data.itemid
        end
    end
end