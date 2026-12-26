#include <stdio.h>
#include <math.h>

double slow_computation(int n) {
    double sum = 0;
    for (int a = 0; a < n; ++a)
        for (int b = 0; b < 1000; ++b)
            sum += sin(a * b) * cos(a + b);
    return sum;
}

int main(void) {
    double total = 0;
#ifdef REUSE
    double value = slow_computation(1000);
#endif
    for (int repeat = 0; repeat < 100; repeat++) {
#ifdef REUSE
        total += value;
#else
        total += slow_computation(1000);
#endif
    }
    printf("Result: %.6f\n", total);
    return 0;
}
