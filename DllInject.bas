#include once "DllInject.bi"

function GetPidByName(strProcessName as string) as DWORD
	dim hSnapshot as HANDLE = CreateToolhelp32Snapshot(TH32CS_SNAPALL,0)
	dim dwProcessId as DWORD = NULL
	if hSnapshot <> INVALID_HANDLE_VALUE then
        dim pe32ProcessInfo as PROCESSENTRY32A
        pe32ProcessInfo.dwSize = sizeof(PROCESSENTRY32A)
        dim bHas as WINBOOL = Process32FirstA(hSnapshot, @pe32ProcessInfo)
        while bHas
            if pe32ProcessInfo.szExeFile = strProcessName then
                dwProcessId = pe32ProcessInfo.th32ProcessID
                exit while
            end if
            bHas = Process32NextA(hSnapshot, @pe32ProcessInfo)
        wend
        CloseHandle (hSnapshot)
	end if
	function = dwProcessId
end function

function DllInject(dwProcessId as DWORD, strDllPath as string) as boolean
    dim hProcess as HANDLE = OpenProcess(PROCESS_ALL_ACCESS, 0, dwProcessId)
    dim hDllModule as HMODULE = NULL
    if hProcess <> NULL then
        dim dwSize as DWORD = len(strDllPath) + 1
        dim pMem as LPVOID = VirtualAllocEx(hProcess, NULL, dwSize, MEM_COMMIT, PAGE_READWRITE)
        if pMem <> NULL then
            WriteProcessMemory(hProcess, pMem, strptr(strDllPath), dwSize, NULL)
            dim pAddress as LPVOID = GetProcAddress(GetModuleHandle("kernel32.dll"), "LoadLibraryA")
            if pAddress <> NULL then
                dim hThread as HANDLE = CreateRemoteThread(hProcess, NULL, 0, pAddress, pMem, 0, NULL)
                if hThread <> NULL then
                    WaitForSingleObject(hThread, INFINITE)
                    GetExitCodeThread(hThread, @hDllModule)
                    CloseHandle(hThread)
                end if
            end if
            VirtualFreeEx(hProcess, pMem, 0, MEM_RELEASE)
        end if
        CloseHandle(hProcess)
    end if
    function = hDllModule <> NULL
end function

function DllUnload(dwProcessId as DWORD, strDllPath as string) as boolean
    dim hProcess as HANDLE = OpenProcess(PROCESS_ALL_ACCESS, 0, dwProcessId)
    dim hSnapshot as HANDLE = CreateToolhelp32Snapshot(TH32CS_SNAPMODULE, dwProcessId)
    dim hDllModule as HMODULE = NULL
    dim dwExitCode as DWORD = NULL
    if hProcess <> NULL then
        if hSnapshot <> INVALID_HANDLE_VALUE then
            dim me32ModuleInfo as MODULEENTRY32A
            me32ModuleInfo.dwSize = sizeof(MODULEENTRY32A)
            dim bHas as WINBOOL = Module32FirstA(hSnapshot, @me32ModuleInfo)
            while bHas
                if ucase(me32ModuleInfo.szModule) = ucase(strDllPath) then
                    hDllModule = me32ModuleInfo.hModule
                    exit while
                end if
                dim szFileName as zstring * MAX_PATH
                GetModuleFileNameExA(hProcess, me32ModuleInfo.hModule, @szFileName, MAX_PATH)
                if ucase(szFileName) = ucase(strDllPath) then
                    hDllModule = me32ModuleInfo.hModule
                    exit while
                end if
                bHas = Module32NextA(hSnapshot, @me32ModuleInfo)
            wend
            if hDllModule <> NULL then
                dim pAddress as LPVOID = GetProcAddress(GetModuleHandle("kernel32.dll"), "FreeLibrary")
                if pAddress <> NULL then
                    dim hThread as HANDLE = CreateRemoteThread(hProcess, NULL, 0, pAddress, hDllModule, 0, NULL)
                    if hThread <> NULL then
                        WaitForSingleObject(hThread, INFINITE)
                        GetExitCodeThread(hThread, @dwExitCode)
                        CloseHandle(hThread)
                    end if
                end if
            end if
            CloseHandle(hSnapshot)
        end if
        CloseHandle(hProcess)
    end if
    function = dwExitCode = 1
end function

