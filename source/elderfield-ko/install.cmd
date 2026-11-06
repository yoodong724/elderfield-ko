@echo off
chcp 65001 >nul
setlocal EnableExtensions DisableDelayedExpansion
cd /d "%~dp0"
set "GAME_DIR=%~dp0.."
set "PATCH_DIR=%~dp0patch_files"
set "BACKUP_DIR=%~dp0backup-build-26476930"

if not exist "%GAME_DIR%\Game.exe" goto wrong_folder
if not exist "%GAME_DIR%\game_messages.csv" goto wrong_folder
if not exist "%GAME_DIR%\data\System.json" goto wrong_folder
if not exist "%GAME_DIR%\js\plugins.js" goto wrong_folder

if exist "%BACKUP_DIR%" if not exist "%BACKUP_DIR%\.ready" (
  echo [오류] 불완전한 Build 26476930 백업 폴더가 있습니다.
  echo elderfield-ko\backup-build-26476930 폴더를 확인해 주세요.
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
echo [오류] 이 패치는 Steam Build 26476930 전용입니다.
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
call :verify_hash "%GAME_DIR%\data\System.json" "595b1aab710a8cd3037caf647fcf15892c2a0de67016528ea4ad7e3255be9153" || exit /b 1
if exist "%BACKUP_DIR%\.ready" (
  call :verify_hash "%BACKUP_DIR%\game_messages.csv" "c4ebb2a1589c68acd20107e24daf07ca0c26a3a76bbe82876f4fe03664efdd3c" || exit /b 1
  call :verify_hash "%BACKUP_DIR%\js\plugins.js" "1b7b4e9409e9e5797b61abb60171677981f77eba39531141dcf5600aac50d150" || exit /b 1
  call :verify_hash "%BACKUP_DIR%\js\plugins\WTE_OverburdenedDiscardFix.js" "60d4861950a0a09122768ca5b7b5da5bed4e69f99ad5cda48680ba1fcbe36cae" || exit /b 1
  call :verify_hash "%BACKUP_DIR%\js\plugins\DM_InventorySearch.js" "4666e6855e86f2a632fed37b223b13eb694fbf97a8f3a106d1701661b37f3f6d" || exit /b 1
) else (
  call :verify_hash "%GAME_DIR%\game_messages.csv" "c4ebb2a1589c68acd20107e24daf07ca0c26a3a76bbe82876f4fe03664efdd3c" || exit /b 1
  call :verify_hash "%GAME_DIR%\js\plugins.js" "1b7b4e9409e9e5797b61abb60171677981f77eba39531141dcf5600aac50d150" || exit /b 1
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
call :verify_hash "%PATCH_DIR%\game_messages.csv" "4806127f6bfde49797320932c1b9b077d2eca047358277643008e88b21e6fc0f" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Calendar\SeasonofDeath_ch.png_" "18594663c547b07e29789a771aa5c05558131eb384147619f88f8e779748baaf" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Calendar\SeasonofRebirth_ch.png_" "669100e84f57787492f2ebb86bad605bdf6cac4c8ee63c309837a909c73df5f3" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Calendar\SeasonoftheHarvest_ch.png_" "e37cf4ac741112b9b942bd4f8bf0a4ebe2683fbde489f642abbef6ab56b4bace" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Calendar\SeasonoftheWitch_ch.png_" "181ebee8d3e14231efd06d9d270cee68c560650ee440666d3283662ed48c50bb" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\ALLPAD\ExtraControls_ALLPAD_ch.png_" "b5a5fc4e28049dc5f119a3b26cacda8acb54c0ceee719dbda7e8e6927dd307b0" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\ALLPAD\Move_ALLPAD_ch.png_" "5c4ed6dfe52aa218a494798a40d88ead089fc657aa4e148b3739f5cc539a7bc8" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\ALLPAD\Turn in Place_ALLPAD_ch.png_" "f4bea9d0048fee411396724226899821d4a9393d382ed3fb9f116fc1c6b79cad" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\PC\ExtraControls_PC_ch.png_" "45e703d8b99d5d2412d3f7782f332206eee79c0181672f6499e3a8827e5af5b0" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\PC\Interact_PC_ch.png_" "4116133046b98f6e4e069ea7746a39f79bf67b79912122dd7bab622a16d6fad7" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\PC\Menu_PC_ch.png_" "fdc76a2a2b0ae751fd04009ce9afd64eb6c25881577248ff718443603f34e636" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\PC\Move_PC_ch.png_" "e2c84e1ce410ba721222fe4b252995a7d904e5053995b601cf9bc2b6a81912e3" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\PC\Sprint_PC_ch.png_" "dcf67eba654ab912e2add9faf58b9d1c897554338c39de8e9c0f93cad2650104" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\PC\Turn in Place_PC_ch.png_" "3aefad85ecd7aedaa527898302b659d01bbc48b37c30ac121a25480a97508792" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\PS\Interact_PS_ch.png_" "a5de6c6a5472d92399ca86d71748cb40ee8f8f9fe9335cc9c90184a39dea7586" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\PS\Menu_PS_ch.png_" "c9b6a48f64346aa55950eb7c7dec499556a37695821f6f3e21a687a38201dfb5" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\PS\Sprint_PS_ch.png_" "9cdd1b784d5c539e96392d906c6821a30c8b3ba4944634b22122cbc21a81c1fa" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\SW\Interact_SW_ch.png_" "deb7bebafc83e5f3f917e8b718a2b0e2d5e84dac00d09b12edf81a2c7cff99d8" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\SW\Menu_SW_ch.png_" "df91741e8c7d3802bb374b0b266b34b3a5c187a486d94b0694372c4bd60d3073" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\SW\Sprint_SW_ch.png_" "aab6da4571cba603a450c99e35ed333e71b7eec170038425ed440ea76fe654d1" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\XBOX\Interact_XBOX_ch.png_" "efd992c6ca99eb2ae84bf10f6cfebf81738775c6ef54fd655ef9f8094ce76e23" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\XBOX\Menu_XBOX_ch.png_" "0bc9c92c40c4e387f787c55a61ee67121e894c9c1ad98a4d0c3acec107564fde" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\XBOX\Sprint_XBOX_ch.png_" "a0a29eabda644e297a4afdcd4e0c209e17fce3588d0aef5de89a8c8655dfe588" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\CustScene\are_ch.png_" "a10ff278b51e117a7f5ef4b897168af6e44e9ddc38dc502225b842020cebbe1d" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\CustScene\who_ch.png_" "b24ec4cea448473d062e028ae883ee9ba3b812a1fcd48ffb277ba2215ffe7f62" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\CustScene\you_ch.png_" "9976485a3053a6d5d27acceca31f85b4b19bd205dc0e0dddca0503c1f8d84267" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\LoadingFarm_ch.png_" "e5b8b4c4639565899476a2b7ee05137fa0fabeb697534616a0ceb41fb54ebfda" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\LoadingLarge_ch.png_" "9a9be064eb2b90e816bca7baa0a1d88204d499c3dfab267c2f868d17ed44faa9" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Luck_Lucky_ch.png_" "f1c1ea87d06c8652415fc7b0faf55a474d3b077f0b590e2e46722d5c65e391de" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Luck_Neutral_ch.png_" "67791fcce9fececb44367490d447c939f3070f89720ee7ef45806ed777b5e9a5" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Luck_Unlucky_ch.png_" "2b7d2ce73dbeea08abb0d45d38d52a2a23ab8007d4a7be0ad04b3122fbd91f72" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Radio\3_ch.png_" "c56e1d45426e8a07e666b125d75cada65e33bf9c734469ff0023f37498c37740" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Seasons\Banner0_ch.png_" "219cf00c8566d9820c11624d6bb706255647654a73facba6d4f299bfc0ab7926" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Seasons\Banner1_ch.png_" "10456fb23890b4aa0f108e922adb52539d34dc38fce95c2f27c6e1f1896c8117" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Seasons\Banner2_ch.png_" "fd2cf12c77b47d2f20f7e5dfe450295d4850dd6ffbd9cb5e38a1236462cbda7d" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Seasons\Banner3_ch.png_" "e5244ec592e7f745194012b902d42a33bbc3c01f9ba6b6da2bdb38e73841d203" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Signs\watch1_ch.png_" "39f9639dc88690d436c47dceaa14f740143ecc974d88d7db7f8c994ff1ed9c00" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Signs\watch2_ch.png_" "0db95fc66a93d5072bd986bdf48fcf1a496955e64c73428afc051c67422f34d2" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Signs\watch3_ch.png_" "e3c67503df6e2cd4db1b1fb49d7e67c11c664bb7aeeca6b3e95b68c04df66a52" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Signs\watch4_ch.png_" "62dd6e5efea1019a3c3fe5d6cba75e447b6204d7b013b68abf591822b5c12b03" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Tutorial Images\combat8_ch.png_" "430698fc689a61328b04362585ab43692c8aaf315ff85fae7ae7c2244840076b" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Tutorial\combat1_ch.png_" "2a39082c00929a553f624748058e4dddf39da065242a349a8618287c724110f4" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Tutorial\combat7_ch.png_" "826aa62c93996933907556f241a3c54588cfbd8592aa21cf5ed8412306fadfe3" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Tutorial\combat8_ch.png_" "430698fc689a61328b04362585ab43692c8aaf315ff85fae7ae7c2244840076b" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\UpdatingCrops_ch.png_" "bacb3e2461315d33a3aceabf41804b6bb573eab85799a7fc93ecd324391ab9a2" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\hweenDice\TREAT_ch.png_" "a00b0fced9d5e3b8bc73f7d5391d3c88c4e156638b13bde3e6f529cbe1ad2f42" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\hweenDice\TRICK_ch.png_" "5ed69aa92c2184c6d75157cc61886f5bdf7889ec46df7164e9ac2b3e7bcaef4c" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\map_ch.png_" "dbb989b2a031a9b66487147bf21f6bf1ba7ebd00aa40a0e91b142b5e0c42b415" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\relationship bar\decrease_ch.png_" "11e0883e55b844e5e1928dcc30f853a4c3211b7da0bd9c6de22066b35637f462" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\relationship bar\increased_ch.png_" "0b3692698b13ae8546768baf12e894ab6fd010723a621feac32ea3bafd0fbe44" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\system\GameOver_ch.png_" "8f8333bf666f4862f25bb28487e944905718f7ee7e2dc09d46319947581a3c66" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\titles2\Command_0_ch.png_" "60c2ddbdbccf47e91985eafe49cc78aedb4619363e16bd506bdbb32f59ef2c96" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\titles2\Command_1_ch.png_" "6e87f387070ef8f697f5e0e144b1ca2dd8437305cdfd93174f6fe44b942afe86" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\titles2\Command_2_ch.png_" "71df3a355f4b018979a18617ec0050fa47d8c93c57db02847b86b9a05bdf9c9c" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\titles2\Command_3_ch.png_" "14568bf03d37f3601d280f13484834ecc2993ce0a269d47663cffc3aa0c960fc" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\titles2\Command_6_ch.png_" "8f8ca37b4fdac801e3c089bd920a40488038cad5c65abc85b7f63699cff2fd07" || exit /b 1
call :verify_hash "%PATCH_DIR%\js\plugins.js" "265d9f3dafa2b23f65762e373380631bbec57522c796138c3ab1da1fb1f84ada" || exit /b 1
call :verify_hash "%PATCH_DIR%\js\plugins\DM_InventorySearch.js" "b6e0b41577f04dac72bd02648e89c969fce4bbb306120b7ca2e337970962753f" || exit /b 1
call :verify_hash "%PATCH_DIR%\js\plugins\VirtualModLoader_UI.js" "af786d4e71e9faf89e36ef41232a55cbd65d76382f1692da5acc643d4b01f09e" || exit /b 1
call :verify_hash "%PATCH_DIR%\js\plugins\WTE_KoreanSearchInput.js" "61eec3e2c9878e8797245e795ce8e369326dbfc26190ba054df2f5259a218878" || exit /b 1
call :verify_hash "%PATCH_DIR%\js\plugins\WTE_OverburdenedDiscardFix.js" "e0916698bc4782fbe7d531a9daa9b3eca50c0109ad5bf1b7ebcfeb3cfd6661ba" || exit /b 1
call :verify_hash "%PATCH_DIR%\manifest.json" "cf23eacd44082f5e17b858204f199aba3d55aa0b8b2113859febbbfc057868f7" || exit /b 1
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
