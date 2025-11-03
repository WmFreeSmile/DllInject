#include once "DllInject.bi"

dim dwProcessId as DWORD = GetPidByName("test_host.exe")
if dwProcessId = NULL then
    print "Process not found"
    end
end if

if DllInject(dwProcessId, "test_lib.dll") = false then
    print "Dll injection failed"
    end
else
    print "Dll injection success"
end if

if DllUnload(dwProcessId, "test_lib.dll") = false then
    print "Dll unload failed"
    end
else
    print "Dll unload success"
end if