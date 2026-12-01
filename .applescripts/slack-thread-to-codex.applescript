-- Copies a link to the Slack message that you are hovering over (make sure to hover a blank space and not a word), then starts a new Codex chat and pastes that link so you can ask about it

use framework "AppKit"
use scripting additions

set commandFlag to current application's NSEventModifierFlagCommand as integer
set optionFlag to current application's NSEventModifierFlagOption as integer

set pasteboard to current application's NSPasteboard's generalPasteboard()
set initialChangeCount to pasteboard's changeCount() as integer

do shell script "/usr/bin/osascript -l JavaScript -e " & quoted form of "ObjC.import('CoreGraphics'); const position = $.CGEventGetLocation($.CGEventCreate(null)); for (const type of [$.kCGEventRightMouseDown, $.kCGEventRightMouseUp]) {
    const event = $.CGEventCreateMouseEvent(null, type, position, $.kCGMouseButtonRight);
    $.CGEventSetFlags(event, 0);
    $.CGEventPost($.kCGHIDEventTap, event);
}"

delay 0.25

tell application "System Events"
	my sendKey(37, 0) -- L
	repeat 40 times
		if (pasteboard's changeCount() as integer) is not initialChangeCount then exit repeat
		delay 0.05
	end repeat
	if (pasteboard's changeCount() as integer) is initialChangeCount then error "Slack did not copy a link to the clipboard."
	delay 0.25
	set frontmost of (first application process whose bundle identifier starts with "com.openai.codex") to true
	delay 0.25
	my sendKey(31, commandFlag + optionFlag) -- O
	delay 0.25
	my sendKey(9, commandFlag) -- V
	delay 0.25
	my sendKey(49, 0) -- Space
end tell

-- Explicit flags prevent held shortcut modifiers from leaking into generated events.
on sendKey(keyCode, modifierFlags)
	do shell script "/usr/bin/osascript -l JavaScript -e " & quoted form of ("ObjC.import('CoreGraphics');
for (const down of [true, false]) {
    const event = $.CGEventCreateKeyboardEvent(null, " & keyCode & ", down);
    $.CGEventSetFlags(event, " & modifierFlags & ");
    $.CGEventPost($.kCGHIDEventTap, event);
}")
end sendKey
