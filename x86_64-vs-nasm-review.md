# x86_64 vs. nasm-review

**No cross-tree files are byte-for-byte identical.** The tables distinguish shared example names, related implementations and sources without a clear counterpart. Click any path to open the source.

| Classification | Groups | x86_64 files | nasm-review files |
|---|---:|---:|---:|
| Same example name | 78 | 101 | 87 |
| Related examples and renamed variants | 34 | 74 | 56 |
| Only in x86_64 | 115 | 125 | 0 |
| Only in nasm-review | 38 | 0 | 51 |
| **Total** | **265** | **300** | **194** |

Scope: all 188 .asm and 112 .s files in x86_64, plus all 194 .s files in nasm-review. Counts are source files, not standalone programs. Each source occurs once in the four inventories below. Includes, build scripts and assets are excluded.

Names are case-insensitive, with context used to separate unrelated main, hello and kernel files. Related groups include renamed CGI and math examples, width-specific conversions (nibble = 4 bits through qword = 64 bits), SIMD variants and supporting files for array addition. A group can contain several versions. “Only” means no clear match under these rules, not that the same functionality is impossible elsewhere. No runtime equivalence is implied.

## Exact matches to the original NASM source

For 30 pairs, the x86_64 file is byte-identical to the **original** nasm-archive .asm behind the linked GNU as port. This is stronger evidence of shared origin than a matching name. These pairs are also included in the inventories.

| x86_64 original | nasm-review port |
|---|---|
| [examples/tui/system/bootloader16/bootloader16.asm](x86_64/examples/tui/system/bootloader16/bootloader16.asm) | [examples/system/bootloader16/bootloader16.s](nasm-review/examples/system/bootloader16/bootloader16.s) |
| [examples/tui/system/bootloader64/bootloader64.asm](x86_64/examples/tui/system/bootloader64/bootloader64.asm) | [examples/system/bootloader64/bootloader64.s](nasm-review/examples/system/bootloader64/bootloader64.s) |
| [examples/tui/ecc/calculateparity/calculateparity.asm](x86_64/examples/tui/ecc/calculateparity/calculateparity.asm) | [examples/error-checking-correcting/calculateparity.s](nasm-review/examples/error-checking-correcting/calculateparity.s) |
| [examples/tui/cgi/cgiroot/cgiroot.asm](x86_64/examples/tui/cgi/cgiroot/cgiroot.asm) | [examples/common-gateway-interface/cgiroot.s](nasm-review/examples/common-gateway-interface/cgiroot.s) |
| [examples/tui/cgi/cookies/cookies.asm](x86_64/examples/tui/cgi/cookies/cookies.asm) | [examples/common-gateway-interface/cookies.s](nasm-review/examples/common-gateway-interface/cookies.s) |
| [examples/tui/cgi/downloaddata/downloaddata.asm](x86_64/examples/tui/cgi/downloaddata/downloaddata.asm) | [examples/common-gateway-interface/downloaddata.s](nasm-review/examples/common-gateway-interface/downloaddata.s) |
| [examples/tui/system/elf64header/elf64header.asm](x86_64/examples/tui/system/elf64header/elf64header.asm) | [examples/system/elf64header/elf64header.s](nasm-review/examples/system/elf64header/elf64header.s) |
| [examples/tui/basics/Math/Factorial/Recursive/facrecursive.asm](x86_64/examples/tui/basics/Math/Factorial/Recursive/facrecursive.asm) | [examples/math/factorial/facrecursive.s](nasm-review/examples/math/factorial/facrecursive.s) |
| [examples/tui/basics/Math/Fibonacci/Iterative/fibiterative.asm](x86_64/examples/tui/basics/Math/Fibonacci/Iterative/fibiterative.asm) | [examples/math/fibonacci/fibiterative.s](nasm-review/examples/math/fibonacci/fibiterative.s) |
| [examples/tui/basics/Math/Fibonacci/Recursive/fibrecursive.asm](x86_64/examples/tui/basics/Math/Fibonacci/Recursive/fibrecursive.asm) | [examples/math/fibonacci/fibrecursive.s](nasm-review/examples/math/fibonacci/fibrecursive.s) |
| [examples/tui/ecc/hammingcode/hammingcode.asm](x86_64/examples/tui/ecc/hammingcode/hammingcode.asm) | [examples/error-checking-correcting/hammingcode.s](nasm-review/examples/error-checking-correcting/hammingcode.s) |
| [examples/tui/cgi/jsonobject/jsonobject.asm](x86_64/examples/tui/cgi/jsonobject/jsonobject.asm) | [examples/common-gateway-interface/jsonobject.s](nasm-review/examples/common-gateway-interface/jsonobject.s) |
| [examples/tui/system/bootloader16/kernel.asm](x86_64/examples/tui/system/bootloader16/kernel.asm) | [examples/system/bootloader16/kernel.s](nasm-review/examples/system/bootloader16/kernel.s) |
| [examples/tui/libraries/example/libexample.asm](x86_64/examples/tui/libraries/example/libexample.asm) | [examples/libraries/libexample.s](nasm-review/examples/libraries/libexample.s) |
| [examples/tui/modulo97/libmodulo97.asm](x86_64/examples/tui/modulo97/libmodulo97.asm) | [projects/modulo97/libmodulo97.s](nasm-review/projects/modulo97/libmodulo97.s) |
| [examples/tui/basics/Math/MinMax/minmax.asm](x86_64/examples/tui/basics/Math/MinMax/minmax.asm) | [examples/math/minmax/minmax.s](nasm-review/examples/math/minmax/minmax.s) |
| [examples/tui/modulo97/mod97template.asm](x86_64/examples/tui/modulo97/mod97template.asm) | [projects/modulo97/mod97template.s](nasm-review/projects/modulo97/mod97template.s) |
| [examples/tui/database/MySQLClientInfo/mysqlclientinfo.asm](x86_64/examples/tui/database/MySQLClientInfo/mysqlclientinfo.asm) | [examples/database/mysqlclientinfo.s](nasm-review/examples/database/mysqlclientinfo.s) |
| [examples/tui/basics/notify/notify.asm](x86_64/examples/tui/basics/notify/notify.asm) | [examples/interprocess-communication/notify/notify.s](nasm-review/examples/interprocess-communication/notify/notify.s) |
| [examples/tui/cgi/parsejsonobject/parsejsonobject.asm](x86_64/examples/tui/cgi/parsejsonobject/parsejsonobject.asm) | [examples/common-gateway-interface/parsejsonobject.s](nasm-review/examples/common-gateway-interface/parsejsonobject.s) |
| [examples/tui/cgi/postrequest/postrequest.asm](x86_64/examples/tui/cgi/postrequest/postrequest.asm) | [examples/common-gateway-interface/postrequest.s](nasm-review/examples/common-gateway-interface/postrequest.s) |
| [examples/tui/basics/QT/qtwidgetnasm/asm/qchar.asm](x86_64/examples/tui/basics/QT/qtwidgetnasm/asm/qchar.asm) | [examples/qt/qtwidgetnasm/asm/qchar.s](nasm-review/examples/qt/qtwidgetnasm/asm/qchar.s) |
| [examples/tui/cgi/querystring/querystring.asm](x86_64/examples/tui/cgi/querystring/querystring.asm) | [examples/common-gateway-interface/querystring.s](nasm-review/examples/common-gateway-interface/querystring.s) |
| [examples/tui/basics/QT/qtwidgetnasm/asm/sayhello.asm](x86_64/examples/tui/basics/QT/qtwidgetnasm/asm/sayhello.asm) | [examples/qt/qtwidgetnasm/asm/sayhello.s](nasm-review/examples/qt/qtwidgetnasm/asm/sayhello.s) |
| [examples/library/System.Sleep/sleep.asm](x86_64/examples/library/System.Sleep/sleep.asm) | [libraries/source/system/sleep.s](nasm-review/libraries/source/system/sleep.s) |
| [examples/tui/libraries/static/static.asm](x86_64/examples/tui/libraries/static/static.asm) | [examples/libraries/static/static.s](nasm-review/examples/libraries/static/static.s) |
| [examples/tui/inter-process-communication/threads/threads.asm](x86_64/examples/tui/inter-process-communication/threads/threads.asm) | [examples/interprocess-communication/threads.s](nasm-review/examples/interprocess-communication/threads.s) |
| [examples/tui/cgi/webvars/webvars.asm](x86_64/examples/tui/cgi/webvars/webvars.asm) | [examples/common-gateway-interface/webvars.s](nasm-review/examples/common-gateway-interface/webvars.s) |
| [examples/gui/X11/x11hello/x11hello.asm](x86_64/examples/gui/X11/x11hello/x11hello.asm) | [examples/X11/x11hello.s](nasm-review/examples/X11/x11hello.s) |
| [examples/gui/X11/x11info/x11info.asm](x86_64/examples/gui/X11/x11info/x11info.asm) | [examples/X11/x11info.s](nasm-review/examples/X11/x11info.s) |

## Same example name

