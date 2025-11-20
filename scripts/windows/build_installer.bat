@echo off
echo 正在构建Flutter应用...
flutter build windows --release
echo 正在生成安装包...
"C:\Program Files (x86)\NSIS\makensis.exe" "%~dp0installer.nsi"
echo 构建完成！安装包位于 release\windows 目录。
pause