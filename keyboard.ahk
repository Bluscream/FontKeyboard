#SingleInstance Force
#NoEnv
SetWorkingDir %A_ScriptDir%

; Include JSON library
#Include %A_ScriptDir%\AutoHotkey-JSON\JSON.ahk

; Global variables
global currentFont := "_"
global fontMappings := {}
global originalChars := {}

; Initialize the script
InitializeScript()

; Create tray menu
CreateTrayMenu()

return

; Function definitions
InitializeScript() {
    ; Load mappings from JSON file
    LoadMappings()

    ; Create character mapping arrays
    CreateCharMappings()

    ; Set up input hooks for all characters
    SetupInputHooks()
}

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

    } catch e {
        MsgBox, Error loading mappings: %e%
    }
}

CreateCharMappings() {
    ; Create original character arrays
    originalChars.uppercase := ["A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z"]
    originalChars.lowercase := ["a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k", "l", "m", "n", "o", "p", "q", "r", "s", "t", "u", "v", "w", "x", "y", "z"]
    originalChars.numeric := ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9"]
    originalChars.special := ["!", "?", "*", "<", ">", ".", ",", "=", "+", "-", "(", ")"]
}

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

GetReplacementChar(inputChar) {
    ; If current font is default, return original character
    if (currentFont = "_") {
        return inputChar
    }

    ; Find the font in the category structure
    fontData := FindFontData(currentFont)
    if (!fontData) {
        return inputChar
    }

    ; Check if font is disabled
    if (fontData.e = false) {
        return inputChar
    }

    ; Check uppercase
    for i, char in originalChars.uppercase {
        if (char = inputChar) {
            if (fontData.a.u && fontData.a.u[i]) {
                return fontData.a.u[i]
            }
        }
    }

    ; Check lowercase
    for i, char in originalChars.lowercase {
        if (char = inputChar) {
            if (fontData.a.l && fontData.a.l[i]) {
                return fontData.a.l[i]
            }
        }
    }

    ; Check numeric
    for i, char in originalChars.numeric {
        if (char = inputChar) {
            if (fontData.n && fontData.n[i]) {
                return fontData.n[i]
            }
        }
    }

    ; Check special characters
    for i, char in originalChars.special {
        if (char = inputChar) {
            if (fontData.s && fontData.s[i]) {
                return fontData.s[i]
            }
        }
    }

    return inputChar
}

FindFontData(fontName) {
    ; Search through all categories to find the font
    for category, categoryData in fontMappings {
        for name, fontData in categoryData {
            if (name = fontName) {
                return fontData
            }
        }
    }
    return ""
}

CreateTrayMenu() {
    ; Add separator before font options
    Menu, Tray, Add

    ; Add font selection options directly to main menu
    Menu, Tray, Add, Default (Normal), SelectFont

    ; Create submenus for different font categories
    CreateFontSubmenus()

    ; Add separator after font options
    Menu, Tray, Add

    ; Set tray icon - use keyboard icon from Windows system files
    Menu, Tray, Icon, Shell32.dll, 23  ; Keyboard icon

    ; Set tray tip
    UpdateTrayTip()
}

CreateFontSubmenus() {
    ; Create submenus for each category
    for category, categoryData in fontMappings {
        ; Create category menu
        Menu, %category%Menu, Add

        ; Add fonts from this category
        for fontName, fontData in categoryData {
            ; Skip disabled fonts
            if (fontData.e = false) {
                continue
            }

            ; Add font to its category menu
            Menu, %category%Menu, Add, %fontName%, SelectFont
        }

        ; Add category menu to main tray menu
        Menu, Tray, Add, %category%, :%category%Menu
    }
}

UpdateTrayTip() {
    fontDisplay := currentFont = "_" ? "Default" : currentFont
    Menu, Tray, Tip, Font Keyboard - ACTIVE`nCurrent Font: %fontDisplay%`nPress F9 to pause/resume
}

; Handle character input
HandleCharInput:
    if (currentFont != "_") {
        ; Get the pressed key
        key := A_ThisHotkey
        key := RegExReplace(key, "~", "")

        ; Find the replacement character
        replacement := GetReplacementChar(key)

        if (replacement && replacement != key) {
            ; Send the replacement character using Unicode-aware method
            SendUnicodeChar(replacement)
        }
    }
return

; Function to send Unicode characters properly
SendUnicodeChar(char) {
    ; Delete the original character
    SendInput, {BackSpace}

    ; Use Clipboard to send Unicode characters properly
    savedClip := ClipboardAll
    Clipboard := char
    SendInput, ^v
    Sleep, 10
    Clipboard := savedClip
}

; Show about dialog
ShowAbout:
    MsgBox, 64, Font Keyboard, Font Keyboard Script`n`nConverts typed characters to different font styles.`n`nPress F9 to pause/resume.`nRight-click tray icon to select font.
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

; Exit script
ExitScript:
ExitApp
return

; Set up hotkeys (after all functions are defined)
F9::Suspend, Toggle