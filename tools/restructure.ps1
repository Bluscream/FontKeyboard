# PowerShell script to restructure mappings.json
$jsonPath = "p:\FontKeyboard\mappings.json"

# Read the JSON file with UTF8 encoding
$content = Get-Content $jsonPath -Raw -Encoding UTF8
$data = $content | ConvertFrom-Json

# Create new structure
$newData = @{}

# Process each category
foreach ($category in $data.PSObject.Properties) {
    $categoryName = $category.Name
    $fonts = $category.Value
    
    # Process each font in the category
    foreach ($font in $fonts.PSObject.Properties) {
        $fontName = $font.Name
        $fontData = $font.Value
        
        # Create new font object with category
        $newFontData = @{
            "c" = $categoryName
        }
        
        # Copy all existing properties (a, n, s, etc.)
        foreach ($prop in $fontData.PSObject.Properties) {
            $newFontData[$prop.Name] = $prop.Value
        }
        
        # Add to new structure
        $newData[$fontName] = $newFontData
    }
}

# Convert back to JSON and save with UTF8 encoding
$newJson = $newData | ConvertTo-Json -Depth 10
[System.IO.File]::WriteAllText($jsonPath, $newJson, [System.Text.Encoding]::UTF8)

Write-Host "Restructuring complete!"
