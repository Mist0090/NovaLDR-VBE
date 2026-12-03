@echo off
mkdir bin

nasm -f bin src\boot.asm -o bin\mbr.img

pause

cd bin
call vmdk.bat