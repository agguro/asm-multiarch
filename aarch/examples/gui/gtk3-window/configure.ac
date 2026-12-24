AC_PREREQ([2.69])
AC_INIT([window], [1.0.0])
AC_CONFIG_SRCDIR([main.s])
AM_INIT_AUTOMAKE([foreign])
AC_CHECK_PROGS([GAS], [aarch64-linux-gnu-as], [false])
AC_CHECK_PROGS([BINUTILS_LD], [aarch64-linux-gnu-ld], [false])
AC_CHECK_PROGS([STRIP], [aarch64-linux-gnu-strip], [false])
AC_ARG_ENABLE([objects-only], [AS_HELP_STRING([--enable-objects-only],
    [assemble without linking or requiring GTK development files])])
AM_CONDITIONAL([ONLY_OBJECTS], [test "x$enable_objects_only" = xyes])
AS_IF([test "x$enable_objects_only" != xyes], [
    PKG_CHECK_MODULES([GTK], [glib-2.0 >= 2.56.0 gtk+-3.0 >= 3.22.0])
])
AC_CONFIG_FILES([Makefile])
AC_OUTPUT
