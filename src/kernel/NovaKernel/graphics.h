#pragma once
#include "NovaKernel.h"

typedef union
{
    COLORREF rgb;
    struct
    {
        byte b;
        byte g;
        byte r;
        byte unused;
    };
} RGBQUAD, * PRGBQUAD;


#define RGB(r, g, b) ((UINT)(((UINT)(BYTE)(b) | (((UINT)(BYTE)(g)) << 8)) | (((UINT)(BYTE)(r)) << 16)))
#define RGB2UINT(rgb) (RGB(rgb.r, rgb.g, rgb.b))
#define UINT2RGB(uint) (COLORRGB{(BYTE)((uint >> 16) & 0xff), (BYTE)((uint >> 8) & 0xff), (BYTE)(uint & 0xff)})
#define GetRValue(rgb) (BYTE(rgb))
#define GetGValue(rgb) (BYTE(((BYTE)(rgb)) >> 8))
#define GetBValue(rgb) (BYTE((rgb) >> 16))
