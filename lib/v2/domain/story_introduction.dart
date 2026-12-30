/// Player-facing, spoiler-free introductions for the active built-in worlds.
/// This supplements the canonical scenario rather than changing saved revisions.
final class StoryIntroduction {
  const StoryIntroduction(this.title, this.premise, this.prologue);
  final String title;
  final String premise;
  final String prologue;
}

StoryIntroduction? storyIntroduction(String id, int revision) =>
    revision >= 3 ? _introductions[id] : null;

const _introductions = <String, StoryIntroduction>{
  'legacy:unhurried-road': StoryIntroduction(
    r'''A road without a destiny''',
    r'''At twenty-five, you find yourself in a world that has no place reserved for you. There is no royal summons, no prophecy, and no guarantee of extraordinary magic. Instead there are villages connected by old roads, guild contracts that pay modest wages, travelers with their own ambitions, and practical mysteries waiting for someone curious enough to follow them. Make a living, learn a craft, travel with new companions or settle somewhere quiet. This is a second life, not a race to conquer the world.''',
    r'''Your previous life belongs to another world. Now an unfamiliar morning unfolds along a country road. The only things you have to call your own are an ordinary travel bag and a blank charm whose markings you do not recognize. A crooked sign directs travelers toward Bramblegate Waystation, where warm food, a guild counter and the road to Copperleaf Market await. Near a cooking pot, two travelers are discussing an old causeway. Neither knows who you are, and neither expects you to be a hero.''',
  ),
  'legacy:summoned-together': StoryIntroduction(
    r'''An entire classroom, another world''',
    r'''Thirty-two adult final-year students and their teacher disappear from an ordinary classroom and arrive in Eldoria. The kingdom has its own reasons for attempting a summoning, but it has no right to dictate the lives of the people it brought here. Some classmates welcome the idea of becoming heroes; others want to return home, find independent work, or learn what magic actually costs. Your relationships from Earth carry into an unfamiliar society, where friendship, rivalry and responsibility may matter more than any blessing.''',
    r'''It was supposed to be another ordinary day in class. The familiar classroom gives way to a fading circle of unfamiliar light, and suddenly the entire class is standing on the stone floor of a temple. Desks, windows and the world outside have vanished. Haruto checks who is present while the teacher tries to account for everyone. At the edge of the circle, a noblewoman lowers a ritual rod. The students have not yet learned why they are here, whether anyone can return them home, or what the summoners expect in exchange for their hospitality.''',
  ),
  'legacy:arcanum-rebuilt': StoryIntroduction(
    r'''Your first day of magic''',
    r'''A letter of acceptance opens a door to a secluded academy where magic is studied through seven Archives. Students arrive with different backgrounds, resources and ambitions, but you are an ordinary nineteen-year-old beginner. Practical training, friendships, competing clubs and public records give the campus a rhythm of its own. Study the magic that interests you, make allies, or investigate the mysteries hidden in institutional history. Your education is a beginning, not proof that you are a chosen prodigy.''',
    r'''The acceptance letter brought you farther from home than any ordinary school could have. Now the Arcanum Express slows at a mountain terminus, and beyond the platform rises the academy where you will begin your education. First-year students collect their luggage, registration papers and directions. You have no special grimoire, established mastery or reputation here. The courtyard registration desk is open, and two students near the luggage trolley are occupied with orientation duties.''',
  ),
  'legacy:villainess-rebuilt': StoryIntroduction(
    r'''A background character's future''',
    r'''The world resembles a romance game you remember only imperfectly: a royal academy, floating estates and political engagements shaped by wealth and invention. You have awakened as a nineteen-year-old from a minor noble house, not one of the game's leads. The people you recognize have lives far more complicated than their remembered roles. A modest allowance, an education and the choices you make are your starting advantages. Whether you pursue engineering, friendship, politics or independence is entirely up to you.''',
    r'''Somehow, the world around you has taken on the familiar outlines of a game from another life. You remember a villainess, a heroine and a prince, but the memories are incomplete and cannot tell you what these people will actually do. Enrollment morning arrives at Lumeria Royal Academy. Airships cross the sky above the glass reception gallery, and students discuss projects and scholarships. Your family's factor has brought an account summary. You are here to begin a term, not to fulfill anyone else's romance.''',
  ),
  'legacy:bullies-rebuilt': StoryIntroduction(
    r'''A reunion nobody chose''',
    r'''An alumni reunion unexpectedly reunites six adults in an unfamiliar underground labyrinth. Old classmates who hurt you are now facing a world none of you understands. You have limited tools, no established class and no obligation to forgive anyone. Survival may require cooperation, but distance, accountability and an entirely separate future are equally legitimate. The dungeon has its own history; the people trapped within it must decide what their shared past means now.''',
    r'''The last familiar scene was an alumni reunion at a cafe. The lights went out, and the next sight is a circular stone chamber lit by a single lantern. Six platforms stand around the room. Five familiar faces belong to former classmates, and unfamiliar tools lie beside each platform. The symbols on their wristbands offer no immediate explanation. A passage leads deeper into the structure. No one has established a combat role, special power or route home.''',
  ),
  'legacy:tower-rebuilt': StoryIntroduction(
    r'''The first step into the Tower''',
    r'''At twenty-two, your ordinary life on Earth is interrupted by an arrival you cannot explain. The Tower is not simply a succession of monsters and rewards: its floors are inhabited realms with workers, travelers, markets and their own laws. New arrivals start with no rank or special class. Earn qualifications through training and contracts, climb with allies or build a life in the lower realms. Nobody can promise the summit exists, but the people you meet are real participants in this world, not obstacles on your way to power.''',
    r'''Until this moment, the life you knew was on Earth. Now the ground beneath you is an enormous stone arrival platform suspended over distant cloudbanks. Other arrivals stare at a circular display that records visitors without assigning rank, class or boon. Below the platform, a marked ramp leads toward Threshold, a city with shelter, shops and public registration. A grey-coated arrival interface waits beside the ramp. A young woman in a pale blue hoodie studies the same notice; she appears just as unfamiliar with the Tower as you are.''',
  ),
  'legacy:hollow-crown-rebuilt': StoryIntroduction(
    r'''A kingdom without its king''',
    r'''Valedorn's ruler is dead, leaving a fragile council to deal with succession, northern defense, grain shortages and rival trade interests. You are a twenty-four-year-old minor noble working as a junior accounts witness, not a secret heir. Your ordinary last audience with the king may be relevant, but it does not explain his death. Tell the truth, investigate the institutions around the crown, negotiate or remain neutral. Your influence depends on what you establish, not what others hope you will claim.''',
    r'''The news of the king's death has reached the capital. The morning after his passing, rain strikes the windows of the council chamber, where an empty royal chair faces officials with competing priorities. Yesterday you delivered reserve accounts to His Majesty. His only established instruction was to put them before the council for review; you left before the final watch and witnessed no death. Now Chancellor Edric Vayne has opened a witness docket. The public court remains open, and no cause of death or nomination has been established.''',
  ),
  'legacy:ninth-hour-rebuilt': StoryIntroduction(
    r'''The minute before nine''',
    r'''Veyra seems like an ordinary city until its familiar places begin to contradict the memories of a few witnesses. At twenty-one, you are about to encounter a change whose significance may take time to understand. Friends, public records and three documented nights offer different fragments of the truth. Investigate the city's timing network or preserve the ordinary life that makes those discrepancies matter. What someone remembers is not necessarily what can be proved.''',
    r'''It is 20:59 on an otherwise ordinary evening in Veyra. Rain glints on the pavement outside the bookstore you remember passing many times. A nearby cafe is still open; Sophie is collecting its outside sign, and your longtime friend Noah carries a grocery bag along the street. Your phone is about to show nine. Nothing unusual has yet been established tonight. You can go home, linger in the familiar neighborhood or spend a little more time with a friend.''',
  ),
  'legacy:ellen-rebuilt': StoryIntroduction(
    r'''A voice in the dark''',
    r'''The damaged ESV Horizon has fallen silent, and its surviving systems offer incomplete answers. You wake in a protected operations shelter where an unfamiliar independent intelligence, ELLEN, is trying to understand the accident and gaps in her own records. Recover information about survivors, restore auxiliary systems and investigate a signal older than the emergency. You and ELLEN may become trusted companions, but neither of you has complete knowledge or control over the other.''',
    r'''Amber emergency lights illuminate the sealed operations shelter aboard the ESV Horizon. The ship's condition is uncertain, and the rest of the crew has not been accounted for. A route chart marks an interior bypass while the damaged outer service door remains secured. A console activates, showing an unfamiliar adult portrait and a limited power display. The intelligence on the screen is not the ship's ordinary official system. It has something to tell you, but its records are incomplete.''',
  ),
  'legacy:analog-heart-rebuilt': StoryIntroduction(
    r'''A stranger beneath the neon''',
    r'''New Avalon is a city of rain, repair shops, corporate records and people who refuse to fit neatly into the identities assigned to them. A chance encounter with Mira, an adult synthetic whose recent records conflict with her earlier independent life, opens the possibility of friendship, practical work and an investigation into identity. Help only when invited, pursue your own work, or simply discover the city. Mira has her own plans, rights and preferences, whatever connection develops between you.''',
    r'''Rain paints the old station shelter in neon reflections. Public routes lead to the lower district's arcade, clinic, market and service desks, and commuters pass beneath the lights. An adult woman in a slate-blue jacket sits beneath a working lamp, examining a damaged wrist casing and torn sleeve. No pursuing officer is visible. She looks up as you come within conversational distance, apparently seeking information rather than rescue.''',
  ),
  'legacy:last-light-rebuilt': StoryIntroduction(
    r'''Eleven months after the collapse''',
    r'''The world collapsed eleven months ago, but people are still building communities amid the ruins. At twenty-three, you reach Meridian, a battered refuge with supply rules, a garage and people trying to keep communications alive. The dead pose a real danger, but survival also means ordinary meals, disagreements, trade and the uncertainty of reports from other communities. Decide what risks are worth taking and whom to trust; membership and loyalty are never automatic.''',
    r'''Dusk gathers around the intact annex of Meridian Mall. Rain falls on an abandoned shop sign while a dim lamp marks a public refuge entrance. An indistinct melody drifts from a supervised family area inside. Your travel pack is still yours, and no group has admitted you as a member. Two people near the arrival notice and inventory desk are finishing their work. A marked covered route leads toward the garage; the distant ruined highway is not a usable road.''',
  ),
  'legacy:adventurers-under-one-roof': StoryIntroduction(
    r'''A room above the guild road''',
    r'''Lanternreach is a river city where aspiring adventurers need somewhere to sleep, eat and pay the rent between contracts. The Copper Kettle boarding house has a vacant room, a lively kitchen and residents with jobs and plans of their own. Join guild work, explore the river routes, build friendships or enjoy an ordinary household evening. Your place in the house and any adventuring party must be agreed upon, not taken for granted.''',
    r'''A brass bell sounds as the Copper Kettle's door opens. The boarding house is warm after the street outside, and the kitchen smells of soup. A notice advertises a vacant private room and a lease renewal. At a nearby table, an adventurer tries to organize guild cards beside a city map; the proprietor is occupied with a troublesome kettle. The guild and market are close enough to explore, but you have not yet rented a room or joined a party.''',
  ),
  'legacy:ones-they-cast-aside': StoryIntroduction(
    r'''Life after the discarded badge''',
    r'''The Gilded Aegis dismissed you after the Sable Crossing disaster, leaving a cancelled badge and damaged reputation. At a refuge for people discarded for different reasons, there is work to do and a truth that still deserves corroboration. Earn trust through practical choices, investigate the order, challenge its decisions or build an independent company. You owe no one a revenge story, instant allegiance or an account of the past before you choose to share it.''',
    r'''Cold rain follows you into the Castaways' Hearth. Your pack holds the cancelled Gilded Aegis badge and dismissal notice, remnants of a life that has changed since Sable Crossing. Inside, a woman in worn armor examines a repair receipt beside the fire. The proprietor sets a clean cup on the counter. The market and practice yard lie beyond the open door. Neither stranger knows your entire history or what you intend to do next.''',
  ),
  'legacy:only-human-beyond-border': StoryIntroduction(
    r'''Beyond the human frontier''',
    r'''An unexplained crossing deposits you in Noctilume, on the nonhuman side of an old frontier. Its inhabitants have distinct cultures, crafts, civic institutions and disputes, rather than a single shared view of humanity. As an unusual visitor you must learn local customs and find a place for yourself. Explore the city, seek the truth about the gate, find work or form friendships. Returning home is an unanswered question, and belonging is a choice you can make over time.''',
    r'''The last thing you remember is an ordinary evening on Earth. Now a basalt arch casts violet shade across a lantern-lit plaza unlike anything familiar. Vendors and travelers go about their work among unfamiliar buildings. At a neutral guest desk stands a horned watch captain, while a copper-eyed woman reads a charter folio nearby. The guest concourse is open; the outer road is not. You have made no contract and have no established means of returning home.''',
  ),
};
