Unicode true

OutFile "..\..\release\windows\HFPVManagementSystemInstaller.exe"
Name "HF PV Management System"
Caption "HF PV Management System Setup Wizard"
InstallDir "$PROGRAMFILES\HF PV Management System"

InstallDirRegKey HKLM "Software\HF PV Management System" "Install_Dir"

!include "MUI2.nsh"

!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES

!insertmacro MUI_LANGUAGE "English"

Section "Main Program" Section1
  SetOutPath "$INSTDIR"

  SetOutPath "$INSTDIR"
  File /r "D:\projects\hf_pv_smart_management_system\build\windows\x64\runner\Release\*"
  
  CreateDirectory "$SMPROGRAMS\HF PV Management System"
  CreateShortCut "$SMPROGRAMS\HF PV Management System\HF PV Management System.lnk" "$INSTDIR\hf_pv_smart_management_system.exe" "" "$INSTDIR\hf_pv_smart_management_system.exe" 0
  
  CreateShortCut "$DESKTOP\HF PV Management System.lnk" "$INSTDIR\hf_pv_smart_management_system.exe" "" "$INSTDIR\hf_pv_smart_management_system.exe" 0
  
  WriteRegStr HKLM "Software\HF PV Management System" "Install_Dir" "$INSTDIR"
  WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\HF PV Management System" "DisplayName" "HF PV Management System"
  WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\HF PV Management System" "UninstallString" "$INSTDIR\uninstall.exe"
  
  WriteUninstaller "$INSTDIR\uninstall.exe"
SectionEnd

Section "Uninstall" Section2
  Delete "$SMPROGRAMS\HF PV Management System\HF PV Management System.lnk"
  RMDir "$SMPROGRAMS\HF PV Management System"
  
  Delete "$DESKTOP\HF PV Management System.lnk"
  
  DeleteRegKey HKLM "Software\HF PV Management System"
  DeleteRegKey HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\HF PV Management System"
  
  RMDir /r "$INSTDIR\data"
  Delete "$INSTDIR\hf_pv_smart_management_system.exe"
  Delete "$INSTDIR\*.dll"
  Delete "$INSTDIR\uninstall.exe"
  
  RMDir "$INSTDIR"
SectionEnd