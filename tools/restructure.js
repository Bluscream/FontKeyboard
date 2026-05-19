const fs = require('fs');
const path = require('path');

// Read the JSON file
const jsonPath = path.join(__dirname, 'mappings.json');
const content = fs.readFileSync(jsonPath, 'utf8');
const data = JSON.parse(content);

// Create new structure
const newData = {};

// Process each category
for (const [categoryName, fonts] of Object.entries(data)) {
    // Process each font in the category
    for (const [fontName, fontData] of Object.entries(fonts)) {
        // Create new font object with category
        const newFontData = {
            "c": categoryName,
            ...fontData
        };
        
        // Add to new structure
        newData[fontName] = newFontData;
    }
}

// Convert back to JSON and save
const newJson = JSON.stringify(newData, null, 2);
fs.writeFileSync(jsonPath, newJson, 'utf8');

console.log('Restructuring complete!');

