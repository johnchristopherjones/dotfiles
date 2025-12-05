#!/usr/bin/env osascript -l JavaScript

// Required parameters:
// @raycast.schemaVersion 1
// @raycast.title Ephemeral Login
// @raycast.mode fullOutput

// Optional parameters:
// @raycast.icon 🤖
// @raycast.packageName Beam Utils
// @raycast.argument1 { "type": "text", "placeholder": "ephemeral_name", "optional": true }

// Documentation:
// @raycast.description Log into ephemeral as admin
// @raycast.author John Jones
// @raycast.authorURL https://github.com/johnchristopherjones

function getEphemeralName(browser) {
	const pattern = /auth[.](.+?)[.]services[.]beam[.]tools/
	const url = browser.windows[0].activeTab.url()
	const [_, ephemeralName] = pattern.exec(url)
	return ephemeralName
}

function getEphemeralLogin(ephemeralName) {
	app = Application.currentApplication()
	app.includeStandardAdditions = true
	const cmdOut = app.doShellScript(`~/.beam-cli/beam-cli/bin/beam-cli eph login ${ephemeralName}`)
	return JSON.parse(cmdOut)
}


function typeLogin(username, password) {
	const system = Application("System Events")
	system.keystroke(username + '\r')
	delay(0.2)
	system.keystroke(password + '\r')
}


function run(argv) {
	const browser = Application("Google Chrome")

	try {
		const ephemeralName = getEphemeralName(browser)
	} catch (error) {
		if (error instanceof TypeError) {
			console.log("Frontmost tab is not an ephemeral login")
			return
		}
		throw error
	}

	const { web: { url, username, password } } = getEphemeralLogin(ephemeralName)

	browser.activate()
	typeLogin(username, password)
}

function main() {
	run([...arguments])
}