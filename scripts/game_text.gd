extends RefCounted
class_name GameText

# intro
const INTRO_TITLE := "grim's compromise"
const INTRO_SUBTITLE := "Press [Space / E] to Begin - [Esc] Skip"
const INTRO_CONTINUE_HINT := "[Space / E] Continue - [Esc] Skip"
const INTRO_LINES: Array = [
	{
		"text": "picasso is gone. there's nothing you can do to get him back."
	},
	{
		"text": "..."
	},
	{
		"text": "the only way through... is forward."
	}
]

# lv 1
const LEVEL1_TITLE := "...Outside?"
const LEVEL1_EXIT_DOOR_PROMPT := "[E] Open Door"

const LEVEL1_FLOWER_PROMPT := "[E] Inspect Flower"
const LEVEL1_FLOWER_SPEAKER := ""
const LEVEL1_FLOWER_DIALOGUE: PackedStringArray = [
	"this looks like the rose i picked after he passed.",
	"...is it... dead?",
]

const LEVEL1_CROSS_PROMPT := "[E] Inspect Cross"
const LEVEL1_CROSS_SPEAKER := ""
const LEVEL1_CROSS_DIALOGUE: PackedStringArray = [
	"Picasso",
	"2016 - 2023",
]

const LEVEL1_DEATH_PROMPT := "[E] Speak to Death"
const LEVEL1_DEATH_SPEAKER := "Death"
const LEVEL1_DEATH_DIALOGUE: Array = [
	{"speaker": "Death", "text": "..."},
	{"speaker": "Resilient", "text": "..hello?"},
	{"speaker": "Death", "text": "Do you know where you are?"},
	{"speaker": "Resilient", "text": "i'd assume i'm dead since i'm talking to you"},
	{"speaker": "Death", "text": "Not quite, but I'm sure you feel as such."},
	{"speaker": "Resilient", "text": "okay...so what is it that i'm supposed to be doing?"},
	{"speaker": "Death", "text": "I understand you've had a tragic loss."},
	{"speaker": "Resilient", "text": "sure have."},
	{"speaker": "Death", "text": "Step beyond the door..."}
]

# lv 2
const LEVEL2_TITLE := "The Frozen Tear"
const LEVEL2_GATE_PROMPT := "[E] Wake Up"

const LEVEL2_DEATH_START_PROMPT := "[E] Speak to Death"
const LEVEL2_DEATH_START_SPEAKER := "Death"
const LEVEL2_DEATH_START_DIALOGUE: Array = [
	{"speaker": "Death", "text": "Welcome."},
	{"speaker": "Resilient", "text": "what is this? are you sure i'm alive.."},
	{"speaker": "Death", "text": "I'm positive. Otherwise, I'd have already taken you. I want you to experience something."},
	{"speaker": "Resilient", "text": "experience it being cold as hell here?"},
	{"speaker": "Death", "text": "That's only half of it, but yes."},
	{"speaker": "Death", "text": "Do you see those creatures over there?"},
	{"speaker": "Resilient", "text": "..yes.."},
	{"speaker": "Death", "text": "Those happen to be physical manifestations of the negative thoughts surrounding your mind."},
	{"speaker": "Resilient", "text": "and somehow i'm not dead?"},
	{"speaker": "Death", "text": "We are inside your mind."},
	{"speaker": "Death", "text": "Proceed. I will speak with you when you reach the end."},
]

const LEVEL2_DEATH_END_PROMPT := "[E] Speak to Death"
const LEVEL2_DEATH_END_SPEAKER := "Death"
const LEVEL2_DEATH_END_DIALOGUE: Array = [
	{"speaker": "Death", "text": "You have survived 100% of your worst days..."},
	{"speaker": "Death", "text": "...and I know this is one of them."},
	{"speaker": "Resilient", "text": "i thought you only greeted people as they were dying?"},
	{"speaker": "Death", "text": "I take on many forms. This is only one of them."},
	{"speaker": "Death", "text": "Go on, now. And I don't want to see you again until it's your time....naturally."},
]

# good end
const ENDING_SUCCESS_HEADING := "the very long goodbye"
const ENDING_SUCCESS_PRIMARY_BTN := "Play Again"
const ENDING_SUCCESS_SECONDARY_BTN := "Replay Level 2"
const ENDING_SUCCESS_DIALOGUE: Array = [
	{"text": "Nothing you can do will bring him back."},
	{"text": "Though his only physical presence now is a box of ashes next to your bed..."},
	{"text": "...he has never left you, and he knows you would never leave him."},
]

# bad end
const ENDING_FAILURE_HEADING := "you must push forward..."
const ENDING_FAILURE_PRIMARY_BTN := "Retry Level 2"
const ENDING_FAILURE_SECONDARY_BTN := "Restart Intro"
const ENDING_FAILURE_DIALOGUE: Array = [
	{"text": "it's not time to give up.."},
	{"text": "..you must keep pushing."}
]

# hud
const HUD_CONTROLS_HINT := "A/D Move  Space Jump  J/Click Attack  E Interact"
const HUD_SHARDS_LABEL := "Shards"
const HUD_FOES_LABEL := "Foes"

const DIALOGUE_TYPING_HINT := "..."
const DIALOGUE_NEXT_HINT := "[E / Space] Next"
const DIALOGUE_CLOSE_HINT := "[E / Space] Close"
const ENDING_CONTINUE_HINT := "[Space / E] Continue"
