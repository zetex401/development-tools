#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int main(void) {
    char *text = malloc(32);
    if (text == NULL) return 1;
    strcpy(text, "Hello, world!");
    puts(text);
#ifdef DEMO_BUG
    free(text);
#endif
    text[0] = 'J';
    puts(text);
#ifndef DEMO_BUG
    free(text);
#endif
    return 0;
}
