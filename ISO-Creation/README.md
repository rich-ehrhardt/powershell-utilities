# ISO Creation Script

A PowerShell script to create non-bootable data ISO images using the Windows Image Mastering API (IMAPI2).

## Description

This script packages the contents of a specified source directory into an ISO image. It uses the native Windows IMAPI2 COM object, meaning it requires no third-party software to run.

## Prerequisites

- **Operating System**: Windows (required for IMAPI2 COM objects).
- **PowerShell**: Windows PowerShell or PowerShell Core.
- **Permissions**: Ensure you have read access to the source directory and write access to the destination directory.

## Usage

Open a PowerShell terminal and run the script with the required parameters.

### Parameters

| Parameter | Required | Description |
| :--- | :--- | :--- |
| `-SourcePath` | **Yes** | The full path to the directory containing the files you want to include in the ISO. |
| `-ISOPath` | **Yes** | The full path (including filename) where the resulting `.iso` file will be saved. |
| `-VolumeName` | No | The label for the ISO volume. Defaults to `DATA_TRANSFER`. |

### Examples

#### Basic usage
Create an ISO from a folder named `MyFiles` and save it to the `C:\Backups` directory:

```powershell
.\iso-creation.ps1 `
    -SourcePath "C:\Users\Example\Documents\MyFiles" `
    -ISOPath "C:\Backups\Backup.iso"
```

#### Usage with a custom volume name
```powershell
.\iso-creation.ps1 `
    -SourcePath "C:\Temp\Data" `
    -ISOPath "C:\Temp\Output.iso" `
    -VolumeName "MY_CUSTOM_DATA"
```

## Features

- **No Third-Party Tools**: Uses built-in Windows IMAPI2.
- **Large File Support**: Configured to allow large image creation.
- **UDF Filesystem**: Creates images using the UDF filesystem.
- **Checksum Generation**: Automatically calculates and displays the SHA256 hash of the created ISO for integrity verification.
- **Error Handling**: Validates source paths, prevents outputting the ISO into the source directory, and prevents overwriting existing files.

## Troubleshooting

- **Access Denied**: Ensure you are running PowerShell with sufficient permissions to write to the destination path.
- **Source Directory Not Found**: Double-check the path provided to `-SourcePath`.
- **Output Path Inside Source**: The script will throw an error if you attempt to save the `.iso` file inside the directory you are trying to package.
```