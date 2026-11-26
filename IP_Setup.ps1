<# 
    2026 Gianni Schmidt
#>

#Import necessary frameworks 
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName PresentationFramework

#Hide PowerShell window
Add-Type -TypeDefinition @"
    using System;
    using System.Runtime.InteropServices;
    public class User {
        [DllImport("user32.dll")]
        [return: MarshalAs(UnmanagedType.Bool)]
        public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);
    }
"@
$HWND = $([System.Diagnostics.Process]::GetCurrentProcess().MainWindowHandle)
[void][User]::ShowWindow($HWND, 0)  

Start-Sleep -Seconds 1

#GUI
$form = New-Object System.Windows.Forms.Form
$form.Text = "IP Setup"
$form.Size = New-Object System.Drawing.Size(360,358)
$iconPath = Join-Path -Path $PSScriptRoot -ChildPath "icon.ico"
$form.Icon = New-Object System.Drawing.Icon($iconPath)
$form.StartPosition = "CenterScreen"

$labelNetwork = New-Object System.Windows.Forms.Label
$labelNetwork.Text = "Network Parameters"
$labelNetwork.Location = New-Object System.Drawing.Point(20, 10)
$labelNetwork.Size = New-Object System.Drawing.Size(180, 20)
$labelNetwork.Font = New-Object System.Drawing.Font($labelNetwork.Font, [System.Drawing.FontStyle]::Underline)
$form.Controls.Add($labelNetwork)

$labelIP = New-Object System.Windows.Forms.Label
$labelIP.Text = "IP Address:"
$labelIP.Location = New-Object System.Drawing.Point(60, 95)
$labelIP.Size = New-Object System.Drawing.Size(100, 30)
$labelIP.TextAlign = [System.Drawing.ContentAlignment]::MiddleRight
$form.Controls.Add($labelIP)
$comboBoxIP = New-Object System.Windows.Forms.ComboBox
$comboBoxIP.Location = New-Object System.Drawing.Point(170, 100)
$comboBoxIP.Size = New-Object System.Drawing.Size(150, 20)
$comboBoxIP.DropDownStyle = "DropDownList"
$form.Controls.Add($comboBoxIP)
$comboBoxIP.Enabled = $false

$textBoxIP= New-Object System.Windows.Forms.TextBox
$textBoxIP.Location = New-Object System.Drawing.Point(170, 100)
$textBoxIP.Size = New-Object System.Drawing.Size(150, 20)
$textBoxIP.Visible = $false
$form.Controls.Add($textBoxIP)


$labelNetwork = New-Object System.Windows.Forms.Label
$labelNetwork.Text = "Network:"
$labelNetwork.Location = New-Object System.Drawing.Point(20, 30)
$labelNetwork.Size = New-Object System.Drawing.Size(140, 20)
$labelNetwork.TextAlign = [System.Drawing.ContentAlignment]::MiddleRight
$form.Controls.Add($labelNetwork)
$comboBoxNetwork = New-Object System.Windows.Forms.ComboBox
$comboBoxNetwork.Location = New-Object System.Drawing.Point(170, 30)
$comboBoxNetwork.Size = New-Object System.Drawing.Size(150, 20)
$comboBoxNetwork.DropDownStyle = "DropDownList" 
[void]$comboBoxNetwork.Items.AddRange(@("Production", "Automation", "Profinet"))
$form.Controls.Add($comboBoxNetwork)

$addresses = @{
    "Production" = @{
        "Hall1" = @(
            "xxx.xxx.xxx.xxx",
            "xxx.xxx.xxx.xxx"
        )
        "Hall2" = @(
            "xxx.xxx.xxx.xxx",
            "xxx.xxx.xxx.xxx"
        )
        #You may add more Buildings/IP addresses here
    }

    "Automation" = @{
        "Hall1" = @(
            "xxx.xxx.xxx.xxx",
            "xxx.xxx.xxx.xxx"
        )
        #You may add more Buildings/IP addresses here
    }
}

