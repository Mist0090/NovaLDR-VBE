bits 16

%define TEXT_BUFFER 0x000B8000 ; Text buffer address

SetVBEMode:
    PUSHA
    XOR AX, AX
    MOV ES, AX
    MOV AX, 0x4F00
    MOV DI, vbe_info_block
    INT 0x10

    CMP AX, 0x4F
    JNE error

    MOV AX, WORD [vbe_info_block.video_mode_pointer]
    MOV [OFFSET], AX
    MOV AX, WORD [vbe_info_block.video_mode_pointer+2]
    MOV [t_segment], AX
        
    MOV FS, AX
    MOV SI, [OFFSET]

    .find_mode:
        MOV DX, [FS:SI]
        INC SI
        INC SI
        MOV [OFFSET], SI
        MOV [mode], DX

        CMP DX, WORD 0x0FFFF
        JE end_of_modes

        ; Get VBE mode info
        MOV AX, 0x4F01
        MOV CX, [mode]
        MOV DI, mode_info_block
        INT 0x10

        CMP AX, 0x4F
        JNE error

        MOV DX, [mode_info_block.x_resolution]	
        CALL print_hex
        MOV AX, 0x0E20
        INT 0x10

        MOV DX, [mode_info_block.y_resolution]
        CALL print_hex
        MOV AX, 0x0E20
        INT 0x10

        XOR DH, DH
        MOV DL, [mode_info_block.bits_per_pixel]
        CALL print_hex
        MOV AX, 0x0E0A
        INT 0x10
        MOV AL, 0x0D
        INT 0x10

        MOV AX, [width]
        CMP AX, [mode_info_block.x_resolution]
        JNE .next_mode

        MOV AX, [height]					
        CMP AX, [mode_info_block.y_resolution]
        JNE .next_mode

        MOV AL, [bpp]
        CMP AL, [mode_info_block.bits_per_pixel]
        JNE .next_mode

        ; Set VBE mode
        MOV AX, 0x4F02
        MOV BX, [mode]
        OR BX, 0x4000 ; Enable linear framebuffer
        XOR DI, DI
        INT 0x10

        CMP AX, 0x4F
        JNE error

        POPA
        RET

    .next_mode:
        MOV AX, [t_segment]
        MOV FS, AX
        MOV SI, [OFFSET]
        JMP .find_mode

    error:
        MOV AX, 0x0E46
        INT 0x10
        CLI
        HLT

    end_of_modes:
        MOV AX, 0x0E4E
        INT 0x10
        CLI
        HLT

    print_hex:
        MOV CX, 4
        .hex_loop:
            MOV AX, DX
            AND AL, 0x0F
            MOV BX, hex_to_ascii
            XLATB

            MOV BX, CX
            MOV [hexString+BX+1], AL
            ROR DX, 4
        LOOP .hex_loop 

        MOV SI, hexString
        MOV AH, 0x0E
        MOV CX, 6
        .LOOP:
            LODSB
            INT 0x10
        LOOP .LOOP
        RET

width: DW 800
height: DW 600
bpp: DB 32
OFFSET: DW 0
t_segment: DW 0
mode: DW 0

hexString: DB '0x0000'
hex_to_ascii: DB '0123456789ABCDEF'

TIMES 1024 - ($ - $$) DB 0

vbe_info_block:
	.vbe_signature: DB 'VBE2'
	.vbe_version: DW 0
	.oem_string_pointer: DD 0 
	.capabilities: DD 0
	.video_mode_pointer: DD 0
	.total_memory: DW 0
	.oem_software_rev: DW 0
	.oem_vendor_name_pointer: DD 0
	.oem_product_name_pointer: DD 0
	.oem_product_revision_pointer: DD 0
	.reserved: TIMES 222 DB 0
	.oem_data: TIMES 256 DB 0

TIMES 1536 - ($ - $$) DB 0

