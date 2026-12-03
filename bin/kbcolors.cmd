@rem kbcolors([-t] [-rgb R G B | -hsv H S V | -hsl H S L | -ansi N | BRIGHTNESS]): N in env:ERRORLEVEL
@rem   setKeyboardBacklightThroughVendorScript(colorOrBrightness)
:kbcolors
@set ".argp.code=2"&@set ".kb.mode="&@set ".kb.tmp="&@set ".kb.nocolor="
@goto .argp.parse

@rem arg: color models
:arg[-rgb]
@set ".kb.want=rgb"&@goto kb.mode
:arg[-hsv]
@set ".kb.want=hsv"&@goto kb.mode
:arg[-hsl]
@set ".kb.want=hsl"&@goto kb.mode
:arg[-ansi]
@set ".kb.want=ansi"&@goto kb.mode
  :kb.mode
  @if defined .kb.mode (@set ".argp.err=use only one of -rgb, -hsv, -hsl and -ansi"&@set ".kb.want="&@set ".kb.mode="&@goto .argp.fail)
@set ".kb.mode=%.kb.want%"&@set ".kb.want="&@goto .argp.next

@rem arg: -t --temporary
:arg[-t][--temporary]
@set ".kb.tmp=1"&@goto .argp.next

@rem arg: -N --no-color
:arg[-N][--no-color]
@set ".kb.nocolor=1"&@goto .argp.next