$comboBoxNetwork.Add_SelectedIndexChanged({
    if ($comboBoxNetwork.SelectedItem -eq "Profinet") {
        $comboBoxBuilding.Enabled = $false
        $comboBoxIP.Visible = $false
        $textBoxIP.Visible = $true
    } else {
        $textBoxIP.Visible = $false
        $comboBoxIP.Visible = $true
        $comboBoxBuilding.Enabled = $true
    }

    $comboBoxIP.Enabled = $false

    $comboBoxBuilding.Items.Clear()
    $comboBoxIP.Items.Clear()

    if ($addresses.ContainsKey($comboBoxNetwork.SelectedItem)) {

        $buildings = $addresses[$comboBoxNetwork.SelectedItem].Keys |
                     Sort-Object

        [void]$comboBoxBuilding.Items.AddRange(
            [string[]]$buildings
        )
    }
})

$labelBuilding = New-Object System.Windows.Forms.Label
$labelBuilding.Text = "Building:"
$labelBuilding.Location = New-Object System.Drawing.Point(60, 65)
$labelBuilding.Size = New-Object System.Drawing.Size(100, 20)
$labelBuilding.TextAlign = [System.Drawing.ContentAlignment]::MiddleRight
$form.Controls.Add($labelBuilding)
$comboBoxBuilding = New-Object System.Windows.Forms.ComboBox
$comboBoxBuilding.Location = New-Object System.Drawing.Point(170, 65)
$comboBoxBuilding.Size = New-Object System.Drawing.Size(150, 20)
$comboBoxBuilding.DropDownStyle = "DropDownList"
$form.Controls.Add($comboBoxBuilding)
$comboBoxBuilding.Enabled = $false

$comboBoxBuilding.Add_SelectedIndexChanged({

    $comboBoxIP.Enabled = $true
    $comboBoxIP.Items.Clear()

    $network = $comboBoxNetwork.SelectedItem
    $building = $comboBoxBuilding.SelectedItem

    if (
        $network -and
        $building -and
        $addresses[$network].ContainsKey($building)
    ) {
        [void]$comboBoxIP.Items.AddRange(
            [string[]]$addresses[$network][$building]
        )
      }
})

$buttonClear = New-Object System.Windows.forms.Button
$buttonClear.Text = "Reset"
$buttonClear.Location = New-Object System.Drawing.Point(20, 135)
$buttonClear.Size = New-Object System.Drawing.Size(140, 20)
$form.Controls.Add($buttonClear)

$buttonSetParameters = New-Object System.Windows.forms.Button
$buttonSetParameters.Text = "Set Parameters"
$buttonSetParameters.Location = New-Object System.Drawing.Point(180, 135)
$buttonSetParameters.Size = New-Object System.Drawing.Size(140, 20)
$form.Controls.Add($buttonSetParameters)

$pictureBox = New-Object System.Windows.Forms.PictureBox
$pictureBox.SizeMode = "Zoom"
$pictureBox.Location = New-Object System.Drawing.Point(100,170)
$pictureBox.Size = New-Object System.Drawing.Size(140,90)
$imagePath = Join-Path -Path $PSScriptRoot -ChildPath "<Insert the file name of your desired picture here>"
$pictureBox.Image = [System.Drawing.Image]::FromFile($imagePath)
$form.Controls.Add($pictureBox)

$textBoxProgress= New-Object System.Windows.Forms.TextBox
$textBoxProgress.Location = New-Object System.Drawing.Point(10, 270)
$textBoxProgress.Size = New-Object System.Drawing.Size(322, 20)
$textBoxProgress.ReadOnly = $true
$textBoxProgress.TextAlign = "Center"
$form.Controls.Add($textBoxProgress)
$adapter = Get-NetAdapter | Where-Object { $_.Status -eq "Up" } | Select-Object -First 1
$textBoxProgress.Text = "Using network adapter '$($adapter.Name)'"

$networkConfig = @{
    "Production" = @{ Prefix = xxx; Gateway = "xxx" }
    
    "Automation" = @{ Prefix = xxx; Gateway = "xxx" }

    "Profinet" = @{ Prefix = xxx; Gateway = $null }
    
}

$dns = @("xxx")
$suffix  = "xxx"

