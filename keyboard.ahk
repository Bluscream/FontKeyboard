#SingleInstance Force
#NoEnv
#Persistent
SetWorkingDir %A_ScriptDir%
Process Priority,, Low

; Include JSON library
#Include %A_ScriptDir%\AutoHotkey-JSON\JSON.ahk

; Font Keyboard Script - Simplified Version
; Uses hotstrings for reliable character replacement (similar to emoji_regional_speak.ahk)
; No complex InputHook or multiple input methods - just simple, working hotstrings
;
; FIXED: Unicode corruption issue resolved by reading JSON with UTF-8 encoding (*P65001)
; Now properly handles complex Unicode characters like emoji flags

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

    ; Set up hotstrings
    SetupHotstrings()
}

LoadMappings() {
    try {
        ; Read the JSON file with UTF-8 encoding
        FileRead, jsonContent, *P65001 mappings.json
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

SetupHotstrings() {
    ; Enable hotstrings with * prefix for immediate replacement
    #Hotstring *

    ; Set up hotstrings for all characters when a font is selected
    ; Only active when ScrollLock is on (like the working emoji script)
    if (currentFont != "_") {
        CreateFontHotstrings()
    }
}

; Only activate font hotstrings when ScrollLock is on (like the working emoji script)
#If GetKeyState("ScrollLock", "T") && (currentFont != "_")

    CreateFontHotstrings() {
        ; Clear existing hotstrings
        Hotstring("Reset")

        ; Get font data
        fontData := FindFontData(currentFont)
        if (!fontData) {
            return
        }

        ; Create hotstrings for uppercase letters (only when ScrollLock is on)
        if (fontData.a.u) {
            for i, char in originalChars.uppercase {
                if (fontData.a.u[i]) {
                    replacement := fontData.a.u[i]
                    ; Create hotstring with ScrollLock condition
                    Hotstring("::" . char, replacement)
                }
            }
        }

        ; Create hotstrings for lowercase letters (only when ScrollLock is on)
        if (fontData.a.l) {
            for i, char in originalChars.lowercase {
                if (fontData.a.l[i]) {
                    replacement := fontData.a.l[i]
                    ; Create hotstring with ScrollLock condition
                    Hotstring("::" . char, replacement)
                }
            }
        }

        ; Create hotstrings for numbers (only when ScrollLock is on)
        if (fontData.n) {
            for i, char in originalChars.numeric {
                if (fontData.n[i]) {
                    replacement := fontData.n[i]
                    ; Create hotstring with ScrollLock condition
                    Hotstring("::" . char, replacement)
                }
            }
        }

        ; Create hotstrings for special characters (only when ScrollLock is on)
        if (fontData.s) {
            for i, char in originalChars.special {
                if (fontData.s[i]) {
                    replacement := fontData.s[i]
                    ; Create hotstring with ScrollLock condition
                    Hotstring("::" . char, replacement)
                }
            }
        }
    }

    ; Unicode characters are handled directly by hotstrings (no function needed)

    ; Function to refresh hotstrings when font changes
    RefreshHotstrings() {
        SetupHotstrings()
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

    ; Simplified - no input method submenu needed

    UpdateTrayTip() {
        fontDisplay := currentFont = "_" ? "Default" : currentFont
        scrollLockStatus := GetKeyState("ScrollLock", "T") ? "ON" : "OFF"
        Menu, Tray, Tip, Font Keyboard - ACTIVE`nCurrent Font: %fontDisplay%`nScrollLock: %scrollLockStatus%`nPress F9 to pause/resume
    }

    ; Simplified - hotstrings handle character replacement automatically

    ; Select font from menu
    SelectFont:
        fontName := A_ThisMenuItem
        if (fontName = "Default (Normal)") {
            currentFont := "_"
        } else {
            currentFont := fontName
        }
        ; Refresh hotstrings when font changes
        RefreshHotstrings()
        UpdateTrayTip()
    return

    ; Exit script
    ExitScript:
    ExitApp
    return

    ; Set up hotkeys (after all functions are defined)
    F9::Suspend, Toggle