
debug:
	nasm ./main.s -g -felf64 && gcc ./main.o -g -lraylib -o  main
