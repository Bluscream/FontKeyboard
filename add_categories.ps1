# PowerShell script to add categories to mappings.json
$jsonPath = "mappings.json"
$json = Get-Content $jsonPath -Raw | ConvertFrom-Json

# Define category mappings based on font names and descriptions
$categoryMappings = @{
    # Leet/Funny fonts
    "1337" = "Leet/Funny"
    "1337-Speak" = "Leet/Funny"
    "Haxxor" = "Leet/Funny"
    
    # Smooth fonts
    "Smooth" = "Smooth"
    
    # Mathematical fonts
    "Math" = "Mathematical"
    "Monospace" = "Mathematical"
    "Double Struck" = "Mathematical"
    "Fraktur" = "Mathematical"
    
    # Script/Stylish fonts
    "Tai Le" = "Script/Stylish"
    "Script" = "Script/Stylish"
    "Royal" = "Script/Stylish"
    
    # Fancy/Decorated fonts
    "Circled" = "Fancy/Decorated"
    "Boxed" = "Fancy/Decorated"
    "Parenthesized" = "Fancy/Decorated"
    "Diagonal Stripes" = "Fancy/Decorated"
    
    # Small/Compact fonts
    "Dwarf" = "Small/Compact"
    "Lower Upper" = "Small/Compact"
    
    # Cultural/Regional fonts
    "Cherokee" = "Cultural/Regional"
    "Coptic" = "Cultural/Regional"
    "Greek" = "Cultural/Regional"
    "Carrier" = "Cultural/Regional"
    "CJK" = "Cultural/Regional"
    "Africa" = "Cultural/Regional"
    "Tamil" = "Cultural/Regional"
    "Malayalam" = "Cultural/Regional"
    "Chinese" = "Cultural/Regional"
    "Ethiopic" = "Cultural/Regional"
    "Yi" = "Cultural/Regional"
    "Russian" = "Cultural/Regional"
    "Canadian" = "Cultural/Regional"
    "Nigerian" = "Cultural/Regional"
    "Celtic" = "Cultural/Regional"
    "Swipe" = "Cultural/Regional"
    "Swirly" = "Cultural/Regional"
    
    # Cute/Rounded fonts
    "Cute" = "Cute/Rounded"
    "AwCute" = "Cute/Rounded"
    
    # Mirror/Flipped fonts
    "Mirror" = "Mirror/Flipped"
    "Flip" = "Mirror/Flipped"
    "Flipped" = "Mirror/Flipped"
    "Strikethrough" = "Mirror/Flipped"
    
    # Emoji/Symbols fonts
    "Emoji" = "Emoji/Symbols"
    "Regional" = "Emoji/Symbols"
    
    # Default fonts
    "Default" = "Default"
    "_" = "Default"
}

# Process each font
foreach ($fontName in $json.fonts.PSObject.Properties.Name) {
    $font = $json.fonts.$fontName
    
    # Skip if category already exists
    if ($font.PSObject.Properties.Name -contains "category") {
        continue
    }
    
    # Determine category based on font name
    $category = "Other Styles"  # Default category
    
    foreach ($pattern in $categoryMappings.Keys) {
        if ($fontName -like "*$pattern*") {
            $category = $categoryMappings[$pattern]
            break
        }
    }
    
    # Add category to font
    $font | Add-Member -MemberType NoteProperty -Name "category" -Value $category -Force
    
    Write-Host "Added category '$category' to font '$fontName'"
}

# Save the updated JSON
$json | ConvertTo-Json -Depth 10 | Set-Content $jsonPath -Encoding UTF8

Write-Host "Categories added to all fonts in $jsonPath"
