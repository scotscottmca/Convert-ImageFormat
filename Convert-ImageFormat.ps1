<#
    .SYNOPSIS
    Converts the format of an image file to a specified format.

    .DESCRIPTION
    The Convert-ImageFormat function converts an image from one format to another. It requires the path to the input image and the desired output format. 
    Optionally, a path for the output image can be specified; otherwise, the output will be saved in the same location as the input image with the new format.
    The function supports pipeline input for batch processing and includes overwrite protection.

    .PARAMETER InputImagePath
    The path to the input image file that needs to be converted. Supports pipeline input.

    .PARAMETER OutputFormat
    The desired format for the output image. Valid options are "jpg", "jpeg", "png", "gif", "bmp", and "tiff".

    .PARAMETER OutputImagePath
    (Optional) The full path where the converted image will be saved. If not specified, the image will be saved in the same location as the input file with the new format.

    .PARAMETER Force
    (Optional) Overwrites existing files without prompting for confirmation.

    .PARAMETER PassThru
    (Optional) Returns the path of the converted image file.

    .EXAMPLE
    Convert-ImageFormat -InputImagePath "C:\path\to\input\image.png" -OutputFormat "jpg"
    This command converts an image named "image.png" to a JPG format.

    .EXAMPLE
    Convert-ImageFormat -InputImagePath "C:\path\to\input\image.png" -OutputFormat "gif" -OutputImagePath "C:\path\to\output\converted.gif"
    This command converts an image named "image.png" to a GIF format and saves it as "converted.gif" in the specified path.

    .EXAMPLE
    Get-ChildItem "C:\Images\*.png" | Convert-ImageFormat -OutputFormat "jpg" -Force
    This command converts all PNG files in the C:\Images directory to JPG format, overwriting any existing files.

    .OUTPUTS
    System.String (when PassThru is used)
    Returns the path of the converted image file.

    .NOTES
    Author: Scott McAlliister
    Version: 2.0
    Requires: .NET Framework (System.Drawing)
#>
function Convert-ImageFormat {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory=$true, ValueFromPipeline=$true, ValueFromPipelineByPropertyName=$true)]
        [Alias("Path", "FullName")]
        [string]$InputImagePath,

        [Parameter(Mandatory=$true)]
        [ValidateSet("jpg", "jpeg", "png", "gif", "bmp", "tiff")]
        [string]$OutputFormat,

        [Parameter(Mandatory=$false)]
        [string]$OutputImagePath,

        [Parameter(Mandatory=$false)]
        [switch]$Force,

        [Parameter(Mandatory=$false)]
        [switch]$PassThru
    )

    process {

    process {
        try {
            # Validate input file exists
            if (-not (Test-Path -Path $InputImagePath -PathType Leaf)) {
                Write-Error "Input image file does not exist: $InputImagePath" -ErrorAction Stop
            }

            Write-Verbose "Processing image: $InputImagePath"

            # Determine output path
            if (-not $OutputImagePath) {
                $fileDirectory = [System.IO.Path]::GetDirectoryName($InputImagePath)
                $fileNameWithoutExtension = [System.IO.Path]::GetFileNameWithoutExtension($InputImagePath)
                $OutputImagePath = Join-Path -Path $fileDirectory -ChildPath "$fileNameWithoutExtension.$OutputFormat"
            } else {
                # If OutputImagePath is provided, use it as-is (full path to output file)
                # Ensure the directory exists
                $outputDirectory = [System.IO.Path]::GetDirectoryName($OutputImagePath)
                if (-not (Test-Path -Path $outputDirectory -PathType Container)) {
                    try {
                        New-Item -Path $outputDirectory -ItemType Directory -Force | Out-Null
                        Write-Verbose "Created output directory: $outputDirectory"
                    } catch {
                        Write-Error "Unable to create output directory: $outputDirectory. $_" -ErrorAction Stop
                    }
                }
            }

            # Check for existing file and handle overwrite protection
            if ((Test-Path -Path $OutputImagePath) -and -not $Force) {
                if ($PSCmdlet.ShouldProcess($OutputImagePath, "Overwrite existing file")) {
                    # ShouldProcess will handle the confirmation
                } else {
                    Write-Warning "File already exists and -Force was not specified: $OutputImagePath"
                    return
                }
            }

            Write-Verbose "Output path: $OutputImagePath"

            # Load required assembly
            Add-Type -AssemblyName System.Drawing -ErrorAction Stop

            # Load the image
            $image = [System.Drawing.Image]::FromFile($InputImagePath)
            
            # Map format string to ImageFormat (handle case sensitivity)
            $imageFormat = switch ($OutputFormat.ToLower()) {
                "jpg"  { [System.Drawing.Imaging.ImageFormat]::Jpeg }
                "jpeg" { [System.Drawing.Imaging.ImageFormat]::Jpeg }
                "png"  { [System.Drawing.Imaging.ImageFormat]::Png }
                "gif"  { [System.Drawing.Imaging.ImageFormat]::Gif }
                "bmp"  { [System.Drawing.Imaging.ImageFormat]::Bmp }
                "tiff" { [System.Drawing.Imaging.ImageFormat]::Tiff }
                default { throw "Unsupported output format: $OutputFormat" }
            }

            # Save the image
            $image.Save($OutputImagePath, $imageFormat)
            Write-Verbose "Successfully converted $InputImagePath to $OutputImagePath"
            Write-Host "Converted: $(Split-Path $InputImagePath -Leaf) -> $(Split-Path $OutputImagePath -Leaf)" -ForegroundColor Green

            # Return output path if PassThru is specified
            if ($PassThru) {
                return $OutputImagePath
            }
            
        } catch [System.IO.FileNotFoundException] {
            Write-Error "File not found: $($_.Exception.Message)" -ErrorAction Stop
        } catch [System.IO.DirectoryNotFoundException] {
            Write-Error "Directory not found: $($_.Exception.Message)" -ErrorAction Stop
        } catch [System.ArgumentException] {
            Write-Error "Invalid argument: $($_.Exception.Message)" -ErrorAction Stop
        } catch [System.Runtime.InteropServices.ExternalException] {
            Write-Error "GDI+ error (possibly unsupported image format): $($_.Exception.Message)" -ErrorAction Stop
        } catch [System.OutOfMemoryException] {
            Write-Error "Insufficient memory to process the image: $($_.Exception.Message)" -ErrorAction Stop
        } catch [System.UnauthorizedAccessException] {
            Write-Error "Access denied: $($_.Exception.Message)" -ErrorAction Stop
        } catch {
            Write-Error "An unexpected error occurred: $($_.Exception.Message)" -ErrorAction Stop
        } finally {
            # Ensure image resource is disposed
            if ($image) {
                $image.Dispose()
            }
        }
    }
}
