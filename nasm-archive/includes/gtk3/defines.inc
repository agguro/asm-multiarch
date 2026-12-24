%ifndef _ASM_GTK3_DEFINES_INC_
%define _ASM_GTK3_DEFINES_INC_

     ; Window and Widget Layout
     %define   GTK_WINDOW_TOPLEVEL      0
     %define   GTK_WIN_POS_CENTER       1
     %define   GTK_ORIENTATION_VERTICAL 1
     %define   GTK_ALIGN_CENTER         3
     %define   GTK_FILL                 4
     %define   GTK_EXPAND               1
     %define   GTK_SHRINK               2
     %define   GTK_TOOLBAR_ICONS        0
     %define   GTK_JUSTIFY_CENTER       2

     ; GDK and Event Masks
     %define   GDK_BUTTON_PRESS_MASK    256
     %define   GTK_STATE_NORMAL         0
  %define   GTK_WIN_POS_CENTER       1
     %define   GTK_WINDOW_TOPLEVEL      0
     %define   NULL                     0
     %define   TRUE                     1
     %define   FALSE                    0
     %define   GDK_BUTTON_PRESS_MASK    256
     %define   GDK_BUTTON_PRESS         4
     %define   LEFT_MOUSE_BUTTON        1

     ; Dialog and Boolean Constants
     %define   TRUE                     1
     %define   FALSE                    0
     %define   GTK_RESPONSE_OK          -5

     %define   GTK_RESPONSE_APPLY        -10
     %define   GTK_STATE_FLAG_PRELIGHT   2
     %define   GTK_STYLE_PROVIDER_PRIORITY_USER   800
     %define  GTK_STYLE_PROVIDER_PRIORITY_APPLICATION 600
     %define  GTK_STYLE_PROVIDER_PRIORITY_FALLBACK 400
     %define  GTK_STYLE_PROVIDER_PRIORITY_THEME 200
     %define  GTK_STYLE_PROVIDER_PRIORITY_SETTINGS 100
     %define  GTK_STYLE_PROVIDER_PRIORITY_RC 0
     %define  GTK_STYLE_PROVIDER_PRIORITY_URGENT 1000
     %define  GTK_STYLE_PROVIDER_PRIORITY_OVERRIDE 2000
     %define  GTK_STYLE_PROVIDER_PRIORITY_MAX 2147483647
     %define  GTK_STYLE_PROVIDER_PRIORITY_MIN -2147483648
     %define  GTK_STYLE_PROVIDER_PRIORITY_USER 800
     %define  GTK_STYLE_PROVIDER_PRIORITY_APPLICATION 600
     %define  GTK_STYLE_PROVIDER_PRIORITY_FALLBACK 400
     %define  GTK_STYLE_PROVIDER_PRIORITY_THEME 200
     %define  GTK_STYLE_PROVIDER_PRIORITY_SETTINGS 100
     %define  GTK_STYLE_PROVIDER_PRIORITY_RC 0
     %define  GTK_STYLE_PROVIDER_PRIORITY_URGENT 1000

     %define  GTK_ORIENTATION_HORIZONTAL  0
     %define  GTK_ORIENTATION_VERTICAL    1
%endif