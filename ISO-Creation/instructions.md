# ISO Creation Instructions

Follow these steps to create an ISO file using PowerShell:

1. **Open PowerShell**  
   Search for `PowerShell` in your Start menu and run it.

2. **Create a Directory for ISO Contents**  
   Run the following command to create a directory to store the files that will be included in the ISO:
   ```powershell
   New-Item -Path "C:\temp\ISO-content" -ItemType Directory -Force
   ```

3. **Download the Script**  
   Download the `iso-creation.ps1` script to your machine:
   ```powershell
   Invoke-WebRequest -Uri "https://raw.githubusercontent.com/rich-ehrhardt/powershell-utilities/refs/heads/main/ISO-Creation/iso-creation.ps1" -OutFile "c:\Temp\iso-creation.ps1"
   ```

4. **Unblock the Script**  
   To allow the script to run, unblock it using:
   ```powershell
   Unblock-File -Path "C:\temp\iso-creation.ps1"
   ```

5. **Copy ISO contents into the Directory**  

6. **Run the Script**  
   Execute the script by specifying the source directory and the desired output path:
   ```powershell
   C:\temp\iso-creation.ps1 -SourcePath "C:\temp\ISO-content" -ISOPath "C:\temp\data-transfer.iso"
   ```