@rem arg: -h --help
:arg[-h][--help]
@echo Usage: %~n0 [-t] -rgb R G B      R, G, B 0-255
@echo        %~n0 [-t] -hsv H S V      H 0-360, S and V 0-100
@echo        %~n0 [-t] -hsl H S L      H 0-360, S and L 0-100
@echo        %~n0 [-t] -ansi N         xterm 256-color index 0-255
@echo        %~n0 [-t] BRIGHTNESS      0-255, 0 turns the backlight off
@echo        %~n0 [-N]                 print the remembered color as HSV, RGB, HSL,
@echo                                  HEX and exact xterm index, drawn on itself
@echo(
@echo The firmware reports only the brightness level, never the color, so the
@echo color shown is the last one %~n0 stored (all "-" before the first one).
@echo   -N   print without colors
@echo(
@echo Finds the hardware vendor with vendor and passes the color to
@echo ^<vendor^>\kbcolors.ps1 in the banix root (asus\kbcolors.ps1 comes with
@echo the asus package); without that script the vendor is not supported.
@echo The color is scaled by the brightness, so 255 gives the color as is.
@echo   -t   do not store in firmware or in banix.db (lost after reboot)
@echo BANIX_DRYRUN=1 prints the vendor calls instead of making them.
@set ".kb.mode="&@set ".kb.tmp="&@set ".kb.nocolor="&@goto .argp.stop

@rem main(): N in env:ERRORLEVEL
@rem   computeColorStoreAndApply()
:main
@set ".kb.rc=0"
@set ".kb.dbf=%BANIX_DB%"
  @if NOT defined .kb.dbf (@set ".kb.dbf=%~dp0..\..\.ini\banix.db")
@set ".kb.key=kbcolors.%COMPUTERNAME%."
@call "%~dp0..\..\.balib\bdb\bdb.cmd" :.bdb.load "%.kb.dbf%" "%.kb.key%" ".kb.db."
@set ".kb.known="
  @if defined .kb.db.r (@set ".kb.known=1")
  @if NOT defined .kb.db.r (@set ".kb.db.r=255"&@set ".kb.db.g=255"&@set ".kb.db.b=255")
  @if NOT defined .kb.db.bright (@set ".kb.db.bright=255")
  @if NOT defined .kb.mode (@goto main.bright)
@call :kb.%.kb.mode%
  @if defined .kb.err (@goto main.fail)
@goto main.apply
  :main.bright
  @if "%argc%" == "0" (@call :kb.show&@goto main.end)
  @if NOT "%argc%" == "1" (@set ".kb.err=one brightness value 0-255 expected"&@goto main.fail)
@call :kb.num 1 255
  @if defined .kb.err (@goto main.fail)
@set ".kb.db.bright=%.kb.n%"
  :main.apply
@call :kb.apply
  @if defined .kb.err (@set ".kb.rc=1"&@goto main.fail)
  @if NOT defined .kb.tmp @if NOT defined BANIX_DRYRUN (@call "%~dp0..\..\.balib\bdb\bdb.cmd" :.bdb.save "%.kb.dbf%" "%.kb.key%" ".kb.db.")
@goto main.end
  :main.fail
  @if "%.kb.rc%" == "0" (@set ".kb.rc=2")
@for /f "delims=" %%E in ("%.kb.err%") do @echo(%~n0: %%E>&2
  @if "%.kb.rc%" == "2" (@echo(Try '%~n0 --help' for more information.>&2)
  :main.end
@call :kb.clean&@set "ERRORLEVEL=%.kb.rc%"&@goto .std.err.out

@rem kb.num(index, max): N in env:.kb.n  S in env:.kb.err
@rem   decimalArgumentInRange(argumentIndex, maximum)
:kb.num
@set ".kb.n="&@set ".kb.err="
@call set ".kb.v=%%argv[%~1]%%"
  @if NOT defined .kb.v (@set ".kb.err=missing value"&@goto :eof)
@set ".kb.t=x%.kb.v%"
@for %%D in (0 1 2 3 4 5 6 7 8 9) do @call set ".kb.t=%%.kb.t:%%D=%%"
  @if NOT "%.kb.t%" == "x" (@goto kb.num.bad)
  @if NOT "%.kb.v:~5%" == "" (@goto kb.num.bad)
@set ".kb.n=0"
@for /f "tokens=* delims=0" %%A in ("%.kb.v%") do @if NOT "%%A" == "" @set /a ".kb.n=%%A"
  @if %.kb.n% GTR %~2 (@goto kb.num.bad)
@goto :eof
  :kb.num.bad
@set ".kb.err=invalid value '%.kb.v%': expected 0-%~2"
@goto :eof

@rem kb.args(count): S in env:.kb.err
@rem   requireExactArgumentCount(count)
:kb.args
@set ".kb.err="
  @if NOT "%argc%" == "%~1" (@set ".kb.err=-%.kb.mode% needs %~1 value(s)")
@goto :eof

@rem kb.rgb(): S in env:.kb.db.r .kb.db.g .kb.db.b
@rem   colorFromRedGreenBlue(argv[1..3])
:kb.rgb
@call :kb.args 3
  @if defined .kb.err (@goto :eof)
@call :kb.num 1 255
  @if defined .kb.err (@goto :eof)
@set ".kb.r=%.kb.n%"
@call :kb.num 2 255
  @if defined .kb.err (@goto :eof)
@set ".kb.g=%.kb.n%"
@call :kb.num 3 255
  @if defined .kb.err (@goto :eof)
@set ".kb.b=%.kb.n%"
@goto kb.keep

@rem kb.hsv(): S in env:.kb.db.r .kb.db.g .kb.db.b
@rem   colorFromHueSaturationValue(argv[1..3])
:kb.hsv
@call :kb.hsx
  @if defined .kb.err (@goto :eof)
@set /a ".kb.v=%.kb.z%*255/100"
@set /a ".kb.c=%.kb.v%*%.kb.s%/100"
@set /a ".kb.m=%.kb.v%-%.kb.c%"
@goto kb.hue

@rem kb.hsl(): S in env:.kb.db.r .kb.db.g .kb.db.b
@rem   colorFromHueSaturationLightness(argv[1..3])
:kb.hsl
@call :kb.hsx
  @if defined .kb.err (@goto :eof)
@set /a ".kb.t=2*%.kb.z%-100"
  @if %.kb.t% LSS 0 (@set /a ".kb.t=-%.kb.t%")
@set /a ".kb.c=(100-%.kb.t%)*%.kb.s%*255/10000"
@set /a ".kb.m=%.kb.z%*255/100-%.kb.c%/2"
@goto kb.hue

@rem kb.hsx(): N in env:.kb.h .kb.s .kb.z
@rem   readHueAndTwoPercentages(argv[1..3])
:kb.hsx
@call :kb.args 3
  @if defined .kb.err (@goto :eof)
@call :kb.num 1 360
  @if defined .kb.err (@goto :eof)
@set /a ".kb.h=%.kb.n%%%360"
@call :kb.num 2 100
  @if defined .kb.err (@goto :eof)
@set ".kb.s=%.kb.n%"
@call :kb.num 3 100
  @if defined .kb.err (@goto :eof)
@set ".kb.z=%.kb.n%"
@goto :eof

@rem kb.hue(): S in env:.kb.db.r .kb.db.g .kb.db.b
@rem   placeChromaOnHueSector(hueIn.kb.h, chromaIn.kb.c, offsetIn.kb.m)
:kb.hue
@set /a ".kb.t=%.kb.h%%%120-60"
  @if %.kb.t% LSS 0 (@set /a ".kb.t=-%.kb.t%")
@set /a ".kb.x=%.kb.c%*(60-%.kb.t%)/60"
@set /a ".kb.sec=%.kb.h%/60"
  @if "%.kb.sec%" == "0" (@set ".kb.r=%.kb.c%"&@set ".kb.g=%.kb.x%"&@set ".kb.b=0")
  @if "%.kb.sec%" == "1" (@set ".kb.r=%.kb.x%"&@set ".kb.g=%.kb.c%"&@set ".kb.b=0")
  @if "%.kb.sec%" == "2" (@set ".kb.r=0"&@set ".kb.g=%.kb.c%"&@set ".kb.b=%.kb.x%")
  @if "%.kb.sec%" == "3" (@set ".kb.r=0"&@set ".kb.g=%.kb.x%"&@set ".kb.b=%.kb.c%")
  @if "%.kb.sec%" == "4" (@set ".kb.r=%.kb.x%"&@set ".kb.g=0"&@set ".kb.b=%.kb.c%")
  @if "%.kb.sec%" == "5" (@set ".kb.r=%.kb.c%"&@set ".kb.g=0"&@set ".kb.b=%.kb.x%")
@for %%C in (r g b) do @call set /a ".kb.%%C+=%%.kb.m%%"
@for %%C in (r g b) do @call :kb.clamp %%C
@goto kb.keep
  :kb.clamp
@call set ".kb.t=%%.kb.%~1%%"
  @if %.kb.t% LSS 0 (@set ".kb.%~1=0")
  @if %.kb.t% GTR 255 (@set ".kb.%~1=255")
@goto :eof

@rem kb.ansi(): S in env:.kb.db.r .kb.db.g .kb.db.b
@rem   colorFromXterm256Index(argv[1])
:kb.ansi
@call :kb.args 1
  @if defined .kb.err (@goto :eof)
@call :kb.num 1 255
  @if defined .kb.err (@goto :eof)
  @if %.kb.n% GEQ 232 (@set /a ".kb.r=8+10*(%.kb.n%-232)"&@goto kb.ansi.grey)
  @if %.kb.n% GEQ 16 (@goto kb.ansi.cube)
@set ".kb.k=0"
@for %%P in (000000 800000 008000 808000 000080 800080 008080 c0c0c0 808080 ff0000 00ff00 ffff00 0000ff ff00ff 00ffff ffffff) do @call :kb.ansi.pick %%P
@goto kb.keep
  :kb.ansi.pick
  @if "%.kb.k%" == "%.kb.n%" (@set /a ".kb.r=0x%~1/65536"&@set /a ".kb.g=0x%~1/256%%256"&@set /a ".kb.b=0x%~1%%256")
@set /a ".kb.k+=1"
@goto :eof
  :kb.ansi.grey
@set ".kb.g=%.kb.r%"&@set ".kb.b=%.kb.r%"
@goto kb.keep
  :kb.ansi.cube
@set /a ".kb.t=%.kb.n%-16"
@set /a ".kb.r=%.kb.t%/36"
@set /a ".kb.g=%.kb.t%/6%%6"
@set /a ".kb.b=%.kb.t%%%6"
@for %%C in (r g b) do @call :kb.ansi.level %%C
@goto kb.keep
  :kb.ansi.level
@call set ".kb.t=%%.kb.%~1%%"
  @if NOT "%.kb.t%" == "0" (@set /a ".kb.%~1=55+40*%.kb.t%")
@goto :eof

@rem kb.keep(): S in env:.kb.db.r .kb.db.g .kb.db.b
@rem   rememberComputedColor()
:kb.keep
@set ".kb.db.r=%.kb.r%"&@set ".kb.db.g=%.kb.g%"&@set ".kb.db.b=%.kb.b%"
@goto :eof

@rem kb.hex(value): S in env:.kb.hx
@rem   appendByteAsTwoHexDigits(byteValue)
:kb.hex
@set ".kb.dg=0123456789ABCDEF"
@set /a ".kb.hi=%~1/16"&@set /a ".kb.lo=%~1%%16"
@call set ".kb.hx=%.kb.hx%%%.kb.dg:~%.kb.hi%,1%%%%.kb.dg:~%.kb.lo%,1%%"
@goto :eof

@rem kb.show(): void
@rem   printRememberedColorInEveryModelOnItself()
:kb.show
@set ".kb.r=%.kb.db.r%"&@set ".kb.g=%.kb.db.g%"&@set ".kb.b=%.kb.db.b%"
@for %%V in (hv sv vv rv gv bv hl sl ll) do @set ".kb.o.%%V=-"
@set ".kb.o.hex=-"&@set ".kb.o.ansi=-"&@set ".kb.on="&@set ".kb.off="
  @if NOT defined .kb.known (@goto kb.show.print)
@call :kb.models
@call :kb.paint
  :kb.show.print
@set ".kb.t=HSV:"&@for %%V in (hv sv vv) do @call :kb.pad %%V 4
@echo(%.kb.on%%.kb.t%%.kb.off%
@set ".kb.t=RGB:"&@for %%V in (rv gv bv) do @call :kb.pad %%V 4
@echo(%.kb.on%%.kb.t%%.kb.off%
@set ".kb.t=HSL:"&@for %%V in (hl sl ll) do @call :kb.pad %%V 4
@echo(%.kb.on%%.kb.t%%.kb.off%
@set ".kb.t=HEX:"&@call :kb.pad hex 12
@echo(%.kb.on%%.kb.t%%.kb.off%
@set ".kb.t=ANSI:"&@call :kb.pad ansi 11
@echo(%.kb.on%%.kb.t%%.kb.off%
@goto :eof
  :kb.pad
@call set ".kb.p=            %%.kb.o.%~1%%"
@call set ".kb.t=%.kb.t%%%.kb.p:~-%~2%%"
@goto :eof

@rem kb.models(): S in env:.kb.o.<field>
@rem   rgbToHsvHslHexAndExactXtermIndex(colorIn.kb.r .kb.g .kb.b)
:kb.models
@set ".kb.o.rv=%.kb.r%"&@set ".kb.o.gv=%.kb.g%"&@set ".kb.o.bv=%.kb.b%"
@set ".kb.hi=%.kb.r%"&@set ".kb.lo=%.kb.r%"
@for %%C in (%.kb.g% %.kb.b%) do @call :kb.models.mm %%C
@set /a ".kb.d=%.kb.hi%-%.kb.lo%"
@set /a ".kb.o.vv=(%.kb.hi%*200/255+1)/2"
@set ".kb.o.sv=0"
  @if NOT "%.kb.hi%" == "0" (@set /a ".kb.o.sv=(%.kb.d%*200/%.kb.hi%+1)/2")
@set /a ".kb.sum=%.kb.hi%+%.kb.lo%"
@set /a ".kb.o.ll=(%.kb.sum%*200/510+1)/2"
@set /a ".kb.t=%.kb.sum%-255"
  @if %.kb.t% LSS 0 (@set /a ".kb.t=-%.kb.t%")
@set /a ".kb.t=255-%.kb.t%"
@set ".kb.o.sl=0"
  @if NOT "%.kb.t%" == "0" (@set /a ".kb.o.sl=(%.kb.d%*200/%.kb.t%+1)/2")
@set ".kb.o.hv=0"
  @if NOT "%.kb.d%" == "0" (@call :kb.models.hue)
@set ".kb.o.hl=%.kb.o.hv%"
@set ".kb.hx="
@for %%C in (%.kb.r% %.kb.g% %.kb.b%) do @call :kb.hex %%C
@set ".kb.o.hex=#%.kb.hx%"
@call :kb.models.ansi
@goto :eof
  :kb.models.mm
  @if %~1 GTR %.kb.hi% (@set ".kb.hi=%~1")
  @if %~1 LSS %.kb.lo% (@set ".kb.lo=%~1")
@goto :eof
  :kb.models.hue
  @if "%.kb.hi%" == "%.kb.r%" (@set /a ".kb.n=%.kb.g%-%.kb.b%"&@set ".kb.base=0") else @if "%.kb.hi%" == "%.kb.g%" (@set /a ".kb.n=%.kb.b%-%.kb.r%"&@set ".kb.base=120") else (@set /a ".kb.n=%.kb.r%-%.kb.g%"&@set ".kb.base=240")
@set /a ".kb.t=120*%.kb.n%/%.kb.d%"
  @if %.kb.t% GEQ 0 (@set /a ".kb.t=(%.kb.t%+1)/2") else (@set /a ".kb.t=(%.kb.t%-1)/2")
@set /a ".kb.o.hv=(%.kb.base%+%.kb.t%+360)%%360"
@goto :eof
  :kb.models.ansi
@set ".kb.k=0"
@for %%P in (000000 800000 008000 808000 000080 800080 008080 C0C0C0 808080 FF0000 00FF00 FFFF00 0000FF FF00FF 00FFFF FFFFFF) do @call :kb.models.base %%P
  @if NOT "%.kb.o.ansi%" == "-" (@goto :eof)
@set ".kb.n=16"&@set ".kb.k=36"
@for %%C in (%.kb.r% %.kb.g% %.kb.b%) do @call :kb.models.cube %%C
  @if defined .kb.n (@set ".kb.o.ansi=%.kb.n%"&@goto :eof)
  @if NOT "%.kb.r%" == "%.kb.g%" (@goto :eof)
  @if NOT "%.kb.r%" == "%.kb.b%" (@goto :eof)
@set /a ".kb.t=(%.kb.r%-8)%%10"
  @if %.kb.r% GEQ 8 @if %.kb.r% LEQ 238 @if "%.kb.t%" == "0" (@set /a ".kb.o.ansi=232+(%.kb.r%-8)/10")
@goto :eof
  :kb.models.base
  @if "#%~1" == "%.kb.o.hex%" @if "%.kb.o.ansi%" == "-" (@set ".kb.o.ansi=%.kb.k%")
@set /a ".kb.k+=1"
@goto :eof
  :kb.models.cube
  @if NOT defined .kb.n (@goto :eof)
@set ".kb.lv="
@for %%L in ("0 0" "95 1" "135 2" "175 3" "215 4" "255 5") do @for /f "tokens=1,2" %%A in (%%L) do @if "%%A" == "%~1" @set ".kb.lv=%%B"
  @if NOT defined .kb.lv (@set ".kb.n="&@goto :eof)
@set /a ".kb.n+=%.kb.lv%*%.kb.k%"
@set /a ".kb.k/=6"
@goto :eof

@rem kb.paint(): S in env:.kb.on .kb.off
@rem   colorItselfOnBackgroundWithContrastingText(colorIn.kb.r .kb.g .kb.b)
:kb.paint
  @if defined .kb.nocolor (@goto :eof)
@set ".kb.t=0"
@for /f "tokens=2 delims=[]" %%V in ('ver') do @for %%W in (%%V) do @for /f "tokens=3 delims=." %%B in ("%%W") do @set ".kb.t=%%B"
  @if %.kb.t% LSS 10586 (@goto :eof)
@set ".kb.esc="
@for /f "delims=#" %%E in ('"prompt #$E# & for %%E in (1) do rem"') do @set ".kb.esc=%%E"
  @if NOT defined .kb.esc (@goto :eof)
@set /a ".kb.fr=255-%.kb.r%"&@set /a ".kb.fg=255-%.kb.g%"&@set /a ".kb.fb=255-%.kb.b%"
@set /a ".kb.y=(299*%.kb.r%+587*%.kb.g%+114*%.kb.b%)/1000"
  @if %.kb.y% GTR 77 @if %.kb.y% LSS 178 (@call :kb.paint.bw)
@set ".kb.on=%.kb.esc%[48;2;%.kb.r%;%.kb.g%;%.kb.b%;38;2;%.kb.fr%;%.kb.fg%;%.kb.fb%m"
@set ".kb.off=%.kb.esc%[0m"
@goto :eof
  :kb.paint.bw
  @if %.kb.y% GEQ 128 (@set ".kb.fr=0"&@set ".kb.fg=0"&@set ".kb.fb=0") else (@set ".kb.fr=255"&@set ".kb.fg=255"&@set ".kb.fb=255")
@goto :eof

@rem kb.apply(): S in env:.kb.err
@rem   sendBrightnessAndColorToVendorScript()
:kb.apply
@set ".kb.vendor="
@for /f "delims=" %%V in ('@call "%~dp0..\vendor.bat" 2^>NUL') do @set ".kb.vendor=%%V"
  @if NOT defined .kb.vendor (@set ".kb.vendor=unknown")
@for %%F in ("%~dp0..\..\%.kb.vendor%\kbcolors.ps1") do @set ".kb.ps1=%%~fF"
  @if NOT exist "%.kb.ps1%" (@set ".kb.err=no keyboard backlight support for vendor '%.kb.vendor%': %.kb.vendor%\kbcolors.ps1 is not installed"&@goto :eof)
@set ".kb.ps=%WinDir%\System32\WindowsPowerShell\v1.0\powershell.exe"
  @if NOT exist "%.kb.ps%" (@set ".kb.err=PowerShell is required to run %.kb.vendor%\kbcolors.ps1"&@goto :eof)
@set ".kb.fl="
  @if defined .kb.tmp (@set ".kb.fl=-Temporary")
  @if defined BANIX_DRYRUN (@set ".kb.fl=%.kb.fl% -DryRun")
@set ".kb.got="
@for /f "tokens=1*" %%A in ('""%.kb.ps%" -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "%.kb.ps1%" -R %.kb.db.r% -G %.kb.db.g% -B %.kb.db.b% -Brightness %.kb.db.bright% %.kb.fl%" 2^>NUL') do @set ".kb.got=1"&@call :kb.apply.res "%%A" "%%B"
  @if NOT defined .kb.got @if NOT defined .kb.err (@set ".kb.err=%.kb.vendor%\kbcolors.ps1 gave no answer")
@goto :eof
  :kb.apply.res
  @if "%~1" == "+" (@echo(+ %~2&@goto :eof)
  @if "%~1" == "ERR" @if NOT defined .kb.err (@set ".kb.err=%~2")
@goto :eof

@rem kb.clean(): void
@rem   removeCommandVariables()
:kb.clean
@for %%P in (.kb. argv[ argk[) do @for /f "delims==" %%V in ('@set %%P 2^>NUL') do @set "%%V="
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
