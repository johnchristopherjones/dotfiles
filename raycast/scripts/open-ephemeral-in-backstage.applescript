#!/usr/bin/osascript

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Open Ephemeral in Backstage
# @raycast.mode silent

# Optional parameters:
# @raycast.icon 🤖
# @raycast.packageName Beam Utils
# @raycast.argument1 { "type": "text", "placeholder": "ephemeral_name", "optional": true }

# Documentation:
# @raycast.description Find the status and credentials for the current ephemeral (DWIM)
# @raycast.author John Christopher Jones
# @raycast.authorURL https://github.com/johnchristopherjones


on get_ephemeral_name_from_chrome()
	tell application "Google Chrome"
		set the_url to (URL of active tab of first window) as text
	end tell
	log the_url
	set AppleScript's text item delimiters to "/"
	set the_path_parts to every text item of the_url
	log the_path_parts
	set the_domain to item 3 of the_path_parts
	set AppleScript's text item delimiters to "."
	set the_domain_parts to every text item of the_domain
	set the_ephemeral_name to item 2 of the_domain_parts
	-- .services.beam.tools
	set AppleScript's text item delimiters to ""
	return the_ephemeral_name
end get_ephemeral_name_from_chrome

on open_backstage(ephemeral_name)
	tell application "Google Chrome"
		open location "https://backstage.services.beam.tools/ephemerals/" & ephemeral_name
	end tell
end open_backstage

on run argv
	if the (count of argv) is greater than 0 and length of (item 1 of argv) is greater than 0 then
		set the_ephemeral_name to (item 1 of argv)
	else
		set the_ephemeral_name to get_ephemeral_name_from_chrome()
	end if
	
	open_backstage(the_ephemeral_name)
end run