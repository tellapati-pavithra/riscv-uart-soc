@echo off
setlocal
cd /d "%~dp0"
if not exist sim mkdir sim

set TOTAL=0
set FAILED=0
set SOC=rtl\alu.v rtl\regfile.v rtl\immgen.v rtl\cpu.v rtl\bus.v rtl\rom.v rtl\ram.v rtl\uart_tx.v rtl\uart_rx.v rtl\uart.v rtl\soc.v

echo Running all testbenches...
echo.

call :run counter "rtl\counter.v" tb\counter_tb.v
call :run ram     "rtl\ram.v" tb\ram_tb.v
call :run rom     "rtl\rom.v" tb\rom_tb.v
call :run uart_tx "rtl\uart_tx.v" tb\uart_tx_tb.v
call :run uart_rx "rtl\uart_tx.v rtl\uart_rx.v" tb\uart_rx_tb.v
call :run uart    "rtl\uart_tx.v rtl\uart_rx.v rtl\uart.v" tb\uart_tb.v
call :run bus     "rtl\bus.v rtl\rom.v rtl\ram.v rtl\uart_tx.v rtl\uart_rx.v rtl\uart.v" tb\bus_tb.v
call :run alu     "rtl\alu.v" tb\alu_tb.v
call :run regfile "rtl\regfile.v" tb\regfile_tb.v
call :run immgen  "rtl\immgen.v" tb\immgen_tb.v
call :run cpu     "rtl\alu.v rtl\regfile.v rtl\immgen.v rtl\cpu.v" tb\cpu_tb.v
call :run soc     "%SOC%" tb\soc_tb.v
call :run hello   "%SOC%" tb\hello_tb.v

echo.
if %FAILED%==0 (
  echo ALL %TOTAL% TESTS PASSED
) else (
  echo %FAILED% OF %TOTAL% TESTS FAILED
)
endlocal
goto :eof

:run
set /a TOTAL+=1
iverilog -o sim\%1.vvp %~2 %3 > sim\%1.build.txt 2>&1
if errorlevel 1 (
  echo [FAIL] %1 - compile error, see sim\%1.build.txt
  set /a FAILED+=1
  goto :eof
)
vvp sim\%1.vvp > sim\%1.log 2>&1
findstr /C:"FAIL" sim\%1.log > nul
if not errorlevel 1 (
  echo [FAIL] %1 - see sim\%1.log
  set /a FAILED+=1
  goto :eof
)
findstr /C:"PASS" sim\%1.log > nul
if errorlevel 1 (
  echo [FAIL] %1 - no PASS lines found, see sim\%1.log
  set /a FAILED+=1
  goto :eof
)
echo [PASS] %1
goto :eof