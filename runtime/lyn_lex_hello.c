/* F-ASM-04 G6 — C lexer subset for examples/hello.lyn (verbose surface).
 * Emits one token kind per line (stable gold). Not a full Lyn lexer.
 */
#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static void emit(const char *kind) { puts(kind); }

static int is_ident_start(int c) {
    return isalpha(c) || c == '_';
}
static int is_ident_cont(int c) {
    return isalnum(c) || c == '_';
}

static void keyword_or_ident(const char *s) {
    if (strcmp(s, "module") == 0) emit("Module");
    else if (strcmp(s, "fn") == 0) emit("Fn");
    else if (strcmp(s, "let") == 0) emit("Let");
    else if (strcmp(s, "Unit") == 0) emit("Ident");
    else if (strcmp(s, "io") == 0) emit("Ident");
    else if (strcmp(s, "main") == 0) emit("Ident");
    else if (strcmp(s, "msg") == 0) emit("Ident");
    else if (strcmp(s, "print") == 0) emit("Ident");
    else if (strcmp(s, "hello") == 0) emit("Ident");
    else emit("Ident");
}

int main(int argc, char **argv) {
    const char *path = argc > 1 ? argv[1] : "examples/hello.lyn";
    FILE *f = fopen(path, "rb");
    if (!f) {
        fprintf(stderr, "lyn_lex_hello: open %s failed\n", path);
        return 1;
    }
    fseek(f, 0, SEEK_END);
    long n = ftell(f);
    fseek(f, 0, SEEK_SET);
    if (n < 0) {
        fclose(f);
        return 1;
    }
    char *buf = malloc((size_t)n + 1);
    if (!buf) {
        fclose(f);
        return 1;
    }
    if (fread(buf, 1, (size_t)n, f) != (size_t)n) {
        free(buf);
        fclose(f);
        return 1;
    }
    buf[n] = 0;
    fclose(f);

    size_t i = 0;
    size_t len = (size_t)n;
    while (i < len) {
        unsigned char c = (unsigned char)buf[i];
        if (isspace(c)) {
            i++;
            continue;
        }
        if (c == '/' && i + 1 < len && buf[i + 1] == '/') {
            while (i < len && buf[i] != '\n') i++;
            continue;
        }
        if (is_ident_start(c)) {
            size_t j = i + 1;
            while (j < len && is_ident_cont((unsigned char)buf[j])) j++;
            char tmp[64];
            size_t m = j - i;
            if (m >= sizeof(tmp)) m = sizeof(tmp) - 1;
            memcpy(tmp, buf + i, m);
            tmp[m] = 0;
            keyword_or_ident(tmp);
            i = j;
            continue;
        }
        if (c == '"') {
            i++;
            while (i < len && buf[i] != '"') {
                if (buf[i] == '\\' && i + 1 < len) i += 2;
                else i++;
            }
            if (i < len && buf[i] == '"') i++;
            emit("Str");
            continue;
        }
        switch (c) {
        case '(': emit("LParen"); break;
        case ')': emit("RParen"); break;
        case '{': emit("LBrace"); break;
        case '}': emit("RBrace"); break;
        case '-':
            if (i + 1 < len && buf[i + 1] == '>') {
                emit("Arrow");
                i += 2;
                continue;
            }
            emit("Minus");
            break;
        case '!': emit("Bang"); break;
        case '=': emit("Eq"); break;
        default:
            fprintf(stderr, "lyn_lex_hello: bad char 0x%02x at %zu\n", c, i);
            free(buf);
            return 2;
        }
        i++;
    }
    emit("Eof");
    free(buf);
    return 0;
}