; 0x7C00 + 1536 (0x600) = 0x00008200
mode_info_block:
	.mode_attributes: DW 0
	.window_a_attributes: DB 0
	.window_b_attributes: DB 0
	.window_granularity: DW 0
	.window_size: DW 0
	.window_a_segment: DW 0
	.window_b_segment: DW 0
	.window_function_pointer: DD 0
	.bytes_per_scanline: DW 0

	.x_resolution: DW 0
	.y_resolution: DW 0
	.x_charsize: DB 0
	.y_charsize: DB 0
	.number_of_planes: DB 0
	.bits_per_pixel: DB 0
	.number_of_banks: DB 0
	.memory_model: DB 0
	.bank_size: DB 0
	.number_of_image_pages: DB 0
	.reserved1: DB 1

	.red_mask_size: DB 0
	.red_field_position: DB 0
	.green_mask_size: DB 0
	.green_field_position: DB 0
	.blue_mask_size: DB 0
	.blue_field_position: DB 0
	.reserved_mask_size: DB 0
	.reserved_field_position: DB 0
	.direct_color_mode_info: DB 0

	.physical_base_pointer: DD 0
	.reserved2: DD 0
	.reserved3: DW 0
	.linear_bytes_per_scan_line: DW 0
    .bank_number_of_image_pages: DB 0
    .linear_number_of_image_pages: DB 0
    .linear_red_mask_size: DB 0
    .linear_red_field_position: DB 0
    .linear_green_mask_size: DB 0
    .linear_green_field_position: DB 0
    .linear_blue_mask_size: DB 0
    .linear_blue_field_position: DB 0
    .linear_reserved_mask_size: DB 0
    .linear_reserved_field_position: DB 0
    .max_pixel_clock: DD 0

    .reserved4: TIMES 190 DB 0

bits 32
%include "src\peldr32.asm"

kernel_entry: DD 0

real_idt:
	dw 0x03FF ; Limit
	dd 0x00000000 ; Base

second_stage:
	mov al, 0x0FF
	out 0x0A1, al
	out 0x021, al ; Mask 8259A
	mov esi, KRNL_MEM_BASE ; Address of kernel in memory
	call pe_load ; Load kernel PE binary

	jmp 0x0018:.pmode16 ; Switch to 16-bit protected mode

bits 16
.pmode16:
	mov ax, 0x20
	mov ds, ax
	mov es, ax
	mov fs, ax
	mov gs, ax
	mov ss, ax ; Set 16-bit segment registers

	lidt [real_idt] ; Load real mode IVT

	mov eax, cr0
	and al, 0xFE
	mov cr0, eax ; Clear protection enable bit

	jmp 0x0000:.real_mode ; Enter real mode

.real_mode:
	xor ax, ax
	mov ds, ax
	mov es, ax
	mov fs, ax
	mov gs, ax
	mov ss, ax ; Clear segment registers

	mov al, 0x00
	out 0x0A1, al
	out 0x021, al ; Unmask 8259A
	sti

	call SetVBEMode

	cli
	mov al, 0x0FF
	out 0x0A1, al
	out 0x021, al ; Mask 8259A

	lgdt [gdt.descriptor] ; Load GDTR
	mov eax, cr0
	or al, 1
	mov cr0, eax ; Set protection enable bit

	jmp 0x0008:.pmode32 ; Re-enter 32-bit protected mode

bits 32
.pmode32:
	mov ax, 0x10
	mov ds, ax
	mov es, ax
	mov fs, ax
	mov gs, ax
	mov ss, ax ; Set segment registers

	mov eax, [kernel_entry]
	jmp eax ; Jump to kernel entry point

; ESI = String to print
; EDI = Offset in text buffer
; AH  = Color
print32:
	pushad
	xor edx, edx
	add edi, TEXT_BUFFER ; Add text buffer address to offset
.load_char:
	lodsb
	cmp al, 0x0A ; Check for newline
	je .newline
	test al, al ; If zero, stop printing
	jz .end

	mov word [edi], ax ; Write character
	add edi, 2 ; Next character
	add edx, 2 ; Save the offset for newline
	jmp .load_char
.newline:
	mov ecx, 160 ; 80 (Buffer width) * 2
	sub ecx, edx
	add edi, ecx ; Check how many spaces to add for a newline
	xor edx, edx
	jmp .load_char
.end:
	popad
	ret

times BLDR_SIZE - ($ - $$) db 0x00
incbin "src\kernel\NovaKernel.sys"
times BINARY_SIZE - ($ - $$) db 0x00