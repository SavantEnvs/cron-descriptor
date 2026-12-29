/* ELF launcher for an atheris harness: Mayhem needs an ELF cmd, the harness is a Python script.
 * Compile with -DSCRIPT='"/mayhem/mayhem/fuzz_x.py"'. All arguments (libFuzzer flags, input
 * files) are passed through to the script, whose atheris.Setup() parses them. */
#include <stdio.h>
#include <unistd.h>

#ifndef PYTHON
#define PYTHON "/opt/toolchains/python/venv/bin/python3"
#endif

/* Leak detection stays off at build time (SPEC 6.2 item 15). */
int __lsan_is_turned_off(void) { return 1; }

int main(int argc, char **argv) {
  char *args[argc + 3];
  int n = 0;
  args[n++] = PYTHON;
  args[n++] = SCRIPT;
  for (int i = 1; i < argc; i++) args[n++] = argv[i];
  args[n] = NULL;
  execv(PYTHON, args);
  perror("execv " PYTHON);
  return 127;
}
