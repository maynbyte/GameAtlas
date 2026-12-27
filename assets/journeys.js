const GAMES={}, BOOK={};
function game(k,n,r,b,vg,color,blurb,decks=[],part='Adventure'){
 GAMES[k]={n,r,b,vg,color,blurb,decks,part}
}
game('sc','Scarlet','Paldea','pal',25,'#fa836b','Naranja Academy • Koraidon. Look for Armarouge, Great Tusk and past Paradox species.',[31,32,33])
game('vi','Violet','Paldea','pal',25,'#bba2ff','Uva Academy • Miraidon. Look for Ceruledge, Iron Treads and future Paradox species.',[31,32,33])
game('za','Legends: Z-A','Lumiose City','za',30,'#70dec0','Real-time battles, the Z-A Royale and Mega Dimension.',[34,35])
game('la','Legends: Arceus','Hisui','la',24,'#94cee8','Survey the wilds, quell the nobles and complete the first Hisui Pokédex.',[30])
game('sw','Sword','Galar','gal',20,'#69ceff','Bea and Gordie lead the version-specific gyms. Your legendary is Zacian.',[27,28,29])
game('sh','Shield','Galar','gal',20,'#fb82aa','Allister and Melony lead the version-specific gyms. Your legendary is Zamazenta.',[27,28,29])
game('bd','Brilliant Diamond','Sinnoh','sin',23,'#96bbff','Dialga at Spear Pillar. Look for Cranidos in Skull Fossils and Stunky on Route 206.',[5])
game('sp','Shining Pearl','Sinnoh','sin',23,'#f1acd0','Palkia at Spear Pillar. Look for Shieldon in Armor Fossils and Glameow on Route 218.',[5])
game('lp','Let’s Go, Pikachu!','Kanto','lets',19,'#ffd261','Partner Pikachu. The rival raises Eevee. Oddish and Growlithe are native to this edition.',[26])
game('le','Let’s Go, Eevee!','Kanto','lets',19,'#efb483','Partner Eevee. The rival raises Pikachu. Bellsprout and Vulpix are native to this edition.',[26])
game('fr','FireRed','Kanto','fire',7,'#ff9362','Classic Kanto with the Sevii Islands. Growlithe, Ekans and Scyther are among its exclusives.',[2])
game('lg','LeafGreen','Kanto','fire',7,'#98d77a','Classic Kanto with the Sevii Islands. Vulpix, Sandshrew and Pinsir are among its exclusives.',[2])
function fill(id,s){
 const side=['vi','sh','sp','le','lg'].includes(id);
 return s.replace(/\{([^|}]+)\|([^}]+)\}/g,(_,a,b)=>side?b:a)
}
function routeBook(id,raw){
 BOOK[id]=raw.trim().split('\n').map(r=>{let [n,s,b='',group='Story']=r.split('~');return {n,s,b,group}})
}
routeBook('pal',`
Cabo Poco to Mesagoza~Choose your partner, follow Nemona through the catching lesson and help {Koraidon|Miraidon} at the beach. Travel through Los Platos to Mesagoza. Meet Arven, Penny and the director at {Naranja|Uva} Academy. Once the Treasure Hunt starts, take the west gate. The following route interleaves the three paths by difficulty.
Cortondo • Katy~Push the giant olive through the field toward the goal. Approach the narrow gaps straight on. Use Flying or Fire against Katy. Teddiursa becomes Bug when it Terastallizes.~sv0
Stony Cliff Titan • Klawf~Return east through Mesagoza and follow South Province Area Three toward the cliffs. Watch for Klawf clinging to the rock face. Defeat it twice, following it down the slope for the second battle. Arven’s sandwich unlocks dashing.
Artazon • Brassius~Check the play area, pool and flowerbeds for ten Sunflora and lead them to the lawn. Use a Fire or Flying attacker. Sudowoodo becomes Grass but keeps Rock moves, so protect a Flying lead.~sv1
Open Sky Titan • Bombirdier~From Cortondo head northwest to West Province Area One. Dodge rolling boulders on the uphill path. Electric, Ice or Rock hits hard. Follow the Titan for round two to unlock water travel.
Segin Squad • Giacomo~Head to the Dark base in West Province Area One. Put three healthy Fighting, Fairy or Bug attackers first. Defeat 30 Pokémon using auto battles before the timer expires. Heal at the machines and keep a Fighting move for Pawniard.
Levincia • Iono~Follow the coast north from Artazon. Find Clavell on the street, behind the Pokémon Center counter and out on the water. Ground works early. Her Electric Tera Mismagius has Levitate, so finish it with a strong neutral attack.~sv2
Schedar Squad • Mela~Ride to the Fire base in East Province Area One. Use Water, Ground or Rock in the opening rush. Torkoal brings sunlight that weakens Water, so start with Ground or wait out the weather.
Lurking Steel Titan • Orthworm~Enter the mining district near Zapapico. Dash into Orthworm when it peeks above ground and follow through the tunnels. Use Fighting or Fire. Earth Eater heals it when struck by Ground moves. Win both rounds to unlock a higher jump.
Cascarrafa • Kofu~Take Kofu’s wallet to Porto Marinada. Bid for the seaweed within his allowance, then return to Cascarrafa by flight. Bring Grass or Electric for the Water team. Watch for Ice coverage on Crabominable.~sv3
Navi Squad • Atticus~Find the Poison base in Tagtree Thicket. Use Ground against Revavroom and Skuntank. Psychic fails on Skuntank’s Dark typing. Carry poison cures for the boss battle.
Medali • Larry~Visit the Treasure Eatery. Order grilled rice balls, medium serving, extra crispy with Fire Blast and lemon. Use Fighting attacks against the Normal team. Staraptor can still hit Fighting types with Flying moves.~sv4
Montenevera • Ryme~Climb toward the snowy town and prepare a doubles pair. Use Dark attacks and target one opponent at a time to earn crowd boosts. Break Mimikyu’s Disguise with a lighter hit before your stronger partner acts.~sv5
Quaking Earth Titan • {Great Tusk|Iron Treads}~Search the Asado Desert near the western side. Use Water against {Ground and Fighting|Ground and Steel}. Follow it to the cave for the second battle. Glide becomes available after the sandwich.
Alfornada • Tulip~Cross Alfornada Cavern from the west. Use the high jump on uneven ledges. Match the colors in the emotional spectrum exercise. Use Ghost, Bug or Dark moves and watch for Fairy coverage against Dark types.~sv6
Glaseado • Grusha~Ride north into the snow and pass between the slalom markers. Fire and Steel are useful. Set a Rock attacker against Frosmoth, then keep a Fire or Fighting attack ready for Ice Tera Altaria.~sv7
Ruchbah Squad • Ortega~Travel to North Province Area Three near the flower fields. Lead with Steel or Poison. Use Electric against Azumarill and keep Steel healthy for the Fairy Starmobile.
False Dragon Titan • Dondozo and Tatsugiri~Swim to the eastern island of Casseroya Lake. Interact with the orange Tatsugiri calling “Taitaaan!” near the shore. Defeat Dondozo, pursue it for a rematch, then fight Tatsugiri with Fairy or Dragon. Unlock wall climbing.
Caph Squad • Eri~Take the path through North Province Area Two. Bring Flying, Psychic and Fairy attackers. Use Psychic on Toxicroak and a Fire or Ground move on Lucario. Save a special attacker for the Starmobile’s rising Defense.
Victory Road • Pokémon League~Northwest of Mesagoza, give consistent answers in the interview. Remember the town, leader and specialty of the gym you name. Prepare for Ground, Steel, Flying and Dragon. Restore your team between rooms. Beat Geeta, then meet Nemona at the academy and settle the rivalry in Mesagoza.~sve0,sve1,sve2,sve3,sve4
Path of Legends • Arven~After all five Titans, return to the lighthouse lab on Poco Path. Arven challenges you outside with a full team. Fighting helps against Greedent, Garganacl and Mabosstiff. Keep Ice coverage for Toedscruel.
Starfall Street • Cassiopeia~After clearing the bases, meet Clavell outside the academy. His final starter depends on yours. Enter the schoolyard at night from the academy menu. Battle Penny’s Eeveelutions and report to the director, then meet Penny on the stairs.
The Way Home • Area Zero~Meet your friends at Zero Gate. Descend on foot and activate four stations. Enter the crater lab and fight the AI professor’s {ancient|future} team. When normal Poké Balls lock, select your ride partner in the party menu. Follow the prompts to Terastallize and use Tera Blast.
Academy Ace Tournament~Visit the director after the credits. Rechallenge the eight gym leaders, report back and win the tournament. Keep completing challenging raids after Jacq calls to work toward six-star raids.~~Postgame
The Teal Mask • Kitakami~After the Treasure Hunt starts, speak to Briar in the entrance hall with the expansion installed. Visit the three signboards with Kieran. Go to the festival, investigate the Dreaded Den and help repair the mask. Follow the Loyal Three, then challenge Ogerpon through all four masks.~~DLC
The Indigo Disk • Blueberry Academy~Meet Cyrano and complete the Alola form lesson. Finish the main story and Teal Mask to advance. Earn BP from BBQs. Pay for each Elite Trial, build for doubles and catch a local team for Drayton’s trial. Beat Kieran, follow Briar into Area Zero and finish the Terapagos battle.~~DLC
Mochi Mayhem~Finish both expansions and the Academy Ace Tournament. With the Mythical Pecha Berry from Mystery Gift, examine the pink decoration at Peachy’s shop in Mossui. Follow the call home, take your friends to Kitakami and track the source of the strange dancing.~~DLC`)
routeBook('gal',`
Postwick to Motostoke~Pick your starter and follow Hop into the Slumbering Weald. Return home, then visit Magnolia via Wedgehurst and Route 2. Take the train to the Wild Area, cross to Motostoke and register for the Gym Challenge.
Turffield • Milo~Take Route 3 through Galar Mine and follow Route 4. Herd Wooloo into each barrier. Approach from behind and keep Yamper to the outside. Fire, Bug or Flying works well. Dynamax when Eldegoss appears.~swo0
Hulbury • Nessa~Use Route 5, rescue the bike owner and cross the bridge. Work backward from the waterfalls by toggling the colored switches. Use Grass on Drednaw for a quadruple advantage.~swo1
Motostoke • Kabu~Meet Rose at the restaurant, then pass through Galar Mine No. 2. In the gym, catching the wild targets earns more points than knocking them out. Use Rock against Centiskorch or Water if Rock is unavailable.~swo2
Stow-on-Side • {Bea|Allister}~Pass Hammerlocke and climb Route 6. Spin the stick to steer the cup down the slope. {Use Psychic or Flying against Fighting. Avoid Ghost attacks on Normal-type targets.|Bring Dark attacks against Ghost. A Normal Pokémon can switch into Ghost moves but watch for coverage.} Inspect the mural after the match.~swo{3|4}
Ballonlea • Opal~Cross Glimwood Tangle. Answer the quizzes during the gym trials. For Opal, choose the wizard, purple and 16. Steel handles her Fairies. Use Fire on Mawile. Return to Hammerlocke and go east.~swo5
Circhester • {Gordie|Melony}~Battle Hop on Route 7 and climb Route 8. Move slowly when the detector vibrates and skirt the pits. {Use Water or Ground against Coalossal. Watch for its Speed boost after a Water hit.|Use Fire against Frosmoth and bring Electric for Lapras. Break Eiscue’s Ice Face or use a special move.}~swo{6|7}
Spikemuth • Piers~Obtain the water bike upgrade on Route 9. Follow Marnie to the side entrance. No Dynamax here. Use Fairy on Scrafty, Ground on Skuntank and Fighting on Obstagoon. Wait out Obstruct before contact attacks.~swo8
Hammerlocke • Raihan~Return to the stadium and prepare for doubles. Practice weather control against his trainers. Remove the sand setter or change weather. Ice covers Flygon and Ground handles Duraludon.~swo9
Wyndon • Champion Cup~Cross Route 10 and take the stadium semifinals against Marnie and Hop. Find the League staffer holding the key in the plaza, take the monorail and clear Rose Tower. Return for Bede, Nessa, {Bea|Allister} and Raihan.~swot0,swot4,swot5,swot{6|7},swot8
Darkest Day • Eternatus~Return to the Slumbering Weald with Hop and retrieve the relics. Travel to Hammerlocke’s Energy Plant. Bring Fire or Ground against Rose. Survive the opening turns at the summit until the legendary allies arrive, then catch Eternatus.
Champion Leon~Save a Rock attack for Gigantamax Charizard, especially after its Max Overgrowth threatens Water types. Prepare for Ghost and Dragon first. Leon’s team varies with your starter. The three lineups below are alternatives.~swot9,swot10,swot11
Claim {Zacian|Zamazenta}~Revisit the shrine and battle Hop. Follow Sonia and the brothers through the stadium incidents. Return to Hammerlocke’s roof with balls and a status move. Catch {Zacian|Zamazenta} and finish with Hop in the Weald.~~Postgame
Isle of Armor • Kubfu~Take the Armor Pass to Wedgehurst Station. Meet {Klara|Avery}, catch the fast Slowpoke, collect Max Mushrooms and win the dojo battle. Raise friendship with Kubfu at scenic spots. Choose Darkness for Single Strike or Waters for Rapid Strike. Take only Kubfu up the tower.~~DLC
Crown Tundra • expeditions~Use the Crown Pass at Wedgehurst. Complete the Max Lair introduction and meet Peony in Freezington. Restore the statue, choose the snowy or cemetery field for the steed, explore the giant temples and visit Dyna Tree Hill. The three birds scatter to the Tundra, Wild Area and Isle of Armor.~~DLC`)
routeBook('sin',`
Twinleaf to Oreburgh • Roark~Check Lake Verity with Barry, meet Rowan in Sandgem and deliver the parcel in Jubilife. Get the Pokétch and cross Route 203. Find Roark in the mine, then use Grass or Water against his Rock team.~bd0
Floaroma and Eterna • Gardenia~Return through Jubilife and take Route 204. Defeat the meadow grunts to get the Works Key. Rescue the scientist and enter Eterna Forest. Find the hidden gym trainers among trees and use Flying or Fire against Gardenia.~bd1
Galactic building and Cycling Road~Take Cut from Cynthia and clear the Galactic building to rescue the bicycle shop owner. Collect the bike. Ride south to Route 207, cross Mt. Coronet and visit the contest hall in Hearthome. Fantina’s battle comes later.
Veilstone • Maylene~Go east through Solaceon, then use Routes 210 and 215. Slide the wooden panels to create a central path. Use Flying or Psychic except against Lucario, which is vulnerable to Ground or Fire. Recover the missing Pokédex outside the warehouse and pick up Fly.~bd2
Pastoria • Crasher Wake~Travel through Valor Lakefront. Change the gym water level to reach Wake. Use Electric against Gyarados and Grass against Quagsire. Pick up Defog from the NPC near the Great Marsh entrance.~bd3
Celestic and Hearthome • Fantina~Pursue the grunt east from Pastoria. Use Cynthia’s medicine on the Psyduck north of Solaceon and cross the fog to Celestic. Deliver the charm and inspect the ruins to receive Surf. Return to Hearthome. Dark attacks help against the ghosts.~bd4
Canalave • Byron~Surf west of Jubilife via Route 218. Defeat Barry on the bridge and follow the lifts through the gym. Fire handles Bronzor and Fighting or Ground punishes Bastiodon. Meet the others upstairs in the library.~bd5
Lake crisis and Snowpoint • Candice~Visit Valor, then Verity. Go north through Mt. Coronet from Route 211. Pick up Rock Climb behind the house on Route 217. Slide through the snowballs from higher ground. Use Fire on Abomasnow and visit Lake Acuity after winning.~bd6
Galactic HQ and Spear Pillar~Talk to the grunt outside the Veilstone HQ. Enter via the warehouse, find the Galactic Key and free the lake trio. Start the summit ascent from Route 207 with Surf and Rock Climb. Defeat the commanders and Cyrus, then save before approaching {Dialga|Palkia}.
Sunyshore • Volkner~Cross Route 222 and visit the lighthouse to bring Volkner back. Rotate the platforms by stepping on switches. Use Ground on the Electric types but bring Grass for Octillery. Talk to Jasmine on the beach for Waterfall.~bd7
Victory Road and Cynthia~Swim north via Route 223. Use Strength, Rock Smash, Rock Climb, Surf and Waterfall through Victory Road. Win the rival battle, then face Bug, Ground, Fire and Psychic specialists. Bring Fairy for Spiritomb and an Ice plan for Garchomp’s Yache Berry.~bde0,bde1,bde2,bde3,bde4
National Dex and Ramanas Park~See all 150 required Sinnoh species. Visit Cynthia’s grandmother in Celestic for the other box legendary’s picture. Check the mansion book for Manaphy if desired. Return to Rowan. Dig up Mysterious Shards underground and exchange them for slates in Ramanas Park.~~Postgame`)
for(const [key,lets] of [['lets',true],['fire',false]]){
let group=lets?'lg':'fr';
routeBook(key,`
Pallet to Pewter • Brock~${lets?'Meet partner {Pikachu|Eevee}, deliver the parcel and work through Viridian Forest. Catch Oddish or Bellsprout and show a Grass or Water type at the gym entrance. Partner moves and catching combos make leveling easier.':'Choose a starter at Oak’s lab and collect the parcel in Viridian. Return it to Oak, then cross Viridian Forest. If you chose Charmander, train it for Metal Claw or catch Mankey on Route 22.'} Use a Water or Grass move on Onix.~${group}0
Mt. Moon and Cerulean • Misty~Cross Route 3 and enter Mt. Moon. Pick the Helix Fossil for Omanyte or Dome for Kabuto. Reach Cerulean, beat the rival and cross Nugget Bridge. Help Bill on Route 25 for an S.S. Ticket. ${lets?'Show a level 15 or higher Pokémon at the gym.':''} Use Electric or Grass against Starmie.~${group}1
Vermilion • Lt. Surge~Leave via the burgled house, use the underground path from Route 5 to 6 and board the S.S. Anne. Defeat your rival and help the captain to receive ${lets?'Chop Down':'Cut'}. Open the gym entrance, then check the bins. The next switch is adjacent to the first one. Diglett from the nearby cave can handle the Electric team.~${group}2
Rock Tunnel and Lavender~${lets?'Cross Diglett’s Cave and speak to the aide in the Route 2 house for Light Up.':'Catch ten species, cross Diglett’s Cave and visit Oak’s aide on Route 2 for Flash.'} Return to Cerulean, go east via Route 9 and cross Rock Tunnel. Visit Lavender, then go west on Route 8 and use the underground path to Celadon.
Celadon • Erika and Team Rocket~${lets?'Show a cute partner to enter the gym. Get Tea from Brock outside Celadon Condominiums.':'Bring Cut to the southern gym. Get Tea from the elderly woman inside Celadon Mansion.'} Beat Erika with Fire or Flying. Defeat the guard by the Game Corner poster, press the switch, collect the Lift Key in the basement and defeat Giovanni for the Silph Scope.~${group}3
Pokémon Tower and Snorlax~Return to Lavender with the Silph Scope. Climb the tower, resolve the Marowak encounter and help Mr. Fuji. Use his Poké Flute on the sleeping Snorlax blocking Route 12 or 16. Save before the encounter. Head south to Fuchsia.
Fuchsia • Koga~${lets?'Register fifty caught species to enter the gym. Learn Sea Skim from the man beside Lapras near GO Park. Get the Gold Teeth from Team Rocket at the beach and return them to the warden for Strong Push.':'Collect Surf in the Safari Zone Secret House and the Gold Teeth nearby. Return the teeth to the warden for Strength.'} Follow gaps in the invisible walls and use Psychic on Koga’s Poison team.~${group}4
Saffron • Silph Co. and Sabrina~Give Tea to a gate guard. In Silph Co., find the Card Key on 5F. Take the 3F warp to 7F and continue to the president on 11F. Beat Giovanni to get the Master Ball. ${lets?'Show a level 45 or higher Pokémon to enter the gym.':''} Use Bug, Ghost or Dark moves against Sabrina.~${group}5
Cinnabar • Blaine~Travel south from Pallet Town. Revive your fossil at the lab. In Pokémon Mansion use the statue switches and drop from the upper floor to reach the basement. Retrieve the Secret Key, enter the gym and beat Blaine with Water or Ground.~${group}6
${lets?'':'One, Two and Three Islands~Accept Bill’s trip or meet him at Cinnabar’s Pokémon Center later. Visit the game corner on Two Island. Defeat the bikers on Three Island, cross Bond Bridge and rescue Lostelle in Berry Forest. Return to her father and then to Bill. If desired, climb Mt. Ember for Moltres.\n'}Viridian • Giovanni~Return to Viridian City with seven badges. ${lets?'Visit Oak’s lab after checking the gym, then come back.':''} Use the arrow tiles to reach Giovanni. Grass and Water punish Ground types. Take the Earth Badge and head west for the rival battle.~${group}7
Victory Road and Indigo Plateau~Pass all eight checks west of Viridian. Push boulders onto floor switches, then climb through Victory Road. Stock Full Restores and Revives. Bring Electric for Lorelei, Psychic for Bruno and Agatha, and Ice for Lance. ${lets?'Your rival finishes with {Jolteon|Raichu}.':'Your rival brings the starter with a type advantage over yours.'}~${group}e0,${group}e1,${group}e2,${group}e3${lets?',lge{4|5}':',fre4,fre5,fre6'}
${lets?'Master Trainers and Mewtwo~Return to Cerulean after the League. Use Sea Skim from the Nugget Bridge side and enter Cerulean Cave. Search the lower chamber, save and defeat Mewtwo within the battle timer before attempting the catch. Train single species to challenge matching Master Trainers.':'Sevii postgame and Mewtwo~Register at least 60 caught species and speak to Oak after winning the League. Help Celio by collecting the Ruby in Mt. Ember. Use Cut at Dotted Hole on Six Island and recover the stolen Sapphire at the Rocket Warehouse on Five Island. Return it to Celio and revisit Cerulean Cave.'}~~Postgame
Legendary birds~Find Zapdos by traveling over water to the Power Plant on Route 10. In Seafoam Islands, push boulders into holes to slow the currents for Articuno. Look for Moltres in ${lets?'Victory Road':'Mt. Ember on One Island'}. Save before each battle.~~Optional`)
}
const ar=[
'Meet Laventon on Prelude Beach and catch all three loose starters. Approach from behind and wait for the targeting reticle. Follow him to Jubilife Village.',
'Choose your survey partner. In the Obsidian Fieldlands catch Bidoof openly, approach Starly through grass and battle Shinx before throwing a ball. Report to Cyllene.',
'Collect the uniform and visit the craftworks. Use an Apricorn and Tumblestone to craft a Poké Ball. Send your partner at trees and rocks to restock.',
'Read the task list on each Pokédex page. Double arrows give extra research credit. Report to Laventon, then take the first survey rank from Cyllene.',
'Cross Aspiration Hill to meet Mai. Beat Munchlax, then travel to Deertrack Heights and fight the alpha Kricketune. A Flying or Rock attack is useful.',
'Visit Kamado at the top of Galaxy Hall. Prepare healing items and leave spare inventory slots before the trip to Grandtree Arena.',
'Speak with Lian, return to Laventon and bring the balms back to Grandtree Arena. Roll across Kleavor’s rush so it hits a tree. Send out a Water, Rock or Steel attacker when stunned, then throw balms.',
'Enter the Crimson Mirelands at two stars. Visit the Solaceon Ruins and recover the wall fragment from the bandits. Calm Ursaluna. Follow its scent pulses to Arezu, then dodge Lilligant’s jumps and roll through the shock waves at Brava Arena.',
'Return to Jubilife and meet the new arrivals. Report at Galaxy Hall and raise your survey rank to three stars to open the Coastlands.',
'Meet Palina on Veilstone Cape. Visit Iscan and bring a Dusclops from Deadwood Haunt at night. Unlock Basculegion at Ginkgo Landing. Cross to Firespit Island and stay near the center when Arcanine seals off the outer lanes with flames.',
'At four stars take the Coronet Highlands route. Meet Ingo, cross Wayward Cave and unlock Sneasler after the battle. Climb to Moonview Arena. Keep moving through Electrode’s tracking sparks, then attack after its large blast.',
'At five stars travel to the Alabaster Icelands. Follow Sabi into Snowpoint Temple. Enter Rock–Steel–Ice, Ice–Rock–Steel–Rock–Ice, then Steel–Ice–Rock–Ice–Steel–Rock. Use Braviary to obtain Eternal Ice. Dodge Avalugg’s last beam before throwing balms.',
'After the sky changes, follow the village scenes. Visit Lian and Mai, then follow Volo to the Ancient Retreat. Keep your crafting supplies stocked before the next sequence.',
'Choose Adaman for Dialga first or Irida for Palkia first. Both are obtainable. Visit all three lake caverns using your ride Pokémon.',
'At Lake Verity in the Fieldlands, beat Goodra with Ground or Fighting moves. Answer Mesprit’s questions to receive its piece of the chain.',
'At Lake Valor in the Mirelands defeat the alpha Overqwil. Keep accepting Azelf’s challenge and throw balms even after repeated misses. Persistence completes the test.',
'At Lake Acuity in the Icelands, defeat Hisuian Zoroark with Dark attacks. The answer to Uxie’s eye puzzle is 60131. Return with the final piece.',
'Head to the summit. Keep supplies for Beni and Kamado. At the temple, weaken and catch the first legendary. Return to camp when the other appears.',
'Collect Origin Ore from Primeval Grotto. Return for the Origin Ball and bring your captured legendary to the summit. Dodge the expanding rings and clear the frenzy gauge with balms.',
'After the credits, visit the village and meet the team to begin tracking down the remaining plates. Restock Ultra Balls and Revives.',
'Meet Volo at the Heights Camp, investigate the ruins and visit Cogita. Ask about each lead to add all five plate missions.',
'Revisit the three lake caves. Catch Mesprit, Uxie and Azelf instead of knocking them out. Use status moves to make each throw easier.',
'Bring several Balls of Mud into the Firespit Island cave. Break Heatran’s barrier, then battle and catch it. Avoid standing in the fire patches.',
'Reach Moonview Arena. Cresselia reverses your controls. Move deliberately toward it, break the barrier with thrown items and catch it in battle.',
'Return to Snowpoint Temple with the Stone, Iron and Icicle Plates. Open the lower door. Use Fighting attacks and a status condition to catch Regigigas.',
'Meet Kamado at Prelude Beach. Bring a Fighting attacker for Snorlax and a way to handle Flying types. Defeat him to receive the Fist Plate.',
'Take three pieces of Wood to Cogita. Return to Celestica Ruins and follow Volo to the summit. Prepare for six opponents followed by both forms of Giratina without a free heal. Save healthy Fairy and Ice attackers for the finish.',
'Register 237 other required species. Phione, Manaphy, Shaymin and Darkrai are optional. Return to the Temple of Sinnoh and play the Azure Flute. Roll through rings, dodge the delayed strikes and use brief openings for balms.'
]
BOOK.la=PK.quests.a.map((a,i)=>({n:a[1],s:ar[i],group:i>=19?'Postgame':'Story',b:''}))
const za=[
'Follow Pancham from the station through the alleys. Choose Chikorita, Tepig or Totodile and win the first battle to recover your bag.',
'Stay outside enemy vision cones while moving to the exit. For unavoidable fights, lock on and start with a ranged move from behind.',
'Visit Hotel Z and meet Team MZ. Complete the introduction to catching in the first Wild Zone. A back strike makes a clean opening.',
'Enter the red zone at night. Complete bonus card conditions while building points. Redeem a Challenger’s Ticket and follow the promotion marker.',
'Follow the tower investigation and register nearby fast-travel points. Return to the team when prompted and take the next evening challenge.',
'Clear bonus cards to get a fresh ticket. Follow the promotion signal to Yvon and use your partner’s quick moves between longer cooldowns.',
'Prepare for Xavi. Use the daytime to catch a second type and restore your team before triggering the next promotion match.',
'Finish the next night’s bonus tasks and check the promotion opponent on the map. Start from cover so you can build points without spending healing supplies.',
'Follow the mysterious Pokémon between markers. Check for a ladder or scaffolding if the distance reaches zero but the marker is above you.',
'Finish the Mega Evolution lesson. Equip the matching stone, collect Mega Power during combat and activate the transformation before a long opening.',
'Slowbro|Bleu District|Electric, Grass, Ghost or Dark|Move out of overlapping whirlpools and close in again after the wave.',
'Camerupt|the marked arena|Water for a quadruple weakness|Recall your attacker before an eruption and reposition to its flank.',
'Victreebel|the marked arena|Fire, Flying, Ice or Psychic|Move clear of poison pools before committing to a long move.',
'Find Canari through her fan challenge. Bring Ground coverage for her Electric team and keep a ranged option for flying targets.',
'Report to Vinnie. Track each of the three new Rogue Mega incidents independently. Collect the matching stones and report when all three are resolved.',
'Beedrill|the marked arena|Rock, Fire, Flying or Psychic|Sidestep the dash before ordering a ranged attack.',
'Hawlucha|the marked arena|Electric, Flying, Ice, Psychic or Fairy|Move away from the landing circle and attack after the dive.',
'Banette|the marked arena|Ghost or Dark|Stay mobile when it disappears. Lock on again after the teleport.',
'Help locate Gwynn, then challenge Ivor. Bring Psychic, Fairy or Flying attacks for his Fighting team and switch out before a heavy combo.',
'Meet the Rust Syndicate at the indicated office. Prepare different counters for the next three incidents. A Ground attacker helps in two of them.',
'Mawile|the marked arena|Ground or Fire|Use special attacks from a distance while its jaws are busy.',
'Barbaracle|the marked arena|Grass for a quadruple weakness|Step across its line of attack before sending your partner back in.',
'Ampharos|the marked arena|Ground, Dragon, Fairy or Ice|Avoid the electric field and punish after the large discharge.',
'Collect a Challenger’s Ticket and meet Corbeau. Use Ground against Poison targets, but check for Flying or Levitate before relying on it.',
'Follow the invitation to the battle court. Set a Steel attacker and a ranged backup before the match. Return to the team afterward.',
'Meet the SBC and clear its battle objectives. Heal between matches when allowed and follow the new Rogue Mega markers.',
'Froslass|the marked arena|Fire, Steel, Dark, Ghost or Rock|Evade the ice patches and avoid Normal or Fighting moves.',
'Altaria|the marked arena|Steel, Poison, Fairy or Ice|Its Mega form is Dragon and Fairy. Switch away from Dragon attacks.',
'Venusaur|the marked arena|Flying or Psychic|Avoid the wide plant attacks and target it after a volley.',
'Meet Jacinthe for the promotion battle. Use Steel or Poison into Fairy targets and keep a Fire move available for Steel dual types.',
'Check in with Vinnie. Refill your supplies, unlock the closest travel points and take the last group of Rogue Mega encounters one at a time.',
'Dragonite|the marked arena|Ice for a quadruple weakness|Wait for it to finish moving before aiming a strong ranged move.',
'Tyranitar|the marked arena|Fighting for a quadruple weakness|Keep clear of falling rocks and step in during the recovery.',
'Starmie|the marked arena|Electric, Grass, Dark or Ghost|Avoid its rapid approaches and strike as it turns.',
'Follow the clues to Grisham. Cash in the ticket and complete the promotion battle for Rank A. Save before moving on to Prism Tower.',
'Follow the emergency call toward the tower. Prepare healing supplies and a balanced team before the citywide battle.',
'Fight through the blocked routes with your allies. Reach Zygarde and focus on Ange’s vulnerable parts. Target the Light of Ruin with Zygarde’s finishing move when prompted.',
'Return to Hotel Z and resolve the final partner battle and city scenes. Finish the credits to open the remaining missions.',
'Enter the Infinite Royale at night. Earn tickets for reward matches. Vary your bonus cards and use daytime for healing and wild catches.',
'Meet Mable and follow the Xerneas investigation. Bring a Steel attacker, keep balls in reserve and complete the legendary encounter.',
'Work with Grisham and Vinnie to locate Yveltal. Bring Electric, Ice, Rock or Fairy moves. Dodge its broad attacks before committing.',
'After the other legendary missions, follow the Zygarde markers. Bring Ice coverage, keep a second attacker ready and dodge between transformations.'
]
BOOK.za=PK.quests.z.map((a,i)=>{
 let [s,where,weak,tactic]=za[i].split('|')
 if(weak)s='Find '+s+' in '+where+'. Use '+weak+'. '+tactic+' Pick up Mega Power along the edge of the arena and activate Mega Evolution during a safe opening.'
 return {n:a[1],s,b:'',group:i>=38?'Postgame':'Story'}
})
const hyper=['Follow Ansha into the distortion and complete the first survey. Pick up berries before time expires.','Meet Lebanne at Hotel Z. Prepare your team for the new challenge and return to the strategy room.','Have Ansha make a donut, choose a distortion within its level boost and finish the marked research tasks.','Join Ansha and Korrina at the museum and café. Follow the conversation markers before reentering hyperspace.','Investigate the strategy room at Hotel Z. Restock for battle before talking to the group.','Prioritize the objectives shown at entry. Collect berries on the way to the exit and report the new survey data.','Follow Scrafty to locate Naveen. Use the mission marker to find the right distortion and prepare for a battle.','Use a higher-calorie donut to extend exploration time. Focus first on research goals that share a location.','Clear the next survey threshold. Pick a zone you can clear reliably and return to the team for the next lead.','Investigate Lida’s call at the hotel. Prepare before entering the marked distortion and keep a backup attacker ready.','Follow the breakthrough at the tower. Prepare Fairy or Fighting coverage for Darkrai and move out of the dark zones.','Complete the special donut for the emerald distortion. Bring strong Ice coverage for Rayquaza and preserve time for the capture.','Prepare the ruby distortion donut. Bring Ground attacks against Primal Groudon and keep moving during eruptions.','Make the sapphire distortion donut and enter with Electric or Grass moves for Kyogre. Avoid the wide waves before attacking.']
PK.quests.zm.forEach((a,i)=>BOOK.za.push({n:a[1],s:hyper[i],b:'',group:'DLC'}))
function brief(id,n,r,s,classic=false){
 game(id,n,r,id,id==='ch'?32:0,classic?'#e9b880':'#77cdce',s.split('~')[0],id==='ch'?[36]:[],classic?'Classics':'Spin-offs')
 routeBook(id,s)
}
brief('snap','New Pokémon Snap','Lental',`
Build the Photodex~Complete the park by day, submit a well-centered photo of each subject and repeat it to raise research level. Switch to night and photograph the glowing Crystabloom. Follow Meganium in the first Illumina Spot and capture it while the glowing pattern is visible.
Open new paths~Scan before junctions. In Founja Jungle move Liepard before it settles at the waterfall. In Maricopia, photograph the pink Crystabloom underwater to unlock the island’s orb. Use it on Clawitzer near the rocks to open a deeper route on a later run.
Illumina subjects~Light the flowers near Wishiwashi and photograph the assembled school. For Milotic, use Fluffruit to bring it to the surface before throwing an orb. For Volcarona, break through the flames with fruit before using orbs. Aim at Steelix as it comes out of a hole.
Ruins of Remembrance~Activate the flowers beside the six statues. Check behind large Pokémon and move them with orbs or fruit. Follow the new path. Hit the moving light in the final course, then illuminate Xerneas for the photograph.
Star ratings~One to four stars describe different behaviors. Save a common pose and a rare interaction on different visits. For higher scores prioritize a large, centered subject facing the camera, then improve the background.`)
brief('dx','Mystery Dungeon Rescue Team DX','Rescue base',`
Choose a duo~Pick partners with different weaknesses and at least one ranged move. Buy Apples, Reviver Seeds and escape supplies. Clear Tiny Woods, Thunderwave Cave and the first rescue requests. Store spare money and items before entering a dungeon.
Climb the rescue ranks~Combine jobs on the same route. Fight from the mouth of a corridor so only one enemy can hit you. Build camps for recruits, link complementary attacks at Gulpin’s and save a room-wide orb for a Monster House.
The fugitive route~After meeting Xatu, stock up before leaving town. Carry Rock moves for Moltres and Articuno, and a protective orb for each summit. Keep moving toward Mt. Freeze and speak to Ninetales.
Magma Cavern to Sky Tower~Train a Water or Grass attacker for Groudon. Stock ranged and Ice moves for Rayquaza. Use linked moves early in boss rooms and move teammates out of marked danger tiles. Protect your Reviver Seeds for the upper floors.
After the rescue~Return to Whiscash Pond to unlock evolution. Revisit the legendary bosses, check the mail and recruit specialists for longer dungeons. Check entry restrictions before selecting a team.`)
brief('quest','Pokémon Quest','Tumblecube Island',`
First expeditions~Equip Power Stones after each run. Keep a bulky frontliner and two attackers at range. Tap scatter when you see a boss winding up a big move.
Cooking for recruits~Use four Tiny Mushrooms and one Balm Mushroom to try a red recipe. For a Water-focused dish, combine three Bluk Berries with two Tiny Mushrooms. Pick the pot by the ingredient cost and starting level you need.
Power training~Check Bingo Bonuses before investing. Save duplicates for level or move training and lock the Pokémon you want to keep. Support moves such as Bulk Up can help the whole group when equipped with Sharing Stones.
Late islands~Prioritize healing on hit and a reliable area attack. Farm the last stage you can clear consistently, unlock stronger pots and revisit the final island for rare ingredients.`)
brief('pk','Pokkén Tournament DX','Ferrum',`
Pick a battle Pokémon~Use Practice and Action Dojo to learn one approach, one punish and one anti-air. In Field Phase move sideways around projectiles. A phase shift takes you to close-range Duel Phase.
Win the attack triangle~Normal attacks beat grabs, grabs beat counters and counters absorb many normal attacks. If a rival holds a counter, pause and grab. Practice shielding and punishing a missed move.
Ferrum League~Advance through Green, Blue, Red and Chroma. Win league matches to raise rank, qualify for the tournament and defeat the league master. Save support calls to stop a bad approach or extend a confirmed hit.
Shadow battles~Shield through the opening sequence and watch the opponent’s burst gauge. Activate Synergy Burst with enough time to use your burst attack on a confirmed hit.`)
brief('pi','Detective Pikachu Returns','Ryme City',`
Start a case~Finish the introduction at the square. Inspect each marked object with Tim, then speak to nearby Pokémon as Pikachu. Check the case notebook when new evidence appears.
The missing jewel~At the mansion, inspect the display and exits separately. Build a timeline from the witnesses. Follow Growlithe’s scent trail and revisit rooms after new testimony.
Ruins and rescue~Read the murals and compare the symbols with the rooms they describe. Use Darmanitan to break obstacles. During the detention investigation, check both sides of blocked passages and compare what Tim and Pikachu know.
Warehouse and final case~Use Luxray’s sight to check behind walls. Trace the device evidence back to the people who moved it. Finish unresolved deductions before leaving each location, then follow the final lab prompts.`)
brief('un','Pokémon UNITE','Aeos Island',`
Choose a role~Learn one attacker and one defender or supporter. Select a lane before the match. Leave central wild Pokémon to the assigned jungler and share experience with your lane partner.
Early lane~Secure nearby wild Pokémon with a timed finishing hit. Play near your goal while underleveled and use berries before a fight. Bank small scores when the other team retreats.
Objective fights~Follow the current map timer. Gather before a major objective, protect the back line and keep a finishing move available. If you are ahead, avoid starting an objective that opponents can steal.
Final stretch~Check score messages and respawn timers. Group first, then score or defend according to the map objective. The guide works offline. Matches and balance changes depend on the live game.`)
brief('cafe','Pokémon Café ReMix','Café',`
Build a chain~Choose a leader with the right specialty and gimmick skills. Drag a long chain into the target area before releasing. A shorter chain placed beside a blocker is often worth more than a long chain on the far side.
Clear orders~Read the move limit and goals first. Break obstacles that block new icons, then work on count targets. Drag café skills into place and merge compatible skill icons for a stronger effect.
Recruit and train~Serve repeat customers to raise friendship. Spend training resources on staff who answer different gimmicks. Check level thresholds for new specialties before spending cookies.`)
brief('friends','Pokémon Friends','Think Town',`
Solve puzzles~Read the example move first and work backward from the goal. For path puzzles secure narrow passages before open squares. For rotating tiles, align the endpoints first.
Make plush~Collect yarn from completed puzzle sets. Check the yarn category and use the plush machine. Keep a variety of plush for residents’ requests.
Decorate rooms~Check friend quests before giving away plush. Use rewards to unlock furniture and group related plush by color or size. Revisit completed puzzle types for practice.`)
brief('ch','Pokémon Champions','Battle arena',`
Recruit a core~Use a trial recruitment to test a role before committing Victory Points. Check current eligibility before bringing a compatible Pokémon through HOME. The roster in this guide is a snapshot.
Train a team~Choose singles or doubles. Give each teammate a purpose such as fast attacker, defensive switch, speed control or support. Align the moves with its stronger attacking stat. Review weaknesses in the type tool.
First ranked matches~Bring a reliable opening pair in doubles and practice switching against obvious weaknesses. Protect can buy a turn for a partner. Review the first knockout after each match and adjust one move or stat at a time.
Resource plan~Keep Victory Points for recruits you intend to use. Check the active season’s rules in the game before investing. Battles require connectivity.`)
brief('home','Pokémon HOME','Storage companion',`
Before moving anything~Open the Switch app under the Nintendo Account linked to the intended HOME boxes. Confirm the source save profile and destination game. Read the game icons for each Pokémon.
Move between boxes~Select Pokémon and the source save. Move a small test group to a HOME box, save changes, reopen with the destination and check eligibility. Move the group to the new save and confirm.
One-way restrictions~A Pokémon moved from Let’s Go into a later RPG cannot return to Let’s Go. Bank and GO transfers into HOME are one-way. Check move changes and restrictions before saving. HOME itself requires a connection.`)
brief('tcg','Trading Card Game','Game Boy',`Build a deck~At Mason Laboratory choose a starter deck. Keep enough Basic Pokémon to open reliably. Use draw Trainers and limit energy types so attacks come online quickly.
Collect medals~Visit the eight clubs. Defeat members to earn booster packs, adjust for each master’s weaknesses and save before the master duel.
Pokémon Dome~Bring a consistent deck for consecutive Grand Master battles. Retreat a threatened active Pokémon before it gives up a prize. Save a switch option for the last rival duel.`,true)
for(const [id,n,region]of [['stad','Stadium','Kanto'],['stadb','Stadium 2','Johto']])brief(id,n,'Nintendo 64',`Rental lineup~Start with the rental roster. Check actual moves and Speed before picking a favorite. Bring answers to Water, Electric and Psychic. The Switch edition has no Transfer Pak.
Gym Leader Castle~Work through ${region} in order. Inspect the opposing six before choosing three. Lead with a safe matchup and save one healthy counter for the leader’s ace.
Cup strategy~Check level restrictions for each cup. Choose a fast attacker, a bulky counter and a flexible third. Avoid risking a low-accuracy move when two safe attacks can finish the fight.`,true)
brief('classic','Pokémon Snap','Nintendo 64',`Open the Valley~Photograph different species on the Beach to open the Tunnel. Use the rolling Electrode to break the wall near the end of the Tunnel. In the Valley, knock the last Mankey toward the switch and hit it to reveal the path.
Find six signs~Return with the signs objective. Frame the rock formation at the Beach, the shadow in the Tunnel, the smoke at the Volcano, the tree behind Vileplume at the River, the Cave crystals and the mountain at the Valley.
Rainbow Cloud~Break Mew’s shield with repeated throws. Watch for it to chase the bubble, center the camera and take a close photograph as it turns.`,true)
brief('puzzle','Puzzle League','Nintendo 64',`Make a chain~Swap horizontally to clear a line of three. Before it disappears, position blocks above the gap so a second match forms when they fall.
Challenge the league~Keep the tallest column in the middle and preserve empty space near the top. Clear blocks touching garbage to transform it. Use the pause after a clear to arrange a counterchain.`,true)
brief('red','Mystery Dungeon Red Rescue Team','Game Boy Advance',`Prepare for rescue~Choose a partner with complementary typing. Clear Tiny Woods and Thunderwave Cave. Store cash and extra supplies in town and buy Friend Areas to recruit more teammates.
Legendary route~Climb Mt. Thunder, meet Xatu and prepare for the journey through Mt. Blaze and Frosty Forest. Pack food and Reviver Seeds. Fight in corridors and keep ranged moves for bosses.
Save the world~Resolve the story at Mt. Freeze, prepare for Groudon in Magma Cavern and stock Ice coverage for Rayquaza at Sky Tower. Revisit Whiscash Pond after the credits for evolution.`,true)
