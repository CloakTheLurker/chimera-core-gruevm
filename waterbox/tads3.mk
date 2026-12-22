# tads3.mk - GrueVM's vendored Gargoyle TADS 2/3 runtime (GPL-2.0-or-later).
#
# The runtime is compiled as a separate library beside ScummVM's Glk engine;
# waterbox/tads3_bridge.cpp is the entrypoint the Glk TADS 3 engine calls.

TADS3_DIR := $(ROOT)/thirdparty/tads3
TADS3_SRCS := \
	derived/vmuni_cs.cpp askf_os.cpp indlg_os.cpp charmap.cpp md5.cpp resldexe.cpp resload.cpp \
	sha2.cpp std.cpp tcerr.cpp tcerrmsg.cpp tcgen.cpp \
	tcglob.cpp tcmain.cpp tcprs.cpp tcprs_rt.cpp tcprsnf.cpp \
	tcprsnl.cpp tcprsstm.cpp tcsrc.cpp tct3.cpp tct3_d.cpp \
	tct3nl.cpp tct3stm.cpp tct3unas.cpp tctok.cpp utf8.cpp \
	vmanonfn.cpp vmbif.cpp vmbifl.cpp vmbifreg.cpp vmbift3.cpp \
	vmbiftad.cpp vmbiftio.cpp vmbignum.cpp vmbignumlib.cpp vmbt3_nd.cpp \
	vmbytarr.cpp vmcfgmem.cpp vmcoll.cpp vmconhmp.cpp vmconsol.cpp \
	vmcrc.cpp vmcset.cpp vmdate.cpp vmdict.cpp vmdynfunc.cpp \
	vmerr.cpp vmerrmsg.cpp vmfile.cpp vmfilnam.cpp vmfilobj.cpp \
	vmfref.cpp vmfunc.cpp vmglob.cpp vmgram.cpp vmhash.cpp \
	vmhostsi.cpp vmhosttx.cpp vmimage.cpp vmimg_nd.cpp vmini_nd.cpp \
	vminit.cpp vminitim.cpp vmintcls.cpp vmisaac.cpp vmiter.cpp \
	vmlog.cpp vmlookup.cpp vmlst.cpp vmmain.cpp vmmcreg.cpp \
	vmmeta.cpp vmnetfillcl.cpp vmobj.cpp vmop.cpp vmpack.cpp \
	vmpat.cpp vmpool.cpp vmpoolim.cpp vmregex.cpp vmrun.cpp \
	vmrunsym.cpp vmsa.cpp vmsave.cpp vmsort.cpp vmsortv.cpp \
	vmsrcf.cpp vmstack.cpp vmstr.cpp vmstrbuf.cpp vmstrcmp.cpp \
	vmtmpfil.cpp vmtobj.cpp vmtype.cpp vmtypedh.cpp vmtz.cpp \
	vmtzobj.cpp vmundo.cpp vmvec.cpp vmconnom.cpp

TADS3_OBJS := $(patsubst %.cpp,$(B)/tads3/obj/%.o,$(TADS3_SRCS))

TADS3_INCS := -I$(SVM) -I$(ROOT)/extern/scummvm -I$(ROOT)/extern/scummvm/engines \
	-I$(ROOT)/extern/scummvm/engines/glk/tads/tads2 -I$(ROOT)/extern/scummvm/engines/glk/tads \
	-I$(TADS3_DIR) -I$(TADS3_DIR)/include -I$(TADS3_DIR)/derived -I$(TADS3_DIR)/tads2_headers \
	-I$(ROOT)/waterbox/backend -I$(ROOT)/waterbox $(EMULIBC_INC) -I$(MB)/source/guest/include -I$(MB)/extern/jsmn

TADS3_CXXFLAGS := -std=c++11 -fno-exceptions -fpermissive -w -DHAVE_CONFIG_H -DPOSIX \
	-DGLK -DGLK_TIMERS -DGLK_UNICODE -DTC_TARGET_T3 -DRUNTIME -DVMGLOB_STRUCT \
	-include $(ROOT)/waterbox/tads3_compat.h $(SVM_CXXFLAGS)

# The runtime includes ScummVM's headers, so it needs configure's config.h
# before it starts: depend on $(SVM)/config.mk, not only on the source.
$(B)/tads3/obj/%.o: $(TADS3_DIR)/%.cpp $(ROOT)/waterbox/tads3_compat.h $(SVM)/config.mk
	@mkdir -p $(dir $@)
	$(QUIET_CXX)$(CXX) $(TADS3_CXXFLAGS) $(TADS3_INCS) -MMD -MF $(@:.o=.d) -c -o $@ $<

TADS3_BRIDGE_OBJ := $(B)/tads3/obj/waterbox/tads3_bridge.o
$(TADS3_BRIDGE_OBJ): $(ROOT)/waterbox/tads3_bridge.cpp $(ROOT)/waterbox/tads3_compat.h $(SVM)/config.mk
	@mkdir -p $(dir $@)
	$(QUIET_CXX)$(CXX) $(TADS3_CXXFLAGS) $(TADS3_INCS) -MMD -MF $(@:.o=.d) -c -o $@ $<

TADS3_OBJS += $(TADS3_BRIDGE_OBJ)
-include $(wildcard $(B)/tads3/obj/*.d $(B)/tads3/obj/*/*.d)
