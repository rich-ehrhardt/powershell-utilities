<#
.SYNOPSIS
    Creates a data ISO using Windows IMAPI2.

.DESCRIPTION
    Packages the contents of a source directory into a non-bootable ISO image.

    No third-party software required.

.EXAMPLE
    .\iso-creation.ps1 `
        -SourcePath "C:\Temp\ISO_Source" `
        -ISOPath "C:\Temp\Transfer.iso"
#>

[CmdletBinding()]
param (
    [Parameter(Mandatory = $true)]
    [string]$SourcePath,

    [Parameter(Mandatory = $true)]
    [string]$ISOPath,

    [string]$VolumeName = "DATA_TRANSFER"
)

$ErrorActionPreference = "Stop"

# Validate source directory
if (-not (Test-Path -LiteralPath $SourcePath -PathType Container)) {
    throw "Source directory does not exist: $SourcePath"
}

$SourcePath = (Resolve-Path -LiteralPath $SourcePath).Path
$ISOPath = [System.IO.Path]::GetFullPath($ISOPath)

# Ensure output directory exists
$OutputDirectory = Split-Path -Path $ISOPath -Parent
if (-not (Test-Path -LiteralPath $OutputDirectory)) {
    New-Item -Path $OutputDirectory `
        -ItemType Directory -Force | Out-Null
}

# Prevent output ISO from being created inside source directory
$SourcePrefix = $SourcePath.TrimEnd('\') + '\'
if ($ISOPath.StartsWith(
    $SourcePrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
    throw "ISO output path cannot be inside the source directory: $ISOPath"
}

if(Test-Path -LiteralPath $ISOPath) {
    throw "ISO file already exists: $ISOPath"
}

Write-Host "Creating ISO Image..."
Write-Host "Source: $SourcePath"
Write-Host "Output: $ISOPath"

# C# Helper for writing the IMAPI2 COM stream
$Code = @'
using System;
using System.IO;
using System.Runtime.InteropServices;
using System.Runtime.InteropServices.ComTypes;

public static class ISOStreamWriter {
    public static void Write(object comStream, string path) {
       System.Runtime.InteropServices.ComTypes.IStream input =
            (System.Runtime.InteropServices.ComTypes.IStream)comStream;


        byte[] buffer = new byte[1024 * 1024];
        IntPtr bytesReadPtr = Marshal.AllocHGlobal(4);

        try {
            using (FileStream output = new FileStream(
                path,
                FileMode.CreateNew,
                FileAccess.Write)) 
            {
                while(true) {
                    Marshal.WriteInt32(bytesReadPtr, 0);
                    input.Read(
                        buffer,
                        buffer.Length,
                        bytesReadPtr
                    );

                    int bytesRead = Marshal.ReadInt32(bytesReadPtr);
                    if (bytesRead <= 0) {
                        break;
                    }
                    output.Write(buffer, 0, bytesRead);
                }
            }
        } finally {
            Marshal.FreeHGlobal(bytesReadPtr);
        }
    }
}
'@

# Compile Helper
if (-not ("ISOStreamWriter" -as [type])) {
    Add-Type -TypeDefinition $Code -Language CSharp
}

# Create IMAPI2 filesystem image
$FSI = New-Object -ComObject IMAPI2FS.MsftFilesystemImage

# UDF filesystem
$FSI.FileSystemsToCreate = 4

# ISO volume label
$FSI.VolumeName = $VolumeName

# Allow large image creatino
$FSI.FreeMediaBlocks = -1

# Add directory contents
$FSI.Root.AddTree($SourcePath, $false)

# Generate ISO image
$ResultImage = $FSI.CreateResultImage()

# Write image stream to ISO file
[ISOStreamWriter]::Write(
    $ResultImage.ImageStream,
    $ISOPath
)

# Generate SHA256 checksum
$Hash = Get-FileHash `
    -LiteralPath $ISOPath `
    -Algorithm SHA256

Write-Host ""
Write-Host "ISO created successfully." -ForegroundColor Green

# Display output details
$ISO = Get-Item -LiteralPath $ISOPath
Write-Host "ISO file size: $($ISO.Length / 1MB) MB" -ForegroundColor Yellow
Write-Host "ISO file path: $ISOPath" -ForegroundColor Yellow
Write-Host "SHA256:        $($Hash.Hash)" -ForegroundColor Yellow
Write-Host ""
