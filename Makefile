QT_BIN ?= /usr/lib/qt6/bin

.PHONY: test test-js test-qml lint validate preview

test: test-js test-qml lint

# Parsing and math in plain JS, including one run against this machine's /proc.
test-js:
	node --test tests/

# The Quickshell-free components, headless.
test-qml:
	QT_QPA_PLATFORM=offscreen $(QT_BIN)/qmltestrunner -input tests

# Panel.qml is left out: qs.* and Quickshell types only resolve inside the running shell.
lint:
	@for f in manifest.json i18n/*.json; do \
		node -e 'JSON.parse(require("fs").readFileSync(process.argv[1], "utf8"))' "$$f" || { echo "invalid JSON: $$f"; exit 1; }; \
	done
	@for f in components/*.qml tests/*.qml tools/*.qml; do \
		$(QT_BIN)/qmllint --max-warnings 0 "$$f" || { echo "qmllint failed: $$f"; exit 1; }; \
	done

validate:
	omarchy plugin validate .

# The panel with made-up readings. PNG=out.png saves a picture instead of opening a window.
preview:
ifdef PNG
	QT_QPA_PLATFORM=offscreen $(QT_BIN)/qml tools/preview.qml -- --png $(abspath $(PNG))
else
	$(QT_BIN)/qml tools/preview.qml
endif
