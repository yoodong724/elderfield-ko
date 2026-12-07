@echo off
chcp 65001 >nul
setlocal EnableExtensions DisableDelayedExpansion
cd /d "%~dp0"
set "GAME_DIR=%~dp0.."
set "PATCH_DIR=%~dp0patch_files"
set "BACKUP_DIR=%~dp0backup-build-27122836"

if not exist "%GAME_DIR%\Game.exe" goto wrong_folder
if not exist "%GAME_DIR%\game_messages.csv" goto wrong_folder
if not exist "%GAME_DIR%\data\System.json" goto wrong_folder
if not exist "%GAME_DIR%\js\plugins.js" goto wrong_folder

if exist "%BACKUP_DIR%" if not exist "%BACKUP_DIR%\.ready" (
  echo [오류] 불완전한 Build 27122836 백업 폴더가 있습니다.
  echo elderfield-ko\backup-build-27122836 폴더를 확인해 주세요.
  pause
  exit /b 1
)

call :preflight
if errorlevel 1 goto unsupported_build

for %%F in (
  "game_messages.csv"
  "fonts\NotoSansCJKkr-Regular.otf"
  "js\plugins.js"
  "js\plugins\WTE_OverburdenedDiscardFix.js"
  "js\plugins\DM_InventorySearch.js"
  "js\plugins\WTE_KoreanSearchInput.js"
  "img\titles2\Command_0_ch.png_"
  "img\titles2\Command_1_ch.png_"
  "img\titles2\Command_2_ch.png_"
  "img\titles2\Command_3_ch.png_"
  "img\pictures\CustScene\who_ch.png_"
  "img\pictures\CustScene\are_ch.png_"
  "img\pictures\CustScene\you_ch.png_"
  "img\pictures\Calendar\SeasonofDeath_ch.png_"
  "img\pictures\Calendar\SeasonofRebirth_ch.png_"
  "img\pictures\Calendar\SeasonoftheHarvest_ch.png_"
  "img\pictures\Calendar\SeasonoftheWitch_ch.png_"
  "img\pictures\ControlPrompts\ALLPAD\ExtraControls_ALLPAD_ch.png_"
  "img\pictures\ControlPrompts\ALLPAD\Move_ALLPAD_ch.png_"
  "img\pictures\ControlPrompts\ALLPAD\Turn in Place_ALLPAD_ch.png_"
  "img\pictures\ControlPrompts\PC\ExtraControls_PC_ch.png_"
  "img\pictures\ControlPrompts\PC\Interact_PC_ch.png_"
  "img\pictures\ControlPrompts\PC\Menu_PC_ch.png_"
  "img\pictures\ControlPrompts\PC\Move_PC_ch.png_"
  "img\pictures\ControlPrompts\PC\Sprint_PC_ch.png_"
  "img\pictures\ControlPrompts\PC\Turn in Place_PC_ch.png_"
  "img\pictures\ControlPrompts\PS\Interact_PS_ch.png_"
  "img\pictures\ControlPrompts\PS\Menu_PS_ch.png_"
  "img\pictures\ControlPrompts\PS\Sprint_PS_ch.png_"
  "img\pictures\ControlPrompts\SW\Interact_SW_ch.png_"
  "img\pictures\ControlPrompts\SW\Menu_SW_ch.png_"
  "img\pictures\ControlPrompts\SW\Sprint_SW_ch.png_"
  "img\pictures\ControlPrompts\XBOX\Interact_XBOX_ch.png_"
  "img\pictures\ControlPrompts\XBOX\Menu_XBOX_ch.png_"
  "img\pictures\ControlPrompts\XBOX\Sprint_XBOX_ch.png_"
  "img\pictures\LoadingFarm_ch.png_"
  "img\pictures\LoadingLarge_ch.png_"
  "img\pictures\Luck_Lucky_ch.png_"
  "img\pictures\Luck_Neutral_ch.png_"
  "img\pictures\Luck_Unlucky_ch.png_"
  "img\pictures\Radio\3_ch.png_"
  "img\pictures\Seasons\Banner0_ch.png_"
  "img\pictures\Seasons\Banner1_ch.png_"
  "img\pictures\Seasons\Banner2_ch.png_"
  "img\pictures\Seasons\Banner3_ch.png_"
  "img\pictures\Signs\watch1_ch.png_"
  "img\pictures\Signs\watch2_ch.png_"
  "img\pictures\Signs\watch3_ch.png_"
  "img\pictures\Signs\watch4_ch.png_"
  "img\pictures\Tutorial\combat1_ch.png_"
  "img\pictures\Tutorial\combat7_ch.png_"
  "img\pictures\Tutorial\combat8_ch.png_"
  "img\pictures\Tutorial Images\combat8_ch.png_"
  "img\pictures\UpdatingCrops_ch.png_"
  "img\pictures\hweenDice\TREAT_ch.png_"
  "img\pictures\hweenDice\TRICK_ch.png_"
  "img\pictures\map_ch.png_"
  "img\pictures\relationship bar\decrease_ch.png_"
  "img\pictures\relationship bar\increased_ch.png_"
  "img\system\GameOver_ch.png_"
  "img\titles2\Command_6_ch.png_"
  "js\plugins\VirtualModLoader_UI.js"
) do if not exist "%PATCH_DIR%\%%~F" (
  echo [오류] 패치 파일이 없습니다: %%~F
  pause
  exit /b 1
)
call :verify_payload
if errorlevel 1 goto failed
if exist "%BACKUP_DIR%\.ready" call :verify_backup
if errorlevel 1 goto failed
if not exist "%BACKUP_DIR%\.ready" call :make_backup
if errorlevel 1 goto failed

