/* Shared prefix for GrueVM's vendored TADS 3 runtime.
 *
 * The runtime is Gargoyle's GPL-2.0-or-later TADS 2/3 runner source.  It
 * expects global os_* names and TADS types; ScummVM's TADS OS layer lives
 * in Glk::TADS and Glk::TADS::TADS2, so include it and bring its names into
 * the global namespace.  FORBIDDEN_SYMBOL_ALLOW_ALL keeps ScummVM's
 * forbidden-symbol macros out of third-party code.
 */
#ifndef GRUEVM_TADS3_COMPAT_H
#define GRUEVM_TADS3_COMPAT_H

#ifndef FORBIDDEN_SYMBOL_ALLOW_ALL
#define FORBIDDEN_SYMBOL_ALLOW_ALL
#endif

#include <strings.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

#define stricmp strcasecmp
#ifndef OSPATHPWD
#define OSPATHPWD "."
#endif
#define OS_DECLARATIVE_TLS
#define OS_DECL_TLS(typ, varname) typ varname

#include "common/scummsys.h"
#include "glk/tads/tads2/os.h"
#include "glk/tads/os_glk.h"
#include "glk/tads/os_banners.h"
#ifndef OS_ATTR_MONOSP
#define OS_ATTR_MONOSP 0x1000
#endif

using namespace Glk::TADS;
using namespace Glk::TADS::TADS2;

#ifndef GLK
#define GLK
#endif
#ifndef GLK_TIMERS
#define GLK_TIMERS
#endif
#ifndef GLK_UNICODE
#define GLK_UNICODE
#endif
#ifndef TC_TARGET_T3
#define TC_TARGET_T3
#endif
#ifndef RUNTIME
#define RUNTIME
#endif
#ifndef VMGLOB_STRUCT
#define VMGLOB_STRUCT
#endif

#endif