| Example | x86_64 | nasm-review |
|---|---|---|
| aboutbox | [examples/gui/gtk3/aboutbox/aboutbox.asm](x86_64/examples/gui/gtk3/aboutbox/aboutbox.asm) | [projects/agguro/AboutBox/aboutbox.s](nasm-review/projects/agguro/AboutBox/aboutbox.s) |
| arguments | [tui/basics/arguments/arguments.s](x86_64/tui/basics/arguments/arguments.s) | [examples/basics/arguments.s](nasm-review/examples/basics/arguments.s) |
| bebankacc | [examples/tui/basics/bebankaccount/bebankacc.asm](x86_64/examples/tui/basics/bebankaccount/bebankacc.asm)<br>[examples/tui/modulo97/bebankacc.asm](x86_64/examples/tui/modulo97/bebankacc.asm) | [projects/modulo97/bebankacc.s](nasm-review/projects/modulo97/bebankacc.s) |
| bedrvrlic | [examples/tui/basics/bedriverlicense/bedrvrlic.asm](x86_64/examples/tui/basics/bedriverlicense/bedrvrlic.asm)<br>[examples/tui/modulo97/bedrvrlic.asm](x86_64/examples/tui/modulo97/bedrvrlic.asm) | [projects/modulo97/bedrvrlic.s](nasm-review/projects/modulo97/bedrvrlic.s) |
| beidcard | [examples/tui/basics/beidcard/beidcard.asm](x86_64/examples/tui/basics/beidcard/beidcard.asm)<br>[examples/tui/modulo97/beidcard.asm](x86_64/examples/tui/modulo97/beidcard.asm) | [projects/modulo97/beidcard.s](nasm-review/projects/modulo97/beidcard.s) |
| berrn | [examples/tui/basics/berijksregisternr/berrn.asm](x86_64/examples/tui/basics/berijksregisternr/berrn.asm)<br>[examples/tui/modulo97/berrn.asm](x86_64/examples/tui/modulo97/berrn.asm) | [projects/modulo97/berrn.s](nasm-review/projects/modulo97/berrn.s) |
| besiscard | [examples/tui/basics/besiscard/besiscard.asm](x86_64/examples/tui/basics/besiscard/besiscard.asm)<br>[examples/tui/modulo97/besiscard.asm](x86_64/examples/tui/modulo97/besiscard.asm) | [projects/modulo97/besiscard.s](nasm-review/projects/modulo97/besiscard.s) |
| bevatnr | [examples/tui/basics/bevatnr/bevatnr.asm](x86_64/examples/tui/basics/bevatnr/bevatnr.asm)<br>[examples/tui/modulo97/bevatnr.asm](x86_64/examples/tui/modulo97/bevatnr.asm) | [projects/modulo97/bevatnr.s](nasm-review/projects/modulo97/bevatnr.s) |
| bootloader16 | [examples/tui/system/bootloader16/bootloader16.asm](x86_64/examples/tui/system/bootloader16/bootloader16.asm) | [examples/system/bootloader16/bootloader16.s](nasm-review/examples/system/bootloader16/bootloader16.s) |
| bootloader64 | [examples/tui/system/bootloader64/bootloader64.asm](x86_64/examples/tui/system/bootloader64/bootloader64.asm) | [examples/system/bootloader64/bootloader64.s](nasm-review/examples/system/bootloader64/bootloader64.s) |
| bubblesort | [examples/tui/basics/bubblesort/bubblesort.asm](x86_64/examples/tui/basics/bubblesort/bubblesort.asm) | [projects/Bubblesort/bubblesort.s](nasm-review/projects/Bubblesort/bubblesort.s)<br>[projects/bubblesort/bubblesort.s](nasm-review/projects/bubblesort/bubblesort.s) |
| calculateparity | [examples/tui/basics/calculateparity/calculateparity.asm](x86_64/examples/tui/basics/calculateparity/calculateparity.asm)<br>[examples/tui/ecc/calculateparity/calculateparity.asm](x86_64/examples/tui/ecc/calculateparity/calculateparity.asm) | [examples/error-checking-correcting/calculateparity.s](nasm-review/examples/error-checking-correcting/calculateparity.s) |
| cgiroot | [examples/tui/basics/common-gateway-interface/get-CGI-root/cgiroot.asm](x86_64/examples/tui/basics/common-gateway-interface/get-CGI-root/cgiroot.asm)<br>[examples/tui/cgi/cgiroot/cgiroot.asm](x86_64/examples/tui/cgi/cgiroot/cgiroot.asm) | [examples/common-gateway-interface/cgiroot.s](nasm-review/examples/common-gateway-interface/cgiroot.s) |
| cpuid | [tui/basics/cpuid/cpuid.s](x86_64/tui/basics/cpuid/cpuid.s) | [examples/basics/cpuid.s](nasm-review/examples/basics/cpuid.s) |
| cwd | [tui/basics/cwd/cwd.s](x86_64/tui/basics/cwd/cwd.s) | [examples/basics/cwd.s](nasm-review/examples/basics/cwd.s) |
| daysinmonth | [lib/time/daysinmonth.s](x86_64/lib/time/daysinmonth.s) | [libraries/source/datetime/daysinmonth.s](nasm-review/libraries/source/datetime/daysinmonth.s) |
| dealcards | [tui/basics/dealcards/dealcards.s](x86_64/tui/basics/dealcards/dealcards.s) | [examples/basics/dealcards.s](nasm-review/examples/basics/dealcards.s) |
| dirinfo | [tui/basics/dirinfo/dirinfo.s](x86_64/tui/basics/dirinfo/dirinfo.s) | [examples/basics/dirinfo.s](nasm-review/examples/basics/dirinfo.s) |
| downloaddata | [examples/tui/basics/common-gateway-interface/download-data/downloaddata.asm](x86_64/examples/tui/basics/common-gateway-interface/download-data/downloaddata.asm)<br>[examples/tui/cgi/downloaddata/downloaddata.asm](x86_64/examples/tui/cgi/downloaddata/downloaddata.asm) | [examples/common-gateway-interface/downloaddata.s](nasm-review/examples/common-gateway-interface/downloaddata.s) |
| downloadfile | [examples/tui/basics/common-gateway-interface/download-a-file/downloadfile.asm](x86_64/examples/tui/basics/common-gateway-interface/download-a-file/downloadfile.asm)<br>[examples/tui/cgi/downloadfile/downloadfile.asm](x86_64/examples/tui/cgi/downloadfile/downloadfile.asm) | [examples/common-gateway-interface/downloadfile.s](nasm-review/examples/common-gateway-interface/downloadfile.s) |
| elf64header | [examples/tui/basics/elf64header/elf64header.asm](x86_64/examples/tui/basics/elf64header/elf64header.asm)<br>[examples/tui/system/elf64header/elf64header.asm](x86_64/examples/tui/system/elf64header/elf64header.asm) | [examples/system/elf64header/elf64header.s](nasm-review/examples/system/elf64header/elf64header.s) |
| exeapp1 | [examples/tui/inter-process-communication/execve/exeapp1/exeapp1.asm](x86_64/examples/tui/inter-process-communication/execve/exeapp1/exeapp1.asm) | [examples/interprocess-communication/exeapp1.s](nasm-review/examples/interprocess-communication/exeapp1.s) |
| exeapp2 | [examples/tui/inter-process-communication/execve/exeapp2/exeapp2.asm](x86_64/examples/tui/inter-process-communication/execve/exeapp2/exeapp2.asm) | [examples/interprocess-communication/exeapp2.s](nasm-review/examples/interprocess-communication/exeapp2.s) |
| exeapp3 | [examples/tui/inter-process-communication/execve/exeapp3/exeapp3.asm](x86_64/examples/tui/inter-process-communication/execve/exeapp3/exeapp3.asm) | [examples/interprocess-communication/exeapp3.s](nasm-review/examples/interprocess-communication/exeapp3.s) |
| exeapp4 | [examples/tui/inter-process-communication/execve/exeapp4/exeapp4.asm](x86_64/examples/tui/inter-process-communication/execve/exeapp4/exeapp4.asm) | [examples/interprocess-communication/exeapp4.s](nasm-review/examples/interprocess-communication/exeapp4.s) |
| extxterm | [examples/tui/inter-process-communication/ext_xterm/extxterm.asm](x86_64/examples/tui/inter-process-communication/ext_xterm/extxterm.asm) | [examples/interprocess-communication/extxterm.s](nasm-review/examples/interprocess-communication/extxterm.s)<br>[projects/ExtXTerm/extxterm.s](nasm-review/projects/ExtXTerm/extxterm.s)<br>[projects/extxterm/extxterm.s](nasm-review/projects/extxterm/extxterm.s)<br>[projects/redirect-stdout-and-stderr/extxterm.s](nasm-review/projects/redirect-stdout-and-stderr/extxterm.s) |
| forkdemo | [examples/tui/inter-process-communication/fork/forkdemo/forkdemo.asm](x86_64/examples/tui/inter-process-communication/fork/forkdemo/forkdemo.asm) | [examples/interprocess-communication/forkdemo.s](nasm-review/examples/interprocess-communication/forkdemo.s) |
| ftok | [examples/library/System.Ftok/ftok.asm](x86_64/examples/library/System.Ftok/ftok.asm)<br>[examples/tui/basics/ftok/ftok.asm](x86_64/examples/tui/basics/ftok/ftok.asm) | [libraries/source/c/ftok.s](nasm-review/libraries/source/c/ftok.s)<br>[snippets/C-CPP/ftok.s](nasm-review/snippets/C-CPP/ftok.s) |
| hammingcode | [examples/tui/basics/hammingcode/hammingcode.asm](x86_64/examples/tui/basics/hammingcode/hammingcode.asm)<br>[examples/tui/ecc/hammingcode/hammingcode.asm](x86_64/examples/tui/ecc/hammingcode/hammingcode.asm) | [examples/error-checking-correcting/hammingcode.s](nasm-review/examples/error-checking-correcting/hammingcode.s) |
| hello | [tui/basics/hello/hello.s](x86_64/tui/basics/hello/hello.s) | [examples/basics/hello.s](nasm-review/examples/basics/hello.s)<br>[support/Examples/Builds/cmake/src/asm/hello.s](nasm-review/support/Examples/Builds/cmake/src/asm/hello.s)<br>[support/Examples/Builds/qmake/hello/hello.s](nasm-review/support/Examples/Builds/qmake/hello/hello.s) |
| httpserver | [examples/tui/basics/networking/httpserver/httpserver.asm](x86_64/examples/tui/basics/networking/httpserver/httpserver.asm)<br>[examples/tui/networking/HTTP/httpserver/httpserver.asm](x86_64/examples/tui/networking/HTTP/httpserver/httpserver.asm) | [examples/networking/httpserver.s](nasm-review/examples/networking/httpserver.s) |
| inputdemo | [tui/basics/inputdemo/inputdemo.s](x86_64/tui/basics/inputdemo/inputdemo.s) | [examples/basics/inputdemo.s](nasm-review/examples/basics/inputdemo.s) |
| jsonobject | [examples/tui/basics/common-gateway-interface/get-JSON-object/jsonobject.asm](x86_64/examples/tui/basics/common-gateway-interface/get-JSON-object/jsonobject.asm)<br>[examples/tui/cgi/jsonobject/jsonobject.asm](x86_64/examples/tui/cgi/jsonobject/jsonobject.asm) | [examples/common-gateway-interface/jsonobject.s](nasm-review/examples/common-gateway-interface/jsonobject.s) |
| kernel | [examples/tui/system/bootloader16/kernel.asm](x86_64/examples/tui/system/bootloader16/kernel.asm) | [examples/system/bootloader16/kernel.s](nasm-review/examples/system/bootloader16/kernel.s) |
| keyfilter | [tui/basics/keyfilter/keyfilter.s](x86_64/tui/basics/keyfilter/keyfilter.s) | [examples/basics/keyfilter.s](nasm-review/examples/basics/keyfilter.s)<br>[projects/Keyfilter/keyfilter.s](nasm-review/projects/Keyfilter/keyfilter.s) |
| leapyear | [lib/time/leapyear.s](x86_64/lib/time/leapyear.s) | [libraries/source/datetime/leapyear.s](nasm-review/libraries/source/datetime/leapyear.s) |
| libexample | [examples/tui/libraries/example/libexample.asm](x86_64/examples/tui/libraries/example/libexample.asm) | [examples/libraries/libexample.s](nasm-review/examples/libraries/libexample.s) |
| libmodulo97 | [examples/tui/basics/libmodulo97/libmodulo97.asm](x86_64/examples/tui/basics/libmodulo97/libmodulo97.asm)<br>[examples/tui/modulo97/libmodulo97.asm](x86_64/examples/tui/modulo97/libmodulo97.asm) | [projects/modulo97/libmodulo97.s](nasm-review/projects/modulo97/libmodulo97.s) |
| minmax | [examples/tui/basics/Math/MinMax/minmax.asm](x86_64/examples/tui/basics/Math/MinMax/minmax.asm) | [examples/math/minmax/minmax.s](nasm-review/examples/math/minmax/minmax.s) |
| mod97template | [examples/tui/modulo97/mod97template.asm](x86_64/examples/tui/modulo97/mod97template.asm) | [projects/modulo97/mod97template.s](nasm-review/projects/modulo97/mod97template.s) |
| mysqlclientinfo | [examples/tui/database/MySQLClientInfo/mysqlclientinfo.asm](x86_64/examples/tui/database/MySQLClientInfo/mysqlclientinfo.asm) | [examples/database/mysqlclientinfo.s](nasm-review/examples/database/mysqlclientinfo.s) |
| mysqldatabase | [examples/tui/database/MySQLDatabase/mysqldatabase.asm](x86_64/examples/tui/database/MySQLDatabase/mysqldatabase.asm) | [examples/database/mysqldatabase.s](nasm-review/examples/database/mysqldatabase.s) |
| mysqlserverinfo | [examples/tui/database/MySQLServerInfo/mysqlserverinfo.asm](x86_64/examples/tui/database/MySQLServerInfo/mysqlserverinfo.asm) | [examples/database/mysqlserverinfo.s](nasm-review/examples/database/mysqlserverinfo.s) |
| mysqluuid | [examples/tui/database/MySQLUUID/mysqluuid.asm](x86_64/examples/tui/database/MySQLUUID/mysqluuid.asm) | [examples/database/mysqluuid.s](nasm-review/examples/database/mysqluuid.s) |
| notify | [examples/tui/basics/notify/notify.asm](x86_64/examples/tui/basics/notify/notify.asm) | [examples/interprocess-communication/notify/notify.s](nasm-review/examples/interprocess-communication/notify/notify.s) |
| pagesize | [examples/library/System.Pagesize/pagesize.asm](x86_64/examples/library/System.Pagesize/pagesize.asm) | [libraries/source/c/pagesize.s](nasm-review/libraries/source/c/pagesize.s)<br>[snippets/C-CPP/pagesize.s](nasm-review/snippets/C-CPP/pagesize.s) |
| palindrome | [tui/basics/palindrome/palindrome.s](x86_64/tui/basics/palindrome/palindrome.s) | [examples/basics/palindrome.s](nasm-review/examples/basics/palindrome.s) |
| parsejsonobject | [examples/tui/basics/common-gateway-interface/send-and-receive-JSON-object/parsejsonobject.asm](x86_64/examples/tui/basics/common-gateway-interface/send-and-receive-JSON-object/parsejsonobject.asm)<br>[examples/tui/cgi/parsejsonobject/parsejsonobject.asm](x86_64/examples/tui/cgi/parsejsonobject/parsejsonobject.asm) | [examples/common-gateway-interface/parsejsonobject.s](nasm-review/examples/common-gateway-interface/parsejsonobject.s) |
| pipedemo1 | [examples/tui/inter-process-communication/pipes/pipedemo1/pipedemo1.asm](x86_64/examples/tui/inter-process-communication/pipes/pipedemo1/pipedemo1.asm) | [examples/interprocess-communication/pipedemo1.s](nasm-review/examples/interprocess-communication/pipedemo1.s) |
| pipedemo2 | [examples/tui/inter-process-communication/pipes/pipedemo2/pipedemo2.asm](x86_64/examples/tui/inter-process-communication/pipes/pipedemo2/pipedemo2.asm) | [examples/interprocess-communication/pipedemo2.s](nasm-review/examples/interprocess-communication/pipedemo2.s) |
| pipedemo3 | [examples/tui/inter-process-communication/pipes/pipedemo3/pipedemo3.asm](x86_64/examples/tui/inter-process-communication/pipes/pipedemo3/pipedemo3.asm) | [examples/interprocess-communication/pipedemo3.s](nasm-review/examples/interprocess-communication/pipedemo3.s) |
| pipedemo4 | [examples/tui/inter-process-communication/pipes/pipedemo4/pipedemo4.asm](x86_64/examples/tui/inter-process-communication/pipes/pipedemo4/pipedemo4.asm) | [examples/interprocess-communication/pipedemo4.s](nasm-review/examples/interprocess-communication/pipedemo4.s) |
| pipedemo5 | [examples/tui/inter-process-communication/pipes/pipedemo5/pipedemo5.asm](x86_64/examples/tui/inter-process-communication/pipes/pipedemo5/pipedemo5.asm) | [examples/interprocess-communication/pipedemo5.s](nasm-review/examples/interprocess-communication/pipedemo5.s) |
| pipedemo6 | [examples/tui/inter-process-communication/pipes/pipedemo6/pipedemo6.asm](x86_64/examples/tui/inter-process-communication/pipes/pipedemo6/pipedemo6.asm) | [examples/interprocess-communication/pipedemo6.s](nasm-review/examples/interprocess-communication/pipedemo6.s) |
| printenv | [tui/basics/printenv/printenv.s](x86_64/tui/basics/printenv/printenv.s) | [examples/basics/printenv.s](nasm-review/examples/basics/printenv.s) |
| qchar | [examples/tui/basics/QT/qtwidgetnasm/asm/qchar.asm](x86_64/examples/tui/basics/QT/qtwidgetnasm/asm/qchar.asm) | [examples/qt/qtwidgetnasm/asm/qchar.s](nasm-review/examples/qt/qtwidgetnasm/asm/qchar.s) |
| quadrimester | [lib/time/quadrimester.s](x86_64/lib/time/quadrimester.s) | [libraries/source/datetime/quadrimester.s](nasm-review/libraries/source/datetime/quadrimester.s) |
| readfile | [tui/basics/readfile/readfile.s](x86_64/tui/basics/readfile/readfile.s) | [examples/basics/readfile.s](nasm-review/examples/basics/readfile.s) |
| rotatebits | [tui/basics/rotatebits/rotatebits.s](x86_64/tui/basics/rotatebits/rotatebits.s) | [examples/basics/rotatebits.s](nasm-review/examples/basics/rotatebits.s) |
| sayhello | [examples/tui/basics/QT/qtwidgetnasm/asm/sayhello.asm](x86_64/examples/tui/basics/QT/qtwidgetnasm/asm/sayhello.asm) | [examples/qt/qtwidgetnasm/asm/sayhello.s](nasm-review/examples/qt/qtwidgetnasm/asm/sayhello.s) |
| semester | [lib/time/semester.s](x86_64/lib/time/semester.s) | [libraries/source/datetime/semester.s](nasm-review/libraries/source/datetime/semester.s) |
| shared | [examples/tui/libraries/shared/shared.asm](x86_64/examples/tui/libraries/shared/shared.asm) | [examples/libraries/shared/shared.s](nasm-review/examples/libraries/shared/shared.s) |
| shiftedmonth | [lib/time/shiftedmonth.s](x86_64/lib/time/shiftedmonth.s) | [libraries/source/datetime/shiftedmonth.s](nasm-review/libraries/source/datetime/shiftedmonth.s) |
| sigfpe | [examples/tui/inter-process-communication/signals/sigFPE/sigfpe.asm](x86_64/examples/tui/inter-process-communication/signals/sigFPE/sigfpe.asm) | [examples/interprocess-communication/sigfpe.s](nasm-review/examples/interprocess-communication/sigfpe.s) |
| sleep | [examples/library/System.Sleep/sleep.asm](x86_64/examples/library/System.Sleep/sleep.asm)<br>[examples/tui/basics/sleep/sleep.asm](x86_64/examples/tui/basics/sleep/sleep.asm) | [libraries/source/system/sleep.s](nasm-review/libraries/source/system/sleep.s) |
| sslsocket | [examples/tui/networking/SSL/socket/sslsocket.asm](x86_64/examples/tui/networking/SSL/socket/sslsocket.asm) | [examples/networking/sslsocket.s](nasm-review/examples/networking/sslsocket.s) |
| static | [examples/tui/libraries/static/static.asm](x86_64/examples/tui/libraries/static/static.asm) | [examples/libraries/static/static.s](nasm-review/examples/libraries/static/static.s) |
| structmsg | [examples/tui/basics/structmsg/structmsg.asm](x86_64/examples/tui/basics/structmsg/structmsg.asm)<br>[examples/tui/modulo97/structmsg.asm](x86_64/examples/tui/modulo97/structmsg.asm) | [projects/modulo97/structmsg.s](nasm-review/projects/modulo97/structmsg.s) |
| threads | [examples/tui/inter-process-communication/threads/threads.asm](x86_64/examples/tui/inter-process-communication/threads/threads.asm) | [examples/interprocess-communication/threads.s](nasm-review/examples/interprocess-communication/threads.s) |
| trimester | [lib/time/trimester.s](x86_64/lib/time/trimester.s) | [libraries/source/datetime/trimester.s](nasm-review/libraries/source/datetime/trimester.s) |
| uuid | [tui/basics/uuid/uuid.s](x86_64/tui/basics/uuid/uuid.s) | [examples/basics/uuid.s](nasm-review/examples/basics/uuid.s) |
| waitforenterkeypress | [tui/basics/waitforenterkeypress/waitforenterkeypress.s](x86_64/tui/basics/waitforenterkeypress/waitforenterkeypress.s) | [examples/basics/waitforenterkeypress.s](nasm-review/examples/basics/waitforenterkeypress.s) |
| waitforkeypress | [tui/basics/waitforkeypress/waitforkeypress.s](x86_64/tui/basics/waitforkeypress/waitforkeypress.s) | [examples/basics/waitforkeypress.s](nasm-review/examples/basics/waitforkeypress.s) |
| webvars | [examples/tui/basics/common-gateway-interface/view-web-variables/webvars.asm](x86_64/examples/tui/basics/common-gateway-interface/view-web-variables/webvars.asm)<br>[examples/tui/cgi/webvars/webvars.asm](x86_64/examples/tui/cgi/webvars/webvars.asm) | [examples/common-gateway-interface/webvars.s](nasm-review/examples/common-gateway-interface/webvars.s) |
| winsize | [tui/basics/winsize/winsize.s](x86_64/tui/basics/winsize/winsize.s) | [examples/basics/winsize.s](nasm-review/examples/basics/winsize.s) |
| x11hello | [examples/gui/X11/x11hello/x11hello.asm](x86_64/examples/gui/X11/x11hello/x11hello.asm) | [examples/X11/x11hello.s](nasm-review/examples/X11/x11hello.s) |
| x11info | [examples/gui/X11/x11info/x11info.asm](x86_64/examples/gui/X11/x11info/x11info.asm)<br>[examples/tui/basics/x11info/x11info.asm](x86_64/examples/tui/basics/x11info/x11info.asm) | [examples/X11/x11info.s](nasm-review/examples/X11/x11info.s) |
| xorshift | [examples/tui/basics/xorshift/xorshift.asm](x86_64/examples/tui/basics/xorshift/xorshift.asm)<br>[examples/tui/pseudo_random/xor_shift/xorshift.asm](x86_64/examples/tui/pseudo_random/xor_shift/xorshift.asm)<br>[tui/pseudo_random/xor_shift/xorshift.asm](x86_64/tui/pseudo_random/xor_shift/xorshift.asm) | [examples/pseudo-random-generators/xorshift.s](nasm-review/examples/pseudo-random-generators/xorshift.s) |

