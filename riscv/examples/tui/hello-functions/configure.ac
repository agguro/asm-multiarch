AC_PREREQ([2.69])
AC_INIT([hello], [1.0.0])
AC_CONFIG_SRCDIR([main.s])
AM_INIT_AUTOMAKE([foreign])
AC_CHECK_PROGS([GAS], [riscv64-linux-gnu-as], [false])
AC_CHECK_PROGS([BINUTILS_LD], [riscv64-linux-gnu-ld], [false])
AC_CHECK_PROGS([STRIP], [riscv64-linux-gnu-strip], [false])
AC_CONFIG_FILES([Makefile])
AC_OUTPUT
