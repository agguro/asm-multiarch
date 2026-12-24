AC_PREREQ([2.69])
AC_INIT([hello], [1.0.0])
AC_CONFIG_SRCDIR([main.s])
AM_INIT_AUTOMAKE([foreign])
AC_CHECK_PROGS([GAS], [as], [false])
AC_CHECK_PROGS([BINUTILS_LD], [ld], [false])
AC_CHECK_PROGS([STRIP], [strip], [false])
AC_CONFIG_FILES([Makefile])
AC_OUTPUT