## Related examples and renamed variants

| Example | x86_64 | nasm-review |
|---|---|---|
| addarrays | [tui/math/addarrays/avx/avx_addarrays.s](x86_64/tui/math/addarrays/avx/avx_addarrays.s)<br>[tui/math/addarrays/avx/main.s](x86_64/tui/math/addarrays/avx/main.s)<br>[tui/math/addarrays/avx2/avx2_addarrays.s](x86_64/tui/math/addarrays/avx2/avx2_addarrays.s)<br>[tui/math/addarrays/avx2/main.s](x86_64/tui/math/addarrays/avx2/main.s)<br>[tui/math/addarrays/avx512/avx512_addarrays.s](x86_64/tui/math/addarrays/avx512/avx512_addarrays.s)<br>[tui/math/addarrays/avx512/main.s](x86_64/tui/math/addarrays/avx512/main.s)<br>[tui/math/addarrays/fpu/fpu_addarrays.s](x86_64/tui/math/addarrays/fpu/fpu_addarrays.s)<br>[tui/math/addarrays/fpu/main.s](x86_64/tui/math/addarrays/fpu/main.s)<br>[tui/math/addarrays/gpr/gpr_addarrays.s](x86_64/tui/math/addarrays/gpr/gpr_addarrays.s)<br>[tui/math/addarrays/gpr/main.s](x86_64/tui/math/addarrays/gpr/main.s)<br>[tui/math/addarrays/multithread/avx2_addarrays_float.s](x86_64/tui/math/addarrays/multithread/avx2_addarrays_float.s)<br>[tui/math/addarrays/multithread/avx2_thread_bridge.s](x86_64/tui/math/addarrays/multithread/avx2_thread_bridge.s)<br>[tui/math/addarrays/multithread/generate_data.s](x86_64/tui/math/addarrays/multithread/generate_data.s)<br>[tui/math/addarrays/multithread/main_threaded.s](x86_64/tui/math/addarrays/multithread/main_threaded.s)<br>[tui/math/addarrays/scalar/main.s](x86_64/tui/math/addarrays/scalar/main.s)<br>[tui/math/addarrays/scalar/scalar_addarrays.s](x86_64/tui/math/addarrays/scalar/scalar_addarrays.s)<br>[tui/math/addarrays/sse/main.s](x86_64/tui/math/addarrays/sse/main.s)<br>[tui/math/addarrays/sse/sse_addarrays.s](x86_64/tui/math/addarrays/sse/sse_addarrays.s) | [examples/avx/avxAddArrays/addarrays.s](nasm-review/examples/avx/avxAddArrays/addarrays.s) |
| appiconmem | [examples/gui/gtk3/appiconmemory/appiconmemory.asm](x86_64/examples/gui/gtk3/appiconmemory/appiconmemory.asm) | [projects/agguro/AppIconMemory/appiconmem.s](nasm-review/projects/agguro/AppIconMemory/appiconmem.s) |
| bcd2ascii_uint16 | [lib/conversion/bcd2ascii_uint16.s](x86_64/lib/conversion/bcd2ascii_uint16.s) | [examples/conversion-routines/wordbcd2ascii.s](nasm-review/examples/conversion-routines/wordbcd2ascii.s)<br>[snippets/Conversion-routines/Number-bases/wordbcd2ascii.s](nasm-review/snippets/Conversion-routines/Number-bases/wordbcd2ascii.s) |
| bcd2ascii_uint32 | [lib/conversion/bcd2ascii_uint32.s](x86_64/lib/conversion/bcd2ascii_uint32.s) | [examples/conversion-routines/dwordbcd2ascii.s](nasm-review/examples/conversion-routines/dwordbcd2ascii.s)<br>[snippets/Conversion-routines/Number-bases/dwordbcd2ascii.s](nasm-review/snippets/Conversion-routines/Number-bases/dwordbcd2ascii.s) |
| bcd2ascii_uint4 | [lib/conversion/bcd2ascii_uint4.s](x86_64/lib/conversion/bcd2ascii_uint4.s) | [examples/conversion-routines/nibblebcd2ascii.s](nasm-review/examples/conversion-routines/nibblebcd2ascii.s)<br>[snippets/Conversion-routines/Number-bases/nibblebcd2ascii.s](nasm-review/snippets/Conversion-routines/Number-bases/nibblebcd2ascii.s) |
| bcd2ascii_uint64 | [lib/conversion/bcd2ascii_uint64.s](x86_64/lib/conversion/bcd2ascii_uint64.s) | [examples/conversion-routines/qwordbcd2ascii.s](nasm-review/examples/conversion-routines/qwordbcd2ascii.s)<br>[snippets/Conversion-routines/Number-bases/qwordbcd2ascii.s](nasm-review/snippets/Conversion-routines/Number-bases/qwordbcd2ascii.s) |
| bcd2ascii_uint8 | [lib/conversion/bcd2ascii_uint8.s](x86_64/lib/conversion/bcd2ascii_uint8.s) | [examples/conversion-routines/bytebcd2ascii.s](nasm-review/examples/conversion-routines/bytebcd2ascii.s)<br>[snippets/Conversion-routines/Number-bases/bytebcd2ascii.s](nasm-review/snippets/Conversion-routines/Number-bases/bytebcd2ascii.s) |
| bcd2bin_uint16 | [lib/conversion/bcd2bin_uint16.s](x86_64/lib/conversion/bcd2bin_uint16.s) | [examples/conversion-routines/wordbcd2bin.s](nasm-review/examples/conversion-routines/wordbcd2bin.s)<br>[snippets/Conversion-routines/Number-bases/wordbcd2bin.s](nasm-review/snippets/Conversion-routines/Number-bases/wordbcd2bin.s) |
| bcd2bin_uint32 | [lib/conversion/bcd2bin_uint32.s](x86_64/lib/conversion/bcd2bin_uint32.s) | [examples/conversion-routines/dwordbcd2bin.s](nasm-review/examples/conversion-routines/dwordbcd2bin.s)<br>[snippets/Conversion-routines/Number-bases/dwordbcd2bin.s](nasm-review/snippets/Conversion-routines/Number-bases/dwordbcd2bin.s) |
| bcd2bin_uint4 | [lib/conversion/bcd2bin_uint4.s](x86_64/lib/conversion/bcd2bin_uint4.s) | [examples/conversion-routines/nibblebcd2bin.s](nasm-review/examples/conversion-routines/nibblebcd2bin.s)<br>[snippets/Conversion-routines/Number-bases/nibblebcd2bin.s](nasm-review/snippets/Conversion-routines/Number-bases/nibblebcd2bin.s) |
| bcd2bin_uint64 | [lib/conversion/bcd2bin_uint64.s](x86_64/lib/conversion/bcd2bin_uint64.s) | [examples/conversion-routines/qwordbcd2bin.s](nasm-review/examples/conversion-routines/qwordbcd2bin.s)<br>[snippets/Conversion-routines/Number-bases/qwordbcd2bin.s](nasm-review/snippets/Conversion-routines/Number-bases/qwordbcd2bin.s) |
| bcd2bin_uint8 | [lib/conversion/bcd2bin_uint8.s](x86_64/lib/conversion/bcd2bin_uint8.s) | [examples/conversion-routines/bytebcd2bin.s](nasm-review/examples/conversion-routines/bytebcd2bin.s)<br>[snippets/Conversion-routines/Number-bases/bytebcd2bin.s](nasm-review/snippets/Conversion-routines/Number-bases/bytebcd2bin.s) |
| bin2bcd_uint16 | [lib/conversion/bin2bcdP_uint16.s](x86_64/lib/conversion/bin2bcdP_uint16.s)<br>[lib/conversion/bin2bcdU_uint16.s](x86_64/lib/conversion/bin2bcdU_uint16.s)<br>[lib/conversion/bin2bcd_uint16.s](x86_64/lib/conversion/bin2bcd_uint16.s) | [examples/conversion-routines/wordbin2bcd.s](nasm-review/examples/conversion-routines/wordbin2bcd.s)<br>[snippets/Conversion-routines/Number-bases/wordbin2bcd.s](nasm-review/snippets/Conversion-routines/Number-bases/wordbin2bcd.s) |
| bin2bcd_uint32 | [lib/conversion/bin2bcdP_uint32.s](x86_64/lib/conversion/bin2bcdP_uint32.s)<br>[lib/conversion/bin2bcdU_uint32.s](x86_64/lib/conversion/bin2bcdU_uint32.s)<br>[lib/conversion/bin2bcd_uint32.s](x86_64/lib/conversion/bin2bcd_uint32.s) | [examples/conversion-routines/dwordbin2bcd.s](nasm-review/examples/conversion-routines/dwordbin2bcd.s)<br>[snippets/Conversion-routines/Number-bases/dwordbin2bcd.s](nasm-review/snippets/Conversion-routines/Number-bases/dwordbin2bcd.s) |
| bin2bcd_uint4 | [lib/conversion/bin2bcdP_uint4.s](x86_64/lib/conversion/bin2bcdP_uint4.s)<br>[lib/conversion/bin2bcdU_uint4.s](x86_64/lib/conversion/bin2bcdU_uint4.s)<br>[lib/conversion/bin2bcd_uint4.s](x86_64/lib/conversion/bin2bcd_uint4.s) | [examples/conversion-routines/nibblebin2bcd.s](nasm-review/examples/conversion-routines/nibblebin2bcd.s)<br>[snippets/Conversion-routines/Number-bases/nibblebin2bcd.s](nasm-review/snippets/Conversion-routines/Number-bases/nibblebin2bcd.s) |
| bin2bcd_uint64 | [lib/conversion/bin2bcdP_uint64.s](x86_64/lib/conversion/bin2bcdP_uint64.s)<br>[lib/conversion/bin2bcdU_uint64.s](x86_64/lib/conversion/bin2bcdU_uint64.s)<br>[lib/conversion/bin2bcd_uint64.s](x86_64/lib/conversion/bin2bcd_uint64.s) | [examples/conversion-routines/qwordbin2bcd.s](nasm-review/examples/conversion-routines/qwordbin2bcd.s)<br>[snippets/Conversion-routines/Number-bases/qwordbin2bcd.s](nasm-review/snippets/Conversion-routines/Number-bases/qwordbin2bcd.s) |
| bin2bcd_uint8 | [lib/conversion/bin2bcdP_uint8.s](x86_64/lib/conversion/bin2bcdP_uint8.s)<br>[lib/conversion/bin2bcdU_uint8.s](x86_64/lib/conversion/bin2bcdU_uint8.s)<br>[lib/conversion/bin2bcd_uint8.s](x86_64/lib/conversion/bin2bcd_uint8.s) | [examples/conversion-routines/bytebin2bcd.s](nasm-review/examples/conversion-routines/bytebin2bcd.s)<br>[snippets/Conversion-routines/Number-bases/bytebin2bcd.s](nasm-review/snippets/Conversion-routines/Number-bases/bytebin2bcd.s) |
| bin2hexascii_uint16 | [lib/conversion/bin2hexascii_uint16.s](x86_64/lib/conversion/bin2hexascii_uint16.s) | [examples/conversion-routines/wordbin2hexascii.s](nasm-review/examples/conversion-routines/wordbin2hexascii.s)<br>[snippets/Conversion-routines/Number-bases/wordbin2hexascii.s](nasm-review/snippets/Conversion-routines/Number-bases/wordbin2hexascii.s) |
| bin2hexascii_uint32 | [lib/conversion/bin2hexascii_uint32.s](x86_64/lib/conversion/bin2hexascii_uint32.s) | [examples/conversion-routines/dwordbin2hexascii.s](nasm-review/examples/conversion-routines/dwordbin2hexascii.s)<br>[snippets/Conversion-routines/Number-bases/dwordbin2hexascii.s](nasm-review/snippets/Conversion-routines/Number-bases/dwordbin2hexascii.s) |
| bin2hexascii_uint4 | [lib/conversion/bin2hexascii_uint4.s](x86_64/lib/conversion/bin2hexascii_uint4.s) | [examples/conversion-routines/nibblebin2hexascii.s](nasm-review/examples/conversion-routines/nibblebin2hexascii.s)<br>[snippets/Conversion-routines/Number-bases/nibblebin2hexascii.s](nasm-review/snippets/Conversion-routines/Number-bases/nibblebin2hexascii.s) |
| bin2hexascii_uint64 | [lib/conversion/bin2hexascii_uint64.s](x86_64/lib/conversion/bin2hexascii_uint64.s) | [examples/conversion-routines/qwordbin2hexascii.s](nasm-review/examples/conversion-routines/qwordbin2hexascii.s)<br>[snippets/Conversion-routines/Number-bases/qwordbin2hexascii.s](nasm-review/snippets/Conversion-routines/Number-bases/qwordbin2hexascii.s) |
| bin2hexascii_uint8 | [lib/conversion/bin2hexascii_uint8.s](x86_64/lib/conversion/bin2hexascii_uint8.s) | [examples/conversion-routines/bytebin2hexascii.s](nasm-review/examples/conversion-routines/bytebin2hexascii.s)<br>[snippets/Conversion-routines/Number-bases/bytebin2hexascii.s](nasm-review/snippets/Conversion-routines/Number-bases/bytebin2hexascii.s) |
| checkparitybit | [examples/tui/basics/checkparity/checkparity.asm](x86_64/examples/tui/basics/checkparity/checkparity.asm)<br>[examples/tui/ecc/checkparity/checkparity.asm](x86_64/examples/tui/ecc/checkparity/checkparity.asm) | [examples/error-checking-correcting/checkparitybit.s](nasm-review/examples/error-checking-correcting/checkparitybit.s) |
| congruentialrng | [examples/tui/basics/congruentialrng/congruentialrng.asm](x86_64/examples/tui/basics/congruentialrng/congruentialrng.asm)<br>[examples/tui/pseudo_random/liblcg/liblcg.asm](x86_64/examples/tui/pseudo_random/liblcg/liblcg.asm)<br>[tui/pseudo_random/liblcg/liblcg.asm](x86_64/tui/pseudo_random/liblcg/liblcg.asm) | [examples/pseudo-random-generators/congruentialrng.s](nasm-review/examples/pseudo-random-generators/congruentialrng.s) |
| cookies | [examples/tui/basics/common-gateway-interface/set-cookies/setcookie.asm](x86_64/examples/tui/basics/common-gateway-interface/set-cookies/setcookie.asm)<br>[examples/tui/cgi/cookies/cookies.asm](x86_64/examples/tui/cgi/cookies/cookies.asm) | [examples/common-gateway-interface/cookies.s](nasm-review/examples/common-gateway-interface/cookies.s) |
| facrecursive | [examples/tui/basics/Math/Factorial/Recursive/facrecursive.asm](x86_64/examples/tui/basics/Math/Factorial/Recursive/facrecursive.asm)<br>[examples/tui/basics/factorialrecursive/facrec.asm](x86_64/examples/tui/basics/factorialrecursive/facrec.asm) | [examples/math/factorial/facrecursive.s](nasm-review/examples/math/factorial/facrecursive.s) |
| fibiterative | [examples/tui/basics/Math/Fibonacci/Iterative/fibiterative.asm](x86_64/examples/tui/basics/Math/Fibonacci/Iterative/fibiterative.asm)<br>[examples/tui/basics/fibonacciiteratively/fibonacci.asm](x86_64/examples/tui/basics/fibonacciiteratively/fibonacci.asm) | [examples/math/fibonacci/fibiterative.s](nasm-review/examples/math/fibonacci/fibiterative.s) |
| fibrecursive | [examples/tui/basics/Math/Fibonacci/Recursive/fibrecursive.asm](x86_64/examples/tui/basics/Math/Fibonacci/Recursive/fibrecursive.asm)<br>[examples/tui/basics/fibonaccirecursively/fibrec.asm](x86_64/examples/tui/basics/fibonaccirecursively/fibrec.asm) | [examples/math/fibonacci/fibrecursive.s](nasm-review/examples/math/fibonacci/fibrecursive.s) |
| mt19937-32 | [examples/tui/pseudo_random/mersenne_twister/MT19937/MT19937.asm](x86_64/examples/tui/pseudo_random/mersenne_twister/MT19937/MT19937.asm)<br>[tui/pseudo_random/mersenne_twister/MT19937/MT19937.asm](x86_64/tui/pseudo_random/mersenne_twister/MT19937/MT19937.asm) | [examples/pseudo-random-generators/MT19937-32.s](nasm-review/examples/pseudo-random-generators/MT19937-32.s)<br>[projects/mersenne-twister/MT19937-32/MT19937-32.s](nasm-review/projects/mersenne-twister/MT19937-32/MT19937-32.s) |
| mt19937-64 | [examples/tui/pseudo_random/mersenne_twister/MT19937-64/MT19937-64.asm](x86_64/examples/tui/pseudo_random/mersenne_twister/MT19937-64/MT19937-64.asm)<br>[tui/pseudo_random/mersenne_twister/MT19937-64/MT19937-64.asm](x86_64/tui/pseudo_random/mersenne_twister/MT19937-64/MT19937-64.asm) | [projects/mersenne-twister/MT19937-64/mt19937_64.s](nasm-review/projects/mersenne-twister/MT19937-64/mt19937_64.s) |
| postrequest | [examples/tui/basics/common-gateway-interface/get-POST-parameters/getpostparams.asm](x86_64/examples/tui/basics/common-gateway-interface/get-POST-parameters/getpostparams.asm)<br>[examples/tui/cgi/postrequest/postrequest.asm](x86_64/examples/tui/cgi/postrequest/postrequest.asm) | [examples/common-gateway-interface/postrequest.s](nasm-review/examples/common-gateway-interface/postrequest.s) |
| querystring | [examples/tui/basics/common-gateway-interface/get-GET-parameters/geturlparams.asm](x86_64/examples/tui/basics/common-gateway-interface/get-GET-parameters/geturlparams.asm)<br>[examples/tui/cgi/querystring/querystring.asm](x86_64/examples/tui/cgi/querystring/querystring.asm) | [examples/common-gateway-interface/querystring.s](nasm-review/examples/common-gateway-interface/querystring.s) |
| sockettest | [examples/tui/basics/networking/httpserver/sockettest/sockettest.asm](x86_64/examples/tui/basics/networking/httpserver/sockettest/sockettest.asm)<br>[examples/tui/basics/networking/httpsocket/httpsocket.asm](x86_64/examples/tui/basics/networking/httpsocket/httpsocket.asm)<br>[examples/tui/networking/HTTP/httpclient/httpclient.asm](x86_64/examples/tui/networking/HTTP/httpclient/httpclient.asm) | [examples/networking/sockettest.s](nasm-review/examples/networking/sockettest.s) |
| strlen | [lib/strings/strlen.s](x86_64/lib/strings/strlen.s) | [manuals/Agner-Fog/asmexamples/strlen32.s](nasm-review/manuals/Agner-Fog/asmexamples/strlen32.s)<br>[manuals/Agner-Fog/asmexamples/strlenSSE2.s](nasm-review/manuals/Agner-Fog/asmexamples/strlenSSE2.s) |

