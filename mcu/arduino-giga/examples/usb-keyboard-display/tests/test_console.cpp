// SPDX-License-Identifier: Apache-2.0
#include <cassert>
#include <string>
#include <vector>
#include <iostream>
#include "../terminal.cpp"

TestSerial Serial;
extern "C" { ApplicationTypeDef Appli_state = APPLICATION_READY; }
extern "C" int keyboard_display_init() { return 0; }
extern "C" uint32_t azerty_decode(uint32_t key,uint32_t mod,uint32_t cap) {
    (void)mod; (void)cap; return key;
}
static std::vector<std::string> commands;
static bool fail_next = false;
extern "C" int draw_relay(const char *cmd, uint32_t n) {
    assert(n == strlen(cmd) && n < 96 && n > 0);
    commands.emplace_back(cmd);
    if (fail_next) { fail_next=false; return 2; }
    return 0;
}
static void type(const char *s) {
    while (*s) input_codepoint((unsigned char)*s++);
}
int main() {
    setup();
    assert(keyboard_started && display_ok && row == 0 && col == 0);
    assert(commands.front() == "clear");
    const auto init_count=commands.size();
    type("clear");
    assert(col == 5 && cells[0][0]=='c' && cells[0][4]=='r');
    for (size_t i=init_count;i<commands.size();++i) assert(commands[i]!="clear");
    input_codepoint(10);
    assert(row==1 && col==0);
    type("AZERTY");
    input_codepoint(8);
    assert(row==1 && col==5 && cells[1][5]==0);
    input_codepoint(0xe9);
    assert(cells[1][5]==0xe9 && col==6);
    input_codepoint(0x20ac);
    assert(cells[1][6]==0x20ac);
    input_codepoint(9);
    assert(col==8);
    input_codepoint(27);
    assert(row==0 && col==0 && cells[0][0]==0);
    for (unsigned i=0;i<COLS;++i) input_codepoint('X');
    assert(row==1 && col==0 && cells[0][COLS-1]=='X');
    input_codepoint(8);
    assert(row==0 && col==COLS-1 && cells[0][COLS-1]==0);
    input_codepoint(27);
    type("first");
    input_codepoint(10);
    type("second");
    for (unsigned i=0;i<ROWS-1;++i) input_codepoint(10);
    assert(row==ROWS-1 && col==0 && cells[0][0]=='s');
    assert(cells[ROWS-1][0]==0);
    // Duplicate reports do not generate typematic repeats.
    HID_KEYBD_Info_TypeDef rep{};
    rep.keys[0]='A';
    process_report(rep);
    process_report(rep);
    assert(col==1);
    rep.keys[0]=0;
    process_report(rep);
    rep.keys[0]='A';
    process_report(rep);
    assert(col==2);
    // Cancellation after a failed mailbox operation.
    fail_next=true;
    input_codepoint('B');
    assert(!display_ok);
    const auto end_count=commands.size();
    input_codepoint('C');
    assert(commands.size()==end_count);
    for (const auto &cmd : commands) std::cout << cmd << '\n';
}
