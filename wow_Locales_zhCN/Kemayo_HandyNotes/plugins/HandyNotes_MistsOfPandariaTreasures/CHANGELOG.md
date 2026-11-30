# HandyNotes: Mists of Pandaria (Treasures and Rares)

## [v53](https://github.com/kemayo/wow-handynotes-lostandfound/tree/v53) (2026-09-05)
[Full Changelog](https://github.com/kemayo/wow-handynotes-lostandfound/compare/v52...v53) [Previous Releases](https://github.com/kemayo/wow-handynotes-lostandfound/releases)

- Update handler submodule to main (2e6d81f)  
    New changes:  
    67ec596 rewards.Item: new flag `held` for items that count as complete when carried  
    1f90585 New formatting subvariant for map: group  
    3ddc841 Secret taint issue: comparison tooltip for a mob with no loot  
    2893746 Remove point.covenant  
    19207cc Split foldConditions out into its own file  
    80766ca Reorganize some of the shared systems into a subdirectory  
    67b64c3 Remove ns.map\_spellids  
    15f53d4 Don't error if render\_string is passed nil  
    0f26a04 Don't error if a map group has no members  
    ab59875 Rewards: cope with INVTYPE\_NON\_EQUIP\_IGNORE gear in tooltips  
    2e6d81f Rares with only shared loot vanished once the achievement was done  
- Fill in the loot each Pandaria rare drops on its own  
    The shared pools went in without the other half of the same data: every zone  
    rare also has an item that only it drops, and most of them were missing it.  
    Ferdinand and Mister Ferocious share the Ook-Breaker Mace between them, so it  
    goes on both.  
- Fill in the shared loot pools for Pandaria's rares  
    Each zone's rares roll one pool of ilvl 414 gear keyed to an armour slot,  
    which the data did not record. Those pools now sit on the RegisterPoints  
    defaults, together with the Timeless Isle pool, the Zandalari scouting  
    parties', Champions of Lei Shen and the Vale's One Many Army rares. Nasra  
    Spothide was listed in two zones at once; she rolls the Valley of the Four  
    Winds pool, so only that copy stays and it translates onto the Jade Forest  
    map.  
- Clean up some comments  
