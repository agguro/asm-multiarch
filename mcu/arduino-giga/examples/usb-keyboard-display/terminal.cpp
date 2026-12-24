// SPDX-License-Identifier: Apache-2.0
// Standalone USB keyboard text console. M7 receives keyboard reports,
// M4 renders the text via the existing ASCII graphics mailbox.
// Typed strings are never executed as commands.
#include <Arduino.h>
#include <USBHostGiga.h>
#include <Arduino_GigaDisplay_GFX.h>  // Link the tested panel driver
#include <stdio.h>
#include <string.h>

extern "C" uint32_t azerty_decode(uint32_t, uint32_t, uint32_t);
extern "C" int keyboard_display_init();
extern "C" int draw_relay(const char *, uint32_t);
extern "C" ApplicationTypeDef Appli_state;

Keyboard keyboard;
static constexpr unsigned COLS = 66, ROWS = 24;
static constexpr unsigned CELL_W = 12, CELL_H = 20;
static uint32_t cells[ROWS][COLS];
static unsigned row_used[ROWS];
static unsigned row = 0, col = 0;
static uint8_t previous[6] = {};
static bool caps = false;
static bool display_ok = false;
static bool keyboard_started = false;

// Only internal renderer commands reach the M4 parser.
static bool send_draw(const char *command) {
    if (!display_ok) return false;
    const size_t n = strlen(command);
    if (!n || n >= 96 || draw_relay(command, n) != 0) {
        display_ok = false;
        if (Serial) Serial.println("M4 display mailbox failed; reset required.");
        return false;
    }
    return true;
}

static void rect(bool white, unsigned x0, unsigned y0, unsigned x1, unsigned y1) {
    char cmd[64];
    snprintf(cmd, sizeof(cmd), "fillrect %s,%u,%u,%u,%u",
             white ? "white" : "black", x0, y0, x1, y1);
    send_draw(cmd);
}

static void show_ascii(unsigned x, unsigned y, const char *text) {
    char cmd[96];
    const int n = snprintf(cmd, sizeof(cmd), "text white,%u,%u,2,%s", x, y, text);
    if (n > 0 && n < (int)sizeof(cmd)) send_draw(cmd);
}

// Accented Latin letters reuse the M4's 5x7 glyphs; the top/bottom
// margins contain small accent strokes, also rendered by the M4.
enum Mark : uint8_t { NONE, ACUTE, GRAVE, CIRCUMFLEX, DIAERESIS, CEDILLA };
struct Letter { char base; Mark mark; };

static Letter letter(uint32_t cp) {
    if (cp >= 32 && cp <= 126) return {(char)cp, NONE};
    switch (cp) {
        case 0x00e9: return {'e', ACUTE}; case 0x00c9: return {'E', ACUTE};
        case 0x00e8: return {'e', GRAVE}; case 0x00c8: return {'E', GRAVE};
        case 0x00e0: return {'a', GRAVE}; case 0x00c0: return {'A', GRAVE};
        case 0x00f9: return {'u', GRAVE}; case 0x00d9: return {'U', GRAVE};
        case 0x00e7: return {'c', CEDILLA}; case 0x00c7: return {'C', CEDILLA};
        case 0x00e2: return {'a', CIRCUMFLEX}; case 0x00c2: return {'A', CIRCUMFLEX};
        case 0x00ea: return {'e', CIRCUMFLEX}; case 0x00ca: return {'E', CIRCUMFLEX};
        case 0x00ee: return {'i', CIRCUMFLEX}; case 0x00ce: return {'I', CIRCUMFLEX};
        case 0x00f4: return {'o', CIRCUMFLEX}; case 0x00d4: return {'O', CIRCUMFLEX};
        case 0x00fb: return {'u', CIRCUMFLEX}; case 0x00db: return {'U', CIRCUMFLEX};
        case 0x00e4: return {'a', DIAERESIS}; case 0x00c4: return {'A', DIAERESIS};
        case 0x00eb: return {'e', DIAERESIS}; case 0x00cb: return {'E', DIAERESIS};
        case 0x00ef: return {'i', DIAERESIS}; case 0x00cf: return {'I', DIAERESIS};
        case 0x00f6: return {'o', DIAERESIS}; case 0x00d6: return {'O', DIAERESIS};
        case 0x00fc: return {'u', DIAERESIS}; case 0x00dc: return {'U', DIAERESIS};
        default: return {'?', NONE};
    }
}

