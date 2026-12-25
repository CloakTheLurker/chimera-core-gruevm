/* tads3_bridge.cpp - entrypoint from the Glk TADS 3 engine into the
 * vendored Gargoyle TADS 3 runtime. */

#include "vmmain.h"
#include "vmmaincn.h"
#include "vmhostsi.h"
#include "vmfile.h"
#include "vmglob.h"
#include "vmsave.h"
#include "vmerr.h"
#include "vmobj.h"
#include "vmstack.h"
#include "vmtype.h"
#include "vmrun.h"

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

/* Save the T3 VM object state in TADS 3's native save format.  A load made
 * through ScummVM's menu is replayed as a TADS RESTORE command so the game
 * library runs its post-restore handling (transient streams, banners, input
 * state) itself. */
extern "C" int gruevm_tads3_save_state(const char *filename) {
	if (!G_image_loader || !G_interpreter)
		return -1;
	osfildef *fp = osfoprwtb(filename, OSFTT3SAV);
	if (!fp)
		return -1;
	CVmFile *file = new CVmFile(fp, 0);
	int result = 0;
	err_try {
		CVmSaveFile::save(vmg_ file, (CVmObjLookupTable *)nullptr);
	} err_catch(exc) {
		result = exc->get_error_code();
	} err_end;
	delete file;
	return result != 0 ? result : 0;
}