## Only in x86_64

| Example | x86_64 |
|---|---|
| applicationicon | [examples/gui/gtk3/applicationicon/applicationicon.asm](x86_64/examples/gui/gtk3/applicationicon/applicationicon.asm) |
| bcd2ascii_uint128 | [lib/conversion/bcd2ascii_uint128.s](x86_64/lib/conversion/bcd2ascii_uint128.s) |
| bcd2ascii_uint256 | [lib/conversion/bcd2ascii_uint256.s](x86_64/lib/conversion/bcd2ascii_uint256.s) |
| bcd2bin | [examples/tui/basics/bcd2bin/bcd2bin.asm](x86_64/examples/tui/basics/bcd2bin/bcd2bin.asm) |
| bcd2bin_uint128 | [lib/conversion/bcd2bin_uint128.s](x86_64/lib/conversion/bcd2bin_uint128.s) |
| bcd2bin_uint256 | [lib/conversion/bcd2bin_uint256.s](x86_64/lib/conversion/bcd2bin_uint256.s) |
| bin2bcd | [examples/tui/basics/bin2bcd/bin2bcd.asm](x86_64/examples/tui/basics/bin2bcd/bin2bcd.asm) |
| bin2bcd_big | [lib/conversion/bin2bcd_big.s](x86_64/lib/conversion/bin2bcd_big.s) |
| bin2bcd_uint128 | [lib/conversion/bin2bcdP_uint128.s](x86_64/lib/conversion/bin2bcdP_uint128.s)<br>[lib/conversion/bin2bcdU_uint128.s](x86_64/lib/conversion/bin2bcdU_uint128.s)<br>[lib/conversion/bin2bcd_uint128.s](x86_64/lib/conversion/bin2bcd_uint128.s) |
| bin2bcd_uint256 | [lib/conversion/bin2bcdP_uint256.s](x86_64/lib/conversion/bin2bcdP_uint256.s)<br>[lib/conversion/bin2bcdU_uint256.s](x86_64/lib/conversion/bin2bcdU_uint256.s)<br>[lib/conversion/bin2bcd_uint256.s](x86_64/lib/conversion/bin2bcd_uint256.s) |
| bin2hex_uint128 | [lib/conversion/bin2hex_uint128.s](x86_64/lib/conversion/bin2hex_uint128.s) |
| bin2hex_uint256 | [lib/conversion/bin2hex_uint256.s](x86_64/lib/conversion/bin2hex_uint256.s) |
| bin2hexascii_uint128 | [lib/conversion/bin2hexascii_uint128.s](x86_64/lib/conversion/bin2hexascii_uint128.s) |
| bin2hexascii_uint256 | [lib/conversion/bin2hexascii_uint256.s](x86_64/lib/conversion/bin2hexascii_uint256.s) |
| bits128tobinary | [examples/tui/basics/bits128tobinary/bits128tobinary.asm](x86_64/examples/tui/basics/bits128tobinary/bits128tobinary.asm) |
| bits128todecimal | [examples/tui/basics/bits128todecimal/bits128todecimal.asm](x86_64/examples/tui/basics/bits128todecimal/bits128todecimal.asm) |
| bits128tohexadecimal | [examples/tui/basics/bits128tohexadecimal/bits128tohexadecimal.asm](x86_64/examples/tui/basics/bits128tohexadecimal/bits128tohexadecimal.asm) |
| bits128tooctal | [examples/tui/basics/bits128tooctal/bits128tooctal.asm](x86_64/examples/tui/basics/bits128tooctal/bits128tooctal.asm) |
| centeredwindow | [examples/gui/gtk3/centeredwindow/centeredwindow.asm](x86_64/examples/gui/gtk3/centeredwindow/centeredwindow.asm) |
| chaos_demo | [examples/tui/pseudo_random/chaos_demo/chaos_demo.asm](x86_64/examples/tui/pseudo_random/chaos_demo/chaos_demo.asm)<br>[tui/pseudo_random/chaos_demo/chaos_demo.asm](x86_64/tui/pseudo_random/chaos_demo/chaos_demo.asm)<br>[tui/pseudo_random/chaos_demo/chaos_demo.s](x86_64/tui/pseudo_random/chaos_demo/chaos_demo.s) |
| colorselection | [examples/gui/gtk3/colorselection/colorselection.asm](x86_64/examples/gui/gtk3/colorselection/colorselection.asm) |
| disconncallback | [examples/gui/gtk3/disconncallback/disconncallback.asm](x86_64/examples/gui/gtk3/disconncallback/disconncallback.asm) |
| dragndrop | [examples/gui/gtk3/dragndrop/dragndrop.asm](x86_64/examples/gui/gtk3/dragndrop/dragndrop.asm) |
| dynamic-library hello | [examples/tui/basics/dynamic-library/hello.asm](x86_64/examples/tui/basics/dynamic-library/hello.asm) |
| entersignal | [examples/gui/gtk3/entersignal/entersignal.asm](x86_64/examples/gui/gtk3/entersignal/entersignal.asm) |
| eventssignals | [examples/gui/gtk3/eventssignals/eventssignals.asm](x86_64/examples/gui/gtk3/eventssignals/eventssignals.asm) |
| exeapp1 hello | [examples/tui/inter-process-communication/execve/exeapp1/hello.asm](x86_64/examples/tui/inter-process-communication/execve/exeapp1/hello.asm) |
| fisher_yates_shuffle | [lib/math/fisher_yates_shuffle.s](x86_64/lib/math/fisher_yates_shuffle.s) |
| fontselection | [examples/gui/gtk3/fontselection/fontselection.asm](x86_64/examples/gui/gtk3/fontselection/fontselection.asm) |
| forkprimer | [examples/tui/inter-process-communication/fork/forkprimer/forkprimer.asm](x86_64/examples/tui/inter-process-communication/fork/forkprimer/forkprimer.asm) |
| ftpsocket | [examples/tui/basics/networking/ftpsocket/ftpsocket.asm](x86_64/examples/tui/basics/networking/ftpsocket/ftpsocket.asm) |
| generator_template | [examples/tui/pseudo_random/generator_template/generator_template.asm](x86_64/examples/tui/pseudo_random/generator_template/generator_template.asm)<br>[tui/pseudo_random/generator_template/generator_template.asm](x86_64/tui/pseudo_random/generator_template/generator_template.asm) |
| gpm_mouse_client | [examples/tui/basics/mouse-programming/gpm_mouse_client/gpm_mouse_client.asm](x86_64/examples/tui/basics/mouse-programming/gpm_mouse_client/gpm_mouse_client.asm) |
| gpm_mouse_modifiers | [examples/tui/basics/mouse-programming/gpm_mouse_modifiers/gpm_mouse_modifiers.asm](x86_64/examples/tui/basics/mouse-programming/gpm_mouse_modifiers/gpm_mouse_modifiers.asm) |
| gpm_ncurses_menu | [examples/tui/basics/mouse-programming/gpm_ncurses_menu/gpm_ncurses_menu.asm](x86_64/examples/tui/basics/mouse-programming/gpm_ncurses_menu/gpm_ncurses_menu.asm) |
| gpm_roi_windows | [examples/tui/basics/mouse-programming/gpm_roi_windows/gpm_roi_windows.asm](x86_64/examples/tui/basics/mouse-programming/gpm_roi_windows/gpm_roi_windows.asm) |
| gtkalignment | [examples/gui/gtk3/gtkalignment/gtkalignment.asm](x86_64/examples/gui/gtk3/gtkalignment/gtkalignment.asm) |
| gtkbutton | [examples/gui/gtk3/gtkbutton/gtkbutton.asm](x86_64/examples/gui/gtk3/gtkbutton/gtkbutton.asm) |
| gtkcheckbutton | [examples/gui/gtk3/gtkcheckbutton/gtkcheckbutton.asm](x86_64/examples/gui/gtk3/gtkcheckbutton/gtkcheckbutton.asm) |
| gtkcombobox | [examples/gui/gtk3/gtkcombobox/gtkcombobox.asm](x86_64/examples/gui/gtk3/gtkcombobox/gtkcombobox.asm) |
| gtkentry | [examples/gui/gtk3/gtkentry/gtkentry.asm](x86_64/examples/gui/gtk3/gtkentry/gtkentry.asm) |
| gtkfixed | [examples/gui/gtk3/gtkfixed/gtkfixed.asm](x86_64/examples/gui/gtk3/gtkfixed/gtkfixed.asm) |
| gtkframe | [examples/gui/gtk3/gtkframe/gtkframe.asm](x86_64/examples/gui/gtk3/gtkframe/gtkframe.asm) |
| gtkiconview | [examples/gui/gtk3/gtkiconview/gtkiconview.asm](x86_64/examples/gui/gtk3/gtkiconview/gtkiconview.asm) |
| gtkmarkuplabel | [examples/gui/gtk3/gtkmarkuplabel/gtkmarkuplabel.asm](x86_64/examples/gui/gtk3/gtkmarkuplabel/gtkmarkuplabel.asm) |
| gtkseparators | [examples/gui/gtk3/gtkseparators/gtkseparators.asm](x86_64/examples/gui/gtk3/gtkseparators/gtkseparators.asm) |
| gtkstatusbar | [examples/gui/gtk3/gtkstatusbar/gtkstatusbar.asm](x86_64/examples/gui/gtk3/gtkstatusbar/gtkstatusbar.asm) |
| gtktable | [examples/gui/gtk3/gtktable/gtktable.asm](x86_64/examples/gui/gtk3/gtktable/gtktable.asm) |
| gtkvbox | [examples/gui/gtk3/gtkvbox/gtkvbox.asm](x86_64/examples/gui/gtk3/gtkvbox/gtkvbox.asm) |
| hci_inquiry_scan | [examples/tui/basics/bluetooth/hci_inquiry_scan/hci_inquiry_scan.asm](x86_64/examples/tui/basics/bluetooth/hci_inquiry_scan/hci_inquiry_scan.asm) |
| imagemenu | [examples/gui/gtk3/imagemenu/imagemenu.asm](x86_64/examples/gui/gtk3/imagemenu/imagemenu.asm) |
| inc-dec | [examples/gui/gtk3/inc-dec/inc-dec.asm](x86_64/examples/gui/gtk3/inc-dec/inc-dec.asm) |
| ip2hex | [examples/tui/basics/networking/ip2hex/ip2hex.asm](x86_64/examples/tui/basics/networking/ip2hex/ip2hex.asm) |
| kirk | [examples/tui/inter-process-communication/message-queues/kirk.asm](x86_64/examples/tui/inter-process-communication/message-queues/kirk.asm) |
| l2cap-client | [examples/tui/basics/bluetooth/logical-link-control-and-adaptation-protocol/l2cap-client/l2cap-client.asm](x86_64/examples/tui/basics/bluetooth/logical-link-control-and-adaptation-protocol/l2cap-client/l2cap-client.asm) |
| l2cap_server | [examples/tui/basics/bluetooth/logical-link-control-and-adaptation-protocol/l2cap-server/l2cap_server.asm](x86_64/examples/tui/basics/bluetooth/logical-link-control-and-adaptation-protocol/l2cap-server/l2cap_server.asm) |
| libchaos | [examples/tui/pseudo_random/libchaos/libchaos.asm](x86_64/examples/tui/pseudo_random/libchaos/libchaos.asm)<br>[tui/pseudo_random/libchaos/libchaos.s](x86_64/tui/pseudo_random/libchaos/libchaos.s) |
| libhello | [examples/tui/basics/dynamic-library/libhello.asm](x86_64/examples/tui/basics/dynamic-library/libhello.asm)<br>[examples/tui/basics/static-library/libhello.asm](x86_64/examples/tui/basics/static-library/libhello.asm) |
| libpyfunctions | [examples/tui/python_module/libpyfunctions.asm](x86_64/examples/tui/python_module/libpyfunctions.asm) |
| lockdemo | [examples/tui/inter-process-communication/file-locking/lockdemo.asm](x86_64/examples/tui/inter-process-communication/file-locking/lockdemo.asm) |
| merge_shuffle | [lib/math/merge_shuffle.s](x86_64/lib/math/merge_shuffle.s) |
| move-event | [examples/gui/gtk3/move-event/move-event.asm](x86_64/examples/gui/gtk3/move-event/move-event.asm) |
| msgdialogs | [examples/gui/gtk3/msgdialogs/msgdialogs.asm](x86_64/examples/gui/gtk3/msgdialogs/msgdialogs.asm) |
| nlz | [lib/math/nlz.s](x86_64/lib/math/nlz.s) |
| popcount | [lib/math/popcount.s](x86_64/lib/math/popcount.s) |
| print_stringz | [lib/io/print_stringz.s](x86_64/lib/io/print_stringz.s) |
| print_uint8array | [lib/io/print_uint8array.s](x86_64/lib/io/print_uint8array.s) |
| rawpostdata | [examples/tui/basics/common-gateway-interface/view-raw-POSTed-data/rawpostdata.asm](x86_64/examples/tui/basics/common-gateway-interface/view-raw-POSTed-data/rawpostdata.asm) |
| rfcomm_client | [examples/tui/basics/bluetooth/radio-frequency-communication/rfcomm-client/rfcomm_client.asm](x86_64/examples/tui/basics/bluetooth/radio-frequency-communication/rfcomm-client/rfcomm_client.asm) |
| rfcomm_server | [examples/tui/basics/bluetooth/radio-frequency-communication/rfcomm-server/rfcomm_server.asm](x86_64/examples/tui/basics/bluetooth/radio-frequency-communication/rfcomm-server/rfcomm_server.asm) |
| rotatenbitsleft | [examples/tui/basics/rotatenbitsleft/rotatenbitsleft.asm](x86_64/examples/tui/basics/rotatenbitsleft/rotatenbitsleft.asm) |
| sattolo_shuffle | [lib/math/sattolo_shuffle.s](x86_64/lib/math/sattolo_shuffle.s) |
| semdemo | [examples/tui/inter-process-communication/semaphores/sem-demo/semdemo.asm](x86_64/examples/tui/inter-process-communication/semaphores/sem-demo/semdemo.asm) |
| semrm | [examples/tui/inter-process-communication/semaphores/sem-demo/semrm.asm](x86_64/examples/tui/inter-process-communication/semaphores/sem-demo/semrm.asm) |
| set_flush_timout | [examples/tui/basics/bluetooth/set_flush_timeout/set_flush_timout.asm](x86_64/examples/tui/basics/bluetooth/set_flush_timeout/set_flush_timout.asm) |
| sigint | [examples/tui/inter-process-communication/signals/sigint/sigint.asm](x86_64/examples/tui/inter-process-communication/signals/sigint/sigint.asm) |
| signed_rotate | [lib/math/signed_rotate.s](x86_64/lib/math/signed_rotate.s) |
| sigusr | [examples/tui/inter-process-communication/signals/sigusr1/sigusr.asm](x86_64/examples/tui/inter-process-communication/signals/sigusr1/sigusr.asm) |
| simplemenu | [examples/gui/gtk3/simplemenu/simplemenu.asm](x86_64/examples/gui/gtk3/simplemenu/simplemenu.asm) |
| simplewindow | [examples/gui/gtk3/simplewindow/simplewindow.asm](x86_64/examples/gui/gtk3/simplewindow/simplewindow.asm) |
| smc_example1 | [examples/tui/self_modifying_code/32bits/smc_example1/smc_example1.asm](x86_64/examples/tui/self_modifying_code/32bits/smc_example1/smc_example1.asm)<br>[examples/tui/self_modifying_code/64bits/example1/smc_example1.asm](x86_64/examples/tui/self_modifying_code/64bits/example1/smc_example1.asm) |
| smc_example2 | [examples/tui/self_modifying_code/32bits/smc_example2/smc_example2.asm](x86_64/examples/tui/self_modifying_code/32bits/smc_example2/smc_example2.asm) |
| smc_example3 | [examples/tui/self_modifying_code/32bits/smc_example3/smc_example3.asm](x86_64/examples/tui/self_modifying_code/32bits/smc_example3/smc_example3.asm) |
| smc_example4 | [examples/tui/self_modifying_code/64bits/example4/smc_example4.asm](x86_64/examples/tui/self_modifying_code/64bits/example4/smc_example4.asm) |
| socket | [examples/tui/basics/networking/socket/socket.asm](x86_64/examples/tui/basics/networking/socket/socket.asm) |
| speak | [examples/tui/inter-process-communication/fifos-named-pipes/speak.asm](x86_64/examples/tui/inter-process-communication/fifos-named-pipes/speak.asm) |
| spock | [examples/tui/inter-process-communication/message-queues/spock.asm](x86_64/examples/tui/inter-process-communication/message-queues/spock.asm) |
| sqlite-opendatabase | [examples/tui/basics/database/sqlite/sqlite-open-a-database/sqlite-opendatabase.asm](x86_64/examples/tui/basics/database/sqlite/sqlite-open-a-database/sqlite-opendatabase.asm) |
| static-library hello | [examples/tui/basics/static-library/hello.asm](x86_64/examples/tui/basics/static-library/hello.asm) |
| statusbar | [examples/gui/gtk3/statusbar/statusbar.asm](x86_64/examples/gui/gtk3/statusbar/statusbar.asm) |
| switchcase_gpr | [lib/strings/switchcase_gpr.s](x86_64/lib/strings/switchcase_gpr.s) |
| switchcase_xmm | [lib/strings/switchcase_xmm.s](x86_64/lib/strings/switchcase_xmm.s) |
| switchcase_ymm | [lib/strings/switchcase_ymm.s](x86_64/lib/strings/switchcase_ymm.s) |
| switchcase_zmm | [lib/strings/switchcase_zmm.s](x86_64/lib/strings/switchcase_zmm.s) |
| tick | [examples/tui/inter-process-communication/fifos-named-pipes/tick.asm](x86_64/examples/tui/inter-process-communication/fifos-named-pipes/tick.asm) |
| timer | [examples/gui/gtk3/timer/timer.asm](x86_64/examples/gui/gtk3/timer/timer.asm) |
| tolower_gpr | [lib/strings/tolower_gpr.s](x86_64/lib/strings/tolower_gpr.s) |
| tolower_xmm | [lib/strings/tolower_xmm.s](x86_64/lib/strings/tolower_xmm.s) |
| tolower_ymm | [lib/strings/tolower_ymm.s](x86_64/lib/strings/tolower_ymm.s) |
| tolower_zmm | [lib/strings/tolower_zmm.s](x86_64/lib/strings/tolower_zmm.s) |
| toolbar | [examples/gui/gtk3/toolbar/toolbar.asm](x86_64/examples/gui/gtk3/toolbar/toolbar.asm) |
| toupper_gpr | [lib/strings/toupper_gpr.s](x86_64/lib/strings/toupper_gpr.s) |
| toupper_xmm | [lib/strings/toupper_xmm.s](x86_64/lib/strings/toupper_xmm.s) |
| toupper_ymm | [lib/strings/toupper_ymm.s](x86_64/lib/strings/toupper_ymm.s) |
| toupper_zmm | [lib/strings/toupper_zmm.s](x86_64/lib/strings/toupper_zmm.s) |
| u64toa | [lib/conversion/u64toa.s](x86_64/lib/conversion/u64toa.s) |
| u64tobin | [lib/conversion/u64tobin.s](x86_64/lib/conversion/u64tobin.s) |
| u64tohex | [lib/conversion/u64tohex.s](x86_64/lib/conversion/u64tohex.s) |
| undoredo | [examples/gui/gtk3/undoredo/undoredo.asm](x86_64/examples/gui/gtk3/undoredo/undoredo.asm) |
| unzip | [examples/tui/compressing/unzip/unzip.asm](x86_64/examples/tui/compressing/unzip/unzip.asm) |
| unzip_docx_hack | [examples/tui/basics/compressing/unzip_docx_hack/unzip_docx_hack.asm](x86_64/examples/tui/basics/compressing/unzip_docx_hack/unzip_docx_hack.asm) |
| weekend | [lib/time/weekend.s](x86_64/lib/time/weekend.s) |
| windows | [examples/gui/gtk3/windows/windows.asm](x86_64/examples/gui/gtk3/windows/windows.asm) |
| zip | [examples/tui/compressing/zip/zip.asm](x86_64/examples/tui/compressing/zip/zip.asm) |
| zip_docx_hack | [examples/tui/basics/compressing/zip_docx_hack/zip_docx_hack.asm](x86_64/examples/tui/basics/compressing/zip_docx_hack/zip_docx_hack.asm) |

