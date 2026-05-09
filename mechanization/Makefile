.PHONY: all clean check-no-admit check-axiom-budget

all: Makefile.coq
	$(MAKE) -f Makefile.coq

Makefile.coq: _CoqProject
	coq_makefile -f _CoqProject -o Makefile.coq

clean: Makefile.coq
	$(MAKE) -f Makefile.coq clean
	rm -f Makefile.coq Makefile.coq.conf

check-no-admit:
	@echo "Checking no Admitted. in any .v file ..."
	@if grep -rE '^\s*Admitted\.' --include='*.v' .; then \
		echo "FAIL: Admitted. found"; exit 1; \
	else \
		echo "OK: no Admitted."; \
	fi

check-axiom-budget:
	@echo "Checking axiom budget (= 0 global Axioms) ..."
	@count=$$(grep -rcE '^\s*Axiom\s' --include='*.v' . | awk -F: '{ s += $$2 } END { print s+0 }'); \
	if [ "$$count" -eq 0 ]; then \
		echo "OK: $$count global Axiom"; \
	else \
		echo "FAIL: $$count global Axiom (must be 0; use Section/Hypothesis pattern instead)"; exit 1; \
	fi

check-parameter-budget:
	@echo "Counting Parameter declarations (informative) ..."
	@count=$$(grep -rcE '^\s*Parameter\s' --include='*.v' . | awk -F: '{ s += $$2 } END { print s+0 }'); \
	hcount=$$(grep -rcE '^\s*Hypothesis\s' --include='*.v' . | awk -F: '{ s += $$2 } END { print s+0 }'); \
	echo "  $$count Parameter declaration(s); $$hcount Hypothesis declaration(s)"; \
	echo "  Each MUST carry a CITATION comment in PROOF_LOG.md"
