.PHONY: build release run install clean test dmg reinstall uninstall sbom release-artifacts

# Development
build:
	swift build

run: build
	.build/debug/NullMode

# Production
release:
	swift build -c release

install: release
	sudo cp .build/release/NullMode /usr/local/bin/nullmode
	sudo cp .build/release/NullModeEnforcer /usr/local/bin/nullmode-enforcer
	sudo chmod +x /usr/local/bin/nullmode
	sudo chmod +x /usr/local/bin/nullmode-enforcer

dmg:
	./scripts/build_dmg.sh

sbom:
	./scripts/generate_sbom.sh

# Full release artifact set: signed (ad-hoc) DMG + SHA256SUMS + SBOM.
# Output: dist/{NullMode.app, NullMode-1.0.0.dmg, SHA256SUMS, sbom.json}
release-artifacts: dmg sbom
	@echo ""
	@echo "Release artifacts ready under dist/:"
	@ls -la dist/NullMode-*.dmg dist/SHA256SUMS dist/sbom.json 2>/dev/null

# Rebuild the DMG, replace the /Applications copy, strip quarantine, and
# launch the fresh app. Handy for dogfooding after every change.
reinstall: dmg
	rm -rf /Applications/NullMode.app
	cp -R dist/NullMode.app /Applications/
	xattr -cr /Applications/NullMode.app
	open /Applications/NullMode.app

# Privileged uninstall via the bundled script.
uninstall:
	sudo ./scripts/uninstall.sh

# Testing
test:
	swift test

# Cleanup
clean:
	swift package clean
	rm -rf .build dist
