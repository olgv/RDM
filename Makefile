#!/usr/bin/env make -f

PREFIX=/usr
IDENTIFIER=net.alkalay.RDM

# Version and build number are set in Info.plist
VERSION:=$(shell /usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' Info.plist)
BUILD:=$(shell /usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' Info.plist)

CC=clang++
PACKAGE_BUILD=/usr/bin/pkgbuild
# Universal binary: Apple Silicon and Intel
ARCH_FLAGS=-arch arm64 -arch x86_64 -mmacosx-version-min=11.0
# "-" is an ad-hoc signature: downloaded copies must be approved with "Open Anyway".
# With a certificate: make SIGN_IDENTITY="Developer ID Application: ..."
SIGN_IDENTITY=-

.PHONY: build

RDM.app: SetResX Resources Info.plist monitor.icns
	mkdir -p RDM.app/Contents/MacOS/
	cp SetResX RDM.app/Contents/MacOS/
	cp -r Info.plist Resources RDM.app/Contents
	rm RDM.app/Contents/Resources/Icon_512x512.png
	rm RDM.app/Contents/Resources/StatusIcon_sel.png
	rm RDM.app/Contents/Resources/StatusIcon_sel@2x.png
	mv monitor.icns RDM.app/Contents/Resources
	codesign --force --sign "$(SIGN_IDENTITY)" RDM.app


SetResX: main.o SRApplicationDelegate.o ResMenuItem.o cmdline.o utils.o 
	$(CC) $^ -o $@ $(ARCH_FLAGS) -framework Foundation -framework ApplicationServices -framework AppKit 


clean:
	rm -f SetResX
	rm -f *.o
	rm -f *icns
	rm -rf RDM.app
	rm -rf pkgroot dmgroot
	rm -f *.pkg *.dmg *.zip

%.o: %.mm
	$(CC) $(CPPFLAGS) $(CFLAGS) $(ARCH_FLAGS) $< -c -o $@


%.icns: %.png
	sips -s format icns $< --out $@

# The file to attach to a GitHub release
zip: RDM.app
	rm -f RDM-$(VERSION)-$(BUILD).zip
	ditto -c -k --norsrc --noextattr --keepParent $< RDM-$(VERSION)-$(BUILD).zip

pkg: RDM.app
	mkdir -p pkgroot/Applications
	mv $< pkgroot/Applications/
	$(PACKAGE_BUILD) --root pkgroot/  --identifier $(IDENTIFIER) \
		--version $(VERSION) "RDM-$(VERSION).pkg"
	rm -f RDM.pkg
	ln -s RDM-$(VERSION).pkg RDM.pkg

dmg: pkg
	mkdir -p dmgroot
	cp RDM-$(VERSION).pkg dmgroot/
	rm -f RDM-$(VERSION).dmg
	hdiutil makehybrid -hfs -hfs-volume-name "RDM $(VERSION)" \
		-o "RDM-$(VERSION).dmg" dmgroot/
	rm -f RDM.dmg
	ln -s RDM-$(VERSION).dmg RDM.dmg

.PHONY: zip pkg dmg install build clean
