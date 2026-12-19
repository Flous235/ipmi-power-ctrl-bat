# ipmi-power-ctrl-bat

![Platform](https://img.shields.io/badge/Platform-Windows%2010%2F11%20%7C%20Server-0078D6?logo=windows) ![Tool](https://img.shields.io/badge/Dependency-curl.exe%20\(built--in\)-2C3E50) ![Hardware](https://img.shields.io/badge/Hardware-RI1102H%20%2F%20ATEN%20IPMI-4CAF50) ![License](https://img.shields.io/badge/License-MIT-blue)

A lightweight Windows Batch script to power on and off an **RI1102H server** (as well as other servers with a compatible ATEN IPMI web interface) using `curl.exe` – without requiring any additional tools like `ipmitool`, Python, or PowerShell modules.

---

## Table of Contents

 1. [Features](#features)
 2. [Compatibility](#compatibility)
 3. [Prerequisites](#prerequisites)
 4. [Installation & Configuration](#installation--configuration)
 5. [Usage](#usage)
 6. [How It Works](#how-it-works)
 7. [Security Notes](#security-notes)
 8. [Troubleshooting](#troubleshooting)

---

## Features

* **No external dependencies:** Uses `curl.exe`, which is pre-installed on Windows 10/11 and Windows Server.
* **Automatic login:** Authenticates via `/cgi/login.cgi` and automatically manages the session cookie (`SID`) via `cookies.txt`.
* **Two usage modes:**
  * **CLI mode** with arguments (`start` or `stop`) – ideal for shortcuts, scripts, or Windows Task Scheduler.
  * **Interactive mode** by double-clicking without arguments.
* **Easy to customize:** Credentials, IP address, and power command codes are clearly placed at the top of the script.

---

## Compatibility

This script was developed for the **RI1102H** and uses the legacy CGI web interface by **ATEN International Co Ltd.** (`/cgi/login.cgi` and `/cgi/ipmi.cgi`).

It generally works on the following systems:

* **RI1102H** (tested)
* Other **Thomas-Krenn** and **Supermicro servers/motherboards** of the same generation with the classic ATEN IPMI web interface
* Other **OEM servers** using the same ATEN CGI firmware

### How to check compatibility yourself

1. Open the IPMI web interface in your browser and press `F12` (**Network** tab).
2. Log in and trigger a power command.
3. Check if the following endpoints are called:
   * **Login:** `POST /cgi/login.cgi` (with the fields `name` and `pwd`)
   * **Control:** `POST /cgi/ipmi.cgi` (with `POWER_INFO.XML=(1%2C...)`)

*(Note: Newer servers with a pure HTML5 interface or Redfish API use different endpoints and are not directly compatible with this script.)*

---

## Prerequisites

* Windows 10 / 11 or Windows Server (with built-in `curl.exe`)
* Network access to the server's IPMI management interface
* Valid IPMI username and password with power control permissions

---

## Installation & Configuration

1. Save the code from the section below as **`ipmi_power.bat`**.
2. Open the file with a text editor (e.g., Notepad++ or VS Code) and adjust the three variables at the top:

```bat
set "ipmi_user=<USERNAME>"
set "ipmi_pass=<PASSWORD>"
set "ipaddr=<IP_ADDRESS>"
```

### Customizing power command codes (optional)

Depending on the firmware version, the parameters for `POWER_INFO.XML` may vary. By default, the script uses:

* `start` → `1%%2C1` (Power On)
* `stop` → `1%%2C0` (Power Off / immediate shutdown)

*(Tip: On many ATEN/Supermicro systems, `1%%2C5` corresponds to a graceful shutdown via the operating system. The double `%%` is mandatory in `.bat` files so that CMD does not interpret `%2C` as a variable.)*

---

## Usage

### 1. Via Command Line / Shortcut / Task Scheduler

```cmd
ipmi_power.bat start
ipmi_power.bat stop
```

*(Case-insensitive. The window closes automatically after execution.)*

### 2. Interactive (Double-click)

Run `ipmi_power.bat` without parameters. The script will prompt you for the desired action:

```text
Aktion eingeben (start/stop):
```

After execution, the window stays open with `pause` so you can read the server's response.

---

## How It Works

1. **Login Request:** Sends a `POST` request with `name` and `pwd` to `http://<IP>/cgi/login.cgi` and saves the returned `SID` cookie to `cookies.txt`.
2. **Power Request:** Sends a `POST` request with `application/x-www-form-urlencoded; charset=UTF-8`, the required AJAX headers (`X-Requested-With: XMLHttpRequest`, `X-Prototype-Version: 1.5.0`, `Referer`, `Origin`), and the saved `SID` to `http://<IP>/cgi/ipmi.cgi`.
3. **Response:** The server returns an XML response containing the current power status.

---

## Security Notes

* **Plaintext credentials:** Username and password are stored in plaintext inside the `.bat` file. Protect the file with appropriate file permissions and never commit real credentials to a public repository.
* **Unencrypted HTTP:** The script uses `http://`. Only use it within a trusted local management VLAN or over a VPN connection.

---

## Troubleshooting

| Issue | Possible Cause & Solution |
| :--- | :--- |
| No or empty response | The session ID was not saved or sent. Check if `cookies.txt` was created and contains a line with `SID`. |
| Login fails | Verify `ipmi_user`, `ipmi_pass`, and `ipaddr`. Ensure there are no spaces around the `=` in `set "var=value"`. |
| Wrong power state on `stop` | Check in the browser developer tools (`F12`) what value `POWER_INFO.XML` actually sends when shutting down, and update `power_cmd` in the script (`%%2C` instead of `%2C`). |
| Special characters in password | URL-sensitive characters like `&`, `%`, or `=` in the password must be URL-encoded, and `%` must be written as `%%` in Batch files. |
| `curl` not found | Ensure `curl.exe` is in your system PATH (check with `where curl.exe` in Command Prompt). |

