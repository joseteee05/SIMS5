Unicode True
Target amd64-unicode
!include "MUI2.nsh"
!include "x64.nsh"
Name "SIMS 5 · Pruebas internas"
OutFile "..\build\SIMS5_Setup.exe"
InstallDir "$LOCALAPPDATA\Programs\Brisa\SIMS5"
RequestExecutionLevel user
SetCompressor /SOLID zlib
!define MUI_ICON "Brisa.ico"
!define MUI_UNICON "Brisa.ico"
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "Spanish"
!insertmacro MUI_LANGUAGE "Catalan"
!insertmacro MUI_LANGUAGE "English"
!insertmacro MUI_LANGUAGE "French"
!insertmacro MUI_LANGUAGE "German"
!insertmacro MUI_LANGUAGE "Italian"
!insertmacro MUI_LANGUAGE "Portuguese"
Function .onInit
  ${IfNot} ${RunningX64}
    MessageBox MB_ICONSTOP "Se necesita Windows de 64 bits."
    Abort
  ${EndIf}
  !insertmacro MUI_LANGDLL_DISPLAY
FunctionEnd
Section "SIMS 5" Game
  SectionIn RO
  SetOutPath "$INSTDIR"
  File "..\build\SIMS5.exe"
  File "..\build\SIMS5.pck"
  File "Brisa.ico"
  File "..\docs\CREDITOS.md"
  File "..\game\art\Godot-License.txt"
  File "..\game\art\Godot-Copyright.txt"
  File "..\game\art\OFL.txt"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  CreateDirectory "$SMPROGRAMS\SIMS 5"
  CreateShortcut "$SMPROGRAMS\SIMS 5\SIMS 5.lnk" "$INSTDIR\SIMS5.exe" "" "$INSTDIR\Brisa.ico"
  CreateShortcut "$SMPROGRAMS\SIMS 5\Vulkan.lnk" "$INSTDIR\SIMS5.exe" "--rendering-driver vulkan" "$INSTDIR\Brisa.ico"
  CreateShortcut "$SMPROGRAMS\SIMS 5\Compatibilidad.lnk" "$INSTDIR\SIMS5.exe" "--rendering-method gl_compatibility --rendering-driver opengl3" "$INSTDIR\Brisa.ico"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\BrisaSIMS5" "DisplayName" "SIMS 5 · Pruebas internas"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\BrisaSIMS5" "UninstallString" '"$INSTDIR\Uninstall.exe"'
SectionEnd
Section "Escritorio / Desktop"
  CreateShortcut "$DESKTOP\SIMS 5.lnk" "$INSTDIR\SIMS5.exe" "" "$INSTDIR\Brisa.ico"
SectionEnd
Section "Uninstall"
  Delete "$DESKTOP\SIMS 5.lnk"
  Delete "$SMPROGRAMS\SIMS 5\SIMS 5.lnk"
  Delete "$SMPROGRAMS\SIMS 5\Vulkan.lnk"
  Delete "$SMPROGRAMS\SIMS 5\Compatibilidad.lnk"
  RMDir "$SMPROGRAMS\SIMS 5"
  Delete "$INSTDIR\SIMS5.exe"
  Delete "$INSTDIR\SIMS5.pck"
  Delete "$INSTDIR\Brisa.ico"
  Delete "$INSTDIR\CREDITOS.md"
  Delete "$INSTDIR\Godot-License.txt"
  Delete "$INSTDIR\Godot-Copyright.txt"
  Delete "$INSTDIR\OFL.txt"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR"
  DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\BrisaSIMS5"
SectionEnd
