@echo off
chcp 65001 >nul
setlocal EnableExtensions DisableDelayedExpansion
cd /d "%~dp0"
set "GAME_DIR=%~dp0.."
set "PATCH_DIR=%~dp0patch_files"
set "BACKUP_DIR=%~dp0backup-build-26440372"

if not exist "%GAME_DIR%\Game.exe" goto wrong_folder
if not exist "%GAME_DIR%\game_messages.csv" goto wrong_folder
if not exist "%GAME_DIR%\data\System.json" goto wrong_folder
if not exist "%GAME_DIR%\js\plugins.js" goto wrong_folder

if exist "%BACKUP_DIR%" if not exist "%BACKUP_DIR%\.ready" (
  echo [오류] 불완전한 Build 26440372 백업 폴더가 있습니다.
  echo elderfield-ko\backup-build-26440372 폴더를 확인해 주세요.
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
echo [오류] 이 패치는 Steam Build 26440372 전용입니다.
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
call :verify_hash "%GAME_DIR%\data\System.json" "d31ed7f86b69be12d610dab38e0bd4198054569567727c88248eca1fc46940cf" || exit /b 1
if exist "%BACKUP_DIR%\.ready" (
  call :verify_hash "%BACKUP_DIR%\game_messages.csv" "c4ebb2a1589c68acd20107e24daf07ca0c26a3a76bbe82876f4fe03664efdd3c" || exit /b 1
  call :verify_hash "%BACKUP_DIR%\js\plugins.js" "5489cb120fdfc7906c2b2b8aafc39d04f5662bf35a03efb48b2dd2de9bbb7b25" || exit /b 1
  call :verify_hash "%BACKUP_DIR%\js\plugins\WTE_OverburdenedDiscardFix.js" "60d4861950a0a09122768ca5b7b5da5bed4e69f99ad5cda48680ba1fcbe36cae" || exit /b 1
  call :verify_hash "%BACKUP_DIR%\js\plugins\DM_InventorySearch.js" "4666e6855e86f2a632fed37b223b13eb694fbf97a8f3a106d1701661b37f3f6d" || exit /b 1
) else (
  call :verify_hash "%GAME_DIR%\game_messages.csv" "c4ebb2a1589c68acd20107e24daf07ca0c26a3a76bbe82876f4fe03664efdd3c" || exit /b 1
  call :verify_hash "%GAME_DIR%\js\plugins.js" "5489cb120fdfc7906c2b2b8aafc39d04f5662bf35a03efb48b2dd2de9bbb7b25" || exit /b 1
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
call :verify_hash "%PATCH_DIR%\img\pictures\Calendar\SeasonofDeath_ch.png_" "295aa54b6f465942cd00d33a8dc74562c4c9e38aa920f49e133592805e812290" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Calendar\SeasonofRebirth_ch.png_" "bd1824723c15ad3b146f4f9c36477174ebdc374cb56b94d71099f5c0940e4f5e" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Calendar\SeasonoftheHarvest_ch.png_" "a4732148fc46cfb32e6516171c88d9a68ef44c248391a86f6aed7c19fdd126bd" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Calendar\SeasonoftheWitch_ch.png_" "7d5a8c4c4730a41f2965fdf5db747b5511647406529543a022e73e789ae18bb3" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\ALLPAD\ExtraControls_ALLPAD_ch.png_" "33e563716e50722badfcbdf08b310ce0b88253d59f6ebbcc7073a505a36adf1e" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\ALLPAD\Move_ALLPAD_ch.png_" "b841bc3090ce9cdd98e95830d508175b2edefe8777c14cc4ea969bd00fa36dac" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\ALLPAD\Turn in Place_ALLPAD_ch.png_" "afdb6d718fff8702bd5ae2826a3580bcd34c710150698b4309cdbe107f2c6e00" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\PC\ExtraControls_PC_ch.png_" "db82b0008ae6cdae7d12e7ff0be64d4b744492001fc8bfc1f1dcde14bdd6d0fc" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\PC\Interact_PC_ch.png_" "78a646152c5c1dcde59ca1a47e65a9f588b826642501f8e389147bdb4a0d3e19" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\PC\Menu_PC_ch.png_" "0abda96e62078f5ef632c78053c9b742d584237a24947ac5be23e5ec81d983de" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\PC\Move_PC_ch.png_" "8e26de8ba5f2d6991ea12c87acea11706dd97ce856f79e0348df82b04545d7ad" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\PC\Sprint_PC_ch.png_" "533d38b30622f8144fe3a535d478fc56b9db0880c7e6677efc51a766a894c5a5" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\PC\Turn in Place_PC_ch.png_" "e5fa9954bb714a205bac657f65714b4f181067c51b11262c0095219090ea3602" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\PS\Interact_PS_ch.png_" "e01143c73b41a76d8b08b821e68e52a6fff59238b67eface257cf33372c88f90" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\PS\Menu_PS_ch.png_" "4f897a11aa6d1dbd9701faf6cff153e62640277cad1b8541ca0916ce9e00fda5" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\PS\Sprint_PS_ch.png_" "0b67623222607c3234db806db7f0b136785fea15e5491fe40024ebdf34a44d5a" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\SW\Interact_SW_ch.png_" "4542bc1aa598052874f6cbc14280cf042115ab430538fe8cd239a3dcc94578c7" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\SW\Menu_SW_ch.png_" "8daa4cf09d9f32a0264a26575ff6ee8729a5f09cb7f2e0e605ddac357f4433ee" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\SW\Sprint_SW_ch.png_" "cda7f4de31144b77066e1547bd8ecb994383ca0c84dfc049e90a8c7b63c0856d" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\XBOX\Interact_XBOX_ch.png_" "d1b1d33a0cc81418671c16a90f54cae8ef305c08dd2b27c70f71b6d7e5e7a07c" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\XBOX\Menu_XBOX_ch.png_" "cab25e29b2ea5b515e2f954dee5fb8f94cd1b307ca1bba2c28e66f5e8f386bbd" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\ControlPrompts\XBOX\Sprint_XBOX_ch.png_" "b1cc062765d208a082ce7d4c2a9c3fa5e2e22eeab11b1f39b39db64a5335507c" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\CustScene\are_ch.png_" "0e09a73b6a4b47f995db00c8f1fa52e0a3a02b09011724b13a4cacaf151276b3" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\CustScene\who_ch.png_" "0f99731d35f6034b999dd04c14b91b336f6d76c39791929280f918870e132a8f" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\CustScene\you_ch.png_" "1d96eaf7d6b5ad00cd8b0360c0eb884df7d3960509070be73ce31a42aece04af" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\LoadingFarm_ch.png_" "070267e6c30a48774a8a95422b7f2c938aa515c7c7f2e91da1b4bc857eada823" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\LoadingLarge_ch.png_" "5610b16cd2f2f9cfd3ba83ee6e6591e0e93e7f563ec01d04e928357986e6a327" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Luck_Lucky_ch.png_" "31858255811d756e16c821e5828396b373501d9037ef34db1e9ea69b246b38f2" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Luck_Neutral_ch.png_" "a71d10f5dd72e7d495311461927b253c9637d6e5ee21bb732bf2d3367d57549c" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Luck_Unlucky_ch.png_" "667a3137d3c657bde96214248ef075966d3324ecfa1ba238730229d55e3aab58" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Radio\3_ch.png_" "c735fef6392eb0275230758ababd686485845a7bf971561743e7a74b1c98ab0c" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Seasons\Banner0_ch.png_" "b19dc77d350fa8585d7c6589d4a38f5b3a695a0f043c7e860c9e15533df87199" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Seasons\Banner1_ch.png_" "3df8b868897b0e0e4cd44f2fe93a96aaa8de4dc7c2a8088b0edbebec57c57843" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Seasons\Banner2_ch.png_" "b7af1e67b49cc6b34e4701e3ea25dde634c1afae35460d9b112828d873d3ae07" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Seasons\Banner3_ch.png_" "3e1e1e1a7987f009da22578af38c13161eacbe46484405a803c6abb5c683b661" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Signs\watch1_ch.png_" "4a8d16fd2416dea0bf4eab9a18f131305c5bb2f7e09b71741aefcf838e219ece" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Signs\watch2_ch.png_" "7f57e27236b6e20f17af7b64b6c5454f9f44f7911081604df54d104865fa9b14" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Signs\watch3_ch.png_" "9f4671e754a55fbf1ddabaffc18848884630db1c15e5255344297049f270f1e9" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Signs\watch4_ch.png_" "9e4a20ca14fa2433a8dd4cb633d6090aee3f5561aa0bb6ca4c11cb9407916b37" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Tutorial Images\combat8_ch.png_" "1b6ba5a6c4338f86a2f595b1ce38a2c74731e5885b7e78ea922203c93f5a2d03" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Tutorial\combat1_ch.png_" "0ad587b29cd663ecfbb1b599772240897a1d2ba014966e2161de68c9410abd77" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Tutorial\combat7_ch.png_" "3fb8c06df0c232b5096dcbafcfbc642607da140f91f9d6bbad562387929aa8a6" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\Tutorial\combat8_ch.png_" "1b6ba5a6c4338f86a2f595b1ce38a2c74731e5885b7e78ea922203c93f5a2d03" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\UpdatingCrops_ch.png_" "48c129157bb553f7ff5ca49c3b4927172aef10ab24a7d41799596df825d83715" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\hweenDice\TREAT_ch.png_" "88b1e00b14476f60997d676fca8ab48c15d5aa7f35fb9069e39981ced8081b99" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\hweenDice\TRICK_ch.png_" "4871b837cd19be1ec0cc47c1375def195b06dd8c4db173ea45424c842abe04b5" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\map_ch.png_" "9e5d2bae5cf4540433568814533b9e9b3412f4cfcab8e170112eb37ec6c5909e" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\relationship bar\decrease_ch.png_" "64e08ffe74ef4e161ad11daf945e5704c68b23766f5c2117348ece4cbfec175f" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\pictures\relationship bar\increased_ch.png_" "b5c78e15dfd69e1fb3f3fc987f1e361a39d13f558a46325fca7fbfe2328a7ce2" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\system\GameOver_ch.png_" "4570719cf462d637716c1046b94e37942ba6fd497874303371b3e2fa4aa2bd19" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\titles2\Command_0_ch.png_" "8e0531eaac96a655b4071d78c80a6ef54f4dc378d65b49278b815147e194ca60" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\titles2\Command_1_ch.png_" "1d0ee720e7f2522bc7ac261bcb4387f8c28f5c69482fe22bacbb18de767cd39a" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\titles2\Command_2_ch.png_" "4a157a77eaf50b001c913b10eb47859af7279ed2ffb638c4988457cbc1e02497" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\titles2\Command_3_ch.png_" "41d2ac717209bd9f340fce8ab7d2decf1dd772b0ad30f1821319c42f4b6ba511" || exit /b 1
call :verify_hash "%PATCH_DIR%\img\titles2\Command_6_ch.png_" "dd15321180210f0708093b4a381f937763fc56b5a131702389c4f22c68217dd9" || exit /b 1
call :verify_hash "%PATCH_DIR%\js\plugins.js" "92959895f7434ce1b768e79812be23f2c74add61f126a443086f4c280d13e3b2" || exit /b 1
call :verify_hash "%PATCH_DIR%\js\plugins\DM_InventorySearch.js" "b6e0b41577f04dac72bd02648e89c969fce4bbb306120b7ca2e337970962753f" || exit /b 1
call :verify_hash "%PATCH_DIR%\js\plugins\VirtualModLoader_UI.js" "af786d4e71e9faf89e36ef41232a55cbd65d76382f1692da5acc643d4b01f09e" || exit /b 1
call :verify_hash "%PATCH_DIR%\js\plugins\WTE_KoreanSearchInput.js" "61eec3e2c9878e8797245e795ce8e369326dbfc26190ba054df2f5259a218878" || exit /b 1
call :verify_hash "%PATCH_DIR%\js\plugins\WTE_OverburdenedDiscardFix.js" "e0916698bc4782fbe7d531a9daa9b3eca50c0109ad5bf1b7ebcfeb3cfd6661ba" || exit /b 1
call :verify_hash "%PATCH_DIR%\manifest.json" "50c3f0c611699a69707f167dfb3946220538b55243a275c9dab13d4e5f897f67" || exit /b 1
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
