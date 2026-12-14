#!/bin/zsh
# App Store screenshots. Build once:
#   flutter build ios --simulator --debug --dart-define=DEMO=true
# install on the «Azix iPhone 16 Pro Max» simulator, then:
#   shoot.sh <lang> <locale> <screen> <out.png> [dark]
# screens: home add wallet stats accounts categories settings
U=${AZIX_SIM:-3E1A3D14-98FE-4385-82B6-0A631F698D09}
xcrun simctl terminate $U com.azentix.azixapp >/dev/null 2>&1
xcrun simctl ui $U appearance ${5:-light} >/dev/null
xcrun simctl launch $U com.azentix.azixapp -AppleLanguages "($1)" -AppleLocale $2 -demo "$1 $3" >/dev/null
sleep ${SLEEP:-5}
xcrun simctl io $U screenshot $4 >/dev/null 2>&1