call :copy_patch
if errorlevel 1 goto rollback

echo 한국어 패치 설치가 완료되었습니다.
pause
exit /b 0

:wrong_folder
echo [오류] elderfield-ko 폴더를 Game.exe가 있는 게임 폴더 안에 넣어 주세요.
pause
exit /b 1

:unsupported_build
echo [오류] 이 패치는 Steam Build 27122836 전용입니다.
echo Steam에서 게임 파일을 최신 상태로 복구한 뒤 다시 시도해 주세요.
pause
exit /b 1

:preflight
call :verify_hash "%GAME_DIR%\js\plugins\WTE_Professions.js" "b3753248ac12feee34eab5aee8f0b2ae0170e2954c6145d7911823414e7a2435" || exit /b 1
if exist "%BACKUP_DIR%\.ready" (
  call :verify_hash "%BACKUP_DIR%\js\plugins\VirtualModLoader_UI.js" "2bb2e5a8e473b1cc1de01002b71f17afea8e260c3d3181b7661f4b810695e8ac" || exit /b 1
) else (
  call :verify_hash "%GAME_DIR%\js\plugins\VirtualModLoader_UI.js" "2bb2e5a8e473b1cc1de01002b71f17afea8e260c3d3181b7661f4b810695e8ac" || exit /b 1
)
call :verify_hash "%GAME_DIR%\data\System.json" "7ca4f742d98165dbf03a6f5a43795ff06da68815cd46b74cfcd627e7612e6817" || exit /b 1
if exist "%BACKUP_DIR%\.ready" (
  call :verify_hash "%BACKUP_DIR%\game_messages.csv" "c4ebb2a1589c68acd20107e24daf07ca0c26a3a76bbe82876f4fe03664efdd3c" || exit /b 1
  call :verify_hash "%BACKUP_DIR%\js\plugins.js" "15230f6489460e6e347bf8840552ef992e07ac0a979bbc96bf371fb467ce33df" || exit /b 1
  call :verify_hash "%BACKUP_DIR%\js\plugins\WTE_OverburdenedDiscardFix.js" "60d4861950a0a09122768ca5b7b5da5bed4e69f99ad5cda48680ba1fcbe36cae" || exit /b 1
  call :verify_hash "%BACKUP_DIR%\js\plugins\DM_InventorySearch.js" "4666e6855e86f2a632fed37b223b13eb694fbf97a8f3a106d1701661b37f3f6d" || exit /b 1
) else (
  call :verify_hash "%GAME_DIR%\game_messages.csv" "c4ebb2a1589c68acd20107e24daf07ca0c26a3a76bbe82876f4fe03664efdd3c" || exit /b 1
  call :verify_hash "%GAME_DIR%\js\plugins.js" "15230f6489460e6e347bf8840552ef992e07ac0a979bbc96bf371fb467ce33df" || exit /b 1
  call :verify_hash "%GAME_DIR%\js\plugins\WTE_OverburdenedDiscardFix.js" "60d4861950a0a09122768ca5b7b5da5bed4e69f99ad5cda48680ba1fcbe36cae" || exit /b 1
  call :verify_hash "%GAME_DIR%\js\plugins\DM_InventorySearch.js" "4666e6855e86f2a632fed37b223b13eb694fbf97a8f3a106d1701661b37f3f6d" || exit /b 1
)
exit /b 0

