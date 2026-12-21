/* tads3_bridge.cpp - entrypoint from the Glk TADS 3 engine into the
 * vendored Gargoyle TADS 3 runtime. */

#include "vmmain.h"
#include "vmmaincn.h"
#include "vmhostsi.h"

extern "C" int gruevm_tads3_run(const char *filename) {
	char *argv[3] = {(char *)"t3run", (char *)filename, nullptr};
	int argc = 2;
	os_init(&argc, argv, nullptr, nullptr, 0);
	CVmMainClientConsole clientifc;
	CVmHostIfc *hostifc = new CVmHostIfcStdio(argv[0]);
	int stat = vm_run_image_main(&clientifc, "t3run", 2, argv, TRUE, FALSE, hostifc);
	delete hostifc;
	os_uninit();
	return stat;
}

/* TADS 3's one required global UI hook (no extra initialization). */
class CVmBifTable;
class CVmMetaTable;
void os_init_ui_after_load(CVmBifTable *, CVmMetaTable *) {
}

/* POSIX TZ parser hook: time zone data is not used by the core's clock. */
extern "C" int oss_parse_posix_tz(struct os_tzinfo_t *, const char *, size_t, int) {
	return 0;
}
