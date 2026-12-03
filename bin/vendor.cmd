@rem vendor([-f] [-b] [--help] [--version]): N in env:ERRORLEVEL
@rem   printShortHardwareVendorName(options)
:vendor
@set ".argp.code=2"&@set ".vd.full="&@set ".vd.board="
@goto .argp.parse

@rem arg: -f --full
:arg[-f][--full]
@set ".vd.full=1"&@goto .argp.next

@rem arg: -b --board
:arg[-b][--board]
@set ".vd.board=1"&@goto .argp.next

@rem arg: --help
:arg[-h][--help]
@echo Usage: %~n0 [OPTION]...
@echo Print the hardware vendor as one short lowercase word (asus, dell, lenovo...).
@echo(
@echo   -f, --full     print the manufacturer string as the firmware reports it
@echo   -b, --board    use the motherboard maker instead of the system maker
@echo       --help     display this help and exit
@echo       --version  output version information and exit
@echo(
@echo Placeholders such as "To be filled by O.E.M." fall back to the motherboard
@echo maker. Exit status is 1 when no vendor can be found ("unknown").
@set ".vd.full="&@set ".vd.board="&@goto .argp.stop

@rem arg: --version
:arg[--version]
@echo %~n0 (banix) 0.1
@set ".vd.full="&@set ".vd.board="&@goto .argp.stop

@rem main(): N in env:ERRORLEVEL
@rem   findAndPrintVendor()
:main
  @if NOT "%argc%" == "0" (@goto main.extra)
@set ".vd.rc=0"&@set ".vd.m="
  @if NOT defined .vd.board (@call :vd.read SystemManufacturer Win32_ComputerSystem Manufacturer)
@call :vd.junk
  @if defined .vd.junk (@call :vd.read BaseBoardManufacturer Win32_BaseBoard Manufacturer)
@call :vd.junk
  @if defined .vd.junk (@set ".vd.m=unknown"&@set ".vd.rc=1"&@goto main.print)
  @if defined .vd.full (@goto main.print)
@call :vd.short
  :main.print
@set ".vd.m=%.vd.m:^=^^%"
@set ".vd.m=%.vd.m:&=^&%"
@echo(%.vd.m%
@call :vd.clean&@set "ERRORLEVEL=%.vd.rc%"&@goto .std.err.out
  :main.extra
@for /f "tokens=1* delims==" %%A in ('@set argv[1] 2^>NUL') do @if "%%A" == "argv[1]" @echo(%~n0: extra operand '%%B'>&2
@echo(Try '%~n0 --help' for more information.>&2
@call :vd.clean&@set "ERRORLEVEL=2"&@goto .std.err.out

@rem vd.read(regValue, wmiClass, wmiProp): S in env:.vd.m
@rem   manufacturerFromRegistryOrWmi(registryValueName, wmiClassName, wmiPropertyName)
:vd.read
@set ".vd.m="
@for /f "tokens=2*" %%A in ('@call "%WinDir%\System32\reg.exe" query "HKLM\HARDWARE\DESCRIPTION\System\BIOS" /v %~1 2^>NUL') do @set ".vd.m=%%B"
@call :vd.junk
  @if NOT defined .vd.junk (@goto :eof)
@call "%~dp0..\..\.balib\cim\cim.cmd" :.cim.get %~2 "%~3" ""
@call set ".vd.m=%%.cim[1].%~3%%"
@call "%~dp0..\..\.balib\cim\cim.cmd" :.cim.clean
@goto :eof

@rem vd.junk(): B in env:.vd.junk
@rem   isEmptyOrPlaceholderManufacturer(nameIn.vd.m)
:vd.junk
@set ".vd.junk="
  @if NOT defined .vd.m (@set ".vd.junk=1"&@goto :eof)
@for /f "tokens=*" %%A in ("%.vd.m%") do @set ".vd.m=%%A"
@for %%P in ("System manufacturer" "To be filled by O.E.M." "Default string" "O.E.M." "OEM" "Not Applicable" "Not Specified" "None" "Unknown" "Manufacturer" "Default") do @if /i "%.vd.m%" == "%%~P" @set ".vd.junk=1"
@goto :eof

@rem vd.short(): S in env:.vd.m
@rem   shortLowercaseVendorName(nameIn.vd.m)
:vd.short
@set ".vd.s="&@set ".vd.t=#%.vd.m% "
  @if /i "%.vd.t:~0,4%" == "#HP " (@set ".vd.s=hp")
  @if /i "%.vd.t:~0,5%" == "#MSI " (@set ".vd.s=msi")
@for %%P in ("asustek asus" "asus asus" "alienware alienware" "dell dell" "lenovo lenovo" "hewlett hp" "micro-star msi" "acer acer" "gigabyte gigabyte" "asrock asrock" "microsoft microsoft" "apple apple" "samsung samsung" "dynabook dynabook" "toshiba toshiba" "huawei huawei" "honor honor" "xiaomi xiaomi" "razer razer" "fujitsu fujitsu" "sony sony" "medion medion" "lg electronics lg" "clevo clevo" "framework framework" "google google" "supermicro supermicro" "intel intel" "vmware vmware" "innotek virtualbox" "qemu qemu" "parallels parallels" "xen xen" "red hat redhat" "nutanix nutanix" "amazon amazon") do @if NOT defined .vd.s @call :vd.short.try %%P
  @if defined .vd.s (@set ".vd.m=%.vd.s%"&@goto vd.short.end)
@for /f "tokens=1 delims=,.() " %%A in ("%.vd.m%") do @set ".vd.m=%%A"
@for %%L in (a b c d e f g h i j k l m n o p q r s t u v w x y z) do @call set ".vd.m=%%.vd.m:%%L=%%L%%"
  :vd.short.end
@set ".vd.s="&@set ".vd.t="
@goto :eof
  :vd.short.try
@for /f "tokens=1,2*" %%A in ("%~1") do @set ".vd.n=%%A"&@set ".vd.v=%%B"&@if not "%%C" == "" @set ".vd.n=%%A %%B"&@set ".vd.v=%%C"
@call set ".vd.t=%%.vd.m:%.vd.n%=%%"
  @if /i NOT "%.vd.t%" == "%.vd.m%" (@set ".vd.s=%.vd.v%")
@goto :eof

@rem vd.clean(): void
@rem   removeCommandVariables()
:vd.clean
@for %%P in (.vd. argv[ argk[) do @for /f "delims==" %%V in ('@set %%P 2^>NUL') do @set "%%V="
@set "argc="
@goto :eof

@rem argp.parse(args...): goto main
@rem   parseCommandLineArgumentsInCallerFrame(commandLine)
:.argp.parse
@set ".argp.src=%~f0"&@set ".argp.name=%~n0"&@set ".argp.cli="
  @if NOT exist "%~f0" (@for %%E in (.cmd .bat) do @if exist "%~f0%%E" @set ".argp.src=%~f0%%E")
  :.argp.parse.init
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.begin
  @if defined .argp.err (@goto .argp.parse.fail)
  :.argp.parse.cap
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.cap.pre
@(
  @echo on
  @for %%# in (%%#) do rem # %1 #
) >"%.argp.tmp%"
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.cap.post
  @if defined .argp.end (@goto .argp.parse.run)
@shift /1
@goto .argp.parse.cap
  :.argp.parse.run
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.step
  @if defined .argp.err (@goto .argp.parse.fail)
  @if defined .argp.done (@goto .argp.parse.done)
@call :%.argp.hit%
  @if defined .argp.halt (@set ".argp.halt="&@goto .std.err.out)
@goto .argp.parse.run
  :.argp.parse.done
  @if defined .argp.cli (@echo(argc=%argc%&@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.clean&@set "ERRORLEVEL=0"&@goto .std.err.out)
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.clean
@goto main
  :.argp.parse.fail
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.fail.out
@goto .std.err.out

@rem argp.next(): void
@rem   returnFromHandlerToParser()
:.argp.next
@goto :eof

@rem argp.stop(): void in env:.argp.halt
@rem   endProgramFromHandler()
:.argp.stop
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.clean all
@set ".argp.halt=1"&@goto :eof

@rem argp.take(): goto .argp.ret
@rem   takeValueForHandler()
:.argp.take
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.pop
@goto %.argp.ret%

@rem argp.peek(): goto .argp.ret
@rem   lookAtNextWordForHandler()
:.argp.peek
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.look
@goto %.argp.ret%

@rem argp.need(): void in env:.argp.halt ERRORLEVEL
@rem   failForMissingValue()
:.argp.need
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.need.err
  :.argp.fail
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.fail.out
@set ".argp.halt=1"&@goto :eof

@rem std.errOut(): N in env:ERRORLEVEL
@rem   returnFrozenErrorLevel()
:.std.err.out
  @set "ERRORLEVEL="&@call "%WinDir%\System32\cmd.exe" /D /K @exit /B %ERRORLEVEL%