#Eingabefelder leeren
$buttonClear.Add_Click({
    $textBoxIP.Clear()
    $comboBoxIP.SelectedIndex = -1
    $comboBoxBuilding.SelectedIndex = -1
    $comboBoxNetwork.SelectedIndex = -1
    $comboBoxIP.Enabled = $false
    $comboBoxBuilding.Enabled = $false
})

#Set Parameters
$buttonSetParameters.Add_Click({
    try{
        $textBoxIP.ReadOnly = $true
        $comboBoxIP.Enabled = $false
		$comboBoxBuilding.Enabled = $false
        $comboBoxNetwork.Enabled = $false
		
        if ($comboBoxNetwork.SelectedItem -eq "Profinet") {
            $selectetdNetwork = $comboBoxNetwork.SelectedItem.ToString()
            $ip = $textBoxIP.Text
            $keyValue = "Profinet"
        } else {
            $selectetdNetwork = $comboBoxNetwork.SelectedItem.ToString()
            $selectetdBuilding = $comboBoxBuilding.SelectedItem.ToString()
            $ip = $comboBoxIP.SelectedItem.ToString()
            $keyValue = "$selectetdNetwork|$selectetdBuilding"
        }

        if ($networkConfig.ContainsKey($keyValue)) {
			
            $prefix = $networkConfig[$keyValue].Prefix
            $gateway = $networkConfig[$keyValue].Gateway

            Get-NetIPAddress -InterfaceIndex $adapter.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue | Remove-NetIPAddress -Confirm:$false
            Remove-NetRoute -InterfaceIndex $adapter.ifIndex -AddressFamily IPv4 -Confirm:$false -ErrorAction SilentlyContinue

            Set-NetIPInterface -InterfaceIndex $adapter.ifIndex -AddressFamily IPv4 -Dhcp Enabled
            Set-DnsClientServerAddress -InterfaceIndex $adapter.ifIndex -ResetServerAddresses

            Start-Sleep -Seconds 2
			
			if ($comboBoxNetwork.SelectedItem -eq "Profinet") {

				#IP-Adresse ohne Gateway setzen
				New-NetIPAddress `
					-InterfaceIndex $adapter.ifIndex `
					-IPAddress $ip `
					-PrefixLength $prefix `

				Start-Sleep -Seconds 2

				#DNS-Server und -Suffix setzen		
				Set-DnsClientServerAddress `
					-InterfaceIndex $adapter.ifIndex `
					-ServerAddresses $dns
				Set-DNSClientGlobalSetting -SuffixSearchList @($suffix)
				Start-Sleep -Seconds 2

				[System.Windows.Forms.MessageBox]::Show("The IP address has been set sucessfully.", " ", [System.Windows.MessageBoxButton]::Ok, "Information")

				$comboBoxBuilding.Enabled = $true
				$comboBoxNetwork.Enabled = $true
				$textBoxIP.ReadOnly = $false
				$comboBoxIP.Enabled = $true
			}
			else{

				New-NetIPAddress `
					-InterfaceIndex $adapter.ifIndex `
					-IPAddress $ip `
					-PrefixLength $prefix `
					-DefaultGateway $gateway

				Start-Sleep -Seconds 2

				Set-DnsClientServerAddress `
					-InterfaceIndex $adapter.ifIndex `
					-ServerAddresses $dns
				Set-DNSClientGlobalSetting -SuffixSearchList @($suffix)
				Start-Sleep -Seconds 2

				[System.Windows.Forms.MessageBox]::Show("The IP address has been set sucessfully.", " ", [System.Windows.MessageBoxButton]::Ok, "Information")

				$comboBoxBuilding.Enabled = $true
				$comboBoxNetwork.Enabled = $true
				$textBoxIP.ReadOnly = $false
				$comboBoxIP.Enabled = $true
			}
        } else {
            [System.Windows.Forms.MessageBox]::Show("No valid combination could be found for those inserts.", " ", [System.Windows.MessageBoxButton]::Ok, "Error")
        }
	} catch {
		[System.Windows.MessageBox]::Show("An error occured while setting the network parameters:`n`n$_", " ", [System.Windows.MessageBoxButton]::Ok, [System.Windows.MessageBoxImage]::Error)
		$form.Close()
	}
})

$form.ShowDialog() | Out-Null
