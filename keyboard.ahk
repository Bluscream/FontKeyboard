#SingleInstance Force
#InstallKeybdHook
#NoEnv
SetWorkingDir %A_ScriptDir%

; Include JSON library
#Include %A_ScriptDir%\AutoHotkey-JSON\JSON.ahk

; Global variables
global currentFont := "_"
global fontMappings := {}
global originalChars := {}
global inputHook := ""
global currentInputMethod := "CopyPaste"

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

    ; Set up input hook
    SetupInputHook()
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

SetupInputHook() {
    ; Create input hook for all characters
    inputHook := InputHook("V", "L1")

    ; Set up the input hook callback
    inputHook.OnChar := Func("HandleCharInput")

    ; Start the input hook
    inputHook.Start()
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

    ; Add input method submenu
    CreateInputMethodSubmenu()

    ; Add separator after input methods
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

CreateInputMethodSubmenu() {
    ; Create input method submenu
    Menu, InputMethodMenu, Add

    ; Add input method options with checkboxes
    Menu, InputMethodMenu, Add, CopyPaste, SelectInputMethod
    Menu, InputMethodMenu, Add, Event, SelectInputMethod
    Menu, InputMethodMenu, Add, Play, SelectInputMethod
    Menu, InputMethodMenu, Add, Input, SelectInputMethod
    Menu, InputMethodMenu, Add, InputThenPlay, SelectInputMethod

    ; Set initial checked state
    UpdateInputMethodMenu()

    ; Add input method submenu to main tray menu
    Menu, Tray, Add, Input Method, :InputMethodMenu
}

UpdateInputMethodMenu() {
    ; Uncheck all input methods first
    Menu, InputMethodMenu, Uncheck, CopyPaste
    Menu, InputMethodMenu, Uncheck, Event
    Menu, InputMethodMenu, Uncheck, Play
    Menu, InputMethodMenu, Uncheck, Input
    Menu, InputMethodMenu, Uncheck, InputThenPlay

    ; Check the current input method
    Menu, InputMethodMenu, Check, %currentInputMethod%
}

UpdateTrayTip() {
    fontDisplay := currentFont = "_" ? "Default" : currentFont
    Menu, Tray, Tip, Font Keyboard - ACTIVE`nCurrent Font: %fontDisplay%`nInput Method: %currentInputMethod%`nPress F9 to pause/resume
}

; Handle character input using InputHook
HandleCharInput(this, char) {
    if (currentFont != "_") {
        ; Find the replacement character
        replacement := GetReplacementChar(char)

        if (replacement && replacement != char) {
            ; Send the replacement character using the selected input method
            SendUnicodeChar(replacement)
            return  ; Prevent the original character from being sent
        }
    }
    ; If no replacement or default font, let the original character through
    return 1
}

; Function to send Unicode characters using the selected input method
SendUnicodeChar(char) {
    if (currentInputMethod = "CopyPaste") {
        ; Use Clipboard method - most reliable for Unicode
        savedClip := ClipboardAll
        Clipboard := char
        SendInput, ^v
        Sleep, 10
        Clipboard := savedClip
    } else if (currentInputMethod = "Event") {
        ; Use Event mode with Raw flag
        SendMode, Event
        SendInput, {Raw}%char%
    } else if (currentInputMethod = "Play") {
        ; Use Play mode with Raw flag
        SendMode, Play
        SendInput, {Raw}%char%
    } else if (currentInputMethod = "Input") {
        ; Use Input mode with Raw flag
        SendMode, Input
        SendInput, {Raw}%char%
    } else if (currentInputMethod = "InputThenPlay") {
        ; Use InputThenPlay mode with Raw flag
        SendMode, InputThenPlay
        SendInput, {Raw}%char%
    }
}

; Show about dialog
ShowAbout:
    MsgBox, 64, Font Keyboard, Font Keyboard Script`n`nConverts typed characters to different font styles.`n`nPress F9 to pause/resume.`nRight-click tray icon to select font and input method.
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

; Select input method from menu
SelectInputMethod:
    inputMethod := A_ThisMenuItem
    currentInputMethod := inputMethod
    UpdateInputMethodMenu()
    UpdateTrayTip()
return

; Exit script
ExitScript:
ExitApp
return

; Set up hotkeys (after all functions are defined)
F9::Suspend, Toggle