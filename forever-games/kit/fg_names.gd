class_name FGNames
extends RefCounted
## Names for the variations: a species comes back as "Turbo Soda Burp", "Soda Burp 3: Gassier",
## "Soda Burp at Grandma's". Picked with the level's own seeded rng, so every player sees the same name.

const ADJ := ["Extra Soggy", "Turbo", "Haunted", "Deluxe", "Midnight", "Greasy", "Tiny", "Enormous", "Lukewarm",
	"Forbidden", "Grandma's", "Budget", "Sticky", "Radioactive", "Unwashed", "Premium", "Moist", "Suspicious",
	"Ultra", "Discount", "Spicy", "Damp", "Legendary", "Wobbly", "Industrial", "Pocket", "Royal", "Feral"]
const SUB := ["Gassier", "The Reckoning", "Even Stickier", "No Napkins", "Return of the Smell", "Unflushed",
	"Twice as Loud", "The Morning After", "Director's Cut", "Now With Beans", "Smellovision", "Overtime",
	"The Wet One", "Do Not Lick", "Family Size", "Ask Your Doctor"]
const PLACE := ["at the Dentist", "at Grandma's", "in Space", "at the Wedding", "at 3 AM", "on a Bus",
	"at the Zoo", "in the Library", "on a Cruise", "at Summer Camp", "in a Lift", "at the Opera", "Underwater",
	"at the Petting Zoo", "on Picture Day"]
const TAG := ["(Remix)", "(Unwashed)", "(Live)", "(Hot Take)", "(Extended)", "(Sticky Edition)", "(Again)"]


static func variation(title: String, appearance: int, r: FGRng) -> String:
	var k := r.next()
	if k < 0.34:
		return "%s %s" % [r.pick(ADJ), title]
	if k < 0.6:
		return "%s %d: %s" % [title, appearance + 1, r.pick(SUB)]
	if k < 0.86:
		return "%s %s" % [title, r.pick(PLACE)]
	return "%s %s" % [title, r.pick(TAG)]


const NICK_A := ["Damp", "Soggy", "Crusty", "Gassy", "Sticky", "Wobbly", "Lumpy", "Smelly", "Fizzy", "Greasy",
	"Sneaky", "Burpy", "Toasty", "Squishy", "Rusty", "Moldy", "Crunchy", "Gooey", "Bouncy", "Lukewarm"]
const NICK_B := ["Kettle", "Sock", "Noodle", "Pickle", "Toaster", "Plunger", "Walrus", "Muffin", "Goblin",
	"Sandwich", "Pigeon", "Potato", "Burrito", "Llama", "Trombone", "Meatball", "Nugget", "Hamster", "Crouton", "Waffle"]


## A silly nickname for a new player: "Damp Kettle 42".
static func nickname(r: FGRng) -> String:
	return "%s %s %d" % [r.pick(NICK_A), r.pick(NICK_B), r.int_between(1, 99)]
