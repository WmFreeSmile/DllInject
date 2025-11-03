TARGET=test.exe test_host.exe test_lib.dll

X64=1

ifeq ($(X64),1)
FBC=fbc64
else
FBC=fbc32
endif

$(TARGET):test.bas test_host.bas test_lib.bas
	$(FBC) test.bas DllInject.bas -x test.exe
	$(FBC) test_host.bas -x test_host.exe
	$(FBC) test_lib.bas -x test_lib.dll -dylib