// Additional 5x7 symbols as row masks. Each run of pixels is sent as
// one filled rectangle; no framebuffer access from this CPU.
static const uint8_t *symbol(uint32_t cp) {
    static const uint8_t euro[7] = {7,8,30,8,28,8,7};
    static const uint8_t pound[7] = {6,9,8,30,8,8,31};
    static const uint8_t section[7] = {14,16,14,17,14,1,14};
    static const uint8_t degree[7] = {6,9,9,6,0,0,0};
    static const uint8_t squared[7] = {14,1,6,8,15,0,0};
    static const uint8_t cubed[7] = {14,1,6,1,14,0,0};
    static const uint8_t micro[7] = {0,0,17,17,17,30,16};
    static const uint8_t diaeresis[7] = {10,10,0,0,0,0,0};
    switch (cp) {
        case 0x20ac: return euro; case 0x00a3: return pound;
        case 0x00a7: return section; case 0x00b0: return degree;
        case 0x00b2: return squared; case 0x00b3: return cubed;
        case 0x00b5: return micro; case 0x00a8: return diaeresis;
        default: return nullptr;
    }
}

static void draw_cell(unsigned r, unsigned c, uint32_t cp) {
    const unsigned x = c * CELL_W, y = r * CELL_H;
    if (!cp || cp == ' ') return;
    if (const uint8_t *glyph = symbol(cp)) {
        for (unsigned gy = 0; gy < 7; ++gy) {
            unsigned gx = 0;
            while (gx < 5) {
                if (!(glyph[gy] & (16u >> gx))) { ++gx; continue; }
                unsigned start = gx++;
                while (gx < 5 && (glyph[gy] & (16u >> gx))) ++gx;
                rect(true, x + 2*start, y + 4 + 2*gy,
                     x + 2*gx - 1, y + 5 + 2*gy);
            }
        }
        return;
    }
    const Letter l = letter(cp);
    char str[2] = {l.base, 0};
    show_ascii(x, y+4, str);
    switch (l.mark) {
        case ACUTE:
            rect(true,x+4,y+2,x+5,y+3);
            rect(true,x+6,y,x+7,y+1);
            break;
        case GRAVE:
            rect(true,x+2,y,x+3,y+1);
            rect(true,x+4,y+2,x+5,y+3);
            break;
        case CIRCUMFLEX:
            rect(true,x+4,y,x+5,y+1);
            rect(true,x+2,y+2,x+3,y+3);
            rect(true,x+6,y+2,x+7,y+3);
            break;
        case DIAERESIS:
            rect(true,x+2,y+1,x+3,y+2);
            rect(true,x+6,y+1,x+7,y+2);
            break;
        case CEDILLA:
            rect(true,x+3,y+18,x+5,y+19);
            break;
        default: break;
    }
}

// Redraw contiguous ASCII runs in a single mailbox command per run.
static void redraw_screen() {
    if (!send_draw("clear")) return;
    for (unsigned r = 0; r < ROWS; ++r) {
        unsigned c = 0;
        while (c < COLS) {
            const uint32_t cp = cells[r][c];
            if (!cp || cp == ' ') { ++c; continue; }
            if (cp >= 32 && cp <= 126) {
                char run[COLS+1];
                const unsigned start = c;
                unsigned n = 0;
                while (c < COLS && cells[r][c] >= 32 && cells[r][c] <= 126)
                    run[n++] = (char)cells[r][c++];
                run[n] = 0;
                show_ascii(start*CELL_W, r*CELL_H+4, run);
            } else {
                draw_cell(r,c,cp);
                ++c;
            }
        }
    }
}

