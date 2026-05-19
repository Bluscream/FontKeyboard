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

; Define favorite fonts (easy to customize)
global favoriteFonts := ["Typewriter", "Emoji Regional", "Underline", "Fraktur", "Double Struck", "Boxed"]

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

; Only activate font hotstrings when ScrollLock is off (hotkeys enabled when ScrollLock is off)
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

    ; Function to convert text to a specific font style
    ConvertToFontStyle(text, fontName) {
        ; Get font data
        fontData := FindFontData(fontName)
        if (!fontData) {
            return text  ; Return original text if font not found
        }

        result := ""
        Loop, Parse, text
        {
            char := A_LoopField
            replacement := char  ; Default to original character

            ; Check uppercase letters
            if (fontData.a.u) {
                for i, originalChar in originalChars.uppercase {
                    if (originalChar = char) {
                        if (fontData.a.u[i]) {
                            replacement := fontData.a.u[i]
                            break
                        }
                    }
                }
            }

            ; Check lowercase letters
            if (fontData.a.l && replacement = char) {
                for i, originalChar in originalChars.lowercase {
                    if (originalChar = char) {
                        if (fontData.a.l[i]) {
                            replacement := fontData.a.l[i]
                            break
                        }
                    }
                }
            }

            ; Check numbers
            if (fontData.n && replacement = char) {
                for i, originalChar in originalChars.numeric {
                    if (originalChar = char) {
                        if (fontData.n[i]) {
                            replacement := fontData.n[i]
                            break
                        }
                    }
                }
            }

            ; Check special characters
            if (fontData.s && replacement = char) {
                for i, originalChar in originalChars.special {
                    if (originalChar = char) {
                        if (fontData.s[i]) {
                            replacement := fontData.s[i]
                            break
                        }
                    }
                }
            }

            result .= replacement
        }

        return result
    }

    ; Function to find original font name from styled font name
    FindOriginalFontName(styledFontName) {
        ; Search through all fonts to find which one produces this styled name
        for fontName, fontData in fontMappings {
            if (fontData.e = false) {
                continue
            }

            ; Convert this font name to its styled version
            styledName := ConvertToFontStyle(fontName, fontName)

            ; If it matches, return the original font name
            if (styledName = styledFontName) {
                return fontName
            }
        }

        ; If not found, return the styled name as-is (fallback)
        return styledFontName
    }

    FindFontData(fontName) {
        ; Search through all fonts to find the one with matching name
        for name, fontData in fontMappings {
            if (name = fontName) {
                return fontData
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

        ; Add separator before favorites
        Menu, Tray, Add

        ; Create Favorites submenu
        CreateFavoritesMenu()

        ; Add separator after font options
        Menu, Tray, Add

        ; Set tray icon - use keyboard icon from Windows system files
        Menu, Tray, Icon, Shell32.dll, 23  ; Keyboard icon

        ; Set tray tip
        UpdateTrayTip()
    }

    CreateFontSubmenus() {
        ; First, collect all fonts by category
        categories := {}

        ; Group fonts by their category
        for fontName, fontData in fontMappings {
            ; Skip disabled fonts
            if (fontData.e = false) {
                continue
            }

            ; Get category from the "c" key
            category := fontData.c
            if (!category) {
                category := "Other"  ; Default category if none specified
            }

            ; Initialize category array if it doesn't exist
            if (!categories[category]) {
                categories[category] := []
            }

            ; Add font to category
            categories[category].Push(fontName)
        }

        ; Create submenus for each category
        for category, fontList in categories {
            ; Create category menu
            Menu, %category%Menu, Add

            ; Add fonts from this category
            for i, fontName in fontList {
                ; Convert font name to its styled version
                styledFontName := ConvertToFontStyle(fontName, fontName)

                ; Add font to its category menu with styled name
                Menu, %category%Menu, Add, %styledFontName%, SelectFont
            }

            ; Add category menu to main tray menu
            Menu, Tray, Add, %category%, :%category%Menu
        }
    }

    CreateFavoritesMenu() {
        ; Create Favorites submenu
        Menu, FavoritesMenu, Add

        ; Add each favorite font to the menu
        for i, fontName in favoriteFonts {
            ; Check if this font exists in the mappings
            fontData := FindFontData(fontName)
            if (fontData) {
                ; Convert font name to its styled version
                styledFontName := ConvertToFontStyle(fontName, fontName)

                ; Add font to favorites menu with styled name
                Menu, FavoritesMenu, Add, %styledFontName%, SelectFont
            }
        }

        ; Add Favorites submenu to main tray menu
        Menu, Tray, Add, Favorites, :FavoritesMenu
    }

    ; Simplified - no input method submenu needed

    UpdateTrayTip() {
        if (currentFont = "_") {
            fontDisplay := "Default"
        } else {
            ; Show the styled font name in the tray tip
            fontDisplay := ConvertToFontStyle(currentFont, currentFont)
        }
        scrollLockStatus := GetKeyState("ScrollLock", "T") ? "ON" : "OFF"
        hotkeyStatus := GetKeyState("ScrollLock", "T") ? "DISABLED" : "ENABLED"
        Menu, Tray, Tip, Font Keyboard - ACTIVE`nCurrent Font: %fontDisplay%`nScrollLock: %scrollLockStatus%`nHotkeys: %hotkeyStatus%`nPress ScrollLock to toggle
    }

    ; Simplified - hotstrings handle character replacement automatically

    ; Select font from menu
    SelectFont:
        fontName := A_ThisMenuItem
        if (fontName = "Default (Normal)") {
            currentFont := "_"
        } else {
            ; Convert styled font name back to original font name
            currentFont := FindOriginalFontName(fontName)
        }
        ; Refresh hotstrings when font changes
        RefreshHotstrings()
        UpdateTrayTip()
    return

    ; Exit script
    ExitScript:
    ExitApp
    return

    ; Set up Scroll Lock hotkey to control suspend state
    ScrollLock::
        Suspend, Toggle
        UpdateTrayTip()
    return