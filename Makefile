# Convenience targets for installing, uninstalling, and testing this repository.
# Usage: make test | make install | make uninstall
.PHONY: test install uninstall

test:
	bash tests/run_tests.sh

install:
	sh ./install.sh

uninstall:
	sh ./uninstall.sh