:verify_hash
setlocal EnableDelayedExpansion
set "ACTUAL_HASH="
for /f "skip=1 tokens=* delims=" %%H in ('certutil -hashfile "%~1" SHA256 2^>nul') do if not defined ACTUAL_HASH set "ACTUAL_HASH=%%H"
set "ACTUAL_HASH=!ACTUAL_HASH: =!"
if /i not "!ACTUAL_HASH!"=="%~2" (endlocal & exit /b 1)
endlocal & exit /b 0

:make_backup
mkdir "%BACKUP_DIR%" >nul 2>nul || exit /b 1
type nul >"%BACKUP_DIR%\absent.txt"
if errorlevel 1 exit /b 1
for %%F in (
  "game_messages.csv"
  "fonts\NotoSansCJKkr-Regular.otf"
  "js\plugins.js"
  "js\plugins\WTE_OverburdenedDiscardFix.js"
  "js\plugins\DM_InventorySearch.js"
  "js\plugins\WTE_KoreanSearchInput.js"
  "img\titles2\Command_0_ch.png_"
  "img\titles2\Command_1_ch.png_"
  "img\titles2\Command_2_ch.png_"
  "img\titles2\Command_3_ch.png_"
  "img\pictures\CustScene\who_ch.png_"
  "img\pictures\CustScene\are_ch.png_"
  "img\pictures\CustScene\you_ch.png_"
  "img\pictures\Calendar\SeasonofDeath_ch.png_"
  "img\pictures\Calendar\SeasonofRebirth_ch.png_"
  "img\pictures\Calendar\SeasonoftheHarvest_ch.png_"
  "img\pictures\Calendar\SeasonoftheWitch_ch.png_"
  "img\pictures\ControlPrompts\ALLPAD\ExtraControls_ALLPAD_ch.png_"
  "img\pictures\ControlPrompts\ALLPAD\Move_ALLPAD_ch.png_"
  "img\pictures\ControlPrompts\ALLPAD\Turn in Place_ALLPAD_ch.png_"
  "img\pictures\ControlPrompts\PC\ExtraControls_PC_ch.png_"
  "img\pictures\ControlPrompts\PC\Interact_PC_ch.png_"
  "img\pictures\ControlPrompts\PC\Menu_PC_ch.png_"
  "img\pictures\ControlPrompts\PC\Move_PC_ch.png_"
  "img\pictures\ControlPrompts\PC\Sprint_PC_ch.png_"
  "img\pictures\ControlPrompts\PC\Turn in Place_PC_ch.png_"
  "img\pictures\ControlPrompts\PS\Interact_PS_ch.png_"
  "img\pictures\ControlPrompts\PS\Menu_PS_ch.png_"
  "img\pictures\ControlPrompts\PS\Sprint_PS_ch.png_"
  "img\pictures\ControlPrompts\SW\Interact_SW_ch.png_"
  "img\pictures\ControlPrompts\SW\Menu_SW_ch.png_"
  "img\pictures\ControlPrompts\SW\Sprint_SW_ch.png_"
  "img\pictures\ControlPrompts\XBOX\Interact_XBOX_ch.png_"
  "img\pictures\ControlPrompts\XBOX\Menu_XBOX_ch.png_"
  "img\pictures\ControlPrompts\XBOX\Sprint_XBOX_ch.png_"
  "img\pictures\LoadingFarm_ch.png_"
  "img\pictures\LoadingLarge_ch.png_"
  "img\pictures\Luck_Lucky_ch.png_"
  "img\pictures\Luck_Neutral_ch.png_"
  "img\pictures\Luck_Unlucky_ch.png_"
  "img\pictures\Radio\3_ch.png_"
  "img\pictures\Seasons\Banner0_ch.png_"
  "img\pictures\Seasons\Banner1_ch.png_"
  "img\pictures\Seasons\Banner2_ch.png_"
  "img\pictures\Seasons\Banner3_ch.png_"
  "img\pictures\Signs\watch1_ch.png_"
  "img\pictures\Signs\watch2_ch.png_"
  "img\pictures\Signs\watch3_ch.png_"
  "img\pictures\Signs\watch4_ch.png_"
  "img\pictures\Tutorial\combat1_ch.png_"
  "img\pictures\Tutorial\combat7_ch.png_"
  "img\pictures\Tutorial\combat8_ch.png_"
  "img\pictures\Tutorial Images\combat8_ch.png_"
  "img\pictures\UpdatingCrops_ch.png_"
  "img\pictures\hweenDice\TREAT_ch.png_"
  "img\pictures\hweenDice\TRICK_ch.png_"
  "img\pictures\map_ch.png_"
  "img\pictures\relationship bar\decrease_ch.png_"
  "img\pictures\relationship bar\increased_ch.png_"
  "img\system\GameOver_ch.png_"
  "img\titles2\Command_6_ch.png_"
  "js\plugins\VirtualModLoader_UI.js"
) do call :backup_one "%%~F" || exit /b 1
call :verify_backup
if errorlevel 1 exit /b 1
type nul >"%BACKUP_DIR%\.ready"
if errorlevel 1 exit /b 1
exit /b 0

