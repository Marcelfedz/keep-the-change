class_name Lines
## Everything Gerald says. One line is picked per event, never the same twice in a row.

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
	"truck": ["There is a TRUCK. In my LOBBY. AGAIN.", "Sir. SIR. That is a load-bearing wall."],
	"magnet": ["Pennies aren't even magnetic! HOW IS IT DOING THAT?", "Mind the lamps. MIND THE LAMPS!"],
	"nephew": ["How old is the driver?!", "He can't see over the wheel. He CAN'T SEE OVER THE WHEEL."],
	"win1": ["Window 1 is... done. I need to lie down. Inside myself."],
	"win2": ["Window 2 is paid. My lunch is made of copper now."],
	"win3": ["Window 3. The sun is going down. So am I."],
	"win4": ["That was... the last one. It's over. It's... wait. Whose signature is that?"],
	"frenzy": ["Why is that one GOLD?!", "Slow down! SLOW DOWN!"],
	"side": ["That window is closed too!", "That one isn't even a window. It's decoration!"],
}
static var last := {}

static func pick(key: String) -> String:
	var a: Array = SAY[key]; var i := randi() % a.size()
	if a.size() > 1 and i == last.get(key, -1): i = (i + 1) % a.size()
	last[key] = i; return a[i]
