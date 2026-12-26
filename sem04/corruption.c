#include <stdio.h>

typedef struct {
    int id;
    int scores[3];
} Student;

Student students[] = {{1001, {85, 92, 78}}, {1002, {90, 88, 95}}};

void curve_scores(int index, int bonus) {
    int *scores = students[index].scores;
#ifdef DEMO_BUG
    int count = 4;
#else
    int count = sizeof students[index].scores / sizeof scores[0];
#endif
    for (int i = 0; i < count; ++i) {
        scores[i] += bonus;
    }
}

int main(void) {
    int before = students[1].id;
    curve_scores(0, 5);
    int after = students[1].id;
    printf("Second ID: %d -> %d\n", before, after);
    return before != after;
}
