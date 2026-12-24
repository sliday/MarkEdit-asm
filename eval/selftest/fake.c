// Test stand-in for medit: sends its arguments to selftest/server.py, which answers from the oracle.
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <sys/stat.h>
#include <sys/un.h>
#include <unistd.h>
static void all(int fd, const char *p, size_t n) { while (n) { ssize_t k = write(fd, p, n); if (k <= 0) exit(1); p += k; n -= k; } }
static void get(int fd, char *p, size_t n) { while (n) { ssize_t k = read(fd, p, n); if (k <= 0) exit(1); p += k; n -= k; } }
int main(int argc, char **argv) {
  struct sockaddr_un a = {.sun_family = AF_UNIX};
  snprintf(a.sun_path, sizeof a.sun_path, "%s", getenv("FAKE_SOCKET"));
  int s = socket(AF_UNIX, SOCK_STREAM, 0);
  if (connect(s, (void *)&a, sizeof a)) { perror("fake"); return 1; }
  const char *name = strrchr(argv[0], '/') ? strrchr(argv[0], '/') + 1 : argv[0];
  uint32_t n = argc; all(s, (char *)&n, 4);
  for (int i = 0; i < argc; i++) { const char *v = i ? argv[i] : name; n = strlen(v); all(s, (char *)&n, 4); all(s, v, n); }
  uint32_t h[3]; get(s, (char *)h, 12);
  char *out = malloc(h[1] + h[2] + 1); get(s, out, h[1] + h[2]);
  struct stat st;
  if (!strcmp(name, "bug-quad") && !stat(argv[argc - 1], &st))  // burns CPU: about 0.05 s at 100 KB, 16 times that at 400 KB
    for (volatile uint64_t i = 0, end = (uint64_t)st.st_size * st.st_size / 100; i < end && i < 3000000000u; i++) {}
  if (h[0] == 99) abort();
  if (h[0] == 98) for (;;) pause();
  all(1, out, h[1]); all(2, out + h[1], h[2]);
  return h[0];
}