static void cursor(bool visible) {
    const unsigned x = col*CELL_W, y = row*CELL_H;
    rect(visible,x,y+18,x+9,y+19);
}

static void advance_row() {
    col = 0;
    if (++row < ROWS) return;
    memmove(cells, cells+1, sizeof(cells)-sizeof(cells[0]));
    memset(cells[ROWS-1],0,sizeof(cells[0]));
    memmove(row_used,row_used+1,sizeof(row_used)-sizeof(row_used[0]));
    row_used[ROWS-1]=0;
    row = ROWS-1;
    redraw_screen();
}

static void input_codepoint(uint32_t cp) {
    if (!display_ok || !cp || (cp < 32 && cp != 8 && cp != 9 && cp != 10 && cp != 27)) return;
    cursor(false);
    if (cp == 27) {
        memset(cells,0,sizeof(cells));
        memset(row_used,0,sizeof(row_used));
        row = col = 0;
        send_draw("clear");
    } else if (cp == 10) {
        advance_row();
    } else if (cp == 8) {
        if (col) --col;
        else if (row) { --row; col = row_used[row] ? row_used[row]-1 : 0; }
        cells[row][col] = 0;
        if (row_used[row] > col) row_used[row] = col;
        rect(false,col*CELL_W,row*CELL_H,
             col*CELL_W+CELL_W-1,row*CELL_H+CELL_H-1);
    } else if (cp == 9) {
        const unsigned spaces = 4 - (col % 4);
        for (unsigned i=0;i<spaces;++i) {
            cells[row][col] = ' ';
            if (row_used[row] < col+1) row_used[row] = col+1;
            rect(false,col*CELL_W,row*CELL_H,
                 col*CELL_W+CELL_W-1,row*CELL_H+CELL_H-1);
            if (++col == COLS) advance_row();
        }
    } else {
        cells[row][col] = cp;
        if (row_used[row] < col+1) row_used[row] = col+1;
        rect(false,col*CELL_W,row*CELL_H,
             col*CELL_W+CELL_W-1,row*CELL_H+CELL_H-1);
        draw_cell(row,col,cp);
        if (++col == COLS) advance_row();
    }
    cursor(true);
}

static void process_report(const HID_KEYBD_Info_TypeDef &report) {
    const uint8_t mod =
        (report.lctrl ? 1 : 0) | (report.lshift ? 2 : 0) |
        (report.lalt ? 4 : 0) | (report.lgui ? 8 : 0) |
        (report.rctrl ? 16 : 0) | (report.rshift ? 32 : 0) |
        (report.ralt ? 64 : 0) | (report.rgui ? 128 : 0);
    for (uint8_t key : report.keys) if (key >= 1 && key <= 3) return;
    for (size_t i = 0; i < sizeof(report.keys); ++i) {
        const uint8_t key = report.keys[i];
        if (!key || memchr(previous,key,sizeof(previous)) ||
            memchr(report.keys,key,i)) continue;
        if (key == 0x39) caps = !caps;
        else input_codepoint(azerty_decode(key,mod,caps));
    }
    memcpy(previous,report.keys,sizeof(previous));
}

void setup() {
    Serial.begin(115200); // optional diagnostics, never wait for a laptop
    display_ok = keyboard_display_init() == 0;
    if (display_ok) {
        send_draw("clear"); // first ACK verifies the existing M4 firmware
        cursor(true);
    }
    if (display_ok) {
        pinMode(PA_15, OUTPUT);
        keyboard.begin();
        keyboard_started = true;
    }
}

void loop() {
    if (keyboard_started) {
        if (Appli_state == APPLICATION_DISCONNECT || Appli_state == APPLICATION_IDLE)
            memset(previous,0,sizeof(previous));
        while (keyboard.available()) process_report(keyboard.read());
    }
    delay(1);
}
