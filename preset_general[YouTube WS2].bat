@echo off
chcp 65001 > nul

net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [Error] Please run this file as Administrator.
    pause
    exit /b
)

cd /d "%~dp0"

:menu
cls
echo ==========================================
echo  1. Start Zapret (Manual Mode)
echo  2. Install as Windows Service
echo  3. Exit
echo ==========================================
echo.
set /p choice="Select an option (1-3): "

if "%choice%"=="1" goto run
if "%choice%"=="2" goto install
if "%choice%"=="3" goto exit

echo.
echo Invalid choice, please try again.
pause
goto menu

:install
call zapret_manager.bat zapret_set_ts
call zapret_manager.bat zapret_game_init
echo:
set "BIN_PATH=%~dp0bins\"
set "LUA=%~dp0lua\"
set "LISTS=%~dp0files\"
set ARGS=^
--debug=0 --wf-tcp-out=80,443,2053,2083,2087,2096,8443,%GameFilterTCP% --wf-udp-out=443,19294-19344,50000-50100,%GameFilterUDP% ^
--wf-tcp-empty=1 --ipcache-hostname=1 ^
--lua-init=@\"%LUA%blobs.lua\" ^
--lua-init=@\"%LUA%zapret-lib.lua\" ^
--lua-init=@\"%LUA%zapret-antidpi.lua\" ^
--lua-init=@\"%LUA%wssize-compensate.lua\" ^
--lua-init=@\"%LUA%wssize-retry.lua\" ^
--template=i ^
--ipset-exclude=\"%LISTS%ipset-exclude.txt\" ^
--new ^
--template=h ^
--hostlist-exclude=\"%LISTS%list-exclude.txt\" ^
--import=i ^
--new ^
--name=\"Domain Quic\" ^
--filter-udp=443 ^
--hostlist=\"%LISTS%list-general.txt\" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google2:repeats=4 ^
--lua-desync=fake:blob=quic_google3:repeats=1 ^
--lua-desync=udplen:increment=32:min=1200:max=1300 ^
--new ^
--name=\"Discord Voice\" ^
--filter-udp=19294-19344,50000-50100 ^
--filter-l7=discord,stun ^
--payload=discord_ip_discovery,stun ^
--lua-desync=fake:blob=ACTIVE_DISCORD:repeats=6 ^
--new ^
--name=\"Discord Media\" ^
--filter-tcp=2053,2083,2087,2096,8443 ^
--hostlist-domains=discord.media ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=tls_google:tcp_ts=-600000:repeats=8 ^
--lua-desync=multisplit:pos=1:seqovl=681:seqovl_pattern=tls_google ^
--new ^
--name=\"Googlevideo\" ^
--filter-tcp=443 ^
--hostlist-domains=googlevideo.com ^
--payload=all ^
--in-range=-s1 ^
--lua-desync=wssize_first_retry ^
--lua-desync=wssize_compensate ^
--in-range=x ^
--lua-desync=wssize:wsize=1:scale=1 ^
--payload=tls_client_hello ^
--lua-desync=multidisorder:pos=1,midsld-1:ip_id=zero ^
--new ^
--name=\"Youtube\" ^
--filter-tcp=443 ^
--hostlist=\"%LISTS%list-google.txt\" ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=www.google.com:tcp_seq=-10000:tcp_ack=-66000:ip_id=zero:repeats=11 ^
--lua-desync=multisplit:pos=1,sld+2,midsld+1,endhost-1:seqovl=600:seqovl_pattern=tls_google3:ip_id=zero ^
--new ^
--name=\"Domain TLS\" ^
--filter-tcp=80,443 ^
--hostlist=\"%LISTS%list-general.txt\" ^
--import=h ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=stun2:tcp_ts=-600000:repeats=8 ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=8 ^
--lua-desync=multisplit:pos=1:seqovl=661:seqovl_pattern=tls_sferum ^
--payload=http_req ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=8 ^
--lua-desync=multisplit:pos=1:seqovl=661:seqovl_pattern=tls_sferum ^
--new ^
--name=\"IP Quic\" ^
--filter-udp=443 ^
--ipset=\"%LISTS%ipset-general.txt\" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=11 ^
--new ^
--name=\"IP TLS\" ^
--filter-tcp=80,443,8443 ^
--ipset=\"%LISTS%ipset-general.txt\" ^
--import=h ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=stun2:tcp_ts=-600000:repeats=8 ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=8 ^
--lua-desync=multisplit:pos=1:seqovl=661:seqovl_pattern=tls_sferum ^
--payload=http_req ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=8 ^
--lua-desync=multisplit:pos=1:seqovl=661:seqovl_pattern=tls_sferum ^
--new ^
--name=\"GameFilter TCP\" ^
--filter-tcp=%GameFilterTCP% ^
--ipset=\"%LISTS%ipset-general.txt\" ^
--import=i ^
--out-range=-n4 ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=stun2:tcp_ts=-600000:repeats=8 ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=8 ^
--lua-desync=multisplit:pos=1:seqovl=661:seqovl_pattern=tls_sferum ^
--payload=http_req ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=8 ^
--lua-desync=multisplit:pos=1:seqovl=661:seqovl_pattern=tls_sferum ^
--payload=unknown ^
--lua-desync=fake:blob=stun2:tcp_ts=-600000:repeats=8:payload=all ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=8:payload=all ^
--lua-desync=multisplit:pos=1:seqovl=661:seqovl_pattern=tls_sferum:payload=all ^
--new ^
--name=\"GameFilter UDP\" ^
--filter-udp=%GameFilterUDP% ^
--ipset=\"%LISTS%ipset-general.txt\" ^
--import=i ^
--out-range=-n4 ^
--payload=all ^
--lua-desync=fake:blob=ACTIVE_GAME:repeats=10:payload=all
sc create "zapret" binPath= "\"%BIN_PATH%winws2.exe\" %ARGS%" DisplayName= "zapret DPI bypass : winws2" start= auto
sc description "zapret" "zapret DPI bypass software"
sc start "zapret"
pause
exit /b

