# Convert-ImageFormat PowerShell Module

A PowerShell function to convert image files between different formats using .NET's System.Drawing capabilities.

## Features

- Convert images between popular formats: JPG, JPEG, PNG, GIF, BMP, and TIFF
- Pipeline support for batch processing
- Automatic output path generation or custom output paths
- Overwrite protection with confirmation prompts
- Verbose logging and progress feedback
- Comprehensive error handling
- Support for `ShouldProcess` (WhatIf and Confirm parameters)

## Requirements

- PowerShell 3.0 or higher
- .NET Framework (System.Drawing assembly)
- Windows operating system (due to System.Drawing dependency)

## Installation

1. Download or clone this repository
2. Import the module:
   ```powershell
   Import-Module .\Convert-ImageFormat.ps1
   ```

## Usage

### Basic Usage

Convert a single image:
```powershell
Convert-ImageFormat -InputImagePath "C:\Images\photo.png" -OutputFormat "jpg"
```

### Specify Custom Output Path

```powershell
Convert-ImageFormat -InputImagePath "C:\Images\photo.png" -OutputFormat "gif" -OutputImagePath "C:\Output\converted.gif"
```

### Batch Processing with Pipeline

Convert all PNG files in a directory to JPG:
```powershell
Get-ChildItem "C:\Images\*.png" | Convert-ImageFormat -OutputFormat "jpg" -Force
```

### Using WhatIf to Preview Changes

```powershell
Get-ChildItem "C:\Images\*.bmp" | Convert-ImageFormat -OutputFormat "png" -WhatIf
```

### Verbose Output

```powershell
Convert-ImageFormat -InputImagePath "C:\Images\photo.png" -OutputFormat "jpg" -Verbose
```

### Return Output Paths

```powershell
$convertedFiles = Get-ChildItem "C:\Images\*.png" | Convert-ImageFormat -OutputFormat "jpg" -PassThru
```

## Parameters

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `InputImagePath` | String | Yes | Path to the input image file. Supports pipeline input. |
| `OutputFormat` | String | Yes | Target format: "jpg", "jpeg", "png", "gif", "bmp", "tiff" |
| `OutputImagePath` | String | No | Full path for output file. If not specified, saves to same location as input. |
| `Force` | Switch | No | Overwrites existing files without confirmation. |
| `PassThru` | Switch | No | Returns the path of the converted image file. |
| `WhatIf` | Switch | No | Shows what would happen without executing. |
| `Confirm` | Switch | No | Prompts for confirmation before overwriting files. |
| `Verbose` | Switch | No | Provides detailed progress information. |

## Examples

### Example 1: Single Image Conversion
```powershell
Convert-ImageFormat -InputImagePath "C:\Photos\vacation.png" -OutputFormat "jpg"
# Output: Creates vacation.jpg in C:\Photos\
```

### Example 2: Batch Convert with Custom Output Directory
```powershell
Get-ChildItem "C:\Images\*.bmp" | ForEach-Object {
    Convert-ImageFormat -InputImagePath $_.FullName -OutputFormat "png" -OutputImagePath "C:\Converted\$($_.BaseName).png"
}
```

### Example 3: Safe Batch Processing with Confirmation
```powershell
Get-ChildItem "C:\Images\*.tiff" | Convert-ImageFormat -OutputFormat "jpg" -Confirm
```

### Example 4: Convert and Track Results
```powershell
$results = Get-ChildItem "C:\Images\*.png" | Convert-ImageFormat -OutputFormat "jpg" -PassThru -Force
Write-Host "Converted $($results.Count) files"
$results | ForEach-Object { Write-Host "Created: $_" }
```

## Error Handling

The function includes comprehensive error handling for common scenarios:

- **File not found**: Clear message when input file doesn't exist
- **Directory creation**: Automatically creates output directories if needed
- **Access denied**: Handles permission issues
- **Memory issues**: Manages out-of-memory conditions
- **Invalid formats**: Catches unsupported image formats
- **GDI+ errors**: Provides context for graphics interface errors

## Supported Image Formats

| Format | Input | Output | Notes |
|--------|-------|--------|-------|
| JPEG/JPG | ✅ | ✅ | Lossy compression |
| PNG | ✅ | ✅ | Lossless, supports transparency |
| GIF | ✅ | ✅ | Supports animation (first frame only) |
| BMP | ✅ | ✅ | Uncompressed bitmap |
| TIFF | ✅ | ✅ | High quality, multiple pages (first page only) |

## Limitations

- Relies on System.Drawing, which may have limited support for some advanced image features
- Animated GIFs are converted to static images (first frame only)
- Multi-page TIFF files only convert the first page
- Some metadata may be lost during conversion
- Performance may vary with very large images

## Version History

### Version 2.0
- Added pipeline support for batch processing
- Implemented overwrite protection with ShouldProcess
- Fixed output path handling bug
- Added verbose logging and progress feedback
- Improved error handling and messages
- Added PassThru parameter for scripting scenarios
- Enhanced documentation and examples

### Version 1.0
- Initial release with basic image conversion functionality

## Contributing

Feel free to submit issues, feature requests, or pull requests to improve this module.

## License

This project is provided as-is under the MIT License. See the LICENSE file for details.

## Author

Scott McAlliister - Version 2.0 improvements and documentation