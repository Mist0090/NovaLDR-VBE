#pragma once
#include <stdarg.h>
#include <stdint.h>
#include <stddef.h>

typedef signed int int32_t, INT32, INT, * PINT;
typedef unsigned int uint32_t, UINT32, UINT;
typedef unsigned short uint16_t, UINT16, USHORT, * PUSHORT;
typedef signed short int16_t, INT16;
typedef unsigned char uint8_t, UINT8, BYTE, byte, UCHAR, * PUCHAR, * PBYTE, * LPBYTE;
typedef signed char int8_t, INT8, CHAR, * PCHAR, * LPCH, * PCH, * PSZ;
typedef const signed char* LPCSTR, * PCSTR;
typedef const unsigned char* LPWSTR;
typedef unsigned long long uint64_t, SIZE_T, UINT64;
typedef unsigned long ULONG, * PULONG, DWORD, COLORREF, uintptr_t;

#define TRUE 1
#define FALSE 0
#ifndef NULL
#define MAX_PATH 260
#ifdef __cplusplus
#define NULL 0
#else
#define NULL ((void *)0)
#endif
#endif
#define CONST const

#define VOID void
#define PVOID void *
#define LONG long
#define ULONG unsigned long
#define LONGLONG long long
#define ULONGLONG unsigned long long
#define BOOL int
#define FLOAT float
#define DOUBLE double
#define SHORT short

#define EXTERN_C extern "C"

#include "graphics.h"
#include "math.h"

#pragma pack(push, 1)
typedef struct {
	uint16_t mode_attributes;
	uint8_t  window_a_attributes;
	uint8_t  window_b_attributes;
	uint16_t window_granularity;
	uint16_t window_size;
	uint16_t window_a_segment;
	uint16_t window_b_segment;
	uint32_t window_function_pointer;
	uint16_t bytes_per_scanline;

	uint16_t x_resolution;
	uint16_t y_resolution;
	uint8_t  x_charsize;
	uint8_t  y_charsize;
	uint8_t  number_of_planes;
	uint8_t  bits_per_pixel;
	uint8_t  number_of_banks;
	uint8_t  memory_model;
	uint8_t  bank_size;
	uint8_t  number_of_image_pages;
	uint8_t  reserved1;

	uint8_t  red_mask_size;
	uint8_t  red_field_position;
	uint8_t  green_mask_size;
	uint8_t  green_field_position;
	uint8_t  blue_mask_size;
	uint8_t  blue_field_position;
	uint8_t  reserved_mask_size;
	uint8_t  reserved_field_position;
	uint8_t  direct_color_mode_info;

	uint32_t physical_base_pointer;
	uint32_t reserved2;
	uint16_t reserved3;
	uint16_t linear_bytes_per_scan_line;
	uint8_t  bank_number_of_image_pages;
	uint8_t  linear_number_of_image_pages;
	uint8_t  linear_red_mask_size;
	uint8_t  linear_red_field_position;
	uint8_t  linear_green_mask_size;
	uint8_t  linear_green_field_position;
	uint8_t  linear_blue_mask_size;
	uint8_t  linear_blue_field_position;
	uint8_t  linear_reserved_mask_size;
	uint8_t  linear_reserved_field_position;
	uint32_t max_pixel_clock;

	uint8_t  reserved4[190];
} vbe_mode_info_t;
#pragma pack(pop)

#define VBE_MODE_INFO_ADDRESS 0x00008200

static vbe_mode_info_t* gfx_mode = (vbe_mode_info_t*)VBE_MODE_INFO_ADDRESS;

typedef struct
{
	uint32_t fg_color;
	uint32_t bg_color;
} user_gfx_info_t;

#define WIDTH (gfx_mode->x_resolution)
#define HEIGHT (gfx_mode->y_resolution)

#define screen ((uint32_t*)gfx_mode->physical_base_pointer)