EXEC     := SigmaTimer
SCRATCH  := $(HOME)/Library/Caches/$(EXEC)Build/scratch
STAGE    := $(HOME)/Library/Caches/$(EXEC)Build
BUNDLE   := $(STAGE)/$(EXEC).app
CONTENTS := $(BUNDLE)/Contents
## debug for `make run`; `make install` builds release.
CONFIG   ?= debug

## A stable signature keeps permission grants across rebuilds; ad hoc ("-") is the fallback.
SIGN_ID := $(shell security find-identity -v -p codesigning 2>/dev/null \
             | grep -E "Developer ID Application|SigmaFlow Dev" | head -1 | sed -E 's/.*"(.*)".*/\1/')
ifeq ($(strip $(SIGN_ID)),)
SIGN_ID := -
endif

.PHONY: all build app run install dmg test clean
all: app

build:
	swift build -c $(CONFIG) --scratch-path "$(SCRATCH)"

## With only the Command Line Tools selected, Swift Testing sits off the default search path.
## When Xcode is the selected toolchain it brings its own, and the two must not be mixed.
TEST_FW := /Library/Developer/CommandLineTools/Library/Developer/Frameworks
TEST_LIB := /Library/Developer/CommandLineTools/Library/Developer/usr/lib
USING_CLT := $(findstring CommandLineTools,$(shell xcode-select -p 2>/dev/null))
TEST_FLAGS := $(if $(and $(USING_CLT),$(wildcard $(TEST_FW)/Testing.framework)),-Xswiftc -F -Xswiftc $(TEST_FW) -Xlinker -F -Xlinker $(TEST_FW) \
                -Xlinker -rpath -Xlinker $(TEST_FW) -Xlinker -rpath -Xlinker $(TEST_LIB))

test:
	swift test --scratch-path "$(SCRATCH)" $(TEST_FLAGS)

app: build
	@rm -rf "$(BUNDLE)"
	@mkdir -p "$(CONTENTS)/MacOS" "$(CONTENTS)/Resources"
	@cp "$(SCRATCH)/$(CONFIG)/$(EXEC)" "$(CONTENTS)/MacOS/$(EXEC)"
	@cp Resources/Info.plist "$(CONTENTS)/Info.plist"
	@cp -R Resources/Fonts "$(CONTENTS)/Resources/Fonts"
	@cp -R Resources/Icons "$(CONTENTS)/Resources/Icons"
	@if [ -f Resources/background.png ]; then cp Resources/background.png "$(CONTENTS)/Resources/"; fi
	@if [ -f Resources/AppIcon.icns ]; then cp Resources/AppIcon.icns "$(CONTENTS)/Resources/"; fi
	@printf 'APPL????' > "$(CONTENTS)/PkgInfo"
	@xattr -cr "$(BUNDLE)"
	@codesign --force --sign "$(SIGN_ID)" --options runtime --timestamp=none "$(BUNDLE)"
	@codesign --verify --strict "$(BUNDLE)" && echo "built $(BUNDLE)  [signed: $(SIGN_ID)]"

run: app
	@pkill -x $(EXEC) 2>/dev/null || true
	@open "$(BUNDLE)"

install:
	@$(MAKE) app CONFIG=release
	@pkill -x $(EXEC) 2>/dev/null || true
	@rm -rf "/Applications/$(EXEC).app"
	@cp -R "$(BUNDLE)" "/Applications/$(EXEC).app"
	@open "/Applications/$(EXEC).app"

## A disk image for a GitHub release: the app beside a link to Applications.
DMG := $(STAGE)/$(EXEC).dmg
dmg:
	@$(MAKE) app CONFIG=release
	@rm -rf "$(STAGE)/dmg" "$(DMG)"
	@mkdir -p "$(STAGE)/dmg"
	@cp -R "$(BUNDLE)" "$(STAGE)/dmg/"
	@ln -s /Applications "$(STAGE)/dmg/Applications"
	@hdiutil create -volname "Sigma Timer" -srcfolder "$(STAGE)/dmg" -ov -format UDZO "$(DMG)" >/dev/null
	@echo "built $(DMG)"

clean:
	@rm -rf .build "$(STAGE)"
