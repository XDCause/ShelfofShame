-- Achievement icons onto Steam's current image host (2026-11-26, steam.icon_url): the API still names the old one,
-- steamcdn-a.akamaihd.net, which blocklists often block (icons didn't show) and which is losing pictures. Idempotent:
-- a second run finds nothing to change.
BEGIN;

UPDATE vg_achievements
SET icon = replace(icon, 'https://steamcdn-a.akamaihd.net/steamcommunity/public/images/apps/',
                         'https://shared.akamai.steamstatic.com/community_assets/images/apps/'),
    icon_gray = replace(icon_gray, 'https://steamcdn-a.akamaihd.net/steamcommunity/public/images/apps/',
                                   'https://shared.akamai.steamstatic.com/community_assets/images/apps/')
WHERE icon LIKE 'https://steamcdn-a.akamaihd.net/%' OR icon_gray LIKE 'https://steamcdn-a.akamaihd.net/%';

UPDATE vg_other_achievements
SET icon = replace(icon, 'https://steamcdn-a.akamaihd.net/steamcommunity/public/images/apps/',
                         'https://shared.akamai.steamstatic.com/community_assets/images/apps/'),
    icon_gray = replace(icon_gray, 'https://steamcdn-a.akamaihd.net/steamcommunity/public/images/apps/',
                                   'https://shared.akamai.steamstatic.com/community_assets/images/apps/')
WHERE icon LIKE 'https://steamcdn-a.akamaihd.net/%' OR icon_gray LIKE 'https://steamcdn-a.akamaihd.net/%';

COMMIT;
