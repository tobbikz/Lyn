/* guide.S — `lyn guide [TOPIC]` (#726): one card of Lyn, from inside this binary: no network, no checkout, no file is read.
 * Each card is its name and its text. What is under Example: runs in tests/cmd/guide.lyn, and has to print what is under Prints:
 * (a file when it has f/main, else the body of main). */
	.section	.note.GNU-stack,"",@progbits
	.text
	.globl	lyn_guide_main
	.type	lyn_guide_main, @function
lyn_guide_main:				/* edi argc, rsi argv: lyn guide [TOPIC] > eax 0, 1 when there is no such card */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	leaq	gd_cards(%rip), %rbx
	leaq	gd_start(%rip), %r12
	cmpl	$3, %edi
	jl	1f
	movq	16(%rsi), %r12
1:	movq	(%rbx), %rdi
	testq	%rdi, %rdi
	je	8f
	movq	%r12, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	2f
	addq	$16, %rbx
	jmp	1b
2:	movq	8(%rbx), %rdi
	leaq	stdout(%rip), %rax
	movq	(%rax), %rsi
	call	fputs@PLT
	xorl	%eax, %eax
	jmp	9f
8:	leaq	stderr(%rip), %rax
	movq	(%rax), %rdi
	leaq	gd_none(%rip), %rsi
	movq	%r12, %rdx
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, %eax
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_guide_main, .-lyn_guide_main

	.section	.data.rel.ro,"aw"
	.balign	8
gd_cards:
	.quad	gd_n_start, gd_t_start
	.quad	gd_n_language, gd_t_language
	.quad	gd_n_lists, gd_t_lists
	.quad	gd_n_text, gd_t_text
	.quad	gd_n_choices, gd_t_choices
	.quad	gd_n_records, gd_t_records
	.quad	gd_n_results, gd_t_results
	.quad	gd_n_check, gd_t_check
	.quad	gd_n_commands, gd_t_commands
	.quad	gd_n_qa, gd_t_qa
	.quad	gd_n_debug, gd_t_debug
	.quad	gd_n_projects, gd_t_projects
	.quad	0, 0
	.section	.rodata
gd_start:	.string	"start"
gd_none:	.string	"lyn guide: there is no card %s. The cards: start language lists text choices records results check commands qa debug projects\n"
gd_n_start:	.string	"start"
gd_t_start:
	.ascii	"lyn guide: Lyn in a few cards, from inside this program, with no network and no files\n"
	.ascii	"  lyn FILE           runs the function main of the file\n"
	.ascii	"  lyn --check FILE   looks at it without running it: check ok, or the first mistake and its line\n"
	.ascii	"  lyn help           the commands: lyn grep, lyn ls, lyn sort...\n"
	.ascii	"  lyn guide TOPIC    one card: language lists text choices records results check commands qa debug projects\n"
	.ascii	"  Example:\n"
	.ascii	"    print(\"hello\")\n"
	.ascii	"  Prints:\n"
	.ascii	"    hello\n"
	.byte	0
gd_n_language:	.string	"language"
gd_t_language:
	.ascii	"language\n"
	.ascii	"  A file starts with m/name; i/sys brings the module std/sys.lyn.\n"
	.ascii	"  f/add(a:I,b:I)>I{^a+b} takes two numbers and gives one: ^ gives it back.\n"
	.ascii	"  Types: I a whole number, F one with a point, S a text, B true or false, L[I] a list of them, U nothing.\n"
	.ascii	"  x:=1 makes x, x=2 changes it. A function that prints or reads says /io after what it gives (E311 when not).\n"
	.ascii	"  Example:\n"
	.ascii	"    m/add\n"
	.ascii	"    f/add(a:I,b:I)>I{^a+b}\n"
	.ascii	"    f/main()>U/io{print(add(2,3))}\n"
	.ascii	"  Prints:\n"
	.ascii	"    5\n"
	.byte	0
gd_n_lists:	.string	"lists"
gd_t_lists:
	.ascii	"lists\n"
	.ascii	"  [1,2,3] is a list. get(xs,0) the first, len(xs) how many, push(xs,4) the list with 4 at its end,\n"
	.ascii	"  list_slice(xs,1,3) a part of it. %x~xs{...} goes through it, one x after another.\n"
	.ascii	"  Example:\n"
	.ascii	"    xs:=push([1,2],3)\n"
	.ascii	"    n:=0\n"
	.ascii	"    %x~xs{n=n+x}\n"
	.ascii	"    print(len(xs))\n"
	.ascii	"    print(n)\n"
	.ascii	"  Prints:\n"
	.ascii	"    3\n"
	.ascii	"    6\n"
	.byte	0
gd_n_text:	.string	"text"
gd_t_text:
	.ascii	"text\n"
	.ascii	"  \"abc\" is a text (S). str_len, str_concat, str_slice(s,from,to), str_find, str_contains, str_split, str_join,\n"
	.ascii	"  str_lower, str_upper, str_trim; str_int(42) is \"42\". They count bytes; txt_len and txt_slice count letters.\n"
	.ascii	"  Example:\n"
	.ascii	"    s:=str_join([\"a\",\"b\",\"c\"],\"-\")\n"
	.ascii	"    print(s)\n"
	.ascii	"    print(str_slice(s,2,3))\n"
	.ascii	"    print(str_contains(s,\"b\"))\n"
	.ascii	"  Prints:\n"
	.ascii	"    a-b-c\n"
	.ascii	"    b\n"
	.ascii	"    true\n"
	.byte	0
