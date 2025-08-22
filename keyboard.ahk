#SingleInstance Force
#NoEnv
SetWorkingDir %A_ScriptDir%

; Include JSON library
#Include %A_ScriptDir%\AutoHotkey-JSON\JSON.ahk

; Global variables
global currentFont := "_"
global isPaused := false
global fontMappings := {}
global originalChars := {}

; Initialize the script
InitializeScript()

; Create tray menu
CreateTrayMenu()

; Set up hotkeys
F9:: TogglePause()

; Initialize the script
InitializeScript() {
    ; Load mappings from JSON file
    LoadMappings()

    ; Create character mapping arrays
    CreateCharMappings()

    ; Set up input hooks for all characters
    SetupInputHooks()
}

; Load mappings from JSON file
LoadMappings() {
    try {
        ; Read the JSON file
        FileRead, jsonContent, mappings.json
        if (ErrorLevel) {
            MsgBox, Error reading mappings.json file!
            return
        }

        ; Parse JSON using the library
        fontMappings := JSON.Load(jsonContent)

        ; Extract fonts section
        fontMappings := fontMappings.fonts

    } catch e {
        MsgBox, Error loading mappings: %e%
    }
}

; Create character mapping arrays
CreateCharMappings() {
    ; Create original character arrays
    originalChars.uppercase := ["A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z"]
    originalChars.lowercase := ["a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k", "l", "m", "n", "o", "p", "q", "r", "s", "t", "u", "v", "w", "x", "y", "z"]
    originalChars.numeric := ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9"]
    originalChars.special := ["!", "?", "*", "<", ">", ".", ",", "=", "+", "-", "(", ")"]
}

; Set up input hooks for all characters
SetupInputHooks() {
    ; Set up hotkeys for all characters
    for i, char in originalChars.uppercase {
        Hotkey, ~%char%, HandleCharInput
    }
    for i, char in originalChars.lowercase {
        Hotkey, ~%char%, HandleCharInput
    }
    for i, char in originalChars.numeric {
        Hotkey, ~%char%, HandleCharInput
    }
    for i, char in originalChars.special {
        Hotkey, ~%char%, HandleCharInput
    }
}

; Handle character input
HandleCharInput:
    if (!isPaused && currentFont != "_") {
        ; Get the pressed key
        key := A_ThisHotkey
        key := RegExReplace(key, "~", "")

        ; Find the replacement character
        replacement := GetReplacementChar(key)

        if (replacement && replacement != key) {
            ; Send the replacement character
            SendInput, {BackSpace}%replacement%
        }
    }
return

; Get replacement character for the given input
GetReplacementChar(inputChar) {
    ; Check if we have mappings for current font
    if (!fontMappings[currentFont]) {
        return inputChar
    }

    ; Check if font is enabled (skip if disabled)
    if (fontMappings[currentFont].enabled = false) {
        return inputChar
    }

    ; Check uppercase
    for i, char in originalChars.uppercase {
        if (char = inputChar) {
            if (fontMappings[currentFont].alphabet.uppercase[i]) {
                return fontMappings[currentFont].alphabet.uppercase[i]
            }
        }
    }

    ; Check lowercase
    for i, char in originalChars.lowercase {
        if (char = inputChar) {
            if (fontMappings[currentFont].alphabet.lowercase[i]) {
                return fontMappings[currentFont].alphabet.lowercase[i]
            }
        }
    }

    ; Check numeric
    for i, char in originalChars.numeric {
        if (char = inputChar) {
            if (fontMappings[currentFont].numeric[i]) {
                return fontMappings[currentFont].numeric[i]
            }
        }
    }

    ; Check special characters
    for i, char in originalChars.special {
        if (char = inputChar) {
            if (fontMappings[currentFont].special[i]) {
                return fontMappings[currentFont].special[i]
            }
        }
    }

    return inputChar
}

; Create tray menu
CreateTrayMenu() {
    ; Create main menu
    Menu, Tray, NoStandard
    Menu, Tray, Add, Font Keyboard, ShowAbout
    Menu, Tray, Add
    Menu, Tray, Add, Select Font, ShowFontMenu
    Menu, Tray, Add, Pause / Resume (F9), TogglePause
    Menu, Tray, Add
    Menu, Tray, Add, Exit, ExitScript

    ; Create font selection submenu
    Menu, FontMenu, Add, Default (Normal), SelectFont

    ; Add all available fonts to the menu
    for fontName, fontData in fontMappings {
        ; Skip disabled fonts
        if (fontData.enabled = false) {
            continue
        }

        ; Add font to menu
        Menu, FontMenu, Add, %fontName%, SelectFont
    }

    ; Set tray icon
    Menu, Tray, Icon, %A_ScriptDir%\keyboard.ico
    if (!FileExist(A_ScriptDir . "\keyboard.ico")) {
        ; Use default icon if custom icon doesn't exist
        Menu, Tray, Icon, Shell32.dll, 23
    }

    ; Set tray tip
    UpdateTrayTip()
}

; Show about dialog
ShowAbout:
    MsgBox, 64, Font Keyboard, Font Keyboard Script`n`nConverts typed characters to different font styles.`n`nPress F9 to pause/resume.`nRight-click tray icon to select font.
return

; Show font selection menu
ShowFontMenu:
    Menu, FontMenu, Show
return

; Select font from menu
SelectFont:
    fontName := A_ThisMenuItem
    if (fontName = "Default (Normal)") {
        currentFont := "_"
    } else {
        currentFont := fontName
    }
    UpdateTrayTip()
return

; Toggle pause/resume
TogglePause:
    isPaused := !isPaused
    UpdateTrayTip()
return

; Update tray tip
UpdateTrayTip() {
    status := isPaused ? "PAUSED" : "ACTIVE"
    fontDisplay := currentFont = "_" ? "Default" : currentFont
    Menu, Tray, Tip, Font Keyboard - %status%`nCurrent Font: %fontDisplay%`nPress F9 to pause/resume
}

; Exit script
ExitScript:
ExitApp
return