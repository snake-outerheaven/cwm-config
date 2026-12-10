# dwm version
VERSION = 6.4

# Customize below to fit your system

# System: OpenBSD or FreeBSD (Linux only for testing), detected automatically.
# "!=" e variaveis aninhadas funcionam no make do OpenBSD, no make do FreeBSD e no GNU make.
# Qualquer valor pode ser trocado na linha de comando: make X11INC=/outro/caminho
OS != uname -s

# paths
PREFIX = /usr/local

X11INC_OpenBSD = /usr/X11R6/include
X11LIB_OpenBSD = /usr/X11R6/lib
X11INC_FreeBSD = /usr/local/include
X11LIB_FreeBSD = /usr/local/lib
X11INC_Linux   = /usr/include
X11LIB_Linux   = /usr/lib
X11INC = ${X11INC_${OS}}
X11LIB = ${X11LIB_${OS}}

MANPREFIX_OpenBSD = ${PREFIX}/man
MANPREFIX_FreeBSD = ${PREFIX}/share/man
MANPREFIX_Linux   = ${PREFIX}/share/man
MANPREFIX = ${MANPREFIX_${OS}}

# Xinerama, comment if you don't want it
XINERAMALIBS  = -lXinerama
XINERAMAFLAGS = -DXINERAMA

# freetype
FREETYPELIBS = -lfontconfig -lXft
FREETYPEINC_OpenBSD = ${X11INC}/freetype2
FREETYPEINC_FreeBSD = /usr/local/include/freetype2
FREETYPEINC_Linux   = /usr/include/freetype2
FREETYPEINC = ${FREETYPEINC_${OS}}

# swallow: o OpenBSD acha o processo pai pelo kvm(3);
# o FreeBSD pelo sysctl(3) kern.proc.pid, sem biblioteca extra
KVMLIB_OpenBSD = -lkvm
KVMLIB = ${KVMLIB_${OS}}
XCBLIBS = -lX11-xcb -lxcb -lxcb-res


# includes and libs
INCS = -I${X11INC} -I${FREETYPEINC}
LIBS = -L${X11LIB} -lX11 ${XINERAMALIBS} ${FREETYPELIBS} ${XCBLIBS} ${KVMLIB}

# No FreeBSD, _POSIX_C_SOURCE esconde tudo que e BSD (sys/_visible.h) e
# _BSD_SOURCE nao tem efeito: sem ele o ambiente padrao mostra tudo,
# o que o swallow precisa (sys/user.h, struct kinfo_proc)
POSIXFLAGS_OpenBSD = -D_POSIX_C_SOURCE=200809L
POSIXFLAGS_Linux   = -D_POSIX_C_SOURCE=200809L
POSIXFLAGS = ${POSIXFLAGS_${OS}}

# flags
CPPFLAGS = -D_DEFAULT_SOURCE -D_BSD_SOURCE ${POSIXFLAGS} -DVERSION=\"${VERSION}\" ${XINERAMAFLAGS}
#CFLAGS   = -g -std=c99 -pedantic -Wall -O0 ${INCS} ${CPPFLAGS}
CFLAGS   = -std=c99 -pedantic -Wall -Wno-deprecated-declarations -Os ${INCS} ${CPPFLAGS}
LDFLAGS  = ${LIBS}

# Solaris
#CFLAGS = -fast ${INCS} -DVERSION=\"${VERSION}\"
#LDFLAGS = ${LIBS}

# compiler and linker
CC = cc
