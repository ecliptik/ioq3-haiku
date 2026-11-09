#!/bin/sh
# Build OpenArena 0.8.8's cgame, ui and qagame QVMs with ioquake3's q3lcc and q3asm.
#
# Debian's OpenArena data (the paks the tests use) ships 29-byte "NTVE" stubs in
# place of vm/*.qvm, which stock ioquake3 can't load. Build the real QVMs from
# https://github.com/OpenArena/gamecode (branch oa-0.8.8, commit 1006052f) and put
# them in <fs_homepath>/baseoa/vm/, which is searched before the paks.
#
# usage: oa-qvms.sh <gamecode>/code <ioq3 build>/tools/Release <out dir>
set -e
C=$1; T=$2; O=$3
mkdir -p "$O/asm" "$O/vm"
LCC=$T/q3lcc; ASM=$T/q3asm

# comp <define> <module> <source...>: compile to .asm, print the .asm list
comp() {
	def=$1; mod=$2; shift 2; list=""
	for f in "$@"; do
		a=$O/asm/$mod-$(basename "$f" .c).asm
		"$LCC" -D$def -o "$a" "$C/$f"
		list="$list $a"
	done
	echo $list
}

BG="game/bg_misc.c game/bg_lib.c"
QC="qcommon/q_math.c qcommon/q_shared.c"

# the lists follow the gamecode Makefile's Q3CGOBJ_, Q3UIOBJ_ and Q3GOBJ_
cg=$(comp CGAME cgame cgame/cg_main.c $BG game/bg_pmove.c game/bg_slidemove.c \
	$(for m in challenges consolecmds draw drawtools effects ents event info \
		localents marks players playerstate predict scoreboard servercmds \
		snapshot unlagged view weapons; do echo cgame/cg_$m.c; done) $QC)
"$ASM" -o "$O/vm/cgame.qvm" $cg "$C/cgame/cg_syscalls.asm"

ui=$(comp UI ui q3_ui/ui_main.c $BG \
	$(for m in addbots atoms cdkey challenges cinematics confirm connect \
		controls2 credits demo2 display firstconnect gameinfo ingame loadconfig \
		menu mfield mods network options password playermodel players \
		playersettings preferences qmenu removebots saveconfig serverinfo \
		servers2 setup sound sparena specifyserver splevel sppostgame spskill \
		startserver team teamorders video votemenu votemenu_fraglimit \
		votemenu_timelimit votemenu_gametype votemenu_kick votemenu_map \
		votemenu_custom; do echo q3_ui/ui_$m.c; done) $QC)
"$ASM" -o "$O/vm/ui.qvm" $ui "$C/ui/ui_syscalls.asm"

g=$(comp QAGAME game game/g_main.c \
	$(for m in ai_chat ai_cmd ai_dmnet ai_dmq3 ai_main ai_team ai_vcmd bg_misc \
		bg_lib bg_pmove bg_slidemove g_active g_arenas g_admin g_bot g_client \
		g_cmds g_cmds_ext g_combat g_items bg_alloc g_fileops g_killspree \
		g_misc g_missile g_mover g_playerstore g_session g_spawn g_svcmds \
		g_svcmds_ext g_target g_team g_trigger g_unlagged g_utils g_vote \
		g_weapon; do echo game/$m.c; done) $QC)
"$ASM" -o "$O/vm/qagame.qvm" $g "$C/game/g_syscalls.asm"

ls -l "$O/vm"
