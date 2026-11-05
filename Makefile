EXEC     := SigmaTimer
SCRATCH  := $(HOME)/Library/Caches/$(EXEC)Build/scratch
STAGE    := $(HOME)/Library/Caches/$(EXEC)Build
BUNDLE   := $(STAGE)/$(EXEC).app
CONTENTS := $(BUNDLE)/Contents

## A stable signature keeps permission grants across rebuilds; ad hoc ("-") is the fallback.
SIGN_ID := $(shell security find-identity -v -p codesigning 2>/dev/null \
             | grep -E "Developer ID Application|SigmaFlow Dev" | head -1 | sed -E 's/.*"(.*)".*/\1/')
ifeq ($(strip $(SIGN_ID)),)
SIGN_ID := -
endif

.PHONY: all build app run install clean
all: app

build:
	swift build -c debug --scratch-path "$(SCRATCH)"

app: build
	@rm -rf "$(BUNDLE)"
	@mkdir -p "$(CONTENTS)/MacOS" "$(CONTENTS)/Resources"
	@cp "$(SCRATCH)/debug/$(EXEC)" "$(CONTENTS)/MacOS/$(EXEC)"
	@cp Resources/Info.plist "$(CONTENTS)/Info.plist"
	@cp -R Resources/Fonts "$(CONTENTS)/Resources/Fonts"
	@cp -R Resources/Icons "$(CONTENTS)/Resources/Icons"
	@if [ -f Resources/background-colour.jpg ]; then cp Resources/background-colour.jpg "$(CONTENTS)/Resources/"; fi
	@if [ -f Resources/AppIcon.icns ]; then cp Resources/AppIcon.icns "$(CONTENTS)/Resources/"; fi
	@printf 'APPL????' > "$(CONTENTS)/PkgInfo"
	@xattr -cr "$(BUNDLE)"
	@codesign --force --sign "$(SIGN_ID)" --options runtime --timestamp=none "$(BUNDLE)"
	@codesign --verify --strict "$(BUNDLE)" && echo "built $(BUNDLE)  [signed: $(SIGN_ID)]"

run: app
	@pkill -x $(EXEC) 2>/dev/null || true
	@open "$(BUNDLE)"

install: app
	@pkill -x $(EXEC) 2>/dev/null || true
	@rm -rf "/Applications/$(EXEC).app"
	@cp -R "$(BUNDLE)" "/Applications/$(EXEC).app"
	@open "/Applications/$(EXEC).app"

clean:
	@rm -rf .build "$(STAGE)"
