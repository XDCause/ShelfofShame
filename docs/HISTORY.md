# Off the Clock - build history

Everything built, in order, with the reasons and the lessons at the time (moved out of CLAUDE.md on 2026-10-16 so
the notes Claude reads first stay short). Newest at the bottom. **Entries 1 to 3zzs (2026-10-11 to 10-16) are in
[HISTORY-early.md](HISTORY-early.md)** - the first week, the first hobbies, and lessons like barcodes (3d), the
database pool (3z) and the first check-overs (3zt, 3zw). Search both before changing something old.

## Since then

3zzt. **Health check: fixes** (2026-10-16; user asked for a critical review, then "fix everything"). Rated B+ (78/100).
   - Walk-through isolation: run_e2e.ps1 now starts a THROWAWAY copy (compose project hobby-e2e, volume hobby_e2e_pgdata,
     ports 5436/8003/8083) from the images the copy runs + a pg_dump of its data; videos are hard links in .e2e\media
     (deleting one in the test leaves yours); its backups folder holds that dump (Settings > Backups lists it);
     DAILY_SYNCS=off. Assert-E2EConfig refuses to run `down -v` unless compose resolved to hobby-e2e + its own volume.
     Dev's data is never touched, so the "tell the user before e2e" rule is gone. docker-compose: BACKUP_PATH /
     MEDIA_PATH / DAILY_SYNCS (defaults = before). walkthrough.py logs every HTTP >= 400 with its address.
   - Weekly site check (api/app/sitecheck.py, 62_site_checks.sql): one real look-up per site the app reads (Tamiya
     81701, Hasegawa JT86, HLJ RX-78-2 barcode, Good Games AdMech Combat Patrol, Gameology Catan, Blue Sky Way of Wade,
     Open Library Way of Kings, Steam store Portal 2, SteamHunters 620, Exophase Portal 2), checking the answer's shape;
     failing_since kept. Settings > Lookup sites (Check now), Home warns when one fails. All 10 OK on first run.
   - Quality gates in `npm run build`: web/scripts/check-css-clashes.js (a class's plain rule defined in two sections
     of styles.css fails the build) then ESLint 9.30.1 (web/eslint.config.js, --max-warnings 0; the 3 deliberate
     exhaustive-deps cases carry eslint-disable comments saying why). The check found a REAL bug from Goals: its
     .goal-bar / .goal-percent restyled the video games and reading goal bars (now .goal-meter / .goal-big-percent).
     9 duplicated plain rules merged (pixel-compared 78 screenshots before / after: no change).
   - Splits: gear routes -> api/app/gear.py; Steam sync -> api/app/vgsync.py (videogames.py keeps routes + maths);
     Goodreads import + covers -> api/app/readimport.py (COVERS state stays in reading.py); web GearPanel.jsx out of
     VolleyballPanels.jsx (FormPanel exported).
   - npm: override sass 1.83.4 (chokidar 4, no braces) -> npm audit 0. Docker build cache pruned (8.3 GB).
   - api/Dockerfile: uvicorn --workers 1 on purpose (in-memory progress + daily loops). Daily Steam loop logs failures.
   - Firewall: both web rules now allow LocalSubnet + Tailscale 100.64.0.0/10 (Tailscale's profile is Private).
   - Backups to the network drive: the Seagate on the Telstra modem's USB share, \\10.0.0.138\Seagate_ExpansionDesk_2_917f
     (guest, ~2 MB/s; big fast writes hung it once - unplug/replug fixed it). backup.ps1 -CopyTo keeps $Keep there,
     checks the copy's hash, and copies videos with robocopy /Z /R:3 /W:30 /IPG:5 for \\ paths. The nightly task
     passes -CopyTo "...\Off the Clock backups". Prod's 5 GB of videos seeded by hand once.
3zzu. **Hiking placeholder** (2026-10-16): modules/hiking (like shooting: underConstruction, BootIcon, one empty Hikes page);
   63_calendar_hiking.sql + MODULE_IDS; calendar tone 'ok'. e2e: 10 hobby cards.
3zzv. **Hiking: AllTrails import** (2026-10-16; user: "build an exporter for AllTrails with as much information as possible").
   AllTrails has no public API (partners only) and its site is bot-protected, so the way in is the user's own GPX
   export, uploaded (like the Goodreads CSV). 64_hikes.sql; api/app/gpx.py (pure: parse + measure) and hiking.py.
   - From the track: distance (per segment - a pause's gap isn't walked), moving time (faster than 0.3 m/s between
     points) and total time, climb / descent (elevation smoothed over 5 points with the window narrowing at the ends so
     the start and summit keep their height, then a 3 m hysteresis - raw GPS elevation wobbles and doubles the climb),
     highest / lowest point, per-km splits (moving time, up, down), loop or one way (start and end within 250 m),
     waypoints, the AllTrails link from <link>, the description -> notes. The track is thinned to 1500 points evenly by
     distance for drawing; the original file is kept (download it back). sha256 = the same file twice is skipped.
   - Safety: files with <!DOCTYPE / <!ENTITY are refused before parsing (XML bombs); 30 MB cap.
   - The day hiked = the start time in the database's time zone (GPX times are UTC).
   - Web (modules/hiking): Dashboard (this year, km per month, personal bests, latest), Hikes (search, year), the hike
     panel (numbers, route drawn as SVG - longitude scaled by cos(latitude), north up, a scale bar - and the elevation
     profile: hovering one marks the point on the other; splits; waypoints; details form; notes; photo; links to AllTrails,
     the GPX, OpenStreetMap). No map tiles (an outside source with its own terms). Log a hike by hand too.
   - Activity "Hiked" (kind hike), so Home and the calendar show hikes. Home tile: km this year (only once there's a hike).
   - RecordFields: a number field can take a step (0.1 for km).
3zzw. **Hiking: maps, your photos, landmarks** (2026-10-16; user picked all four: topo map, satellite, own photos on the
   track, landmarks). 64_hikes.sql was reworked before it reached prod (dev's hikes table dropped and made again):
   the single cover photo became hike_photos; hikes gained landmarks / nearby_photos / landmarks_at / landmarks_error.
   - Map: Leaflet 1.9.4 (plain Leaflet in an effect, no react-leaflet), OpenTopoMap or Esri World Imagery (toggle,
     remembered in localStorage), route with a white edge, start / finish, waypoints, landmark diamonds with a popup
     (built as DOM elements - OSM names are never HTML), your photos as thumbnail pins; the profile's hover point shows
     on the map. Scroll-wheel zoom off (the panel scrolls). Tiles get Referrer-Policy strict-origin-when-cross-origin
     (the app's own policy is same-origin, which sends none; tile servers ask for one).
   - Your photos: EXIF read in the browser BEFORE shrinking (canvas re-encoding drops it): GPS + DateTimeOriginal
     (+ OffsetTimeOriginal). The API places each: by GPS (on the track if within 1 km) or by time (interpolated between
     track points; a camera time without a zone is read in the database's zone). Gallery, a viewer (caption, prev /
     next, Escape closes only it - stopPropagation before the drawer's document listener), marks on the profile.
     1600 px max. A hike's thumbnail = its first photo along the way.
   - Landmarks: Overpass, one query (6 kinds, `around:250` a 60-point line along the track) in the background after an
     import, then Wikidata P18 / wikimedia_commons -> Commons thumbnails with author + licence. Nearby photos: Commons
     geosearch around up to 4 points, kept within 200 m of the track, 12 spread along it. Overpass was slow (38 s
     queue) and both mirrors returned 500 on the day, so: main server only, retries after 20 s / 60 s, results saved.
     "Look again" re-runs; an error is shown and the last results kept. DAILY_SYNCS=off (the walk-through copy)
     skips it; the walk-through also serves the map tiles a blank PNG. Both sources are on the weekly site check.
3zzx. **Hiking gear** (2026-10-17; "equipment like volleyball for hiking"). gear.hobby existed from the start for this;
   65_hiking_gear.sql allows 'hiking' and adds hike_gear (which gear went on which hike). GET /gear?hobby=; GEAR_SELECT
   adds hikes + hiked_m; volleyball's summary counts only its own gear. PUT /hiking/hikes/{id}/gear (hiking gear only);
   a hike carries its gear and last_gear_ids ("Same as last hike": the previous hike that had gear, minus retired /
   wanted). Web: GearView / GearPanel take a hobby (kinds list per hobby; the Blue Sky shop search stays volleyball's -
   it's a court-sports shop); Hiking -> Gear tab; "Gear used" on each hike; cards show "N hikes · X km".
3zzy. **Gardening placeholder** (2026-10-18): modules/gardening (like shooting: underConstruction, SproutIcon, one empty
   Garden page); 66_calendar_gardening.sql + MODULE_IDS; calendar tone 'ok'. e2e: 11 hobby cards.   The run crossed midnight and found two morning-only problems: the phone calendar's activity icons (4 + "+N")
   didn't wrap, so a busy day widened the page by 3 px (.day-dots now wraps); and the goals step looked for its goal
   in Home's top 8, which date-only items (filed at midday) fill in the morning - it checks the feed instead.
3zzz. **Gardening, fully built** (2026-10-18; "everything you could add to a gardening app", Bunnings, a visual layout
   with what's in each space and timings, notes and photos per item; the user lives in an apartment).
   - Bunnings: no public API, no official catalogue (not Shopify - no UCP). robots.txt disallows /search and /api/ but
     ALLOWS product pages (/*_p*), so bunnings.py reads only a product page the user pasted / shared, 2 s apart, honest
     User-Agent. The page is Next.js: everything is in __NEXT_DATA__ props.pageProps.dehydratedState.queries
     ("retail-product": name, itemNumber, manufacturer, averageRating, numberOfReviews, weight, allCategories, feature,
     installationInformation, images; "product-retail-price": value for the default store). Cloudflare's passive
     "challenge-platform" script is on the page but it's not a wall - a real challenge (no __NEXT_DATA__) is an error.
     Photos only from media.bunnings.com.au at &t=w1200 (the size their page uses; w600 is a 404). "Search Bunnings" opens their search in the user's browser.
     Tests use a made-up page (their page isn't copied into the repo).
   - Open-Meteo for weather tips (heat >= 30/35, gusts >= 45/60 for outdoor spaces, rain >= 5 mm for uncovered ones,
     nights <= 5, UV >= 11); forecast cached an hour; place search sets garden_settings (lat / lon in the DB only).
   - 67_garden.sql: garden_settings (climate zone), spaces (size, open side + facing, sun h, covered, wind, grow light,
     weight limit), containers (placed in cm, kind, shape, litres, level, self-watering, photo), guides, plantings (stage,
     dates, rhythm, last watered / fed, harvest window, parent = propagated from, item = seed packet), logs (kinds incl.
     Harvested amount + unit, problem tags), photos (on logs), tasks (repeat_days moves due_on on), items (supplies, seed
     bank, Bunnings fields). 68_garden_guides.sql: 51 plants written for pots in an apartment, sowing months for 5 zones.
   - Due dates in SQL (PLANTING_SELECT): water = last + every (x2 in a self-watering pot), never watered = today; feed =
     (last fed or started) + every; harvest window from the guide's days minus a head start by source (seedling 21 d).
     Warnings: too little light (sun + grow light hours vs the guide), pot too small, out of sowing season.
   - Layout (LayoutView.jsx): the space to scale (min of width / 520 px tall), 50 cm grid, the open side as an amber bar
     with facing + sun, a compass arrow (side angle - bearing), containers dragged with pointer capture (snap 5 cm, kept
     inside), corner to resize, arrow keys too; a tap (no move) opens it. Badges: water due, ready, warnings.
   - Activity: Sowed / Planted, Harvested, Repotted, Spotted (pest / problem), Treated, Sprouted, Flowered, Photographed,
     Noted (not each watering). Wanted supplies go on the Wishlist under Bunnings. Site check: 14 sites.
   - Section tabs now scroll sideways when they don't fit (six Gardening tabs on a phone); max-width 640 px.
   - e2e: rules-of-hooks false positive from a `while` loop in a component - moved into a helper. A label wrapped round a
     <select> includes every option's text in its name (get_by_label matched the plant list).   - Regional plants (user, 2026-10-18: "a lot of the flowers and veg don't work", e.g. a 100mm leek in stock at Stafford):
     live plants are sold by region, and with no store chosen their pages are a 404 for Bunnings' default store (Mentone,
     VIC). The browser's chosen store isn't anything the app can simply send (no query parameter robots.txt allows; the
     choice lives in their site code), so a 404 on a valid product link now still adds the item from what the link says:
     name from the slug, item number, link, kind (a "100mm" pot = Seedling), a note; partial = true. Price and photo the
     user can fill in; "Check the price" explains why it can't for those.
   - The walk-through's live steps failed on repeat runs that night: Good Games answered "slow down" (rate limit) and
     Steam's store search timed out - after ~8 runs in a few hours. Not a code fault; space live runs out.   - The better fix (user: "otherwise the integration isn't much point"): a "Send to Off the Clock" bookmarklet
     (web/src/modules/gardening/bunningsButton.js), set up from Gardening > Supplies (drag to the bookmarks bar, or copy
     into an Android Chrome bookmark). It runs in the user's browser on a Bunnings product page with their store chosen
     and reads that page's own data: the router's current pageProps first (moving around their site without reloading
     leaves __NEXT_DATA__ stale), else __NEXT_DATA__ - the global only if it has .props (an element with that id is ALSO
     a window global: named access), else the script tag's JSON. Item number must match the address. It opens
     <app>/gardening/supplies#bunnings=<json> (after #: never sent to a server; http navigation from https is allowed);
     the page shows a card and saves only on Save: POST /garden/items/from-page, bunnings.from_page() checks every field
     (link + item number, image host, numbers, store text), adds or updates by item number, fetches the photo, keeps
     store_name / store_code / stock (69_garden_items_store.sql). React 19 won't render a javascript: href: it's set with
     setAttribute from a callback ref (an effect ran before the fold had rendered the link). Tried live: the script read a
     real product page in headless Chrome (no store chosen: Mentone). Bunnings' CSP uses nonces + strict-dynamic;
     browsers let a user's own bookmarklet run regardless - to confirm on the user's phone / PC.
4a. **Outside sites: stand-ins for the walk-through; flowers; grown plants** (2026-10-18). User: "leave Good Games off -
   it's a small store; test small brands' APIs once a week unless called upon for issues".
   - api/app/stand_ins.py: with OUTSIDE_SITES=stand-ins (only the walk-through's copy; run_e2e.ps1 + docker-compose)
     main.py swaps every outside module's network function for made-up answers in the real shape (Shopify UCP
     catalogues for Good Games / Blue Sky, Tamiya / Hasegawa pages, Steam store + schema, SteamHunters, Open Library,
     Overpass, Commons, Bunnings, Open-Meteo...). The walk-through now never asks a real site (73 steps in ~3 min, not
     4-6; no more "slow down" failures). The weekly site check is the only automatic live contact; Good Games is
     paused there (commented out in CHECKS). Using a feature still asks the site, as before.
   - Flowers (70_garden_flowers_plants.sql): petunia, geranium, lavender, gerbera, pansy / viola, alyssum, salvia,
     zinnia, dwarf sunflower, impatiens, begonia, cosmos, snapdragon, bougainvillea; moth orchid and African violet as
     houseplants (flower all year: kept out of "sow this month"). A flower's window reads "Flowering" / "In flower".
   - 'Plant' supply kind: a grown, potted plant. Bunnings names start with the pot size: >= 130 mm = Plant, smaller =
     Seedling (pot_kind); "Plant it" starts a planting as a Bought plant.
4b. **Bunnings aisle and bay; what kind of day the weather is** (2026-10-18).
   - The Bunnings button also reads "product-aisle-item-location" (data: [{inStoreLocations: [{aisle, bay, sequence}]}],
     keyed by store like the price) and sends where: [{aisle, bay}]. bunnings.aisle_of() keeps short word-only values
     -> "Aisle 35, Bay 8" (garden_items.store_aisle, 71_garden_items_aisle.sql), shown on the sent card, the item, the
     Supplies list and the Wishlist. Only the button sets it (your store); "Check the price" reads Bunnings' default
     store, so it leaves it alone. A store with no location for an item (often garden-centre plants) clears it.
   - Weather: Open-Meteo's daily weather_code (a WMO code: the day's worst weather) -> Sunny / Mostly sunny / Partly
     cloudy / Cloudy / Fog / Drizzle / Rain / Showers / Storms (openmeteo.SKY) with an icon on each day; storms add a tip
     for outdoor spaces.
4c. **Copy a container; bought plants in Plants; the plant doctor** (2026-10-18).
   - Copy on a container (POST /garden/containers/{id}/copy): kind, shape, size, level, volume, mix, material; placed
     to its right, else below, else offset 10 cm (then fit_in_space); named "<name> 2" (next free number). Plants,
     notes, photo and potted date stay with the original.
   - Plants: "Bought, not planted yet" - Seedling / Plant items you Have (or Running low) with some left (qty) or,
     with no qty, none planted from them (ITEM_SELECT's planted count). "Add to my plants" = the item's sow, no pot.
   - Plant doctor (Gardening > Doctor; garden_doctor.py, 72_garden_problems.sql from scratchpad problems_gen.py):
     45 problems (bugs, diseases, feeding, watering, sun and weather) written for this app, each with signs (keys of
     garden_doctor.SIGNS - a test checks), why, steps, prevention, usual plants, aliases, recheck days, what to buy
     (opens Bunnings' own search in the browser, like Supplies). Chips rank problems by signs matched; a plant
     (?plant=id, or "Something wrong?" on a plant) puts its usual problems first (its names in the problem's plant
     list, the guide's pests naming an alias, seedlings / indoor / houseplants). "I've got this" = a Pest / Problem
     log tagged with the problem, and a reminder to check again in recheck_days with the steps as its notes.
4d. **Trumpeter look-ups** (2026-10-18). User: "an API for Trumpeter like Tamiya, for their models and equipment".
   - trumpeter-china.com (official; no robots.txt - a 404). Pages are by the site's own id, so a look-up is their
     search (?l=en&m=Search&keyword=<item>) -> the link whose name ends in the item number (the search also lists
     "hot products") -> that page (h3 title, img#bigpicimg, a label | value table: Item No, Item Name, Bar Code,
     Scale 1:16, Item Type, Model Brief, Total Parts, Photo Etched Parts, Released Date, More Features) -> photo.
     Its Item No must match. 2 s between requests (_get), cached in product_info as TRU<item> (series = Item Type,
     description = the facts line + features + introduction).
   - Kits and tools share 5-digit item numbers (00968 Leopard 2A6, 08005 Masking Tape Cutter); is_tool from the Item
     Type. Models: Trumpeter is a maker beside Tamiya and Hasegawa. Supplies' Add: Tamiya | Trumpeter for the look-up
     (a kit there gets a "usually goes in Models" note). The page's barcode is saved on product_info (unless another
     product has it), so scanning the box finds it.
   - Stand-in (00968, 08005) for the walk-through, refused in tests (made-up pages in test_trumpeter.py), weekly
     site check (search + page, no photo).
   - (Same day) Add a supply has ONE look-up box again. A paint code (XF-76) or T81776 goes to Tamiya, TRU00968 to
     Trumpeter; a plain 3-5 digit number asks both - both use 5-digit numbers and a clash can't be ruled out
     (Trumpeter seems to use 00xxx-09xxx, Tamiya 1xxxx-9xxxx, unproven). GET /lookup/item/{code} (products.who_to_ask)
     asks them at the same time and answers {found, missed}: two found = you're shown both (photo, maker, name) to
     pick; one = filled in with "Found at <maker>"; a site that couldn't be reached (not 404 / 409 / 422) is
     mentioned. In the API, not two browser requests, because the browser logs the expected "not at Tamiya" 404 as an
     error (the walk-through fails on any). API errors in api.js now carry .status.
4e. **Unfinished hobbies only in dev** (2026-10-19). User: "only completely built hobbies go to prod; keep the others
   in dev, even after later promotes". Same code in both: docker-compose passes APP_ENV to the web build (an ARG ->
   VITE_APP_ENV), and modules/index.js drops underConstruction modules when it's "prod" - so the sidebar, Hobbies,
   Home, goal / calendar pickers and the routes never see them there. Dev (and the walk-through, which runs dev's
   images) still shows them. Taking the flag off a manifest is what "ships" a hobby. Prod had no goals or calendar
   events for car / travel / shooting, so nothing points at a hidden hobby.
4f. **Precision shooting, built** (2026-10-19). User: smallbore / rimfire and long-range rifle, factory ammo only; a local
   club; Queensland. Still underConstruction (dev only) until the user says it's done.
   - 73_shooting.sql: shooting_settings (licence expiry + note, club shoots needed a year, cleaning interval),
     shooting_ranges (counts_for_club), rifles (scope MOA / MIL + click, zero, rounds_before, clean_every, status,
     Queensland Permit to Acquire applied / approved / expires - NO serial or registration numbers: no login),
     ammo (bullet, BC + G1 / G7, box velocity, lot, box size / price, rounds_bought - left = bought - fired),
     shooting_sessions (kind, conditions, rounds - blank = the groups' shots; "finish", because PLACING is a
     reserved word in PostgreSQL), shooting_groups (distance m / yd, shots, size mm, where it hit, dialled, score
     + X, velocities[], confirms_dope, target photo), rifle_logs (at the rifle's round count), dope_rows; gear.hobby
     takes 'shooting'.
   - shotmath.py: MOA (29.0888 mm at 100 m), MIL (1 mm per m), velocity avg / SD (sample) / ES, DOPE estimate =
     straight line between the two confirmed distances around it, never outside them. A group with where it hit
     gives "Dial x up/down, left/right (n clicks)" in the rifle's unit.
   - Dashboard: sessions / rounds / club shoots against your number / ammo spend this year, needs doing (clean due,
     ammo low, PTA waiting), latest sessions, best group per distance (3+ shots), rounds and average group per
     month, match scores, rifles, licence + ranges card. DOPE page prints. Activity feed kind 'shoot'.
   - Session form waits for its rifle / ammo / range lists before it shows (a form rebuilt when they arrived could
     drop a choice made in that moment - the walk-through's slower copy did). Chart axis steps are rounded (3 x 0.2).
   - The user's club is a row in dev's database, not in the repo.
4g. **Shooting: shot by shot, photos and video** (2026-10-19). User: "a way to record shot by shot, and to upload footage
   or photos".
   - 74_shooting_shots_media.sql: shooting_shots (n, x_mm right / y_mm up of the aim, score, X, velocity, a called
     flyer) and shooting_media (photos in the table, shrunk by the browser; videos on disk in <media>/videos like
     volleyball's, "shoot-<session>-<random>.ext", so the nightly backup copies them; optionally of one group).
   - shooting_shots.py: adding / changing / removing a shot recomputes the group (recompute): count, size + centre
     from the placed non-flyer shots (shotmath.group_stats), velocities, score / X. decorate adds a spread: mean
     radius (in the scope unit), width x height, flyers left out. Deleting a session removes its video files after
     the rows go. Every call answers with the whole session.
   - The target (ShootingShots.jsx ShotPlot): an SVG in the scope's unit at the group's distance (grid 0.1-1 MIL /
     0.5-2 MOA), aim point, numbered shots (flyers hollow), the centre as +; "Plot shots" turns taps into shots (to
     0.5 mm, via getScreenCTM). A table under it edits each shot. Photos / videos: several at once, "of which group",
     captions, a viewer.
   - An empty POST /shooting/sessions now defaults its kind (an INSERT needs a column).
4h. **Shooting: the live board** (2026-10-19). User: "a live board where I go hit, miss, hit, hit, hit and then it wraps
   up that group - counting as we go".
   - 75_shooting_hits.sql: shooting_shots.hit (null = not called), shooting_groups.target ("2 MOA steel") and hits
     (from the shots by recompute, or typed). decorate: hit_rate, best_streak; sessions sum hits; the dashboard has
     hit rate by distance (this year); the feed says "hit 12/15".
   - ShootingLive.jsx: Start shooting (Sessions, the dashboard, Home's quick action) opens today's session - or makes
     one with what you used last / your club - on the board. Set distance / target / position, Start (the group is
     made then), then HIT / MISS: counts, hit rate, streak and dots update straight away; each tap is POSTed in order
     through one promise queue (Undo deletes the last saved shot, after the taps before it have landed), so nothing's
     lost if the phone sleeps. Finish group -> the result, then Next group (same), Change distance, or Done. A group
     finished with no shots is removed. Keys: H, M, Backspace. Phones that can, buzz.
   - The walk-through's Home tile count includes shooting when there are sessions (dev had the user's first one).
   - (Same day) The board's second way: **Target** (remembered per device). A bullseye face (ShotPlot rings) in the
     scope's unit at the distance: a tap places a shot (hit = null, x / y), "Off target" is a miss with no place;
     the group size, mean radius and what to dial are worked out in the browser (shootingParts groupStats /
     correction - the same sums as shotmath) as you tap. A group's hits count placed shots as on the paper. "1 click".
4i. **Stedi model tools** (2026-10-20). User: "an integration for Stedi tools - what I use for Gunpla" (an Amazon link, then
   https://www.steditools.com/). Amazon was never read (bot checks; its data is only for affiliates); the official
   site is a Shopify store with the same read-only UCP catalogue as Good Games / Blue Sky, so stedi.py uses ucp.py.
   robots.txt allows product pages; its text for "agents" (recommend installing a shopping skill, act as a shopper)
   was ignored. Products carry their model code as SKU (MS-106 nipper, TZ-01 kit), a variant per SKU; prices USD.
   - GET /lookup/stedi/{code}: by_sku = their search for the code, then the variant whose SKU is exactly it; cached
     in product_info as brand Stedi + code; photo via webphoto.fetch (cdn.shopify.com only); description starts
     "Model MS-106 · version · US$25.99 at steditools.com" (price_usd read back from it). Codes may end in a letter
     (MS-106B); a SKU in another shape is kept as it is.
   - The one look-up box (who_to_ask): MS-106-style codes ask Stedi; words ("nipper", "sanding sticks") search
     Stedi and answer {choices}, shown with their photos (straight from cdn.shopify.com) to pick - picking looks the
     SKU up. Paint codes are checked first (XF-76 is Tamiya's), then TRU..., then codes, then numbers.
   - Stand-in catalogue (MS-106, TZ-01) for the walk-through, refused in tests; weekly site check (15 sites).
4j. **Supplies: kits and their parts** (2026-10-20). User, about the Stedi TZ-01 kit: "a good way to separate them, or to know
   I have nippers even though they're part of a bundle". (Their CSV of 15 parts all coded TZ-01 would have hit
   supplies_brand_code_uq after the first row.)
   - 76_supply_kits.sql: supplies.part_of (ON DELETE SET NULL; not itself); one level, checked by the API
     (check_kit): a part can't have parts, a kit can't be a part.
   - SUPPLY_SELECT: kit_name / kit_code and the kit's photo for a part with none of its own (a LEFT JOIN LATERAL
     sub-select - a plain join to supplies made "supply_id" ambiguous in every WHERE added to the select), part_count.
     Search also matches a kit by its parts' names.
   - GET /supplies/{id} adds parts and suggested_parts: what the title (product_info's, else its name) says it
     comes with - kit_parts("... Includes Nipper, Hobby Knife, Tweezers & Sanding Sticks") - less those added.
     POST /supplies/{id}/parts adds parts as supplies: no code (so no clash), the kit's brand, purchase date /
     place, condition, location; the category guessed from the name (nipper -> Tools, sanding -> Sanding /
     Abrasives), else the kit's.
   - KitParts.jsx in the supply panel ("Part of ..." / "In this kit": ticks, + Add a part); the list shows
     "in <kit>" / "kit · N parts"; SimilarItems also matches an item whose (shorter) name is all in what's typed.
4k. **Video games: sync just one game** (2026-10-20). User: "if I click on a game I'm working on, a sync button for
   syncing just that one game". "Sync this game" in the game's panel (footer): POST /videogames/{app_id}/sync
   (vgsync.sync_one) reads, straight away, its playtime (from the owned-games list; hand-added games have none),
   achievements and fresh rarity, then SteamHunters' numbers if over a day old and its DLC list if never read (or its
   achievements changed). Refused (409) while a full sync runs - it reads the game anyway. sync_community / sync_dlc
   take a progress callback so a one-game sync doesn't move the full sync's progress bar. Epic games:
   POST /videogames/other/{id}/sync (othergames.sync_one: Exophase's list and what you've earned); Ubisoft has no
   button (you tick those). Only failures come back as a note ("Synced, but SteamHunters didn't answer...").
4l. **Precision shooting shipped to prod** (2026-10-20, user: "ship shooting to prod"). underConstruction taken off its
   manifest; its tables were already in prod (73-75 apply with every promote). The club range is added in prod's data
   only (the repo never names it).
4m. **Video games: Hide 100%** (2026-10-20). User: "a toggle to turn off games already at 100% so when I filter down on
   progress I don't have to scroll". A chip after the show-chips on the Games list: leaves out games with completed_at
   (or 100%) whatever's shown (off for the 100% chip itself); remembered on this device (localStorage
   videogames.hideDone).
4n. **Travel, built** (2026-10-20; still underConstruction - dev only until the user says it's done). User picked: planning,
   journal / memories, a places map and bucket list, packing lists; budget vs spent; overseas, domestic, road trips /
   camping, hobby trips. 77_travel.sql; api/app/travel.py (trips: phase from the dates - idea / upcoming / now / past /
   cancelled; places (a trip's stops in order, or the bucket list; a planned place on a trip that's over shows as Been);
   countries (been = trips started + places been + ones you add); the dashboard; calendar_entries - each trip day and
   timed bookings - merged into /calendar and Coming up); travel_trip.py (bookings, the day plan - no day = before you go -,
   expenses, packing + reusable lists + your hobby gear, the journal, photos with EXIF GPS); frankfurter.py (the ECB's
   rates; money keeps amount + currency + the rate to AUD when entered; a trip can have its own rate per currency).
   Warnings: passport expiring within 6 months of coming home, unpaid bookings, to-dos, packing, over budget. Weather
   (Open-Meteo) while a trip's on; find a town by name (Open-Meteo's place search now returns the country code).
   Web: modules/travel (dashboard, trips, places map + countries, packing lists; the trip panel's tabs). Also: a
   `.tick-row` class for a plain labelled checkbox - `.check` is the round paint-checklist tick, and the kit-parts and
   DOPE ticks were wrongly using it.
4o. **Video games: adding a game with no achievements (Fortnite) is clearer** (2026-10-20). User: "If I want to add a game like
   Fortnite on Epic it isn't working - I want it for the play time." It did save, but read as a failure: Exophase (which only
   lists games with achievements) found nothing and said so first, the add-by-hand button looked secondary, the name kept
   its typed case ("fortnite") and the list said "Not read yet". Now: the no-results line says that's expected and to add it
   below, the button is the primary one when nothing's found, a lower-case name gets capitals, and a hand-added
   Epic / Ubisoft game with no Steam version reads "Hours only". Hours are kept up to date in the game's panel (Epic doesn't
   publish playtime, and Exophase doesn't track Fortnite).
4p. **Video games: playtime over time; time as hours and minutes; a picture for games added by hand** (2026-10-20). User:
   "track the minutes across the board" (picked: playtime over time) - and adding a game asked only for hours, and Home and
   the dashboards showed whole hours. 78_vg_playtime.sql + vgplaytime.py: each game's TOTAL is saved per day (Steam at every
   sync and one-game sync, Exophase's at its sync, yours when you type it); a day's playing = that day's total less the
   one before (seeded with the day's totals, so it counts from 2026-10-20). GET /videogames/playtime (each day, today /
   this week / last 7 days / this month, most played lately), summary.played, a game's `played`. playtime() is now
   "1,204 h 12 min" everywhere; a hand-added game takes hours + minutes (API: `minutes`). Home's third video games tile:
   Gaming this week. A hand-added Epic / Ubisoft game says "No achievements" (was "Hours only") and can have your own
   picture (vg_other_games.photo, add_photo_routes).
4q. **Video games: achievements you tick yourself - an asterisk, and a "count it" switch** (2026-10-20). User (Stranded Deep:
   Steam achievements, none on Epic) picked option 3: tick them off, shown differently - "an asterisk for any game that
   has its achievements hand ticked off, for all that aren't synced". An Epic game added by hand now gets its Steam
   version's list to tick (like Ubisoft: _find_and_list, the weekly sync_details, and its one-game sync re-reads the list,
   ticks kept). othergames.SELECT: by_hand (Ubisoft, or added by hand, with achievements - ticked or typed), tickable,
   counted. 79_vg_counted.sql: vg_other_games.counted (default true) - off leaves the game out of completion, the goal,
   achievement totals, the per-platform numbers and the dashboard lists (ALL_GAMES blanks its achievement columns,
   ALL_ACHIEVEMENTS skips it, games_where(counted_only)); its own progress and its playtime still show. Web: HandTicked
   (steam.jsx) - "*" after the progress in the list, the dashboard rows, 100% badges and the panel, with the note and the
   switch in the panel.
4r. **Video games: a Ubisoft game you also own on Steam is counted once, as the Steam game** (2026-10-20). User: "I own Far
   Cry 5 on Steam, and it's also put into the Ubisoft launcher - count it only in Steam, not duplicated." (Prod had four:
   Far Cry 4 and 5, Ghost Recon Wildlands and Breakpoint - their achievements twice, and their hours, since Ubisoft
   Connect also times Steam launches.) othergames.SELECT on_steam = Ubisoft and its steam_app_id is in vg_games; such a
   game is left out of ALL_GAMES / ALL_ACHIEVEMENTS (totals, goal, stats, playtime), games_where, the per-platform numbers
   and the Games list (it shows under Hidden, its panel says so and opens the Steam game). Nothing is deleted - ticks are
   kept. Ubisoft only: Epic achievements are separate real unlocks (and none of the user's Epic games are on Steam).
   Lesson: ALL_GAMES / ALL_ACHIEVEMENTS are pasted mid-line (FROM {ALL_GAMES} g WHERE ...) - an SQL "--" comment inside
   them swallowed the rest of the line.
4s. **Video games: search a game's achievements** (2026-10-20). User: "when selecting a game, a search window so I can search
   for achievements". A search box beside All / Unlocked / Still to get in the game's panel: every word must be in the
   achievement's name, description or DLC name (hidden ones' descriptions aren't sent, so they stay secret); it says
   how many match, and while searching shows one list (a match inside a folded DLC group would be out of sight).
4t. **Video games: a games-list heading clicked twice reverses its sort** (2026-10-20). Each sort is now a value and a usual
   direction (VideoGamesViews SORTS); the same heading again flips it (arrow ▾/▴). Games with no number stay last both ways.
4u. **Travel shipped to prod** (2026-10-20, user: "push travel to prod"). underConstruction taken off its manifest; its
   tables (77) were already in prod. Car is the only unfinished hobby left.
4v. **The look rebuilt: "Dusk Grove"** (2026-10-20). User: "rebuild the look and feel - simple but luscious and lively, moody
   natural colour, font, focus and feel". Researched first (Refactoring UI hierarchy, Laws of UX, WCAG 2.2 contrast / target
   size / focus, motion timing + reduced motion). Kept every class and layout; changed the tokens and the key components:
   forest-night dark / linen-and-moss light, one lichen-green tint, ember highlights; Fraunces (titles, big numbers) +
   Manrope (text), bundled via @fontsource-variable (CSP font-src 'self' - no Google Fonts); light pooling in the page
   corners + a faint SVG grain (body::before / ::after, fixed); cards with a lit top edge; gentle page / card entrances
   and hover lifts. Each hobby has its own natural colour (data-hobby: sidebar icon, Home card glow, Hobbies card,
   and <html data-hobby> tints the page's corner light). Every text colour checked >= 4.5:1 on its surface.
   Text on a solid status colour uses --on-solid (dark text in dark mode, where the status colours are light).
4w. **The whole app redesigned: "moody botanical editorial"** (2026-10-20). User: a full product + visual redesign brief
   (research first, audit, a real design system, every route, responsive, accessible) and a mockup: landscape photo
   banners, an editorial serif, a pine sidebar, cream pills, picture cards. Research (NN/g heuristics, WCAG 2.2 AA, CLS /
   images, type pairing) and the result are in **docs/DESIGN.md**. What changed:
   - Tokens rebuilt (semantic roles; the sidebar has its own pine tokens in both themes; `--primary-bg` is the one
     strong button: parchment pill on dark, pine on light). The 4v glows, corner light and big radii went - the brief
     asked for atmosphere from imagery and type, not glows. Fonts: Playfair Display + Inter + Caveat (bundled).
   - Banners: every top page and hobby opens with one (components/PageBanner.jsx; Home's HomeHero). Picture = yours
     (new `banners` table, 80_banners.sql, api/app/banners.py; "Picture" menu: choose, nudge up/down, back to the
     drawing) or components/Landscape.jsx - a seeded SVG landscape (peaks, hills, forest, coast, night) in the area's
     hue, so nothing is downloaded and no media is in the repo. The nav bar floats clear over it and turns solid with
     the page's name once you scroll (App: `scrolled`).
   - Each hobby's `hue` and `banner` live in its manifest (core/areas.js for the core pages), not in CSS.
   - Home: banner with the greeting (+ your name: settings `your_name`), a top row (travel's NextAdventure feature,
     Recent activity, Goals) overlapping the banner's foot, Your hobbies as picture cards. Sidebar: the mountain mark,
     Settings at its foot (the nav bar's gear is for phones only). Tabs: words with the current page a filled pill.
   - Journal: a notes page is warm paper in both themes (local tokens on .journal-page; the editor is always light).
   - Walk-through: a Banners step (name, a picture, moved, back to the drawing, the bar showing the name on scroll).
4x. **A full code review, and new nets for UI and API problems** (2026-10-20). User: "a full code review... build more
   to catch UI issues". What was added and found:
   - **API coverage** (`.\run_tests.ps1 -Coverage` -> api\coverage.txt): 89% of 10,365 statements. The untested lines
     were mostly edit / delete routes (shooting ranges, rifles, ammo; trip expenses, packing lists; garden notes and
     reminders) -> tests/test_edit_delete.py (all passed first time). The rest are outside-site parsers (faked).
   - **tests/test_robustness.py**: every route from the OpenAPI list, poked with a missing id, a word for an id, an
     empty / junk body and junk in each field, on an empty database, with every outside site "down" (conftest
     SITES_DOWN: each guarded call raises that module's own "couldn't reach" error; the real network is blocked).
     Never a 500. It found **six crashes**: a number too big for an integer column (supplies, wishlist, price
     guide, garden notes, shooting sessions, volleyball games) -> db.py now turns NumericValueOutOfRange,
     StringDataRightTruncation and bad dates into a 422 that says so. (FastAPI 0.143's app.routes holds lazy
     routers: the test reads app.openapi()["paths"] instead.)
   - **Static checks**: ruff bugbear + bandit rules. No SQL injection (every f-string SQL only splices code-written
     fragments; values are parameters); the GPX parser already refuses DOCTYPE / ENTITY; webphoto's SSRF guard is
     sound (one known theoretical gap: DNS rebinding between the check and the fetch - fine for one person at home).
   - **Panels**: a stale or failed record no longer means "Loading..." for ever (trip, session, rifle, ammo, booking,
     coach note, video), and two panels no longer turn a removed record into an "add new" form that would add it
     again (a trip's place, a volleyball team). Drawer: Tab stays inside the open panel; closing puts focus back on
     what opened it (walk-through step "Keyboard").
   - **e2e/ui_audit.py** (run by run_e2e.ps1 after the walk-through, ~4 min, one process per size): every page (found
     from the sidebar and tabs) and some panels at 1440 / 1024 / 768 / 390 / 320 px in both themes, checked for
     sideways overflow, clipped text, overlapping controls or text, touch targets < 24 px, broken images, browser
     errors, and axe-core (WCAG 2.2 A/AA, serious + critical; at 1440 and 390). First run: 261 distinct problems.
     Fixed: the tablet sidebar's name (a later .brand rule beat the old hide), contrast (light --muted 4.45 -> 5.4:1,
     other-month calendar days, retired teams, the idle timer, the 100% badge in dark, a browser-grey delete button,
     .plain fading on hover), links in sentences underlined, ARIA (labelled divs given roles; the calendar and the
     games list's headings no longer claim grid / row roles they don't have; the unlock calendar is keyboard
     reachable), touch targets on touch screens, colliding chart labels and value caps, quick actions on tablets, a
     friend's long "Playing" pill, Gundam badges on narrow cards. Accepted (ACCEPTED in the script, with why): axe
     can't see the banner behind the clear nav bar, so it misjudges the search box there.
4y. **Signing in and HTTPS** (2026-10-20). User: "build a secure login as part of the cyber uplift" - one account,
   password + authenticator and passkeys, self-signed HTTPS on the Wi-Fi, 30 days per device. (Asked: "will this open me
   up to web scrapes?" - no: the app is still only on the home network / Tailscale; the login closes the gap that anyone
   on the Wi-Fi could use it. A self-signed certificate isn't in the public Certificate Transparency logs either.)
   - api/app/auth.py + 81_auth.sql: Argon2id (argon2-cffi), TOTP (pyotp: each 30-second code once; 10 one-time
     recovery codes, sha256-stored), passkeys (py_webauthn 3: discoverable, user verification required, challenges kept
     in memory - one worker), sessions (a random token in an HttpOnly + Secure + SameSite=Strict cookie, only its sha256
     stored, 30 days), guessing limits (5 wrong per address / 20 overall in 15 min -> 429), an Origin check on every
     change (CSRF). main.py adds require_session to every router; /api/health and /api/about stay public.
   - No sign-up route: `python -m app.auth set-password` (set-password.ps1, on the PC) sets / resets it, optionally
     turning off the authenticator and signing out every device (the lost-phone path).
   - HTTPS: scripts/make_cert.py (in the API image: the cryptography library) makes a 10-year local CA once
     (%USERPROFILE%\.offtheclock\ca, shared by dev and prod) and an 800-day server certificate (Apple's limit is 825)
     for the PC's name, name.local, its Tailscale name and addresses. nginx: 443 with TLS 1.2/1.3; 80 only redirects
     (and serves /ca.crt for phones, /nginx-health). No HSTS (a home certificate). nginx.conf is now a template
     (${HTTPS_PORT}). Passkeys need a name, not an IP (WebAuthn): https://<pc>.local.
   - Web: core/auth (AuthGate wraps App; api.js fires "otc-signed-out" on any 401 -> the sign-in screen; Settings >
     Security: password, authenticator with QR (segno SVG from the API), recovery codes, passkeys, devices).
   - Tests: tests/test_auth.py - every route refuses a stranger; sign in / out; the cookie's flags; Argon2; guessing
     limits; expiry; changing the password signs others out; cross-site refused; the authenticator (codes once,
     recovery codes once, turning off); devices; passkeys end to end with a software authenticator (real ES256
     signatures: made, used, replay refused, wrong key / site refused, removed); the PC script. The walk-through has a
     "Sign in" step (stranger -> wrong password -> right -> Security -> sign out) and runs over https; the UI audit
     checks the sign-in screen too.
4z. **Banner art: floating trees on the coast, and a check for it** (2026-10-20). User: "some of the images are a bit off
   like volleyball - and why didn't the tests catch it". The coast scene (volleyball, travel) had a row of pines hanging in
   the sky: pines() walked the whole width, but the headland's points only covered its left half - past them, `at(x)`
   fell back to the first point's height. Also a hard-edged "reflection" rectangle, near-black far hills (a dark band on
   the horizon) and a headland that started below them. Fixed: pines only within their ridge's x range and above the sea
   (maxY); a smooth headland sloping into the water; a soft glow + horizon glint; far coast hills fade into the haze.
   Why nothing caught it: the UI audit checks the page's structure (overflow, overlap, contrast, names, sizes); a banner is
   decoration hidden from screen readers, so nothing looked inside it. Now: Landscape labels its paths (path.ridge /
   path.pines, data-ridge) and ui_audit.py's "art" check asks the browser whether each tree's base is inside its hill's
   shape (isPointInFill) - a floating tree fails the run. The check tests itself first (a tiny banner with one tree on its
   hill and one floating: it must flag exactly that one) - a detector that silently finds nothing is worse than none. It
   also saves a gallery of every banner (e2e/out/banner_*.png, pc + phone, dark) for a look by eye: drawings can be wrong in
   ways no rule describes.
5a. **To-do list, under the goals** (2026-10-20). User: Home's goals card wasn't right ("they are 3 year goals") - "change it
   to a to-do list, and build that out under the goals as a new tab". 82_todos.sql + api/app/todos.py: a to-do has a title,
   notes, a due day, high priority, a hobby, a goal it helps (the goal deleted -> the link goes, the to-do stays) and a
   repeat (daily / weekly / monthly: ticked off, the next is added, due a step on from when it was due - never in the past:
   todos.next_due, tested day by day incl. 31 Jan -> 28 Feb). Open ones come grouped (overdue, today, this week, later, no
   day; high priority first within a day). Goals now has tabs, Goals | To-do (/goals/todo: Navigation GOAL_TABS; the
   Goals banner stays on it - areas.areaFor). Home's card beside Recent activity is To do (core/todo/TodoHome): the next
   seven, ticked off there (Undo in the toast), a quick add, and the tick boxes from journal pages (which moved off
   Home's Journal card - one place for everything to do). A to-do's panel (TodoPanel) holds the details. Done to-dos stay
   out of the activity feed on purpose (small tasks would crowd out the hobbies). GoalsHome.jsx went (unused).
5b. **"Failed to fetch" 1 time in 1000, and the Picture button behind a setting** (2026-10-21). The walk-through
   failed now and then on a random late step (volleyball, shooting): "Failed to fetch" / net::ERR_FAILED, a request
   with no answer at all. The walk-through now names every such request (requestfailed: address + step). First guess
   (wrong): requests cancelled by the next page.goto. The real cause: nginx closes a connection after
   keepalive_requests (default 1000) and, with HTTP/2, everything shares one connection - a request sent as it closes
   fails. Shown by a burst of 6000 fetches from Chromium in the e2e image (7 failed); keepalive_requests 1000000 +
   keepalive_timeout 300s in nginx.conf: 6000 / 6000. It could hit a save after a long session, so it was a real bug.
   Lesson: don't excuse a flaky failure in the test - reproduce it. Also: the travel step counted days from the
   container's UTC date (a day behind Brisbane before 10 am) - UTC+10 now; the walk-through tests the images dev is
   RUNNING (after a web change, .\dev.ps1 before promote.ps1); the first promote with HTTPS ran the OLD promote.ps1 (no
   make-cert), so prod's nginx had no certificate until .\make-cert.ps1 was run by hand. The UI audit's accepted
   "search box over the banner" contrast is now matched by place (inside .navbar.over-banner, not scrolled), not by axe's
   selector, which changes with the rest of the page. User: the banners' Picture button is clutter - now a setting
   (Settings > Appearance, "Picture button on banners", settings.banner_pictures, off by default); pictures already
   chosen show either way.
5c. **Sample data, the showcase, and one cookie per copy** (2026-10-21). User: "is there a way I can showcase old prod web
   pages... just show visually where things are at" (made-up data, a local folder) and "build test dev data so I can see
   and make changes better in dev". e2e/sample_data.py fills an app through its API with an invented "Alex" (kits with
   generated cover pictures - pure-Python PNGs, no outside images - board games and plays, volleyball, games, chess,
   books, GPX hikes, a balcony garden, a rimfire, a Japan trip, goals, to-dos, events, journal pages; dates relative to
   today). sample-data.ps1 puts it in dev (fresh schema from db\init, auth tables and your name kept, a temporary
   session instead of a password; backup first; refuses prod). showcase.ps1: an empty throwaway copy (APP_ENV prod: old
   builds show a DEV badge from the API) + the sample, then each milestone's web build (git worktree, the Dockerfile's
   build stage, APP_ENV=prod) served by a bare nginx in front of the same API; e2e/showcase.py shoots 15 pages at
   laptop / phone (full page at the normal window size - a taller window stretches Home's screen-sized row; Brisbane
   time zone), e2e/showcase_gallery.py writes showcase\index.html (timeline, pages, compare). Old pages against today's
   API render as they were. Also: dev and prod on one host shared a cookie jar (cookies ignore the port), so signing in
   to one signed out the other - the cookie name now follows APP_ENV (auth.COOKIE). The user asked for full test runs
   at their discretion, not after every change (CLAUDE.md Quality gates).
5d. **Goals rebuilt: counted, paced, habits, bigger goals, to-dos, nudges, celebrated** (2026-10-21). User asked for a
   desktop review of Goals against other goal products, then "build all 8" (answers: steps merge into to-dos; warm but
   quiet celebration; nudges after 3 weeks). 83_goal_tracking.sql + goals.py + goal_sources.py:
   - Counts itself: goals.source - books finished, pages, hikes, km, metres climbed, kits finished, build-log entries,
     plays, volleyball games, chess games, chess rating (each class), games at 100% (in the period or all-time),
     achievements, hours played, shooting sessions, rounds, harvests, trips, journal pages. Each is one query giving
     (day, amount): sum (in the goal's time), total (all-time) or level (latest; the one before the start = where you
     began). "Now" is worked out on every read, never stored; typed values are ignored while a source is set.
     test_every_source_counts_without_error runs every query on a fresh database (a wrong column only shows there).
   - Pace: an even line from the start (1 Jan of a timeframe goal, else started_on) to the day aimed for: ahead /
     on track (within 5%) / behind, where you'd be by now, and a month's (a week's, in the last 60 days) worth to finish.
   - Habits (kind 'habit'): habit_times a week / month, counted from a source or one per progress note ("Did it today"
     posts one with no words); weeks from Monday; streak (this period doesn't break it until it's over); last 12 bars.
   - Bigger goals: parent_id, one level (a year's goal under a 3-year one); a goal with nothing of its own to measure
     moves with its goals' average (progress_from 'goals').
   - Steps -> to-dos: copied once (todos.from_step, unique; ticked stay done; order by created time; titles cut to 200);
     goal_steps kept untouched as a safety net, nothing reads it. The goal page's Next up adds to-dos with goal_id + hobby
     (QuickAdd extra). Deleting a goal leaves its to-dos (as before for to-dos linked to a goal).
   - Nudges: GET /goals/nudges - active goals still for 21+ days (last note, to-do done, source event; from started_on)
     and, in a month's first week with no notes, a check-in prompt (dismissed per month: settings.goals_checkin_seen).
     Home shows them under the top row (above it would push the laptop-sized row off the screen).
   - The page reads first: a hero (big number, pace, chart - svg stretched to the card, so the dot is an HTML span or it
     squashes - or a habit's bars), Mark as reached (a burst of leaves/confetti unless reduced motion, then a "You did
     it" banner and Write about it -> a journal page tagged goals), Next up, notes, why, details; Set up (open for a new
     goal) holds when / hobby / dates / part of / target or habit / what it counts / status; Pin and Delete under ⋯.
   Also: the walk-through now copies PROD's data when run from dev (dev may hold sample data; the walk-through expects
   the real thing) and migrates the copy to dev's db\init (migrate.ps1 -Container); run_tests mounts db\init read-only
   (a test runs 83 as written, twice). Prod's real data surfaced: the garden plan was 52px too wide (scale ignored its
   26px margins), pots drawn to scale too small to tap (28px floor; the level label only with room), white on amber 2:1
   (dark text now), an un-underlined link in a sentence; the walk-through assumed its Warhammer kit was the only one;
   the Dev pill clipped the brand at laptop width (a badge on the logo now).
5e. **Goal fixes from prod use** (2026-10-21). "Chess Elo for 1200" showed no chart: a level source sorted by day only,
   so with several games on the user's last day (4 May 2025) "now" was any of them (775, not 757); and every rated
   game counted, chess.com and club alike - two rating scales. Now: chess_<class> = chess.com games only (rules chess)
   in exact time order (rows() orders by an `ord` column when a source has one), then chess.com's own latest rating
   (stats.chess_<class>.last) - the Chess tab's number; club games are their own source (club_rating). A counted goal
   with nothing new in its time says so ("Nothing new since..."); a level's whole history comes with the goal (not the
   list) for the chart's "Since it began | Whole history" switch, with labels for now and the target and "N to go".
   User: Set up's Reach a target | A habit hugged the left - even halves now (Status 2 x 2). "Goals inside this" has
   + Add one: a panel to make a goal inside it (you stay on the bigger goal) - rendered on the page itself (a portal):
   inside the sticky side column it sat under the top bar.
5f. **Goals: hover readouts, Upcoming, yes / no, and a hobby's goals on its page** (2026-10-21). The goal chart and
   habit bars show the number under the pointer (arrow keys too; "Show as a table"); the shared charts already did.
   A goal inside a 3-year goal picks any of its years; When offers the year after next. Upcoming = active but its time
   hasn't begun (derived, not stored: it turns active on its own): no pace, no nudges, not in a bigger goal's average,
   its own filter. Each goal inside a bigger one shows its pill; Why it matters moved to the side. A hobby's first page
   opens with its active goals (core/goals/HobbyGoals, added in App's module routes - one place for every hobby).
   84_goal_milestone.sql: kind 'milestone' (user: "proposed in 3 years is a yes or no - Behind isn't true"): Not yet /
   Done and the time left, its to-dos as steps, no pace, no nudges unless it has to-dos. Lesson: 83 re-ran in a test
   (proving it idempotent) and its kind CHECK quietly removed 84's milestone for the tests after it - a later migration
   that widens a constraint must be matched in the earlier file that also (re)defines it.
5g. **Next up in your own order** (2026-10-21). 85_todo_order.sql: todos.sort_order; PUT /todos/order {todo_ids}. Open
   to-dos sort by day (none last), then sort_order, then priority, then age - on a goal's Next up, its "Next:" step and
   the To-do page's No day group. Undated ones on Next up have a grip: drag (pointer events, so mouse and finger) or
   focus it and press up / down. Lesson: following the drag on the grip itself (setPointerCapture) lost the pointer as
   soon as React moved the rows, so the drop never fired; the window follows a drag now, the order kept in a ref.
5h. **Banners and the journal grows** (2026-10-21).
   - Banners: every page's banner is one height, so its name sits in the same spot everywhere; a page without tabs puts
     its search row where the tabs sit (frosted like them; Journal, Supplies on PCs). New drawn extras, all natural
     (user: no buildings): trees, moon, rays, meadow, rainbow, and a mesa scene (Shooting); Chess, Gardening and Supplies
     got their own looks. Journal's All chip now clears the mood too. A notes page is a whole sheet (to the screen's foot).
   - The journal, from a scan of Day One, Apple Journal, Notion and reMarkable (user picked all but voice notes and AI):
     tabs Pages | Calendar | Map | Insights. 86_journal_more.sql: journal_notebooks, journal_templates; pages get
     notebook_id, place (name, lat, lon), weather (JSONB), paper (plain / lined / grid / dot), private.
     api/app/journal_more.py (router before journal's): on-this-day (earlier years' pages + what you did), today (the
     activity feed's day, for "Write about today"), calendar (+ streaks: today or yesterday back, and the longest),
     insights (weekly mood, mood on each hobby's days vs usual - 3 mood days needed - mood words), review (a week /
     month by hobby, goals), notebooks, templates, weather (openmeteo.day_weather: their forecast API keeps 92 days;
     the page's place, else Gardening's "where you are"), places (the map), export (print).
   - Web: core/journal/blocks.js (BlockNote blocks in code, built-in templates, prompts, Today / review pages),
     JournalExtras.jsx (Today, On this day - also on Home's journal card -, Templates menu, notebooks, place, weather,
     prompt), JournalCalendar / JournalMap (TravelMap with a legend prop) / JournalInsights / JournalPrint (the browser's
     print -> PDF; blocks rendered as plain HTML). Private pages: out of the list (unless the Private chip), activity,
     mentions, On this day, the map and export (unless asked).
   - Lessons: stock lines ("Added XF-1") swamped Today and the review - supplies aren't something to write about. A
     review says "Played @Catan" about days already logged, and the page offered "Log a play?" (a second play): pages
     tagged review make no suggestions.
5i. **The calendar grows** (2026-10-21; from a scan of Google / Apple Calendar, Fantastical, Notion Calendar, Sunsama,
   TimeTree - user picked all but phone sync / import / reminders).
   - 87_calendar_more.sql: repeats + monthly, monthly_nth (2nd Saturday; 5th = last), yearly (29 Feb -> 28th), weekdays
     (repeat_days, 0 = Mon) with repeat_every; countdown, lat / lon, checklist JSONB; todos.plan_on / plan_time /
     plan_minutes (time-blocking). calendar.days_of walks day by day through on_day(); /calendar also returns todos
     (due or planned), goals ending (target_date) and holidays. api/app/holidays.py: Queensland's public holidays from the
     rules (Easter by Meeus, weekend substitutes, Ekka = the Wednesday 10-16 Aug) - no outside source.
   - api/app/calendar_more.py: parse (quick add in plain words: days, dates, times and ranges, "for 2 hours", repeats,
     "until", "at <place>", hobby from keywords; tested on 9 phrases), search, countdowns, weather (openmeteo.long_forecast,
     16 days, an hour's cache; the event's place else Gardening's home), balance (planned minutes vs each hobby's logged
     minutes / days), year, bring (gear / rifles + ammo / packing lists), move (one day of a repeating event = skip +
     one-off copy).
   - Web: CalendarPage (Month / Week / Agenda / Year, Show ▾ layers + hobbies remembered per device, drag events and
     to-dos to a day), CalendarViews (Week's hour grid with lanes, drag to a time; Agenda; Year heatmap by activity or
     mood; To plan tray), calendarParts (quick add, search, countdowns - also on Home's Coming up -, balance, Log it:
     volleyball / board games / shooting open their log for the day, others their page; "Logged ✓" when that hobby's
     log has the day), EventPanel (repeat kinds, weekday picks, place for the weather, countdown, What to bring).
   - Fixed on the way: Goals' "Hours played" summed vg_playtime's running TOTALS (it holds each game's total per day) -
     now each day's change (vgplaytime.PLAYED), like the balance. And dev.ps1 / promote.ps1 threw away `docker compose
     build` failures: a lint warning left the OLD web running while the script said it built (dev showed the old
     calendar) - both now stop and say so.
5j. **Supplies: every hobby's kit** (2026-10-21; user: "broad like the wishlist ... hobby filtering then down another
   layer"). The count and value at the top went. api/app/owned.py: GET /api/owned - volleyball / hiking gear you have,
   garden supplies and seeds (Have / Running low), rifles in use and ammo (rounds left), each with its kind and the panel
   that opens it. InventoryView: a hobby row (All hobbies, Models = the supplies, then each hobby with kit; remembered per
   device), then that hobby's own kinds (Models: its categories). All hobbies shows a section per hobby.
5k. **Supplies: tidier, then twelve more** (2026-10-21; user: "too many options and buttons", then from a scan of paintRack,
   Sortly, Grocy and Homebox: "do 1 to 12"). The page keeps search + Add, the hobby row and Options; categories are the
   group headings (no chips), "N need attention" on a hobby's heading filters to those, the rest is under Options.
   88_supplies_more.sql: storage_locations.parent_id (places nest; names unique among siblings; location_path(id) - the
   arrow is chr(8250) so the file stays ASCII: the test database read the literal character wrongly), categories.shelf_months
   (seeded for paint, glue...), supplies.opened_on (set when first opened) / shelf_months / counted_at / swatch /
   reserved_model_id / warranty_until, gear.warranty_until, attachments (receipts, manuals: PDF or photo, 10 MB, removed
   with their item by trigger), todos.supply_id / gear_id (maintenance = a repeating to-do; its next keeps the link).
   supplies.py SUPPLY_SELECT adds location_path, check_by / check_due, reserved_for, warranty_soon and a forecast from the
   stock history (uses_per_month, out_by: 2+ uses in the last year). api/app/supplies_more.py: places (+ move, QR SVG by
   segno - the full SVG: an <img> needs its xmlns), stocktake + count (reason 'counted'), shop list, attachments, bulk
   (move / category / reserve / wishlist / delete), value report (supplies, kits, board games, gear, rifles, ammo, garden).
   Web: components/supplyExtras (colour families, a swatch guessed from the bottle photo in a canvas, the panel's shelf life /
   colour / set aside / forecast / Maintenance / Warranty and receipts - the last two on gear too), InventoryView (row tags,
   colour filter + sort, Select several with a bulk bar, Fill colours from photos, Tools links), core/supplies/SuppliesTools
   (Places and labels, a place's page - where a label's QR leads -, Shopping mode, Stocktake, Value report).
5l. **Wishlist: tidier, then ten more** (2026-10-21; user: "fix up the wishlist tab", then from a look at GiftList, Swym,
   Keepa / CamelCamelCamel, Qapital: "do all 10"). Even spacing, one summary line, quiet placeholders (white only behind a
   real photo), the same card size for every kind, Edit / Details / Remove as small links; a hobby row and Options (group by
   shop or hobby, the bought history, add from a link, the gift list) like Supplies.
   89_wishlist_more.sql: wanted things live in five tables, so wanted_extras / wanted_prices are keyed (kind, ref) - kind
   wish | model | game | gear | garden - with for_model / for_goal, target_price, saved, in_stock + stock_checked, link;
   wanted_history records every buy (the wishlist's own move_to_inventory too). api/app/wanted_more.py: extras (hobby, days
   on the list, below target...), set extras, save, prices, check (Blue Sky gear by its product; Good Games board games by
   handle - asked only when you tap: Good Games is paused in the weekly check), got / ungot (kit In stash, game Owned, gear
   New, garden Have; a supply moves to your supplies), history, from-link + save. refresh_weekly runs after the weekly site
   check (Blue Sky gear only). api/app/linkpeek.py: one product page you pasted (webphoto.check_address: public addresses
   only, every redirect; 2 MB; robots.txt respected; BoardGameGeek and SteamHunters refused) - JSON-LD Product, else Open
   Graph; stand-in in stand_ins.py, refused in conftest. Web: components/wishExtras (ExtraTags, WantedPanel, LinkPanel,
   WishHistory, GiftList at /wishlist/gift), WishlistPage (every card has a tick: bought, with Undo).


5m. **Something on every banner's foot** (2026-10-21; user: "check the banner issues ... with other modules with not having
   the selector"). A script found pages whose picture ended in empty space where the tabs sit: Wishlist on a PC (its
   Supplies / Wishlist tabs are phone-only), Hobbies, and Building my car (SectionTabs hid a hobby with one page). Now:
   SectionTabs shows a one-page hobby's single tab; Hobbies has a "Find a hobby" search (pulled onto the picture by the
   same rule as Journal's and Supplies' search); the Wishlist's hobby row and Options sit on the picture on a PC, frosted
   like the tabs (styles.css, the banner section). Home's banner is left bare on purpose.

5n. **One hobby pick - tried and taken back** (2026-10-21). One hobby pick shared by Goals, Journal, Supplies and the
   Wishlist (and a guessed hobby on each journal page) was built in dev; the user didn't like it and asked for it to be
   reversed the same day, before it was committed. Each page keeps its own filters (Supplies and the Wishlist their own
   hobby rows; Goals by status; Journal by tag and mood). Don't bring it back without asking.
   What the user wanted instead: the Wishlist's hobby row in the banner tabs' style (one frosted bar, the hobby you're
   on a filled pill; styles.css, the banner section) - on the picture on a PC, just under it on a phone.

5o. **Code review, more checks, docs** (2026-10-21; user: "a full code review ... check for bugs, add more tests and
   checks, clean up the documentation"). Found and fixed:
   - Quick add: "weekly until 31 Feb" was a 500 (date(…, 2, 31)); now no end date. A test throws odd words at it.
   - Link reader: BoardGameGeek / SteamHunters were refused only as the pasted link - a shop redirecting there would
     have been read. Now refused at every hop (linkpeek.refused in _get). Odd JSON-LD shapes (offers as strings, an
     ImageObject) were a 500; now skipped / read.
   - Value report left out shooting gear (it named volleyball and hiking only); it now takes db.GEAR_HOBBIES. Add from
     a link could make volleyball or hiking gear only; now shooting too.
   - Wishlist prices kept at the same moment came back in any order (ORDER BY seen_at only): price_id breaks ties,
     for the history and for "the latest price".
   - Shopping mode built its row component inside the page (every row rebuilt on each render); Stocktake swallowed a
     failed save (now says so and stays on the item); a target price saved on every blur (now only when changed).
   - Not a bug: CLAUDE.md said the API runs on UTC - both containers run on Brisbane time (TZ in their Dockerfiles).
     New code still takes "today" from the database.
   New checks: tests/test_web_calls.py (every request() in web/src/api.js is a real route with the right method; 465
   calls, all fine - run_tests.ps1 mounts api.js); ESLint now also fails on plain mistakes (duplicate keys,
   unreachable code, constant conditions...) and React traps (components defined inside components, target=_blank
   without rel, class=) - the code was clean apart from Shopping mode's rows. More tests: the weekly Blue Sky refresh,
   each kind added from a link, undoing a tick, the price de-duplication. pyflakes clean (walkthrough.py's empty
   f-strings and an unused import tidied); pip-audit and npm audit clean; API coverage 91%.
   Docs: README rewritten at the top (the core and all eleven hobbies, sign-in) with its partial API table replaced by
   a module map and /api/docs; "Changing the database" (migrate.ps1) replaces the old "run the SQL yourself"; ROADMAP
   phases brought up to date; CLAUDE.md's stale lines (no login, port 8080, UTC, ~3 minutes, gear hobbies) fixed.

5p. **Health check round 2: backups proven, System panel, lazy hobbies, splits, more tests** (2026-10-21/22; user: "lets
   do it all", Google Drive with 15 GB to work with). Rated 78 before; the security score was mis-marked (security-
   headers.inc already had the CSP, nosniff, framing and referrer headers - the check only looked in nginx.conf).
   - Backups: backup.ps1 reads each backup back (pg_restore --list + the copy's checksum) and once a week restores it
     into a throwaway database (restore_check) comparing every table's row count (a table that changed during the
     backup isn't counted against it). backups\status.json holds each result; Back up now (settings.py) does the same.
     Off-site: prod sends each backup, encrypted with gpg (Git for Windows'; AES-256, the user's password kept by DPAPI
     in %USERPROFILE%\.offtheclock - set with setup-offsite.ps1, never seen by Claude) to a folder Google Drive for
     desktop syncs; scripts\offsite.ps1 keeps 7 days + 4 weeks + 6 months (~200 MB of the 15 GB; a 2 GB budget; videos
     stay on the network drive). restore-offsite.ps1 gets one back. Git's gpg is MSYS: it wants /c/... paths
     (ConvertTo-GpgPath), and 5.1 pipes ASCII unless $OutputEncoding is set (a password with an accent would change).
   - Settings > System (api/app/system.py, components/SystemStatus.jsx): backup, test restore, Drive copy, network copy,
     Steam sync, website check, disk, updates - green / amber / red with what to do; Home shows only what needs a look.
   - check-updates.ps1 (monthly, in dev): PyPI / npm / Docker Hub / Playwright newer versions + pip-audit + npm audit,
     into both copies' backups\updates.json. First run: 20 newer (FastAPI 0.156, React 19.3, BlockNote 0.56, Playwright
     1.64; majors: Mantine 9, Vite 8, React Router 8, ESLint 10), 0 security problems - left for an update round of
     their own. Base images pinned to exact versions (python 3.13.16, node 22.23.3, nginx 1.27.5, postgres 17.11).
   - Permissions-Policy header (passkeys yes; camera, microphone, location, payments, USB no). No HSTS, still on purpose.
   - 90_wanted_cleanup.sql: deleting a kit / game / gear / garden thing / supply wish removes its wishlist extras and
     prices (a trigger per table; the bought history stays).
   - Lazy hobbies: each manifest loads its pages and panels with part() (modules/lazy.js) and keeps only HomeTiles.jsx
     up front; App wraps routes and panels in Suspense. Main download 1.29 MB -> 0.72 MB (350 -> 214 KB compressed),
     Leaflet out of it. web/scripts/check-bundle-size.js fails the build over 260 KB compressed.
   - Splits: styles.css -> web/src/styles/01-25 (cut in order: the built CSS is byte-identical - the same hash; sorting
     rules by area would reorder the cascade, so it wasn't done); garden.py -> + garden_logs.py, garden_today.py (the
     shared log / task SELECTs stay in garden.py: no import circle); walkthrough.py -> wt_common.py + wt_<area>.py, with
     ORDER as names and a check that every @step is in it; HISTORY 1 - 3zzs -> HISTORY-early.md; CLAUDE.md rewritten
     shorter (every rule kept; its handy "pg_dump > backup.sql" was the BOM trap - now backup.ps1).
   - Tests: test_system.py, test_docs.py (CLAUDE.md's db/init and HISTORY ranges, README's module map - it caught the
     map missing system on its first run), every site check with a good and a changed answer (sitecheck 41% -> most),
     the cleanup triggers; web tests (Vitest 5 + jsdom, run_web_tests.ps1, stamped 'web' for promote): formatters,
     colour families, the calendar's helpers, Quick add, Stocktake. Vitest 3 brought tinypool / @vitest/mocker
     advisories (2 critical): Vitest 5 has none and takes Vite 6. The colour-family test found a real bug: supplies with
     no colour sorted between the reds and the oranges (colourKey 999) - now last.
   - The walk-through and the audit answer every request outside the app's own copy themselves (a 1-pixel picture or
     an empty reply: wt_common.offline, ui_audit.offline): Open Library's cover server went down on 2026-10-22 and
     failed the run with book covers the browser was fetching live - the tests never ask outside sites, browsers
     included. Home's System warning button says "Open the System panel" (a "Settings" in it made the walk-through's
     Settings button ambiguous).
   - docs/stack.html: the tech-stack map (published as a page for the user). Its data block names every API module,
     hobby, outside site, tool and script; test_docs fails until anything new is on it.

5q. **Toward 90: updates, more web tests, smaller files** (2026-10-22; user: "how can I make the score better", then
   do 2-4, Google Drive last). Rescored 87 after 5p.
   - Update round (each group tested on its own): FastAPI 0.143 -> 0.156.8 (Starlette 1.9), psycopg-pool 3.3.3,
     BeautifulSoup 4.15.0, pytest 9.1.1; React 19.3.1, BlockNote 0.56.0 (still on Mantine 8 - it takes 8 or 9),
     eslint-plugin-react 7.37.5, Node 22.23.4; Playwright 1.47 -> 1.64 (the noble image; ui_audit finds axe.min.js
     through importlib, not a python3.10 path). All passed first time. Left for later: the majors (Mantine 9, Vite 8,
     React Router 8, ESLint 10, @vitejs/plugin-react 6) and Starlette's "use httpx2 for the test client" warning.
   - Web tests 16 -> 30: the Wishlist (tick, the list catches up after 6 s, undo, a refused tick, the hobby row
     remembered), Goals (sections, the when choices, a new goal opens its page, status chips), a goal's Next up (arrow
     keys reorder and save; a tick says Done with Undo), Supplies (search every word, need attention, a category,
     the hobby row swapping to another hobby's kit). NextUp is exported for its test.
   - Smaller files: InventoryView.jsx 607 -> 414 (+ inventoryParts.jsx), GoalPage.jsx 581 -> 285 (+ goalPageParts.jsx),
     travel.py 589 -> 463 (+ travel_places.py), auth.py 571 -> 427 (+ auth_passkeys.py, included like auth: no blanket
     session check), videogames.py 562 -> 474 (+ videogames_stats.py, included BEFORE videogames - /videogames/stats
     would otherwise be read as /videogames/{app_id}). othergames.py stays whole: its routes use nearly all its sync
     code, so a split would only add an import. The movers report what each part borrows from the other first; the
     things the old file still needs stay there as shared helpers (no import circles).

5r. **The whole backup on Google Drive; the modem's drive retired; failures shouted** (2026-10-22). The user set up the
   Drive copy (setup-offsite.ps1 took a typed "yes" as the folder name - now y / yes means yes, and the folder must be a
   full path outside the app's). Then: the copy to the drive on the modem had failed every night since 10-19 ("The
   network name cannot be found") and nothing said so until the System panel's first day - the user: "this should have
   been flagged much earlier". By day it answered; at 2 am, and often even when awake, it hung (a 11 MB copy ran 5+
   minutes; the 10-18 copy there reads as 0 bytes). So:
   - backup.ps1: Set-Status keeps failing_since and the runs in a row for any part, and a failure pops up a Windows
     notification (WinRT toast as Windows PowerShell; the task runs while signed in). Settings > System: the network
     copy is red once it has failed for a day or twice running, with since when; amber when no copy has been tried in
     3 days. A -CopyTo share is woken first (net view, 4 tries 20 s apart) and the copy tried twice.
   - The user chose to send everything to Google Drive: each video encrypted once into <Drive folder>\media\<path>.gpg
     (Send-OffsiteMedia: decrypted again and compared before it counts; ~5 GB of 15 GB), restore-offsite.ps1 -Videos
     brings them back. The nightly task no longer copies to the modem's drive (-CopyTo dropped; backup.ps1 clears the
     old "copy" status so its red line goes).

5s. **Backups proven from Drive; web tests 44; the big version jumps** (2026-10-22, the user: "Lets do 1, 2 and 3").
   - Did Google really finish uploading? Drive for desktop keeps its state in a SQLite file
     (%LOCALAPPDATA%\Google\DriveFS\<account>\metadata_sqlite_db). backup.ps1 copies it (and its -wal / -shm) into
     backups\.drivefs and the API container reads it (app/drivecheck.py): each .gpg older than 6 h must have a cloud id
     (not "local-..."), the same size, not be trashed, and the upload queue must be empty. The file's layout is
     undocumented, so "can't tell" is ok=null and never fails a backup. Settings > System: Drive upload (red after two
     nights with files waiting - one night can just be a slow upload).
   - Monthly (28 days, or -TestRestore) a dump is taken back FROM the Drive folder, decrypted, and test-restored like
     the weekly one, every table's rows compared with the counts saved for that dump (backups\counts\<name>.json,
     written each night). Restore from Drive: amber if never done or older than 35 days, red if it failed.
   - Web tests 30 -> 44: Settings (Appearance, Backups, System and Home's warning), the calendar views, the journal
     list's filters. src/tests/setup.js gives jsdom matchMedia.
   - The majors, one at a time, each through npm audit, the web tests, lint and a full build: React Router 8.5.0
     (nothing to change), Vite 8.3.5 + @vitejs/plugin-react 6.1.2 (Rolldown: the main download 224 -> 186 KB
     compressed, 218 files instead of 168), Mantine 9.7.3 (only BlockNote uses it), ESLint 10.13.0.
     ESLint 10: eslint-plugin-react (no release since 2025-04) stops at ESLint 9, so its rules moved to
     @eslint-react/eslint-plugin 5.28.4, one for one, except jsx-no-duplicate-props (no counterpart) and
     jsx-uses-vars / jsx-no-undef: ESLint 10 tracks JSX names itself - checked with a file using one import only in
     JSX (fine), one not at all (warned) and an undefined component (error).
   - Fixed 2026-10-26: Drive upload went red after two nights saying "2 change(s) still queued" with every file it
     checked safely up. The check runs seconds after the backup writes tonight's file and removes an old one, so those
     two changes are always queued then. Now only the files old enough to be up decide it; the queue is just mentioned.
   - Also 2026-10-26: the 3 am run on the 26th (just after the laptop woke) logged nothing and was killed at the task's
     15-minute limit - the first docker command waited on a still-waking Docker Desktop. backup.ps1 now asks Docker in
     a job with a 30 s limit, up to 8 times, and fails loudly (log, status, notification) if it never answers.
   - Also 2026-10-28 (user: "Why are not started games not showing medians or 100 percent rates"): SteamHunters was
     asked only about started games (the 2026-10 rule "started games only", when the numbers only fed "Compared with
     other players"). Prod had 71 untouched games with achievements and none had numbers. Now they're read too, but
     monthly (UNTOUCHED_EVERY, full sync or not; started ones stay weekly / daily on a full sync) and after the started
     ones, so the median and 100% rate can help pick what to start. Their DLC lists still wait until they're started.
   - Also 2026-10-30 (user): the backup task moved from 2 am to 8 pm - the laptop is often asleep at 2 am, so the run
     came after waking, and that night's caught-up run checked for G: 3 s before Drive for desktop mounted it (off-site
     copy failed). backup.ps1 now waits up to 2 minutes for the Drive folder. The time is the task's trigger (Task
     Scheduler), not in the repo; the texts that said "2 am" (Settings, system.py hints, README, docs) say 8 pm.
   - Also 2026-11-07 (user: "Error: Gameology didn't answer (HTTP 429)" adding Hive Pocket Edition): Gameology's
     /products/<handle>.js answered 429 "too many requests" (Cloudflare, Retry-After 60) from the first ask and still
     a minute later, while its search answered. Not worked around: adding a game now uses the facts of the search you
     picked it from (kept 10 minutes by handle, _gl_found) - one ask fewer - and a 429 says Gameology is limiting
     requests. Filling in a game you have / Check types still ask for the product and say so if it's refused.

5t. **An offline copy on the phone** (2026-11-11, the user, off to Patagonia with the laptop at home: "if I'm across
   the world and the laptop does a Windows update I need an offline version" - read-only for now; changes offline
   (Goals, Journal, Calendar first) may come later). Settings > Offline copy, per device, off until turned on:
   - A service worker (web/src/offline/sw.js; vite.config.js's offlineWorker writes dist/sw.js with every built file
     and a version made from their contents). Turned on, it saves the app's files; every GET /api answer (JSON or a
     photo) is asked of the server first and saved. When the server can't be reached (an error; or no answer in 6 s
     AND /api/health doesn't answer in 2.5 s - a shop lookup can just be slow) the saved answer is given, marked
     X-OTC-Saved; failing an exact match, the newest saved one that differs only in dates (pages ask "today"-based
     ranges) - never another search or filter's. A change (POST...) with the server down: 503
     "You're offline..." at once. Sign-in answers aren't kept (/api/auth/status is: the app opens on it).
   - api.js notes every answer (offline/state.js) -> the amber Offline banner with Try again. Signing out drops the
     saved data; turning it off removes the worker and everything saved.
   - "Save everything now" (offline/saveAll.js): the app in a hidden same-origin frame, walked by postMessage (App
     listens only when it IS that frame: SAVING) through Home, goals and each goal, the journal and each page (up to
     1000), the calendar this month + 3, the agenda, supplies, the wishlist, every hobby page, and each trip, hike and
     book's panel - 93 stops, ~95 s on the walk-through's data, 27 MB. A frame may only read (sw.js refuses it a change:
     some pages write when opened). Its own fetch is counted so a slow answer isn't missed.
   - A Home Screen app: manifest.webmanifest + icons (the mark on moss, drawn by Playwright from public/icon.svg).
     On an iPhone that's also what stops Safari clearing the copy after 7 days unused; a Home Screen app has its own
     sign-in and storage, so it's turned on in there. nginx serves .webmanifest as application/manifest+json.
   - A service worker needs a TRUSTED https site: a phone without the app's CA installed gets "doesn't trust the app's
     certificate" (and the walk-through's browser now starts with --ignore-certificate-errors: ignore_https_errors
     covers pages, not service worker scripts). Walk-through step offline_copy (its own browser: the worker mustn't
     leak into other steps): on, saved, offline -> a goal, a journal page and the hikes from the copy, a change refused,
     back online, off. Web tests: the banner's on/off and finding ids in any answer.

5u. **Vinyl, the twelfth hobby** (2026-11-11, the user: "a way to digitally see my full collection, get stats and so much
   more" - after a desk review of Discogs and the apps built on it (MOVINYL, Groovv, Discographic, Eggcrate, Rekkrd,
   Phonox): nearly all are Discogs' data with a nicer shelf, stats, a listening log and value tracking. The user has a
   Discogs account (33 records, out of date) and a token; asked for everything in version 2 too; values "the same way
   as hobby inventory" = like the wishlist's prices: checked weekly, kept as a history). 92_vinyl.sql:
   - discogs.py: the official API with the user's personal token (DISCOGS_TOKEN in .env), 1.1 s between calls in a row
     (60 a minute allowed). Never the web pages. Grades are the Goldmine scale Discogs uses (M ... P; a sleeve can be
     Generic / No cover), stored short. Discogs' artist "Name (2)" numbering is dropped; formats -> medium (Vinyl / CD /
     Cassette), LP / EP / Single / Box set, size, discs and a variant line (colour, weight, Limited / Reissue...).
   - Sync (vinyl_sync.py, in the background with progress): collection (folder 0) and wantlist in; a copy already here
     (by instance, else a release with none) is linked and only gets blanks filled (grades / notes from Discogs' three
     standard fields, stars) - the app is the truth, nothing here is removed; a wanted record now in the collection
     becomes Owned. Then each new record's full release (+ its master's first year, for decades), then covers
     (downloaded once into the row, so the offline copy has them), then values. "Keep Discogs in step" (off by default)
     adds records added here to the Discogs collection.
   - Values: Discogs' price suggestion for your record's grade (VG+ if ungraded), converted to AUD with frankfurter.py,
     else the cheapest copy for sale. Weekly by itself (start_weekly, only with a token), or "Check values now"; one a
     day in vinyl_values (the value-over-time chart). "Set my own value" isn't overwritten. Wanted records get the lowest
     price in the wishlist's price history (kind 'record' in wanted_extras / wanted_prices, with its delete trigger).
   - Listening log: plays with sides and a note; Last.fm (lastfm.py, the desktop auth flow - no callback URL to the PC)
     scrobbles the sides' tracks timed back from when the play was logged (Last.fm takes 14 days back at most).
     "What should I play?" picks a never-played record, else one of the ten dustiest. Gathering dust = no play in a year.
   - Everywhere else: activity (played / bought / added), calendar (hobby 'vinyl'; "record store day", "gig"...), goal
     sources (records played / added), journal @mentions ('record'), the wishlist (under Discogs), Supplies' value
     report (Records), the offline walk (each record's panel), Home tiles. CSV export for insurance.
   - Found on the way: the journal offered @trip mentions since 77_travel but journal_links' CHECK never allowed 'trip',
     so saving a page that mentioned a trip failed. 92 adds 'trip' (and 'record'); TARGET_NAME names trips now.
   Tests: test_vinyl.py (Discogs and Last.fm faked with stand_ins' made-up catalogue); walk-through step vinyl (sync,
   connect Last.fm, add by search, play side B, crate / plays / stats / dashboard, the wishlist).

5v. **Sudoku, the thirteenth hobby** (2026-11-11, the user: "I love them, I want to build the best tool possible" - after
   a desk review: Good Sudoku and Sudoku.com lead on hints that teach the technique rather than fill the cell; Enjoy
   Sudoku / HoDoKu / Sudoku Explainer on rating by the hardest technique needed; players ask for notes, mistake
   checking that can be gentle, practice for a technique, typing in a book's puzzle). 93_sudoku.sql:
   - The engine is in the browser (web/src/modules/sudoku/engine.js), so it needs no puzzle site and works in the
     offline copy: a random full grid, clues removed in symmetric pairs while the answer stays unique (bitmask
     backtracking), then graded by solving it like a person - full house, hidden / naked singles; pointing and box/line
     reduction; naked pairs / triples / quads, hidden pairs / triples; X-Wing, Swordfish, XY-Wing, XYZ-Wing. Easy =
     singles with 34+ clues; Medium = singles on a sparse grid or locked candidates; Hard = subsets; Expert = fish /
     wings; Extreme = none of them finishes it (~15% of minimal puzzles). Made in a Web Worker (worker.js) so the
     board never freezes; Expert takes ~0.1 s. Checked on 400 puzzles: no step ever contradicted the answer.
   - Hints: a wrong digit first, then notes that rule out the answer, then the easiest step from where you are (your
     notes count as eliminations) - shown in three stages: the technique and where to look, then the cells and why,
     then apply. Learn explains every technique and makes a puzzle that needs it (practice).
   - The daily puzzle comes from a seed made from the date (the same day, the same puzzle), easy Monday to Expert at
     the weekend; daily streak and a solve streak. Type in a puzzle from a book: checked for one answer, graded.
   - The API (sudoku.py) keeps games and checks each one (a valid answer that agrees with the clues and is the only one;
     a solve must match the answer). A game made while the PC can't be reached is played on the device
     (localStorage) and saved when it answers again.
   - Everywhere else: activity (Solved), calendar ('sudoku'), goal sources (sudokus solved; Hard or harder), Home tiles.
   - Same day, the user: "when the window is resized the grid plays up", "a 16 x 16 mode", "an achievement system":
     - Resizing: the digits were sized from the WINDOW (vw) but the cells from the board, so at some widths (the sidebar
       showing) a digit outgrew its cell and pushed the board out of square. Now the board is a container and every
       size inside it is a share of its own width (cqi); the board and the controls wrap on the space there is (flex),
       not at a fixed screen width. The walk-through checks it at 5 widths (square, inside the window, digits in cells).
     - 16 x 16: the engine is made per size (engineFor(n): 4 x 4 boxes, digits 1-9 then A-G, typed as letters). Full
       grids from a shuffled pattern (backtracking a 16 x 16 can take far too long); clues kept, never minimal - each
       removal needs a full uniqueness check: Easy ~0.1 s, Hard ~10 s, Expert+ can take minutes, so 16 x 16 offers
       Easy / Medium / Hard. sudoku_games.size; the server's checker is size-aware (bit masks).
     - Achievements (sudoku.py ACHIEVEMENTS, 44 in 9 groups: milestones, difficulty, clean, speed, daily, streaks,
       learning, giant, habits): worked out from the solved games every time, oldest first, so games from before an
       award existed count; each knows the solve that earned it, and a solve answers with what it just earned.
   - Then: "practice should be filled out until the point the X-Wing move is needed": practiceStart solves a practice
     puzzle with easier steps up to the moment the technique is the next move, notes filled; the game opens on its lesson
     (the idea, this case, what it rules out - struck in red - and Apply). A lesson isn't counted as a hint.
   - Then (user: more achievements, a weekly, the hardest 100, the newspaper's puzzle, a ranking, events "with cool things
     along the way"):
     - Achievements: 80 now - per difficulty (Easy 25 / 100 ... Extreme 25), weekly, the Hardest 100, events, ranks, papers.
     - The weekly: a 16 x 16 Hard made from the week's Monday (week_of, a Monday; once a week). Past dailies: the last three
       weeks on Today, a missed one playable (it counts towards the daily streak).
     - The Hardest 100 (hardest.js): made by the app, not copied - 100,000 puzzles none of its techniques finish (16 seeded
       runs in parallel), ranked by a solver's search (logic, then guessing the cell with fewest candidates); the top
       1,000 kept in hardest-1000.tsv. Games from a set: source 'set', set_key / set_stop (once each).
     - Papers: NOT fetched - newspapers' sudokus are licensed (syndicated), often paywalled, and their terms forbid copying
       (the SMH / Courier-Mail don't even put theirs on the open web). Instead "Today's paper": type or paste it in, say
       which paper (sudoku_games.paper), and get hints, the grade, rating and achievements; links to the NYT's and The New
       Daily's free pages.
     - Rating: Elo against the puzzle (difficulty -> 800...1900; 16 x 16 +150; Hardest 100 up to 2200); score = pace vs par
       (1.0 within par, down to 0.35) less mistakes (0.06) and hints (0.12); giving up = 0; K 40 for 20 games, then 24. Worked
       out from the games each time, like the achievements; ranks Novice ... Legend (2000).
     - Events (events.js): The Grand Tour (30 stops, always open) and the Patagonia Trail (25 stops named for the trip, open
       1 Dec - 31 Jan); a winding path, each stop made from a seed of the event and stop, opening when the one before is
       solved; board themes earned along the way (and from the Hardest 100), picked in Options.
   - Then ("do all, leaving Killer for the moment"; "how hard is the top 100 really?"):
     - Gauged on trial depth (when logic stalls: does assuming one candidate and following singles to a contradiction
       crack it, or do trials need nesting?): ALL of the first Hardest 100 (and the 1,000) cracked with one level of
       trial with singles - roughly "diabolical newspaper" level; AI Escargot and Inkala's 2012 puzzle (measured locally,
       not stored) need more than two levels. Random generation almost never makes the truly fiendish ones, so the list
       was refined by an evolutionary search ({-1+1} / {-2+2} clue moves that keep one answer and make it harder by
       that measure; 16 workers x 20 minutes) - see hardest.js / hardest-1000.tsv for what it reached.
     - Diagonal (X): engineFor(9, 'x') - both long diagonals are units (generation, the solver, hints, the server's
       check); sudoku_games.variant; Easy-Hard (X Expert is rare to find). Shaded diagonals.
     - Replays and the mistake map: every digit change is kept with its second (state.m); a finished game plays back at
       1x / 4x / 16x; Stats shows where wrong digits land (by cell) and the digits you slip on.
     - The Advent calendar: advent-<year>, 24 stops, door n opens on n December; themes Holly and Snowfall.
     - Reading a photo of a paper's grid (photoRead.js, on the device): the grid's outline from its long dark lines (drag
       the corners to fit), a homography straightens it, each cell's ink is matched against digits drawn in common
       typefaces; the result goes on the type-in board to check before playing.
     - The weekly became a 9 x 9 from the refined hardest list (weekly.js), a week at a time (user's call), not a 16 x 16.
     - Events refreshed (user: "very simple and boring"): each event's landscape as its header, a contour-map ground,
       a trail that turns solid as you walk it, medallion stops, gifts where themes are earned.
   - Then the user solved "the weekly Extreme" in 3 minutes: it had 44 clues. The hardening search's {-2+2} move could
     take the same clue away twice and add two (clues crept up), and the weekly pool reached down to 4-5 step chains.
     The user's bar: "the top 1,000 should be almost impossible; the top 100 near the 2012 puzzle (10-11)". Nothing the
     app made gets there (its best need 19-28 step chains, about 7.5-8.5 on the experts' scale), so (the user's call,
     "both"):
     - The library: 1,000 of the sudoku community's hardest (the enjoysudoku.com forum's collection, rated 11+, via the
       tdoku project's benchmark data) - checked by the app, ranked by nested-search branches; NOT ours to publish, so in
       data/sudoku/hardest-published.tsv (git-ignored) and loaded into sudoku_library by load-sudoku-library.ps1. Ranks
       1-100 are the Hardest 100. Without it (a fresh copy) the app's own lists are used. (At first ranks 101-1000 were the
       weekly - "too hard at this stage, just Extreme" (user): the weekly is back on the app's own Extreme list.)
     - tools/sudoku-search: a search for the user's desktop (Ryzen 7 5700X; Node, worker threads, all but one) that
       nudges the app's own hardest ({-1+1}, {-2+2} on distinct cells, {-1}) and scores like the experts - the shortest
       singles chain at the worst stall, then whether ANY such chain works (tier 2: the famous puzzles' level), then
       nested trials. Its found.tsv loads as the 'weekly' list, which the weekly then prefers.
     - The weekly pool from the app's own list is cut to chains of 12+ and at most 30 clues (379); a web test keeps it so.
     - The offline-copy walk-through step checked "no service worker or saved data left" straight after turning it off;
       unregistering finishes in the background, so a slow full run failed it - it now waits for both.
   - Then: "the events still look off" (with a screenshot of the kind of thing) and "design variation in the layout of the
     stops", a photo that fits each event ("from Google images" - free-licensed Wikimedia Commons ones instead: Trollstigen
     for The Grand Tour, the Cuernos del Paine for Patagonia, a Christmas market for Advent; credited on the card, kept in
     sudoku_event_photos), and "the Hardest 100 should count down - win number 100 to unlock 99 ... number 1 the hardest":
     - The trail: the event's photo (or its drawn landscape) fills the card and stays put; the road scrolls over it from
       stop 1 at the bottom; big medallion stops (milestones every fifth, a 🏁 at the end, 🎁 where a theme is earned); the
       name, progress and days left on top; Play for the next stop pinned at the bottom. Three layouts: a snake (The Grand
       Tour), a switchback mountain path (Patagonia), a garland (Advent).
     - The Hardest 100: number n is the library's rank n (1 = hardest); only 100 is open at first, each one opens when the
       one above it is won (the play page refuses a locked one too); "Number one" is now solving number 1.
     - Commons now serves thumbnails from thumb.wikimedia.org: wikimedia.download takes that host and upload. only.
   Tests: test_sudoku.py, web tests for the engine (sudoku.test.js), walk-through step sudoku.

5w. **Board games at the table** (2026-11-15, the user, after a games event: "the tab is very retroactive" - they wanted
   to start a play as they sat down, with a timer for the teach and the game; the people they play with kept for next
   time, a static group and new people; more on scores; then "who was the starting player, where it was played, a photo
   upload button and so much more"). A desk review of what people use at the table: BG Stats (timer, saved players and
   places, teams, game-specific score sheets, +/- scoring), Board Record (a score sheet per game, by round or category),
   Clepsydris (highest / lowest / co-op / solo scoring, time per team), Board Game Now (live +/- or an end-of-game
   calculator). None times the teach on its own - this does. 94_board_game_table.sql:
   - Live plays (board_game_live, api/app/boardgames_live.py, web LivePlay.jsx): Start a play (Games page, a game's
     panel, Home's quick actions) - the game, who's playing, where, expansions - and the clock runs on setup, the teach
     or playing; tap a stage to move on, pause for a break. The server keeps each stage's from / to (a phone that locks or
     reloads loses nothing) and the screen counts on from them. Who goes first (a spin), scores as you go (+1 / +5 / any
     amount, undo; or the game's score sheet), a round counter, the game's teach notes during the teach, photos, notes;
     the screen stays on (Wake Lock). Finish: final scores, who won (tap the trophy to break a tie), co-op won or lost,
     how good it was (1-5) - saved as an ordinary play (minutes = playing time; setup_minutes and teach_minutes apart),
     so the calendar (which now counts all three), goals and activity never see a half-played game. "Next game" keeps
     the people and the place. A play going on shows on Home and the Games page.
   - Players (board_game_players, boardgames_people.py): everyone once (one is you: is_me); pickers list you first, then
     the people played with most in the last 90 days; groups add a crew in one tap; a new name is added as you go.
     Seats (board_game_play_players): score (typed, the score sheet's parts, or the +/- taps), place, won, colour /
     faction, first play of that game. Who won comes from how the game is scored (board_games.scoring: highest, lowest,
     co-op, none) unless you said. players / winner stay as text written from the seats, so everything that read them
     still does. Rename (rewrites the text), merge a duplicate (refused if they played together), remove only someone
     in no plays.
   - Old plays: "Alex Morgan, Robin and Kit" became a player each; a winner by first name ("Alex") is the listed
     player it starts, not a fourth person (the first try made one - caught on the walk-through's screenshot and tried
     on a copy of prod's data); "Everyone" won together; "Team blue" isn't a person.
   - Plays also keep where, expansions used, who went first, rounds, fun and photos (board_game_play_photos: taken
     live, moved to the play on finishing). New best / record on saving ("Sam's best at Catan: 92 (was 85)").
   - Players page: you against each player (nemesis, the one you beat most, best co-op partner), win rates, per game
     average teach / play time, your best, the record and who holds it, fun; where you play; groups. The Games page's
     "What should we play?": players, time, weight -> your games, longest-unplayed first, or "pick one for us".
   - The phone kept showing Offline (same day): a read slower than 6 s (Tailscale waking up) plus a 2.5 s health check
     marked the server down, and nothing noticed it come back until Try again. sw.js now tells the open pages the
     moment the server answers again (they reload), the app checks again when the phone wakes, and the waits are
     longer (health check 4.5 s, 3.5 s once down).
   Tests: test_boardgames_table.py, boardgamesTable.test.js, walk-through step board_game_table (and the two old play
   steps use the new form); the UI audit opens the live play.
   - Same day, two more from the user: "when I hit the back button on the phone with a model open it should just back
     me out of the popup" - Drawer.jsx keeps one extra history entry while any panel is open: back closes the top
     panel; a panel closed another way takes its entry back out (only if no panel replaced it and no page was opened
     on top), so back never needs pressing twice (walk-through: phone). And "a star for favourite so they sit at the
     top, otherwise alphabetically": settings.favourite_hobbies (the key/value settings table), modules/order.js
     orderModules + core/useHobbies.js used by every hobby list (sidebar, Hobbies page with the stars, Home, calendar,
     goals, to-dos). Built by a subagent from a brief, then checked here.

5x. **Chess: game review and an opening trainer** (2026-11-15, the user: "a chess review tool to see blunders and
   brilliants, much like chess.com's game review... the game rating vs your rating then, accuracy, a bar of who's
   winning, what I should have played, teach me the lines - and a way to train an opening's lines, what they're likely
   to play and how to combat it"). A desk review first: chess.com's Game Review (expected points from rating + eval;
   best / excellent / good / inaccuracy / mistake / blunder by the points lost; brilliant, great and miss by their own
   rules; its formula isn't public), Lichess (a published win% curve and per-move accuracy, a harmonic / volatility
   mix for the game, "Learn from your mistakes"), Chessable's MoveTrainer and Listudy (lines learned by playing them,
   spaced repetition), Lichess's opening names (CC0) and opening explorer (now needs a token: the user made one with no
   scopes and put it in .env themselves - LICHESS_TOKEN, passed to the API by docker-compose).
   - Review (95_chess_review.sql, api/app/chess_review.py, web Review.jsx + PlayBoard.jsx): one game, when you press
     Review this game (the user: not every game in the background - "it will take a lot of time and grow too far").
     Stockfish 17.1 from Debian in the API image (python-chess drives it), depth 16 with the two best lines, ~25 s for
     a 40-move game; kept in chess_reviews. Win% and accuracy are Lichess's formulas; the kinds of move follow
     chess.com's thresholds (brilliant = as good as best and leaves a piece en prise for less, not already winning;
     great = the only move that holds, not a recapture; miss = a mistake straight after the opponent's). Game rating
     is a rough 2900 x accuracy^2.5. The screen: both sides' accuracy and ratings then, counts of each kind, accuracy by
     phase, the opening and where it left the book ("next time, play d5 instead of d6"), the board with a win-chance
     bar and arrows, a graph of the game (tap / arrow keys to jump), each move explained with the best move and the
     engine's line (step through it), key moments, Retry your mistakes (find the better move on the board). A review
     still running when the app restarts says so and can be started again. The Dashboard sums reviewed games.
   - Opening names offline: api/app/data/chess_openings.tsv (Lichess's chess-openings, CC0) read by chess_openings.py
     (name a position, in book, theory moves, search).
   - Opening trainer (96_chess_openings_trainer.sql, api/app/lichess.py + chess_trainer.py, web OpeningExplorer.jsx +
     OpeningTrainer.jsx; built by a subagent from a brief, then checked here): the Openings tab is now Your results |
     Explore | Train. Explore: play moves, see what players near your rating (or masters) play, theory, your own
     record from the position, "How to meet it" (masters' choice the engine agrees with, else the engine's). Train:
     pick an opening and colour, the app builds the lines (your move at your turns; their 2-3 likeliest replies),
     then drills them - learn first, then spaced repetition (SM-2). Explorer answers are cached 30 days; without the
     token or the site, theory from the CC0 list. Weekly site check: Lichess explorer.
   - Found on the way (the walk-through on a copy of prod's data, now with vinyl records): the top-bar search had no
     icon for a record, and a missing icon was an undefined component - React error #130, a blank app. It now falls
     back to the search icon and the API's own label; the journal's @mention list shows "Record" too.
   Tests: test_chess_review.py (the real engine at depth 8), test_chess_trainer.py, openingHelpers.test.js,
   walk-through step chess_review.

5y. **A market review, quick wins, updates, a database check and staging** (2026-11-16, the user, heading off for a while:
   "go through the app top to bottom... a full review of all hobbies against the market... check the layout on desktop
   and mobile... check all the versions... make sure the database structure is holding up... a staging docker so we go
   from dev to staging to prod"; dev only - nothing to prod).
   - Market review: docs/MARKET-REVIEW.md - for every hobby, what the leading apps do that this one doesn't (ranked, with
     sources and effort), and what this app already does better. Researched by three subagents (read-only), checked
     here. Built straight away (DONE in the file), each by a subagent from a brief (two were cut off by a usage limit
     part-way; finished and checked here):
     - Vinyl: Play something (least played, never played, surprise me; by genre and decade) and a Never played card.
     - Reading: pace (pages a day lately, the finish date), the year's goal at your pace (behind by N, to the nearest
       book), re-reads (book_reads, 98_reading_rereads.sql: earlier read-throughs; Read it again).
     - Board games: H-index, win streaks, first player's win rate, and an Unplayed nudge on the Games page.
     - Video games: a status per game (backlog / playing / finished / dropped, 99_vg_backlog.sql - only what you set is
       stored, the rest is a guess from playtime) and "What next?" on the dashboard.
     - Hiking: your own pace from past hikes and a route estimate (hikepace.py; Naismith / Tobler to compare).
     - Shooting: ammo compared (groups, sizes, SD / ES per ammo and rifle).
     - Gardening: harvests' worth against what they'd cost at the shop (garden_crop_values, A00_garden_crop_values.sql).
   - Migration numbers: after 99 they go on A00, A01... - "100_" sorted between "10_" and "11_" (PowerShell, Python and
     the database image's start-up all run them in text order); files already applied keep their names. test_docs checks.
   - Database check (prod, read-only): 48 MB, autovacuum keeping up, no dead-row build-up, no unused indexes; 26 foreign
     key columns had no index (deletes and joins read the whole table): 97_fk_indexes.sql.
   - Updates (check-updates.ps1): FastAPI 0.163.1, psycopg 3.3.9, PyOTP 2.11.2, pytest 9.2.0; BlockNote 0.57, Mantine
     9.8.1, React Router 8.5.1, Vite 8.3.8, Vitest 5.1.0, ESLint 10.15 and the rest of the minor / patch updates; images
     python 3.13.18, node 22.23.5, postgres 17.12; Playwright 1.65.2. jsdom 26 -> 31 (a major, test-only) left for
     now. npm audit's 18 warnings were all in ESLint's own file matcher (build-time only, 0 in the app): minimatch
     11.0.8 pinned for it - 0 left.
   - Staging (stage.ps1): a third copy - C:\Users\xdhar\hobby-inventory-staging, branch staging, https://<pc>.local:8445
     with a STAGING badge, ports 5435 / 8002 / 8082. Its own database, not dev's (dev's can be ahead with a change still
     being built; staging's job is the code on what prod really has), refreshed from a fresh prod backup on every stage,
     then staging's database changes applied - a rehearsal of promote's. No daily syncs or site checks (DAILY_SYNCS=off:
     prod already looks once a week). stage.ps1 tests dev first unless every part passed on that exact code, and stamps
     what it staged; promote.ps1 now moves main to staging when the staging copy exists (and refuses if staging's code
     has no passing tests on record), to dev otherwise. Staging hides unfinished hobbies like prod. Phones need port
     8445 opened in the firewall (an admin step - the user's).
   - Fixed on the way: Vinyl's "Never played" message read backwards; the Play something modes use the segmented
     control (the chosen one looked disabled).
   - Layout pass (every page's phone screenshot from the walk-through; the UI audit itself found nothing): the
     calendar's month now comes first on a phone (quick add, search and countdowns move below it - it started at the
     very bottom of the screen); toolbar buttons keep their words on one line ("+ New / page"); the "Playing now"
     tile shows how long it's been going, with the game's name under it (a long name in the number font overflowed);
     "1 plays"; the hikes search's placeholder fits a phone.

5z. **The market review, built out** (2026-11-16, the user: "build out all of the hobby recommendations you have in dev",
   after staging the 5y batch). Six subagents (two waves of hobbies, each its own files and its own db/init number
   A01-A06; two were cut off by the usage limit and resumed after it reset), the calendar feed here; everything checked,
   fixed and tested here. docs/MARKET-REVIEW.md marks what's DONE; left on purpose: anything needing a new outside service
   or account (RetroAchievements, an "am I back?" alert service, plant ID, booking emails) and the big ones (offline
   map navigation, killer / thermo sudoku).
   - Calendar feed (calendar_feed.py, Settings > Calendar feed): your events (repeats spread out, a month back to a year
     ahead) and trips as a private .ics address for the phone's calendar app. A calendar app can't sign in, so the address
     carries its own secret key (settings.calendar_feed_key, never in /api/settings); a wrong or missing key is a 404 like
     no feed at all; New address retires the old one. The one route main.py includes without the sign-in check besides
     auth's (test_auth's PUBLIC list; test_calendar_feed checks a stranger gets nothing). Lines folded at 75 octets,
     times in UTC from Brisbane's fixed +10. Google Calendar's servers can't reach a home network: subscribe on the phone.
   - Models and Supplies (A01, recipes.py): paint recipes (steps with a paint from your supplies or typed) on a model or on
     their own, copyable; "Can I paint this now?" (owned / low / out / missing, one tap to the wishlist) for a recipe or a
     kit's paint list; time per build step (a trigger stamps each timer session with the step) and finished per year;
     "You own something close" on a low / out paint; Low, out and getting old (opened-on + shelf life); price history and
     "Price dropped" on the wishlist; a paint rack of swatches; CSV exports of builds and recipes.
   - Chess and Sudoku (A02, chess_insights.py): clock stats from the PGN's [%clk] (time per move, mistakes in time
     trouble - old reviews get them from the stored PGN); Your puzzles: your own mistakes as spaced-repetition puzzles;
     won positions you let go; skill scores against your own history; endgame types. Sudoku: per-technique stats with a
     "Practise it" link, a solving-path stepper, colour marking for chains (saved with the game).
   - Core and Travel (A03, focus.py, goals_review.py, journal_day.py, travel_extras.py): a focus timer on a to-do or goal
     (server-kept start; minutes logged; a focus_minutes goal source); voice notes in the journal (the browser's speech
     recognition - Chrome / Edge send the audio to their makers: the tooltip says so, BEFORE_GOING_PUBLIC lists it);
     "Your day" summary into a journal page; habit streak freezes (3 a month) and a weekly review (Sundays, saved as a
     journal page); trip cost splitting (who paid, who shares, settle-up) and a day-by-day trip map (straight-line legs).
   - Shooting, Hiking, Gardening (A04, ballistics.py): a point-mass solver with G1 / G7 drag (RK4), air density and
     density altitude from the session's temperature, pressure and humidity, powder temperature sensitivity from your
     chronograph sessions, the predicted table beside your DOPE (printable). The drag tables were typed from general
     knowledge - check a rifle against your own ballistic app before relying on it (BEFORE_GOING_PUBLIC lists it). Hiking:
     the same trail compared (best time, rank, per-km gaps) and a Year page with every track on one map. Gardening:
     watering that follows the weather (rain on an open space counts; a hot spell brings it forward; rain likely tomorrow
     waits), a photo timeline per plant with a before / after slider, a hand-written Brisbane sowing calendar (the Guide and
     a calendar layer), sun hours per spot.
   - Board and Video games (A05): a per-player turn timer in a live play (the server keeps whose turn and since when; it
     folds into the totals on a pause or a stage change), score by round, tags on plays; time to beat (your guess, else
     SteamHunters' median, else your own median - no HowLongToBeat), the easiest achievement left, cost per hour.
   - Reading, Vinyl, Volleyball (A06, reading_more.py, vinyl_care.py, vinyl_more.py, vbstats.py): a reading year in review,
     private tags and challenges; vinyl value over time, loans, a cleaning log and stylus hours, an insurance page (print),
     a listening year; volleyball serve / pass ratings (0-3), optional rally entry for rotation stats (side-out % per
     rotation), clips tagged by skill and outcome, drill logs with bests and weekly volume.
   - Fixed while checking: the hiking year's "top" helper had a default argument that referenced a name that didn't exist
     yet (the Year page would have crashed); a ballistics test asked for a step bigger than the route allows; a garden test
     didn't fake the forecast that Today's tips ask for.

5za. **A second look: the journal** (2026-11-16, the user: "redesign the full app ... with an alternate look and feel that
   enhances the layout"; asked, they chose "Warm journal" over a clean dashboard or a dark studio, as a choice in Settings
   beside the botanical look rather than a replacement).
   - Settings > Appearance > Look: Botanical | Journal, per device like light / dark (core/look.js, `data-look` on <html>).
     Everything it changes is in styles/32-look-journal.css under `:root[data-look='journal']`, so the botanical look is
     untouched and stays the default. DESIGN.md > The journal look has the palette, type and shapes.
   - Paper and ink: a dot-grid page, index cards, ink-brown text, fountain-pen blue for what you can tap, Fraunces (a new
     bundled font, @fontsource-variable/fraunces 5.3.0) for titles, Caveat for the hand-written lines. Dark is the
     notebook by lamplight. Every text token checked >= 4.5:1 on the page, cards and sheets in both themes.
   - Layout: no sidebar - JournalNav (core/Navigation.jsx) puts the brand, the core pages as tabs (words on a wide screen,
     icons below 1240 px) and a Hobbies menu named after the hobby you're in along the top of the nav bar, in one row with
     search and Settings (not the botanical three-column grid: the search box landed on the tabs). Banners become page
     headers in the column - the title in ink, the tagline in hand, the picture as a photo taped on (Home's with a sticky
     note); everything the botanical look pulled up onto a banner's foot (tabs, search rows, the Wishlist's hobbies, Home's
     first row) sits on the page instead. A hobby's pages are tabs on the edge of the page. Phones keep the bottom tab bar;
     on narrow phones Home's photo goes so "Write today's entry" stays on one line.
   - The UI audit now checks both looks (every page, 5 sizes x 2 themes x 2 looks, ~15 min) and saves a gallery of the
     journal look (e2e/out/journal_*.png). run_e2e.ps1 -AuditOnly [-Look journal] runs just the audit (not a pass for
     promote).
   - **The audit had been passing without looking** (found here): settling a page called finish() on every animation, and
     an infinite one (a spinner, the Sudoku trail's pulse) throws - the worker died, and the report then read the
     previous run's ui_audit_<size>.json as if it were this run's. Now only animations that end are finished, the old
     results are deleted before the workers start, and a worker that exits badly fails the audit. With it really looking,
     it found (in both looks) problems from the 5z batch, fixed: Sudoku's past-day buttons pointed aria-controls at a
     detail that wasn't open; scroll areas a keyboard couldn't reach (Sudoku's tables and trail, a board-game group's
     table: tabIndex + role=region, as the video-games heatmap); the Hardest 100's 26 px cells on a 320 px phone; a
     technique's link in a table too small to tap; chess skill and endgame rows overlapping on a narrow phone; the
     calendar's "Sowing calendar" link at 4.4:1 on its green band (now underlined ink). And two audit false alarms: a chart's own "table"
     fold inside a closed box counted as visible (only the nearest closed <details> was checked - now all of them), and
     the Sudoku trail's stops under its floating title and Play button (ACCEPTED_LIKE: it's a map that scrolls under them).

5zb. **Settings, regrouped** (2026-11-16, the user: "go through the settings menu and give that a refresh as it needs a
   better structure"). Sixteen drop-downs in one long list (Appearance first, the lists last, System between Default shop
   and Backups) become six groups, each a heading, a line saying what it's for and a card of rows with a coloured icon:
   This device (Look and theme, Offline copy), You (Name and banners, Security, Calendar feed), Shopping (Default shop,
   Price guide, Spending, Tamiya catalogue), Lists (Brands, Categories, Storage locations), Your data (Backups, Export to
   CSV) and Behind the scenes (System, Lookup sites). Appearance was three things in one: it's split into Look and theme
   (this device) and Name and banners (you).
   - A "Find a setting" box at the top (it stays put while the rows scroll) narrows the rows by name or by what they're
     for (each row has a few search words: "password" finds Security, "excel" Export to CSV); a single match opens.
   - Closed rows say how things are: System "all OK" or "2 to look at" (a pill), Backups "last 15 Nov", Default shop the
     shop, your name, the look and theme. Rows still load nothing until opened.
   - Home's "Open the System panel" and Lookup sites' "See Settings" open Settings at that row (openPanel('settings',
     { section })). Fold takes a `lead` (the icon). ListsManager is just LookupList now (Settings lays out the lists).
   - styles/33-settings.css; the journal look's groups are index cards with serif headings and round icons. The UI audit
     opens Settings too (every size, theme and look).

5zc. **The weekly site check ran every 6 hours** (found 2026-11-16, looking into an amber Website check in prod). The
   loop decides from the OLDEST result in site_checks - and Good Games, paused on 18 Oct, kept its 16 Oct row, so every
   result looked a week old and the whole check (small shops included) ran at every 6-hourly look for a month, against
   the one-look-a-week rule. sitecheck.due() now counts only the sites still in CHECKS (system.py's Website check too,
   so a paused site's old failure can't stay amber). And a site that failed is asked again on its own a day later
   (RETRY; run_all(only=...)), so a one-off timeout clears itself instead of waiting a week - tonight's was Open-Meteo
   (a TLS handshake timeout from this PC, every other site fine). The amber Updates line was only stale: updates.json
   was from before that day's updates; check-updates.ps1 run again (3 newer, 0 security problems).

5zd. **Settings > System: Check now** (2026-11-17, the user: "add a check now button in the system section ... to get
   the latest info"). Most of System is read fresh on every GET (backups, the restore test, Drive, disk, Steam, the
   updates note); only the website check is stored. So Check now (POST /api/system/check) asks the FAILING websites
   again - only those: the small shops keep their one look a week (Lookup sites' own Check now still asks every site) -
   and SystemStatus reads everything again, every 2 s while the re-check runs (GET /system says `checking`), then
   "Checked at 7:52 am". The updates note can't be refreshed from the app: check-updates.ps1 runs on the PC.

5ze. **Quicker tests** (2026-11-17, the user: "make the testing quicker ... testing all the hobbies at the same time").
   Timed first: a full run was ~18 minutes - the UI audit 17 (its pc and phone workers ran axe and finished long after
   the others), the walk-through 11, the API tests 3.5 alone but 11 beside the browsers. The laptop (Core Ultra 7 155H:
   6 fast cores, often on battery) is CPU-bound, so splitting only helps so far. Done: the API tests run in 6 pytest-xdist
   workers (run_tests.ps1 -Workers; each its own template copy of the test database, conftest picks it by
   PYTEST_XDIST_WORKER; the minute-long junk sweep in 8 slices): 3.5 -> 2.6 min. The walk-through runs in two halves
   side by side on two throwaway copies (walkthrough.py HOBBIES / E2E_HALF; volleyball stays in the core half - it opens
   the calendar step's game; the offline step accepts hikes or none): 11 -> ~7 min. The UI audit is ten (size, look)
   jobs in a pool of 6, axe sizes first: 17 -> 15 min. synchronous_commit off on the test databases made no difference
   (the CPU, not the disk). The Offline copy step's 3 minutes are the feature's own 0.7 s quiet wait per page - kept.

5zf. **Video games: CSV exports** (2026-11-17, the user: "add export to export the data from video games"). Three in
   spending.EXPORTS: video-games (Steam's and Epic / Ubisoft's games in one list, with status, hours, achievements,
   time to beat, price), video-game-achievements (every platform's lists) and video-game-playtime (what you played each
   day: vgplaytime.PLAYED). Links on Video games > Stats and in Settings > Your data > Exports.

5zg. **Weather that survives Open-Meteo, a site check history, a lighter audit** (2026-11-17, the user: "Open meteo
   seems to keep failing quite often"; yes to all three). Open-Meteo's forecast server (api.open-meteo.com,
   51.81.167.44) stopped answering this network on 2026-11-16 - TCP connects, nothing comes back - while its other
   servers answer, and every weather card went blank. openmeteo._kept: each good answer is also kept in the database
   (weather_kept, A07); while Open-Meteo can't be reached, one up to 3 days old answers instead, days already gone left
   out, each day marked as_of - Gardening's weather card and a trip's say "the forecast from 6:05 am". The website
   check asks with fresh=True (never the kept copy). Every check is now logged (site_check_log, a year kept): Lookup
   sites says "Failed 2 of 3 checks in the last 30 days", and System's Website check names the failing sites and since
   when. The UI audit checks dark only at pc and phone (where axe checks contrast): dark changes colours, not layout,
   so the other widths repeated the layout checks (~30% off the audit).

5zh. **Open-Meteo's backup server** (2026-11-17, the user: "Can we swap out Open Meteo as it looks like it wont work").
   Not swapped: their historical-forecast server (historical-forecast-api.open-meteo.com, another machine) answers
   here and takes the same parameters - 3 and 16 days ahead, past_days, a single past day - with every field the app
   uses. Another provider (MET Norway) would have lost the 16-day calendar forecast, past days (watering, the journal)
   and rain chance. openmeteo._get asks the forecast server first and, when it can't be reached, openmeteo.BACKUP;
   the website check says "(their forecast server is down: from the backup)". Place search has its own server
   (geocoding-api), which answers, and no backup.

5zi. **Chess: drag a piece** (2026-11-17, the user: "In the chess train why cant i click and drag pieces"). PlayBoard
   (opening trainer, explorer, review's Retry) only took tap-tap. Now pointer events on the board: a press on a piece
   of the side to move becomes a drag after 6 px (pointer capture, the legal squares lit, a copy follows the pointer);
   dropped on a legal square it plays, anywhere else it goes back. A press that doesn't move stays a tap (the square's
   click), and the click a drop can fire is swallowed. touch-action: none on the pieces only, so a phone still scrolls
   from an empty square.

5zj. **Golf, a new hobby** (2026-11-17, the user: "Do a desktop check of a large sample of other apps and then build out
   the best one mixing them with the best features ... full creative liberty"). Looked at 18Birdies, Hole19, Golfshot
   (GPS to the green, a hole map, tap to measure), TheGrint / GolfLink (handicap, scorecards), Arccos / Shot Scope (shots
   and clubs, strokes gained, benchmarks by handicap), Clippd / V1 Game (stats). Built (A08_golf.sql; api golf.py,
   golf_rounds.py, golf_scores.py, golfmath.py, golf_map.py; web modules/golf - the pages and the live round were
   built by two subagents side by side from the finished API, with a lock file around run_tests.ps1 since they share
   one test database):
   - Courses from OpenStreetMap (overpass.golf_courses_near / golf_course, one human-started request each): the hole
     lines (ref, par, handicap = stroke index) and every green, tee, fairway, bunker and pond given to the nearest hole
     (golf_map.py); or typed. Tees with rating and slope - typed from Golf Australia's lists, never read from a site.
   - The handicap: the WHS sums (best 8 of the last 20, fewer with the table's adjustments; net double bogey; a 9-hole
     differential + 0.52 x index + 1.2) as an ESTIMATE - no playing-conditions adjustment or caps - and Golf
     Australia's daily handicap (x 0.93, a setting). A typed official GA Handicap (GolfLink) wins. Checked against
     Golf Australia's worked example (15.2, slope 124, rating 72, par 70 -> 17).
   - Rounds hole by hole on the phone (GPS front / middle / back, the hole drawn from its shapes, shots marked with a
     club; saves queue in localStorage while there's no signal - every write is an idempotent PUT, so resending is
     safe) or the scorecard typed in after. Stableford, net, the differential.
   - Stats: FIR / GIR / putts / scrambling / sand saves / three-putts / penalties, "plays like a N" against rough
     averages by handicap, strokes gained by category against Broadie's tour baseline (typed from general knowledge,
     like the ballistic tables: labelled rough), club distances from marked shots, hardest holes per course.
   - Practice sessions and drills; goals (rounds, practice minutes); activity, calendar (tee times as golf events),
     journal; CSV exports (rounds, holes).
   Postgres names a column's CHECK `<table>_<column>_check`: a named constraint with that name clashed on a fresh
   database (golf_round_holes_putts_check) - named *_fit instead.

5zk. **Language learning, a new hobby** (2026-11-17, the user: "Can you also build a language learning hobby" - built by a
   subagent alongside golf). From the best of the language apps, with no outside service: a deck per language on FSRS-5
   spaced repetition (Anki's scheduler, written out in srs.py: each card's stability and difficulty, the next review
   when recall would fall to 90%; learning steps of 1 / 5 / 10 minutes; Hard <= Good <= Easy) - asked by flipping,
   typing (accents forgiven but pointed out, one slip a typo) or listening (the browser's own speechSynthesis), cloze
   sentences with {{gaps}} (Clozemaster), Again / Hard / Good / Easy showing when each brings the card back, keys, Undo,
   new cards a day mixed in among the reviews; paste many cards ("word - meaning" a line); a study log by activity with
   tutor and class notes (italki), a daily minutes goal, a streak, this week and a 12-week heatmap (Duolingo); input
   hours toward Dreaming Spanish / Refold's 50-1500 h milestones; resources (LingQ's library); a CEFR can-do checklist
   in our own words; Progress charts and the cards you keep forgetting. Home: cards to review and this week's study;
   quick action Review cards; activity, calendar, goals (minutes, input hours, reviews, words) and two CSV exports.
   Tables in A09_language.sql (which also lets calendar events belong to golf and language).

5zl. **Language learning teaches: a built-in Spanish course (Learn)** (2026-11-18, the user: "it should also teach you the
   language"; they chose built-in lessons + Tatoeba sentences, Spanish). Written by subagents side by side: two course
   writers (A1 units 1-15, A2 units 16-30) from a shared format and outline (api/app/data/courses/README.md), a course
   engine, and Tatoeba (5zm). The course is plain JSON written for the app (courses/es/u01-u30.json: units with a goal
   and a CEFR level, lessons of notes, items and sentences - Latin American Spanish, Spain's forms in notes and
   accepted). language_course.py reads and checks it once at start-up (a unit with a mistake is left out with a
   warning; test_language_course.py fails on any real file that breaks the README's rules). Learn is the hobby's
   landing tab: the course path (units, lessons as steps, Continue). A lesson (/language/learn?lesson=...) shows its
   notes first (**bold** and line breaks, as text, never HTML), then exercises made in the browser from the content
   (lessonMaker.js, seeded): introduce, match, pick the meaning, type it, listen, word order with tiles, fill the gap,
   translate; accents, typos, a missing article count as "almost"; mistakes come back at the end. A finished lesson
   (lang_lesson_runs, A10) puts its items into the deck as word cards and its sentences as cloze cards
   (lang_cards.lesson_id); its time counts as study minutes; feed / calendar (langlesson), a goal (language_lessons),
   Today's "Next lesson" card. A language named Spanish / Español picks the course by itself.

5zm. **Language learning: Read - real sentences at your level (Tatoeba)** (2026-11-18). Spanish sentences with their
   English from Tatoeba (tatoeba.org, CC BY 2.0 FR), read "i+1": Just right = every word but one is in your deck (cards'
   fronts and cloze answers - lessons count, since they add cards), Easy = all of them, Any = a random set; find a word
   in other sentences; the English on a tap (marks it read), the browser's voice, each new word highlighted (tap: Add to
   deck - a cloze on that word, the Tatoeba link in its notes). Words compared by langwords.py (lower case, accents off,
   ñ kept; no stemming), shared by the API and the loader; names and numbers aren't words to know. load-tatoeba.ps1
   downloads three per-language export files once (~33 MB, data/tatoeba, git-ignored; -Refresh for new ones), picks
   the sentences in a throwaway container with no network (scripts/tatoeba_filter.py: 3-20 words, a direct English
   translation, the 200,000 with the commonest words) and loads them into a copy (A11: lang_sentences,
   lang_sentence_words, lang_sentence_seen - no usernames, no audio). Run it in prod after the promote. Credited on the
   page and per sentence; a one-off download, not a live source (no weekly site check).

5zn. **Scuba diving, a new hobby** (2026-11-18, the user: "build a scuba diving hobby now, follow the process we have
   done previously"). Looked at Subsurface, MacDive, Shearwater Cloud, Garmin Dive, Suunto, Diving Log (logbooks and
   computer downloads), Deep Tools, Dive Kit, Abysner (planners: ZHL-16C with gradient factors, gas and nitrox sums),
   the PADI app, DiveMate and Zentacle (sites, species). Built by four subagents side by side from one brief - the
   schema (A12_scuba.sql) and the API contract written first, so the two API halves and the two web halves agreed:
   - The logbook (scuba.py, scuba_dives.py, scuba_stats.py): numbered dives carrying on from the ones logged before
     the app (settings.dives_before), site, trip, depth and time, gas, tank and pressures -> SAC (surface L/min; the
     average depth, else 0.6 x max), conditions, buddy / guide / operator, rating, sightings (a life list); sites,
     trips, certification cards, scuba gear on the shared gear pages (GEAR_HOBBIES) with a service log and due dates;
     alerts (medical, insurance, cards, servicing due in 60 days) and the no-fly time (DAN's 12 h after one dive, 18 h
     after repeat dives or several days running).
   - The tools (scuba_tools.py, divemath.py, diveimport.py): Buhlmann ZHL-16C with gradient factors (no-deco table,
     plan a dive with stops, gas, turn pressure and rock bottom, repeat dives from the logbook's last 24 h), CNS / OTU;
     a dive's analysis from its computer profile (ascent faster than 10 m/min, the safety stop, tissue loading,
     surface GF). Import from UDDF and Subsurface files (every brand's software exports one; XML read with any DOCTYPE
     or entity refused). Checked: air NDL at GF 100 = 60 min at 18 m, 17 at 30 m; EAN32's MOD at 1.4 = 33.75 m.
     Labelled everywhere "for learning and checking - your computer and training rule".
   - A dive-day forecast per site from Open-Meteo Marine (waves, swell, sea temperature, tide highs and lows from
     sea_level_height_msl) and the wind, with a rough good / fair / poor verdict; dive sites near a place from
     OpenStreetMap (sport=scuba_diving, dive shops left out) - both human-started, both with stand-ins.
   - Pages: dashboard, logbook, plan, conditions, sites, trips, life list, stats, gear, certs; the dive panel draws the
     profile (depth, temperature, fast ascents in red, the 3-6 m band, tissue strip). Home tiles, "Log a dive",
     activity, calendar, journal, goals (dives, minutes), CSV exports (dives, sightings).
   Walk-through: test_web_calls guesses a call's method from the text after it - a raw multipart fetch's
   method: 'POST' was read as the next call's; the upload call moved above the others.

5zo. **Fishing, a new hobby** (2026-11-18, the user: "build the hobby fishing, same process as above"). Looked at
   Fishbrain, FishAngler, Fishing Points, Anglr, Fishidy, iAngler and Queensland's Qld Fishing 2.0. Built by four
   subagents side by side from one brief (the schema A13_fishing.sql and the API contract written first):
   - The log (fishing.py, fishing_trips.py, fishing_catches.py, fishing_stats.py): trips (when, where, shore / jetty /
     boat / kayak, target, rating) with their catches (species from a list or typed, length, weight, kept / released /
     tagged, lure or bait, method, depth, GPS position, photos like hike photos); spots; a tackle box (lures and
     baits, so the stats say what worked); rods and reels on the shared gear pages; the Stocked Impoundment Permit and
     boat rego reminders. Each trip saves the conditions then (moon, tide, wind, pressure) so the stats can show your
     own catches by moon phase, tide stage, hour and month - and personal bests, best lures, spots by fish an hour.
   - **No size or possession limits shipped**: Queensland changed them in 2026 and more changes were proposed, and a
     wrong number could get the user fined. The species list is seeded with names only; the user types the rules from
     the official page (linked everywhere) with a "checked on" date, and a kept fish breaking a typed rule (size, no
     take, closed season over New Year, possession limit today) WARNS - never blocks. A rules alert when a kept
     species' rules are unchecked or over a year old.
   - On the water (FishingLive): start a trip ("use my position" picks your spot within 2 km), "Fish!" -> species,
     length, kept / released in a few taps, with GPS and time; works with no signal - a queue in localStorage, a
     temporary id swapped when the server answers, and a client_key on trips and catches so a resend never doubles.
   - A fishing forecast (fishing_tools.py, solunar.py): the sun and moon worked out locally (rise / set / overhead /
     underfoot, phase; sunrise in Brisbane within ~3 min of published times), solunar majors and minors with a day
     rating - labelled an old angling theory, your own log shows what works - with Open-Meteo's wind, pressure trend
     and (salt / estuary spots) Open-Meteo Marine's tide highs and lows; "best windows" where a period meets a tide
     change or dawn / dusk. Boat ramps and fishing spots near a place from OpenStreetMap. Stand-ins for all.
   - Home tiles, "Log a catch", activity, calendar, journal, goals (trips, catches, species), CSV exports (trips,
     catches).
   Location was blocked app-wide: the Permissions-Policy header (the 2026-10-21 health check: geolocation=()) stopped golf's GPS,
   scuba's "near me" and a catch's position on the phone - the browser just said no. Now geolocation=(self); the
   walk-through's console check caught it.

5zp. **Board games: Share my shelf** (2026-11-19, the user: "is there a way to share my list of owned games with someone
   or on a page view?"). The app stays home network + Tailscale only, behind the sign-in - so no public link (that would
   mean port-forwarding or Funnel, ruled out) and no signed-out guest page. Instead Games > Share my shelf makes ONE
   web page file in the browser (modules/boardgames/shelfFile.js, ShelfShare.jsx) to send by message, email or a Drive
   link: the owned games (or the wishlist, "Games I'd like"), expansions on their game, photos shrunk to small JPEGs
   inside the file, search and "players / how long" filters and sorting by a small script inside it - the cards are plain
   HTML, so they still show where scripts are blocked. Opt-in: plays, ratings, BoardGameGeek links, games on loan.
   Never in it: prices, notes, shops, dates bought. On a phone, Share... hands the file to Messages / WhatsApp / email.
   No preview inside the app: a blob page opened from it runs under the app's CSP, which blocks the file's own script.
   No API change (the games list and photos the page already reads).

5zq. **Achievement icons on Steam's current image host** (2026-11-26, the user: "the images for achievements aren't
   loading"). Every saved icon (13,623 + the Epic / Ubisoft ones copied from Steam) named steamcdn-a.akamaihd.net -
   Steam's API still gives that old host - while game pictures use shared.akamai.steamstatic.com. In the test browser
   all of them loaded, so the likely cause is on the device: blocklists (browser content blockers, Pi-hole / DNS
   filters) often block akamaihd.net. The old host was also already missing a picture the current host still has.
   steam.icon_url / schema() save icons on shared.akamai.steamstatic.com/community_assets/images/apps/ and
   A14_steam_icon_host.sql moves the saved ones. (The headless test browser gets a 1x1 picture for a game header from
   Steam - a bot check - so a blank header in a walk-through screenshot isn't a bug.)
   A speed check at the same time (a one-off probe, not kept): 178 pages on a copy of the real data, median 1.1 s to
   fully settled (including the browser's 0.5 s quiet wait), slowest 1.7 s (Video games > Games); 2,692 API calls,
   median 37 ms, slowest ~0.5 s - Home's ~40 calls all at once queueing, nothing slow on its own.
   The UI audit, now on a copy of the real data, found two layout bugs: the year heatmap (Video games, Reading,
   Sudoku stats) labelled its first week's month even when the next month started a week later - "Nov" over "Dec" on
   a phone in late November (the first label now needs 3 weeks of room); and a game's name beside a long detail
   ("What next?", played this week) squeezed to 10px at laptop width in the journal look - those rows now wrap the
   detail under the name (vg-row-wrap).
