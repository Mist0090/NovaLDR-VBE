#include "NovaKernel.h"

void main(void)
{
	while (1)
	{
		for (int x = 0; x < WIDTH * HEIGHT; x++)
			screen[x] = xor128()%0xFFFFFF;
	}
}