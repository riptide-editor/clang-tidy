// The analyzer's check: a null pointer read where `n` is 0. The headers are clang's own.
#include <stdbool.h>
#include <stddef.h>

int first(const int *items, size_t n) {
  const int *p = NULL;
  bool some = n != 0;
  if (some) p = items;
  return *p;
}
