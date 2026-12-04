# HandyNotes: Mists of Pandaria (Treasures and Rares)

## [v54](https://github.com/kemayo/wow-handynotes-lostandfound/tree/v54) (2026-12-04)
[Full Changelog](https://github.com/kemayo/wow-handynotes-lostandfound/compare/v53...v54) [Previous Releases](https://github.com/kemayo/wow-handynotes-lostandfound/releases)

- Update handler submodule to main (1ce1744)  
    New changes:  
    a333875 Rares dropping mounts, toys or pets could show as less notable  
    8a0625b Routes for related points were drawn once per related point  
    19cad80 Minimap routes could be drawn in the wrong place  
    dcf7822 Don't error if a label or note function returns nil  
    cd3ae2f Calendar conditions could read the wrong month  
    2e621e3 Points did not refresh when an addon restriction lifted  
    d9a690b Waypoints for all related points could be sorted wrongly or error  
    a1d2b7a Update Krowi\_WorldMapButtons-1.4 to v11  
    c86b26a Forever counts as retail for ns.CLASSIC again  
    09c2e4c C\_Item.GetItemCount  
    0f33119 render\_string returned gsub's replacement count too  
    c4ff5e2 cache\_string did not preload tokens with a subvariant  
    691ee69 Tokens matched text that was not a token, and ids were parsed loosely  
    596493f {questline} and {gc} tokens did not use their fallback  
    c33b714 Bad covenant, trait or major faction data could error the whole label  
    f3ad268 render\_string\_list: build the list without a shared table  
    91e764f Formatting: render each token variant through a table of renderers  
    20de282 Formatting: let a host translate strings passed to render\_string  
    5c79aa1 Formatting: add render\_tokens for text that is already translated  
    344cae9 Add a translation core to the shared systems  
    0d0939f Translate the world map context menu, with a pilot frFR file  
    9f4a708 Config: translate option names and descriptions through L  
    6aff926 Translate the map button menu and the loot tooltip lines through L  
    3049f60 Conditions: translate the Indoors, Outdoors and day-of-week labels  
    1e5b95b Formatting: add translation\_key to find the key a string is looked up by  
    12b9da3 Add a debug command that lists an addon's strings for translation  
    d307594 ns.AddTranslations: only turn translation on when something was translated  
    42a7de0 Locale dump: keep the translations a client already has  
    6cf456f Rewards: show achievement progress when used in rewards  
    6d61ce1 Locale dump: make the command available in release builds  
    72d965b Achievement tooltips: fix criteria line colours  
    a49c5fa Tooltip: remove a check on an undefined variable  
    e8f0dcb Class: restore the superclass if a super call errors  
    1e5057b Routes: do not keep the per-refresh point set after an error  
    6bf2cb6 Conditions: allow a Faction condition with no rank  
    5e0f67f Conditions: show or-groups as alternatives in requirement text  
    bb1b5f6 Visibility: bracket the hidden-group test  
    8760b6c Pins: stop working out labels that are not used  
    57158c1 Refresh only the providers for the map being redrawn  
    310544d Visibility: look up whether a zone is hidden once per refresh  
    8a0eba0 Rewards: keep recipe and decor tooltip scans for the refresh  
    ad5c8cb Minimap routes: read the rotate setting on change, not every frame  
    cc70e83 Rewards: stop shadowing criteria in the achievement progress loops  
    91b92fe Conditions: do not error on a secret vehicle GUID  
    aa71112 Points: do not fold conditions twice into nearby and related points  
    1ce1744 Points: add world, to also show a point on the overview maps  
- TOC for 12.1.7  
- Isle of Thunder: track whether a rare has dropped a ritual stone or key  
