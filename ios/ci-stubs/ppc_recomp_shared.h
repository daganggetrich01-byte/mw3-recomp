#pragma once
#include <cstdint>
struct PPCReg { uint32_t u32; }; struct PPCContext { PPCReg r1; };
using PPCFunc = void(PPCContext&, uint8_t*);