## Only in nasm-review

| Example | nasm-review |
|---|---|
| biorhythm | [projects/biorhythm/biorhythm.s](nasm-review/projects/biorhythm/biorhythm.s) |
| bits | [projects/OOP/Bits/bits.s](nasm-review/projects/OOP/Bits/bits.s) |
| boot CD kernel | [projects/BootCDROM/kernel/kernel.s](nasm-review/projects/BootCDROM/kernel/kernel.s)<br>[projects/boot-cdrom/kernel/kernel.s](nasm-review/projects/boot-cdrom/kernel/kernel.s) |
| bootcat | [projects/BootCDROM/bootcat/bootcat.s](nasm-review/projects/BootCDROM/bootcat/bootcat.s)<br>[projects/boot-cdrom/bootcat/bootcat.s](nasm-review/projects/boot-cdrom/bootcat/bootcat.s) |
| bootloader | [projects/BootCDROM/bootloader/bootloader.s](nasm-review/projects/BootCDROM/bootloader/bootloader.s)<br>[projects/boot-cdrom/bootloader/bootloader.s](nasm-review/projects/boot-cdrom/bootloader/bootloader.s) |
| databus | [projects/OOP/Databus/databus.s](nasm-review/projects/OOP/Databus/databus.s) |
| easter | [projects/Easter/easter.s](nasm-review/projects/Easter/easter.s) |
| fpubcd2hex | [examples/conversion-routines/fpubcd2hex.s](nasm-review/examples/conversion-routines/fpubcd2hex.s)<br>[snippets/Conversion-routines/Number-bases/fpubcd2hex.s](nasm-review/snippets/Conversion-routines/Number-bases/fpubcd2hex.s) |
| fpuhex2bcd | [examples/conversion-routines/fpuhex2bcd.s](nasm-review/examples/conversion-routines/fpuhex2bcd.s)<br>[snippets/Conversion-routines/Number-bases/fpuhex2bcd.s](nasm-review/snippets/Conversion-routines/Number-bases/fpuhex2bcd.s) |
| gtk3_window build example | [support/Examples/Builds/automake/gtk3_window/main.s](nasm-review/support/Examples/Builds/automake/gtk3_window/main.s) |
| hash | [examples/gimp-toolkit/glib2.0/hash.s](nasm-review/examples/gimp-toolkit/glib2.0/hash.s) |
| hello build example | [support/Examples/Builds/automake/hello/main.s](nasm-review/support/Examples/Builds/automake/hello/main.s) |
| hexdump | [projects/hexdump/hexdump.s](nasm-review/projects/hexdump/hexdump.s) |
| isatty | [projects/IsaTTy/isatty.s](nasm-review/projects/IsaTTy/isatty.s)<br>[projects/isatty/isatty.s](nasm-review/projects/isatty/isatty.s) |
| josephus | [projects/Josephus-Problem/josephus_problem.s](nasm-review/projects/Josephus-Problem/josephus_problem.s)<br>[projects/josephus-problem/josephus.s](nasm-review/projects/josephus-problem/josephus.s) |
| list | [examples/gimp-toolkit/glib2.0/list.s](nasm-review/examples/gimp-toolkit/glib2.0/list.s) |
| mainwindow | [support/Examples/Builds/automake/gtk3_window/mainwindow.s](nasm-review/support/Examples/Builds/automake/gtk3_window/mainwindow.s) |
| memcpysse2 | [manuals/Agner-Fog/asmexamples/memcpySSE2.s](nasm-review/manuals/Agner-Fog/asmexamples/memcpySSE2.s) |
| memmovesse2 | [manuals/Agner-Fog/asmexamples/memmoveSSE2.s](nasm-review/manuals/Agner-Fog/asmexamples/memmoveSSE2.s) |
| memsetsse2 | [manuals/Agner-Fog/asmexamples/memsetSSE2.s](nasm-review/manuals/Agner-Fog/asmexamples/memsetSSE2.s) |
| mysqlversion | [support/Examples/Builds/qmake/mysqlversion/mysqlversion.s](nasm-review/support/Examples/Builds/qmake/mysqlversion/mysqlversion.s) |
| optimizingstep0 | [projects/Bubblesort/optimizingstep0.s](nasm-review/projects/Bubblesort/optimizingstep0.s)<br>[projects/bubblesort/optimizingstep0.s](nasm-review/projects/bubblesort/optimizingstep0.s) |
| optimizingstep1 | [projects/Bubblesort/optimizingstep1.s](nasm-review/projects/Bubblesort/optimizingstep1.s)<br>[projects/bubblesort/optimizingstep1.s](nasm-review/projects/bubblesort/optimizingstep1.s) |
| optimizingstep2 | [projects/Bubblesort/optimizingstep2.s](nasm-review/projects/Bubblesort/optimizingstep2.s)<br>[projects/bubblesort/optimizingstep2.s](nasm-review/projects/bubblesort/optimizingstep2.s) |
| pem1 | [projects/boot-cdrom/pem1/pem1.s](nasm-review/projects/boot-cdrom/pem1/pem1.s) |
| pem2 | [projects/boot-cdrom/pem2/pem2.s](nasm-review/projects/boot-cdrom/pem2/pem2.s) |
| pem3 | [projects/boot-cdrom/pem3/pem3.s](nasm-review/projects/boot-cdrom/pem3/pem3.s) |
| print | [support/Examples/Builds/automake/hello/print.s](nasm-review/support/Examples/Builds/automake/hello/print.s) |
| quadraticequations | [projects/quadraticequations/quadraticequations.s](nasm-review/projects/quadraticequations/quadraticequations.s) |
| shell | [projects/BootCDROM/shell/shell.s](nasm-review/projects/BootCDROM/shell/shell.s) |
| sudoku_solver | [projects/sudoku_solver/sudoku_solver.s](nasm-review/projects/sudoku_solver/sudoku_solver.s) |
| switchcase | [examples/conversion-routines/switchcase.s](nasm-review/examples/conversion-routines/switchcase.s)<br>[snippets/Conversion-routines/Strings/switchcase.s](nasm-review/snippets/Conversion-routines/Strings/switchcase.s) |
| tolower | [examples/conversion-routines/tolower.s](nasm-review/examples/conversion-routines/tolower.s)<br>[snippets/Conversion-routines/Strings/tolower.s](nasm-review/snippets/Conversion-routines/Strings/tolower.s) |
| toupper | [examples/conversion-routines/toupper.s](nasm-review/examples/conversion-routines/toupper.s)<br>[snippets/Conversion-routines/Strings/toupper.s](nasm-review/snippets/Conversion-routines/Strings/toupper.s) |
| tree | [examples/gimp-toolkit/glib2.0/tree.s](nasm-review/examples/gimp-toolkit/glib2.0/tree.s) |
| vatchecker | [projects/vatchecker/vatchecker.s](nasm-review/projects/vatchecker/vatchecker.s) |
| vatchecker-cgi | [projects/vatchecker/vatchecker-cgi.s](nasm-review/projects/vatchecker/vatchecker-cgi.s) |
| viesvatchecker | [projects/viesvatchecker/viesvatchecker.s](nasm-review/projects/viesvatchecker/viesvatchecker.s) |
