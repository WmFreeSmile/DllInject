#include once "Windows.bi"
#include once "win/tlhelp32.bi"
#include once "win/psapi.bi" 

declare function GetPidByName(strProcessName as string) as DWORD
declare function DllInject(dwProcessId as DWORD, strDllPath as string) as boolean
declare function DllUnload(dwProcessId as DWORD, strDllPath as string) as boolean