gd_n_choices:	.string	"choices"
gd_t_choices:
	.ascii	"choices\n"
	.ascii	"  ?cond{...} does it when cond is true, ?cond{...}:{...} one or the other. @cond{...} again while it is true.\n"
	.ascii	"  The ? goes at the start of a line: after a value on the same line it is x?, of an Option.\n"
	.ascii	"  Example:\n"
	.ascii	"    i:=0\n"
	.ascii	"    @i<3{i=i+1}\n"
	.ascii	"    ?i==3{print(\"three\")}:{print(\"not three\")}\n"
	.ascii	"  Prints:\n"
	.ascii	"    three\n"
	.byte	0
gd_n_records:	.string	"records"
gd_t_records:
	.ascii	"records\n"
	.ascii	"  r/Point{x:I y:I} says what a Point has; Point{x:1 y:2} is one, and p.x one of its fields.\n"
	.ascii	"  Example:\n"
	.ascii	"    m/rec\n"
	.ascii	"    r/Point{x:I y:I}\n"
	.ascii	"    f/main()>U/io{\n"
	.ascii	"      p:=Point{x:1 y:2}\n"
	.ascii	"      print(p.x+p.y)\n"
	.ascii	"    }\n"
	.ascii	"  Prints:\n"
	.ascii	"    3\n"
	.byte	0
gd_n_results:	.string	"results"
gd_t_results:
	.ascii	"results\n"
	.ascii	"  Result[I,S] is Ok(a number) or Err(a text). #r{Ok(v)>{...} Err(e)>{...}} looks at both.\n"
	.ascii	"  A Result that nobody looks at, alone in a line, is the mistake E332.\n"
	.ascii	"  Example:\n"
	.ascii	"    m/res\n"
	.ascii	"    f/half(n:I)>Result[I,S]{\n"
	.ascii	"      ?n-n/2*2==1{^Err(\"odd\")}\n"
	.ascii	"      ^Ok(n/2)\n"
	.ascii	"    }\n"
	.ascii	"    f/main()>U/io{\n"
	.ascii	"      r:=half(3)\n"
	.ascii	"      #r{Ok(v)>{print(v)} Err(e)>{print(e)}}\n"
	.ascii	"    }\n"
	.ascii	"  Prints:\n"
	.ascii	"    odd\n"
	.byte	0
gd_n_check:	.string	"check"
gd_t_check:
	.ascii	"check\n"
	.ascii	"  lyn --check FILE looks at types, effects and what comes from outside (E340) without running anything.\n"
	.ascii	"  lyn --fmt FILE writes the file in the one way. LYN_OPT=0 lyn FILE runs it without the optimizer.\n"
	.byte	0
gd_n_commands:	.string	"commands"
gd_t_commands:
	.ascii	"commands\n"
	.ascii	"  lyn NAME runs tools/cmd/NAME.lyn: cat ls cp find grep sort head tail and more; lyn help says what each takes.\n"
	.ascii	"  They are read when they run, so they need the Lyn tree: $LYN_ROOT, the checkout the binary is in, or lyn install.\n"
	.ascii	"  This guide does not: it is inside the binary.\n"
	.byte	0
gd_n_qa:	.string	"qa"
gd_t_qa:
	.ascii	"qa\n"
	.ascii	"  lyn qa runs every test under tests/, in parallel. A test is a .lyn file with a // expect: TEXT line:\n"
	.ascii	"  what it prints, one per line, and an exit of 0. // limit: N gives it N seconds (10 when not said).\n"
	.ascii	"  lyn qa -k TEXT -t SECONDS -j JOBS PATH: only paths with TEXT, a time for each, so many at once.\n"
	.byte	0
gd_n_projects:	.string	"projects"
gd_t_projects:
	.ascii	"projects\n"
	.ascii	"  A program of more than one concern is more than one file. lyn new NAME makes the folder of a project:\n"
	.ascii	"    main.lyn   the start: m/main and f/main, it only starts and calls\n"
	.ascii	"    src/       one module for each concern: one file, one m/, named as what it does\n"
	.ascii	"    tests/     one .lyn for each test, with // expect: lines\n"
	.ascii	"    tools/     the commands of the project, one file each\n"
	.ascii	"  i/greet finds greet.lyn beside the file, then src/greet.lyn of the project: the nearest folder up that has a main.lyn.\n"
	.ascii	"  So main.lyn, tests/ and tools/ all import what is in src/. A module imports only what it uses.\n"
	.ascii	"  When a file grows past one concern, split it: a new module in src/, and i/ where it is used.\n"
	.byte	0
gd_n_debug:	.string	"debug"
gd_t_debug:
	.ascii	"debug\n"
	.ascii	"  lyn debug FILE stops at the first statement; lyn debug FILE 42 fn stops at line 42 and when fn is called.\n"
	.ascii	"  s step, n next (over calls), c continue, b LINE|FN, l locals, p NAME, p NAME KEY, t calls, m measure, w cost of each step, q quit.\n"
	.byte	0