:backup_one
for %%D in ("%BACKUP_DIR%\%~1") do if not exist "%%~dpD" mkdir "%%~dpD" >nul 2>nul
if exist "%GAME_DIR%\%~1" (
  copy /y "%GAME_DIR%\%~1" "%BACKUP_DIR%\%~1" >nul || exit /b 1
  fc /b "%GAME_DIR%\%~1" "%BACKUP_DIR%\%~1" >nul || exit /b 1
  call :record_hash "%BACKUP_DIR%\%~1" || exit /b 1
) else (
  >>"%BACKUP_DIR%\absent.txt" echo(%~1
  if errorlevel 1 exit /b 1
)
exit /b 0

:copy_patch
for %%F in (
  "game_messages.csv"
  "fonts\NotoSansCJKkr-Regular.otf"
  "js\plugins.js"
  "js\plugins\WTE_OverburdenedDiscardFix.js"
  "js\plugins\DM_InventorySearch.js"
  "js\plugins\WTE_KoreanSearchInput.js"
  "img\titles2\Command_0_ch.png_"
  "img\titles2\Command_1_ch.png_"
  "img\titles2\Command_2_ch.png_"
  "img\titles2\Command_3_ch.png_"
  "img\pictures\CustScene\who_ch.png_"
  "img\pictures\CustScene\are_ch.png_"
  "img\pictures\CustScene\you_ch.png_"
  "img\pictures\Calendar\SeasonofDeath_ch.png_"
  "img\pictures\Calendar\SeasonofRebirth_ch.png_"
  "img\pictures\Calendar\SeasonoftheHarvest_ch.png_"
  "img\pictures\Calendar\SeasonoftheWitch_ch.png_"
  "img\pictures\ControlPrompts\ALLPAD\ExtraControls_ALLPAD_ch.png_"
  "img\pictures\ControlPrompts\ALLPAD\Move_ALLPAD_ch.png_"
  "img\pictures\ControlPrompts\ALLPAD\Turn in Place_ALLPAD_ch.png_"
  "img\pictures\ControlPrompts\PC\ExtraControls_PC_ch.png_"
  "img\pictures\ControlPrompts\PC\Interact_PC_ch.png_"
  "img\pictures\ControlPrompts\PC\Menu_PC_ch.png_"
  "img\pictures\ControlPrompts\PC\Move_PC_ch.png_"
  "img\pictures\ControlPrompts\PC\Sprint_PC_ch.png_"
  "img\pictures\ControlPrompts\PC\Turn in Place_PC_ch.png_"
  "img\pictures\ControlPrompts\PS\Interact_PS_ch.png_"
  "img\pictures\ControlPrompts\PS\Menu_PS_ch.png_"
  "img\pictures\ControlPrompts\PS\Sprint_PS_ch.png_"
  "img\pictures\ControlPrompts\SW\Interact_SW_ch.png_"
  "img\pictures\ControlPrompts\SW\Menu_SW_ch.png_"
  "img\pictures\ControlPrompts\SW\Sprint_SW_ch.png_"
  "img\pictures\ControlPrompts\XBOX\Interact_XBOX_ch.png_"
  "img\pictures\ControlPrompts\XBOX\Menu_XBOX_ch.png_"
  "img\pictures\ControlPrompts\XBOX\Sprint_XBOX_ch.png_"
  "img\pictures\LoadingFarm_ch.png_"
  "img\pictures\LoadingLarge_ch.png_"
  "img\pictures\Luck_Lucky_ch.png_"
  "img\pictures\Luck_Neutral_ch.png_"
  "img\pictures\Luck_Unlucky_ch.png_"
  "img\pictures\Radio\3_ch.png_"
  "img\pictures\Seasons\Banner0_ch.png_"
  "img\pictures\Seasons\Banner1_ch.png_"
  "img\pictures\Seasons\Banner2_ch.png_"
  "img\pictures\Seasons\Banner3_ch.png_"
  "img\pictures\Signs\watch1_ch.png_"
  "img\pictures\Signs\watch2_ch.png_"
  "img\pictures\Signs\watch3_ch.png_"
  "img\pictures\Signs\watch4_ch.png_"
  "img\pictures\Tutorial\combat1_ch.png_"
  "img\pictures\Tutorial\combat7_ch.png_"
  "img\pictures\Tutorial\combat8_ch.png_"
  "img\pictures\Tutorial Images\combat8_ch.png_"
  "img\pictures\UpdatingCrops_ch.png_"
  "img\pictures\hweenDice\TREAT_ch.png_"
  "img\pictures\hweenDice\TRICK_ch.png_"
  "img\pictures\map_ch.png_"
  "img\pictures\relationship bar\decrease_ch.png_"
  "img\pictures\relationship bar\increased_ch.png_"
  "img\system\GameOver_ch.png_"
  "img\titles2\Command_6_ch.png_"
  "js\plugins\VirtualModLoader_UI.js"
) do call :copy_one "%%~F" || exit /b 1
exit /b 0

:copy_one
for %%D in ("%GAME_DIR%\%~1") do if not exist "%%~dpD" mkdir "%%~dpD" >nul 2>nul
copy /y "%PATCH_DIR%\%~1" "%GAME_DIR%\%~1" >nul || exit /b 1
fc /b "%PATCH_DIR%\%~1" "%GAME_DIR%\%~1" >nul || exit /b 1
exit /b 0

:rollback
echo [오류] 설치에 실패하여 원본을 복원합니다.
call "%~dp0restore.cmd" /quiet
:failed
pause
exit /b 1

:verify_payload
call :verify_hash "%PATCH_DIR%\fonts\NotoSansCJKkr-Regular.otf" "6bcb2a0703aa137e874fc2dffa85f6c21ba9a67fa329e81b8c801663af7e992a" || exit /b 1
call :verify_hash "%PATCH_DIR%\fonts\NotoSansCJKkr-Regular.otf.LICENSE.txt" "6a73f9541c2de74158c0e7cf6b0a58ef774f5a780bf191f2d7ec9cc53efe2bf2" || exit /b 1
call :verify_hash "%PATCH_DIR%\game_messages.csv" "977adc906c7884baa0cea24c19c77b3e75cafea85ac5f2ddcede18b240872395" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Calendar\SeasonofDeath_ch.png_" "4322d4e6fc2524c02166b422ecb82f25cfe282ad2c1b120cb085ae4b34ecb536" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Calendar\SeasonofRebirth_ch.png_" "66e8fa02bcca795e2ec010ab11e880e9d97ea0eb30ecdf6cda1bd1eab447e2bb" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Calendar\SeasonoftheHarvest_ch.png_" "71f6d0bf84d3ef6ba0c5669ee1c97e335aa99d3c59556132ed93c34446f683c0" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Calendar\SeasonoftheWitch_ch.png_" "daf02c5bedafb5f6ea588ac882b8e8d4afb1a5c7701fea605498fe496fc8831b" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\ALLPAD\ExtraControls_ALLPAD_ch.png_" "563b22b971f5abe457922f9e4f3f2bfdb08254101f66759b091fb53129964d34" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\ALLPAD\Move_ALLPAD_ch.png_" "affaeba51e3e60e7d47f848e668c0e1e92db7b82efbd054a1a91ea7ec5296057" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\ALLPAD\Turn in Place_ALLPAD_ch.png_" "4cc754f6a6b8e0f8eb5cf82a469c3bafcd7dc13961615f4fc1431c381f6b5924" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\PC\ExtraControls_PC_ch.png_" "eb66963d79c8267ec98959f376daa9eca08c5c9e99f550374d453be0212b9b31" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\PC\Interact_PC_ch.png_" "ccefc0a2b06211b2187ce0abd26c76b8cc82cddc10565d474e6649daa81e1cdb" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\PC\Menu_PC_ch.png_" "1d3de4870396b6116d8d7406289b3b432e4420ae8ca142add4f6b4376253fe66" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\PC\Move_PC_ch.png_" "7d8dfc92551b132d434cb1ca03011654aa97abc700475d8d3c77198def671981" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\PC\Sprint_PC_ch.png_" "7070e8136f6e04c06a1533ce615dcf44519637b2b2c3f00ec77a5c06892304ba" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\PC\Turn in Place_PC_ch.png_" "3306ca307e8c010bef297d90821ce054521999095581018bac4ed0c945c7215d" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\PS\Interact_PS_ch.png_" "c29aaf3ff2cee89449a3da7083856400e1f7e6bf749cacd97dccd9f511d337cc" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\PS\Menu_PS_ch.png_" "663dc117f292b0b329dd1b0a8a73a66ecc559d653efd6d3fd2836b7ec1d6904d" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\PS\Sprint_PS_ch.png_" "4165077e5f787e0811394d961d17968ce99b1787c6125ed4f1274fc461c38e49" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\SW\Interact_SW_ch.png_" "264153f426acf348e241250e55052a07712fc7440e7fc2dfb9ad5f858eec3c9f" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\SW\Menu_SW_ch.png_" "9bf36174f858814d44a8982d216ecf0bd5879f45bded222a3d3826df608cabce" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\SW\Sprint_SW_ch.png_" "b27b24d57cbb7cb6e1177aea1846d6784eb942c160fe76bfdba0dd93d9dab4ff" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\XBOX\Interact_XBOX_ch.png_" "5212fc182ed18bf5cf56ec74f7b3fff2283e289eac6e2a02fdc12a2eeb060ca3" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\XBOX\Menu_XBOX_ch.png_" "83233baa91d97c0c7dd8b6a738afd9e65d0568f1c170f0baf824861af96498c1" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\XBOX\Sprint_XBOX_ch.png_" "6c8c91a2d6f411adc175fe5270d279aae2023248f438d8e44239d323d098d667" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\CustScene\are_ch.png_" "3a0baffcc77c4d99df9aac223cfb6ef539cbd859b33cf9fc39d16cc1a8006f00" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\CustScene\who_ch.png_" "0725a7f27c6af2875d93a0742c2833dcf7978ccd5ef9ed790f17d85ab24ef044" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\CustScene\you_ch.png_" "021fd68a9b93ed8c1f6143cf96db6ae69263db52eb30e0c3ce56415953333dfa" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\LoadingFarm_ch.png_" "aa4ed92509fefbfc797e24b324980524d2a43b68e97d63e31be63c8434b7d190" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\LoadingLarge_ch.png_" "6232c97c36222ed6bfe36e5eab94ae840a108f8986e3bbee00be6e4ec509eeb5" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Luck_Lucky_ch.png_" "e21f46c9cb51076af849e1b10dec628e69eae3ae132249e9ac09a7a18b399a76" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Luck_Neutral_ch.png_" "34d80fd5ec47d738e276458f35f8ee130b212713c89ba88e01f10ab83f3b8280" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Luck_Unlucky_ch.png_" "6cc7240c27371ca598f66a0d7a434fe170f3357a151ba54767e14288341e7580" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Radio\3_ch.png_" "d5e88ab6fa09f2fb96689ecaec3467588527799431eb5eb2ddfee5b050097e87" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Seasons\Banner0_ch.png_" "77702c8d97faff64e0a6918d4d7f2a4d2132829780b5e58b845ac300f4e6cfda" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Seasons\Banner1_ch.png_" "1b7db8f66b364cf3255642624c57a463695d4999b70cba05ee854649014f9ce9" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Seasons\Banner2_ch.png_" "75d26d99368f007fb50a9fee1bfb99d537924b343300412cf7958bba80c65e82" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Seasons\Banner3_ch.png_" "500d4f5f6bd012f5a21ec8381659ef104cd7a54141c47a99f791c8de5aff92f8" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Signs\watch1_ch.png_" "dde9aada082e261deeb13f471f6d65a5d2b85d17ffd3ecbf14ca3c8c19380b98" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Signs\watch2_ch.png_" "2a8068ffb74db72669aefaae213d13df697a1253e9d369bda90dc95171851fb3" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Signs\watch3_ch.png_" "ceb3db14d6b191fd5885dbd9bef56f5f873d5f8e198735971c4c455e33419599" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Signs\watch4_ch.png_" "599a61db9a38dd71b6054bc6ccdaf96502109e5b3360576122ba5b5359f60ab4" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Tutorial Images\combat8_ch.png_" "29aefc037db67a356c57bf69a202b8bd080b971d14fcef4dc759137f9f3cc564" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Tutorial\combat1_ch.png_" "0303e5e39b413cfe1c39652cb4a8214d0de7f1eeb33a180672cd49042c30d693" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Tutorial\combat7_ch.png_" "260cb87e4f69482625ddd1092a75d69f3e2286d51df30eca8f28d05760220d1c" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Tutorial\combat8_ch.png_" "29aefc037db67a356c57bf69a202b8bd080b971d14fcef4dc759137f9f3cc564" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\UpdatingCrops_ch.png_" "755b9f9162bba35c4de5d64ec1568038e8b32297e69d5db9ad674065dfcec180" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\hweenDice\TREAT_ch.png_" "85b13c2f0ebf3dd2b85980afc198d97c2917b71af37b0c5ed025b1cba33c2034" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\hweenDice\TRICK_ch.png_" "32c908b89aa4fc49a3c21c30c3f0f9cbfa6b09d5d32d0f78304bb5a6c77bc51c" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\map_ch.png_" "596661614a6fe5ec76851a4e59b5ef0ad05dfde6392d6b8cdce1995c33c78f49" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\relationship bar\decrease_ch.png_" "e4e3cb54ee3ab48d7c297b5d6230fdb27ff3484f52eef7e77deb81de2a88d61d" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\relationship bar\increased_ch.png_" "d2c18cce1d5c659f87eb406ec041104191f28d2aad88e3ce5a73309adcd54470" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\system\GameOver_ch.png_" "17bc8a16fabfb7644ce807bb30acd5700eb31a254424bf33c464b2fc091417b7" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\titles2\Command_0_ch.png_" "ee0608faafb38d66d69019df99828bc460913162bf32c199cf0f0a03d3df80b0" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\titles2\Command_1_ch.png_" "6e5361d79a1f6d75789715b7293becad70689c871b5d7e70dcb984682f5a50a1" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\titles2\Command_2_ch.png_" "4fb8817e99a5a774e60a69084a30a3f81b01e309afc2776c4193f35afc436979" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\titles2\Command_3_ch.png_" "33223efc72725a8cc2c4ec64a223204d91b2e7ca3f8246eae1e9809f44555802" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\titles2\Command_6_ch.png_" "51cf9bf18ab59930bc8fe183a811a7eb0006048d6aa6dc332b413ebaa26a4145" || exit /b 1
call :verify_hash "%PATCH_DIR%\js\plugins.js" "eb4c95822ba2717e44e7e5371647f6f07efe2f0b3b6dc4282cf0b3c9b9b9a2eb" || exit /b 1
call :verify_hash "%PATCH_DIR%\js\plugins\DM_InventorySearch.js" "b6e0b41577f04dac72bd02648e89c969fce4bbb306120b7ca2e337970962753f" || exit /b 1
call :verify_hash "%PATCH_DIR%\js\plugins\VirtualModLoader_UI.js" "af786d4e71e9faf89e36ef41232a55cbd65d76382f1692da5acc643d4b01f09e" || exit /b 1
call :verify_hash "%PATCH_DIR%\js\plugins\WTE_KoreanSearchInput.js" "61eec3e2c9878e8797245e795ce8e369326dbfc26190ba054df2f5259a218878" || exit /b 1
call :verify_hash "%PATCH_DIR%\js\plugins\WTE_OverburdenedDiscardFix.js" "e0916698bc4782fbe7d531a9daa9b3eca50c0109ad5bf1b7ebcfeb3cfd6661ba" || exit /b 1
call :verify_hash "%PATCH_DIR%\manifest.json" "06611ecf2a44957c60487c24e3df55bd6378d609b36b926186c5bac2f86e38f1" || exit /b 1
exit /b 0

:record_hash
setlocal EnableDelayedExpansion
set "ACTUAL_HASH="
for /f "skip=1 tokens=* delims=" %%H in ('certutil -hashfile "%~1" SHA256 2^>nul') do if not defined ACTUAL_HASH set "ACTUAL_HASH=%%H"
set "ACTUAL_HASH=!ACTUAL_HASH: =!"
if "!ACTUAL_HASH:~63,1!"=="" (endlocal & exit /b 1)
if not "!ACTUAL_HASH:~64,1!"=="" (endlocal & exit /b 1)
>"%~1.sha256" echo !ACTUAL_HASH!
if errorlevel 1 (endlocal & exit /b 1)
endlocal & exit /b 0

:verify_backup
if not exist "%BACKUP_DIR%\absent.txt" exit /b 1
for %%F in (
  "game_messages.csv"
  "fonts\NotoSansCJKkr-Regular.otf"
  "js\plugins.js"
  "js\plugins\WTE_OverburdenedDiscardFix.js"
  "js\plugins\DM_InventorySearch.js"
  "js\plugins\WTE_KoreanSearchInput.js"
  "img\titles2\Command_0_ch.png_"
  "img\titles2\Command_1_ch.png_"
  "img\titles2\Command_2_ch.png_"
  "img\titles2\Command_3_ch.png_"
  "img\pictures\CustScene\who_ch.png_"
  "img\pictures\CustScene\are_ch.png_"
  "img\pictures\CustScene\you_ch.png_"
  "img\pictures\Calendar\SeasonofDeath_ch.png_"
  "img\pictures\Calendar\SeasonofRebirth_ch.png_"
  "img\pictures\Calendar\SeasonoftheHarvest_ch.png_"
  "img\pictures\Calendar\SeasonoftheWitch_ch.png_"
  "img\pictures\ControlPrompts\ALLPAD\ExtraControls_ALLPAD_ch.png_"
  "img\pictures\ControlPrompts\ALLPAD\Move_ALLPAD_ch.png_"
  "img\pictures\ControlPrompts\ALLPAD\Turn in Place_ALLPAD_ch.png_"
  "img\pictures\ControlPrompts\PC\ExtraControls_PC_ch.png_"
  "img\pictures\ControlPrompts\PC\Interact_PC_ch.png_"
  "img\pictures\ControlPrompts\PC\Menu_PC_ch.png_"
  "img\pictures\ControlPrompts\PC\Move_PC_ch.png_"
  "img\pictures\ControlPrompts\PC\Sprint_PC_ch.png_"
  "img\pictures\ControlPrompts\PC\Turn in Place_PC_ch.png_"
  "img\pictures\ControlPrompts\PS\Interact_PS_ch.png_"
  "img\pictures\ControlPrompts\PS\Menu_PS_ch.png_"
  "img\pictures\ControlPrompts\PS\Sprint_PS_ch.png_"
  "img\pictures\ControlPrompts\SW\Interact_SW_ch.png_"
  "img\pictures\ControlPrompts\SW\Menu_SW_ch.png_"
  "img\pictures\ControlPrompts\SW\Sprint_SW_ch.png_"
  "img\pictures\ControlPrompts\XBOX\Interact_XBOX_ch.png_"
  "img\pictures\ControlPrompts\XBOX\Menu_XBOX_ch.png_"
  "img\pictures\ControlPrompts\XBOX\Sprint_XBOX_ch.png_"
  "img\pictures\LoadingFarm_ch.png_"
  "img\pictures\LoadingLarge_ch.png_"
  "img\pictures\Luck_Lucky_ch.png_"
  "img\pictures\Luck_Neutral_ch.png_"
  "img\pictures\Luck_Unlucky_ch.png_"
  "img\pictures\Radio\3_ch.png_"
  "img\pictures\Seasons\Banner0_ch.png_"
  "img\pictures\Seasons\Banner1_ch.png_"
  "img\pictures\Seasons\Banner2_ch.png_"
  "img\pictures\Seasons\Banner3_ch.png_"
  "img\pictures\Signs\watch1_ch.png_"
  "img\pictures\Signs\watch2_ch.png_"
  "img\pictures\Signs\watch3_ch.png_"
  "img\pictures\Signs\watch4_ch.png_"
  "img\pictures\Tutorial\combat1_ch.png_"
  "img\pictures\Tutorial\combat7_ch.png_"
  "img\pictures\Tutorial\combat8_ch.png_"
  "img\pictures\Tutorial Images\combat8_ch.png_"
  "img\pictures\UpdatingCrops_ch.png_"
  "img\pictures\hweenDice\TREAT_ch.png_"
  "img\pictures\hweenDice\TRICK_ch.png_"
  "img\pictures\map_ch.png_"
  "img\pictures\relationship bar\decrease_ch.png_"
  "img\pictures\relationship bar\increased_ch.png_"
  "img\system\GameOver_ch.png_"
  "img\titles2\Command_6_ch.png_"
  "js\plugins\VirtualModLoader_UI.js"
) do call :verify_backup_one "%%~F" || exit /b 1
exit /b 0

:verify_backup_one
findstr /x /l /c:"%~1" "%BACKUP_DIR%\absent.txt" >nul
if errorlevel 2 exit /b 1
if not errorlevel 1 (
  if exist "%BACKUP_DIR%\%~1" exit /b 1
  if exist "%BACKUP_DIR%\%~1.sha256" exit /b 1
  exit /b 0
)
if not exist "%BACKUP_DIR%\%~1.sha256" exit /b 1
set "EXPECTED_HASH="
set /p EXPECTED_HASH=<"%BACKUP_DIR%\%~1.sha256" || exit /b 1
call :verify_hash "%BACKUP_DIR%\%~1" "%EXPECTED_HASH%" || exit /b 1
exit /b 0
