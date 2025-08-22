# Font Keyboard

An AutoHotkey script that converts typed characters to different font styles by reading mappings from a JSON file.

## Features

- **Font Selection**: Choose from multiple font styles via system tray menu
- **Real-time Conversion**: Converts typed letters to the selected font style
- **Pause/Resume**: Press F9 to pause or resume the script
- **JSON Configuration**: Font mappings are stored in `mappings.json`
- **System Tray Integration**: Easy access to settings via tray icon

## Installation

1. **Install AutoHotkey**: Download and install AutoHotkey from [autohotkey.com](https://www.autohotkey.com/)
2. **Download Files**: Place `keyboard.ahk` and `mappings.json` in the same folder
3. **Run Script**: Double-click `keyboard.ahk` to start the script

## Usage

### Basic Operation

1. **Start the Script**: Run `keyboard.ahk`
2. **Select Font**: Right-click the tray icon → "Select Font" → Choose your desired font
3. **Start Typing**: Type normally - letters will be converted to the selected font style
4. **Pause/Resume**: Press F9 to pause or resume the conversion

### Tray Menu Options

- **Font Keyboard**: Shows information about the script
- **Select Font**: Opens font selection menu
- **Pause/Resume (F9)**: Toggles script on/off
- **Exit**: Closes the script

### Available Fonts

The script includes many font styles such as:
- 1337 (Leetspeak)
- Smooth v1/v2
- Math styles (Serif, Sans, Bold, Italic)
- Double Struck
- Circled
- Fullwidth
- And many more...

## Configuration

### Adding New Fonts

Edit `mappings.json` to add new font styles:

```json
{
  "fonts": {
    "My Custom Font": {
      "description": "My custom font style",
      "alphabet": {
        "uppercase": ["A", "B", "C", ...],
        "lowercase": ["a", "b", "c", ...]
      },
      "special": ["!", "?", "*", ...],
      "numeric": ["0", "1", "2", ...]
    }
  }
}
```

### Disabling Fonts

Add `"enabled": false` to any font to disable it:

```json
{
  "fonts": {
    "Disabled Font": {
      "description": "This font is disabled",
      "enabled": false,
      "alphabet": { ... }
    }
  }
}
```

## Troubleshooting

### Script Not Working

1. **Check AutoHotkey**: Make sure AutoHotkey is installed
2. **File Location**: Ensure `keyboard.ahk` and `mappings.json` are in the same folder
3. **Permissions**: Run as administrator if needed
4. **Error Messages**: Check for error dialogs when starting the script

### Font Not Converting

1. **Font Selected**: Make sure a font is selected from the tray menu
2. **Script Active**: Ensure the script is not paused (F9)
3. **Application Support**: Some applications may not support Unicode characters

## Requirements

- Windows 10/11
- AutoHotkey v1.1 or later
- `mappings.json` file in the same directory

## License

This script is provided as-is for personal use.

## Support

For issues or questions, check the AutoHotkey documentation or community forums.
