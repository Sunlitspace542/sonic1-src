# This makefile calls the real makefile inside src/.

all:
	@$(MAKE) -C src

clean:
	@$(MAKE) -C src clean