:run
call zapret_manager.bat zapret_set_ts
call zapret_manager.bat zapret_game_init
echo:
set "BIN=%~dp0bins\"
set "LUA=%~dp0lua\"
set "LISTS=%~dp0files\"
cd /d %BIN%
start "zapret: http,https,quic" /min "%BIN%winws2.exe" --debug=0 --wf-tcp-out=80,443,2053,2083,2087,2096,8443,%GameFilterTCP% --wf-udp-out=443,19294-19344,50000-50100,%GameFilterUDP% ^
--wf-tcp-empty=1 --ipcache-hostname=1 ^
--lua-init=@"%LUA%blobs.lua" ^
--lua-init=@"%LUA%zapret-lib.lua" ^
--lua-init=@"%LUA%zapret-antidpi.lua" ^
--lua-init=@"%LUA%wssize-compensate.lua" ^
--lua-init=@"%LUA%wssize-retry.lua" ^
--template=i ^
--ipset-exclude="%LISTS%ipset-exclude.txt" ^
--new ^
--template=h ^
--hostlist-exclude="%LISTS%list-exclude.txt" ^
--import=i ^
--new ^
--name="Domain Quic" ^
--filter-udp=443 ^
--hostlist="%LISTS%list-general.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google2:repeats=4 ^
--lua-desync=fake:blob=quic_google3:repeats=1 ^
--lua-desync=udplen:increment=32:min=1200:max=1300 ^
--new ^
--name="Discord Voice" ^
--filter-udp=19294-19344,50000-50100 ^
--filter-l7=discord,stun ^
--payload=discord_ip_discovery,stun ^
--lua-desync=fake:blob=ACTIVE_DISCORD:repeats=6 ^
--new ^
--name="Discord Media" ^
--filter-tcp=2053,2083,2087,2096,8443 ^
--hostlist-domains=discord.media ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=tls_google:tcp_ts=-600000:repeats=8 ^
--lua-desync=multisplit:pos=1:seqovl=681:seqovl_pattern=tls_google ^
--new ^
--name="Googlevideo" ^
--filter-tcp=443 ^
--hostlist-domains=googlevideo.com ^
--payload=all ^
--in-range=-s1 ^
--lua-desync=wssize_first_retry ^
--lua-desync=wssize_compensate ^
--in-range=x ^
--lua-desync=wssize:wsize=1:scale=1 ^
--payload=tls_client_hello ^
--lua-desync=multidisorder:pos=1,midsld-1:ip_id=zero ^
--new ^
--name="Youtube" ^
--filter-tcp=443 ^
--hostlist="%LISTS%list-google.txt" ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=www.google.com:tcp_seq=-10000:tcp_ack=-66000:ip_id=zero:repeats=11 ^
--lua-desync=multisplit:pos=1,sld+2,midsld+1,endhost-1:seqovl=600:seqovl_pattern=tls_google3:ip_id=zero ^
--new ^
--name="Domain TLS" ^
--filter-tcp=80,443 ^
--hostlist="%LISTS%list-general.txt" ^
--import=h ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=stun2:tcp_ts=-600000:repeats=8 ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=8 ^
--lua-desync=multisplit:pos=1:seqovl=661:seqovl_pattern=tls_sferum ^
--payload=http_req ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=8 ^
--lua-desync=multisplit:pos=1:seqovl=661:seqovl_pattern=tls_sferum ^
--new ^
--name="IP Quic" ^
--filter-udp=443 ^
--ipset="%LISTS%ipset-general.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=11 ^
--new ^
--name="IP TLS" ^
--filter-tcp=80,443,8443 ^
--ipset="%LISTS%ipset-general.txt" ^
--import=h ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=stun2:tcp_ts=-600000:repeats=8 ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=8 ^
--lua-desync=multisplit:pos=1:seqovl=661:seqovl_pattern=tls_sferum ^
--payload=http_req ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=8 ^
--lua-desync=multisplit:pos=1:seqovl=661:seqovl_pattern=tls_sferum ^
--new ^
--name="GameFilter TCP" ^
--filter-tcp=%GameFilterTCP% ^
--ipset="%LISTS%ipset-general.txt" ^
--import=i ^
--out-range=-n4 ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=stun2:tcp_ts=-600000:repeats=8 ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=8 ^
--lua-desync=multisplit:pos=1:seqovl=661:seqovl_pattern=tls_sferum ^
--payload=http_req ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=8 ^
--lua-desync=multisplit:pos=1:seqovl=661:seqovl_pattern=tls_sferum ^
--payload=unknown ^
--lua-desync=fake:blob=stun2:tcp_ts=-600000:repeats=8:payload=all ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=8:payload=all ^
--lua-desync=multisplit:pos=1:seqovl=661:seqovl_pattern=tls_sferum:payload=all ^
--new ^
--name="GameFilter UDP" ^
--filter-udp=%GameFilterUDP% ^
--ipset="%LISTS%ipset-general.txt" ^
--import=i ^
--out-range=-n4 ^
--payload=all ^
--lua-desync=fake:blob=ACTIVE_GAME:repeats=10:payload=all
exit /b