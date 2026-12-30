class_name Lines
## Everything the clerks say; a key that ends in 1, 2 or 3 belongs to that window. One line is picked per event, never the same twice in a row.

const NUMBERS := ["One.", "Two.", "Three.", "Four.", "Five.", "Six.", "Seven.", "Eight.", "Nine.", "Ten.", "Eleven. Are these all pennies?", "Twelve.", "Thirteen.", "Fourteen. Oh no.", "Fifteen."]
const SAY := {
	"hello": ["Good morning. Fine number 4,471. That will be ten thousand dollars.", "Card or ca... what is that behind you?"],
	"calm": ["Forty years in this job.", "I'll need a bigger drawer.", "You know we take cards.", "This one is sticky. Why is it sticky?", "I had plans today. Well. Soup.", "Lost count. Starting again."],
	"bothered": ["We have an app for this.", "Is there an adult I can talk to?", "Please stop smiling.", "There is a bank next door. RIGHT next door.", "My doctor said no surprises.", "I am writing this down."],
	"cross": ["That is not what 'exact change' means!", "I can hear them when I sleep.", "They're in my shoes. I don't even wear shoes.", "I will remember your face. Eventually.", "Do you have ANY paper money?!"],
	"furious": ["STOP. PAYING. ME.", "I'M A TORTOISE. I LIVE TWO HUNDRED YEARS. DON'T TEST ME.", "I'm warning you! I have a form for this!", "It was ONE parking space!"],
	"bell": ["I'm right here.", "Yes. Hello. Still here.", "The bell is for emergencies.", "I can see you ringing it.", "Who gave you a bell? WE gave you a bell?!", "Ding. Yes. Very good."],
	"bonk": ["Ow.", "Counted. With my face.", "That was my good eye.", "Was that a quarter? No. Of course not."],
	"meltdown": ["THAT'S IT! I'M ON MY BREAK!", "NOT TODAY! WINDOW CLOSED!", "I'M GOING INSIDE. I'M ALWAYS INSIDE. HA!", "NOPE. NOPE. NOPE."],
	"back": ["...Is it over? Oh. You're still here.", "I counted to ten. In pennies.", "My break was four seconds long. Union rules.", "Next! ...It's you. It's always you."],
	"pigeon": ["Is that pigeon wearing a hard hat?", "No birds! There is a sign! ...The bird is eating the sign."],
	"grandma": ["Good morning, madam. Please don't-- oh, she's with YOU.", "She gave me a boiled sweet. I hate how nice that was."],
	"intern": ["Are you paying that child? ...In WHAT?", "He looks tired. I like him."],
	"robot": ["It said 'beep'. It said it like a threat.", "They're coming for my job. TAKE IT."],
	"alien": ["Sir, you can't park that here either.", "First contact, and they bring me PENNIES?!"],
	"mothership": ["I HAD A ROOF! That was MY roof! With my NAME on it!", "You brought your MOTHER?!", "Madam! MADAM! There is a HEIGHT LIMIT!"],
	"truck": ["There is a TRUCK. In my LOBBY. AGAIN.", "Sir. SIR. That is a load-bearing wall."],
	"magnet": ["Pennies aren't even magnetic! HOW IS IT DOING THAT?", "Mind the lamps. MIND THE LAMPS!"],
	"nephew": ["How old is the driver?!", "He can't see over the wheel. He CAN'T SEE OVER THE WHEEL."],
	"win1": ["Window 1 is... done. The rest goes to Window 2. Brenda. I'm so sorry, Brenda."],
	"win2": ["That's it, hon, I'm full. Accounts. Window 3. He has more arms than me."],
	"win3": ["I can't close these books. Go upstairs. I mean across. Window 4. HIM."],
	"win4": ["That was... the last one. It's over. It's... wait. Whose signature is that?"],
	"frenzy": ["Why is that one GOLD?!", "Slow down! SLOW DOWN!"],
	"hello1": ["Welcome to Complaints! What seems to be the-- oh. OH. It's YOU. Gerald cried on me.", "Hi hon! We don't take pennies. ...Hon? HON?"],
	"calm1": ["Mm-hm. Mm-hm. I'm writing that down. I'm not.", "I was a dancer, you know.", "Your complaint is important to nobody.", "Is that gum on this one, hon?", "I can see my house from up here."],
	"bothered1": ["Hon. Sweetie. Stop.", "I have a complaint. It's you.", "My neck is hearing all of this.", "I'm going to need a taller form."],
	"cross1": ["I can run seventy an hour. I could LEAVE.", "That one went down my cardigan!", "I will peck you. I have pecked before.", "Do NOT make me stand up!"],
	"furious1": ["I'M A BIRD! I DON'T EVEN HAVE POCKETS!", "I WANT TO SPEAK TO MYSELF! I'M THE MANAGER!", "WHERE IS THE SAND?! WHO MOVED MY SAND?!"],
	"bell1": ["I have ears, hon. Somewhere.", "Ding dong, yes, lovely.", "Do that again and I'll sit on it."],
	"bonk1": ["My LASHES!", "Right in the neck. There's a lot of it.", "Rude!"],
	"meltdown1": ["I CAN'T SEE YOU! YOU CAN'T SEE ME!", "HEAD DOWN! NOBODY HOME!", "NOPE! GOING UNDER!"],
	"back1": ["...Are they gone? Oh for goodness' sake.", "It's nice down there. Quiet. Carpet.", "I found four pennies under the desk. FOUR."],
	"hello2": ["Accounts. Kevin. I have eight arms and I regret all of them.", "Please form an orderly... is that a PIGEON?"],
	"calm2": ["Carry the one. Carry the one. Carry the one.", "I count in eights. This is ruining me.", "Everything is rounded down here. Including me.", "I'm wet AND I'm in Accounts."],
	"bothered2": ["You're getting copper in my ink.", "Arm five has cramp. Arm five!", "This doesn't balance. NOTHING balances.", "I had a system. It was a beautiful system."],
	"cross2": ["I have THREE hearts and you're in all of them!", "I will audit you. I will audit your MOTHER.", "One more and I ink. I mean it.", "Seven hundred and-- NO. LOST IT."],
	"furious2": ["DO YOU KNOW HOW MANY SHOULDERS I HAVE?! ALL OF THEM HURT!", "I'M GOING BACK TO THE SEA!", "THE SPREADSHEET IS FULL! IT CAN'T BE FULL!"],
	"bell2": ["I could ring that eight times at once. Think about that.", "Noted. In triplicate.", "The bell is taxable."],
	"bonk2": ["No bones. Still hurt.", "That's coming out of your account.", "Squish. Happy now?"],
	"meltdown2": ["INK! INK! EVERYBODY OUT!", "I'M A JAR NOW! JARS DON'T COUNT!", "ALL ARMS ON STRIKE!"],
	"back2": ["I squeezed into a mug. It was nice.", "The books are still open. So are you.", "Right. From one."],
	"hello3": ["So. YOU are the one. Sit. Not there. Nowhere.", "I run this city from a pile of phone books. Speak up."],
	"calm3": ["I have a plaque, you know.", "Do you know who I am? Good. Don't tell the others.", "I eat bigger problems for breakfast. And seeds.", "My chair cost more than your fine."],
	"bothered3": ["I shall write a memo. A LOUD one.", "My cheeks are full and I am still talking.", "Who let you up here? We're on the ground floor? WHO DECIDED THAT?", "Somebody get Gerald. Somebody get ANYBODY."],
	"cross3": ["I WILL HAVE YOU TOWED. PERSONALLY.", "That coin is bigger than my HEAD!", "Security! Oh. You have a robot. Never mind.", "I built this department with my own tiny hands!"],
	"furious3": ["I AM A VERY LARGE HAMSTER ON THE INSIDE!", "WAIVE IT! WAIVE THE FINE! WAIT, NO!", "THE WHEEL! I NEED MY WHEEL!"],
	"bell3": ["That bell has more authority than you do.", "One does not RING for a Director!", "I'll have that bell promoted."],
	"bonk3": ["My HAT!", "Do you know how small I am?! That was a CAR!", "I'm telling the mayor. I'm ALSO the mayor."],
	"meltdown3": ["I'M NOT LOOKING! THIS IS NOT HAPPENING!", "TURNING AROUND! MEETING OVER!", "THE DIRECTOR IS OUT! THE CHAIR SAID SO!"],
	"back3": ["I have decided that never happened.", "I was thinking. Loudly. With my eyes shut.", "You're still here. I had you removed. In my head."],
	"overtime": ["Why are they RUNNING?!", "That is NOT union speed!", "Who gave the pigeons espresso?!", "Slow down! There are RULES about joy!"],
	"side": ["That window is closed too!", "That one isn't even a window. It's decoration!"],
}
static var last := {}

## The clerk's own words when there are any.
static func say(key: String, who: int) -> String: return pick(key + str(who) if SAY.has(key + str(who)) else key)

static func pick(key: String) -> String:
	var a: Array = SAY[key]; var i := randi() % a.size()
	if a.size() > 1 and i == last.get(key, -1): i = (i + 1) % a.size()
	last[key] = i; return a[i]
