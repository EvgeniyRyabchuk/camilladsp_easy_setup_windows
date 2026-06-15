# 🎧 CamillaDSP Setup Guide (Windows)

---

## 1. Install Virtual Audio Cable

Install a virtual audio cable driver (for routing system audio into CamillaDSP):

- Example: VB-CABLE  
- After installation, set it as your **default Windows audio output device**

### 🔧 Set default output:
- Windows Settings → Sound → Output
- Select: **VB-CABLE Input**

---

## 2. List All Audio Devices (PowerShell)

To see all available audio endpoints:

```powershell
Get-PnpDevice -Class AudioEndpoint | Select-Object FriendlyName, Status
```

or run list_audio_devices.bat 

then configure config.yml with  CABLE Output (VB-Audio Virtual Cable) as capture and playback as Realtek(R) Audio or whatever you want to out the sound 

## 3. RUN COMMAND 
### TO START ALL IN SIMPLE WAY
- Just clint the start.bat

### TO START CLIENT ALONE VIA TERMINAL 
```powershell 
client\camillagui_backend.exe -c client\gui.yml
```

### TO START SERVER ALONE VIA TERMINAL 
```powershell 
server\camilladsp.exe -p 1234 -s client\state.yml client\config.yml
```


## TO GET YOUR FOLDER STRUCTURE 
```powershell 
tree /f > structure.txt
```


## IN THE END SELECT SYSTEM PLAYBACK DEVICE AS Cable Input 


Close others windows when boot start or install 


always overwrite 

installation should'n erase prev config 

then ask if select cable input 

then boot start.bat 

