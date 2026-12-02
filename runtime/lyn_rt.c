/* Thin AOT entry. Heap/UI/fs/net/quantum symbols come from liblyn.a (Rust host). */

extern long lyn_main(void);

int main(void) {
    lyn_main();
    return 0;
}
