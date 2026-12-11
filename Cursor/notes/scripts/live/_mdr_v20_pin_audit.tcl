# =============================================================================
# _mdr_v20_pin_audit.tcl — MDR-FPGA-01 ② GTP 球位/FGG484 引脚图同图性核验
#   (06 册 06-T3 / MDR-S18 前置·实现前包脚库审计 v0.1 · FPGA-IMPL 2026-12-11)
# 依据: 06 册 v0.5 §9.2A as-built 球号总账(194 球) + MDR-S18 判据
# 用法: vivado -mode batch -source _mdr_v20_pin_audit.tcl
# 产出: mdr_v20_pin_audit_log.txt (运行目录)
# 判据: 回传日志后由 FPGA-IMPL 逐项判读(J1..J7·详随票说明), 脚本本身只出事实账
# =============================================================================

set outfile [open mdr_v20_pin_audit_log.txt w]
proc say {msg} { puts $msg; puts $::outfile $msg }

say "=== MDR V20 pin audit v0.1 (MDR-FPGA-01 item2 / 06-T3 / MDR-S18 precheck) ==="
say "vivado: [version]"

# ---------------- pass A: xc7a35tffg484 (mdr-v20 主器件) ----------------
set parts [get_parts -quiet -filter {DEVICE == 7a35t && PACKAGE == ffg484}]
say "J1 parts(7a35t/ffg484) count=[llength $parts] list=$parts"
if {[llength $parts] == 0} {
    say "J1 FAIL: no xc7a35t ffg484 part in this Vivado install - audit aborted"
    close $outfile ; return
}
if {[lsearch -exact $parts xc7a35tffg484-1] >= 0} { set PARTA xc7a35tffg484-1 } else { set PARTA [lindex [lsort $parts] 0] }
say "J1 PASS: using part A = $PARTA"

if {[catch {link_design -part $PARTA} err]} {
    say "link_design FAIL partA: $err"; close $outfile ; return
}
say "banks(A) = [get_iobanks -quiet]"

# J2: A35T GTP inventory (DS180 网检初证称 FGG484=4 GTP; 本库账为一手终证)
set gtsitesA [get_sites -quiet -filter {SITE_TYPE =~ *GTP*}]
say "J2 A35T GTP-site count = [llength $gtsitesA]"
foreach s $gtsitesA {
    set bk "?"
    catch { set bk [get_property BANK $s] }
    say "    site $s type=[get_property SITE_TYPE $s] bank=$bk"
}
say "J2b A35T package pins bound to GTP-type sites (ball -> sites):"
set gtballsA {}
foreach p [lsort [get_package_pins]] {
    set ss [get_sites -quiet -of_objects $p]
    foreach s $ss {
        if {[string match *GTP* [get_property SITE_TYPE $s]]} {
            lappend gtballsA $p ; say "    $p -> $ss" ; break
        }
    }
}
say "J2b A35T GTP-related ball count = [llength $gtballsA] balls=$gtballsA"

# J3: F10/E10 identity (06 册 §9.2A「GTP 死源」U4 DSC1103 125MHz→MGTREFCLK1P/N)
foreach b {F10 E10} {
    set q [get_package_pins -quiet $b]
    if {[llength $q] == 0} { say "J3 $b MISSING from package"; continue }
    set ss [get_sites -quiet -of_objects $q]
    say "J3 $b exists, sites=$ss"
    foreach s $ss {
        set bk "?" ; catch { set bk [get_property BANK $s] }
        say "    $b site=$s type=[get_property SITE_TYPE $s] bank=$bk"
    }
    say "J3 $b report_property:"
    say [report_property -return_string $q]
}

# J4: §9.2A as-built 194 球逐球账 (分组·事实账: MISSING/NOSITE/GTP/IO)
array set GROUPS {}
set GROUPS(X_J24)        {B20 D20 G20 J20 L19 A18 M20 A19 D19 F19 F18 B22 D22 E22 H22 J22 A21 C20 F20 H20 L20 N19 B18 N20 C19 E19 H19 E18 C22 J19 G22 K22 B21}
set GROUPS(Y_J22)        {K14 H14 E14 C14 G16 E16 B16 M15 J15 G15 D15 B15 G13 A13 C13 K13 H13 J14 F14 D14 A14 F16 D16 A16 L15 H15 F15 C15 A15 B17 E17 L14 F13}
set GROUPS(refclk)       {K18 K19}
set GROUPS(gtp_dead_src) {F10 E10}
set GROUPS(pdclk)        {Y18 R4}
set GROUPS(sync_smp_err) {N17 R2}
set GROUPS(dds_x)        {R17 U17 V17 W17 R18 T18 Y19 U18 V18 AA18 AB18 P19 V19 W19 AA19 P20 T20 U20 R19 AB20 Y22 U21 W21}
set GROUPS(dds_y)        {V2 W2 Y2 AB2 R3 T3 T4 U3 V3 Y3 AA3 AB3 W4 Y4 AA4 T5 U5 V5 V4 R6 U7 U6 W6}
set GROUPS(dds_spi)      {AB21 AB6 Y21 Y6 AA21 AA6 W9 Y9}
set GROUPS(swp_over_cut) {P17 U2}
set GROUPS(drover_cut)   {T21 T6}
set GROUPS(profile_cut)  {V20 W20 AA20 AB5 AA5 W5}
set GROUPS(dsa_x)        {R16 P16 P15 N15 R14 P14 N14 N13}
set GROUPS(dsa_y)        {W7 Y7 AB7 V8 Y8 AA8 AB8 V9}
set GROUPS(mbx)          {R1 B2 C2 D2 B1 E1 D1 F1 A1 G1 J1 K1 L1 M1}
set GROUPS(dflash)       {H3 K3 L3 M3 N3 F4 L12 T19 P22 R22 P21 R21}
set GROUPS(mmcm_ok)      {G4}
set GROUPS(sense)        {P2 F3 E3 G3 E2 G2 H2 J2}
set GROUPS(rf_enable)    {K2}
set GROUPS(jtag)         {V12 T13 R13 U13}

set all {} ; set seen {}
foreach g [array names GROUPS] {
    foreach b $GROUPS($g) {
        if {[lsearch -exact $seen $b] >= 0} { say "J6 DUP ball $b (group $g)" ; continue }
        lappend seen $b ; lappend all "$g $b"
    }
}
say "J4 total unique as-built balls = [llength $all] (raw [expr {[llength $all]+0}])"
say "J4 per-ball fact ledger (group ball -> class sites(banks)):"
set nMISS 0 ; set nNOSITE 0 ; set nGTP 0 ; set nIO 0 ; set missL {} ; set nositeL {} ; set gtpL {}
foreach rec $all {
    set g [lindex $rec 0] ; set b [lindex $rec 1]
    set q [get_package_pins -quiet $b]
    if {[llength $q] == 0} {
        incr nMISS ; lappend missL "$g/$b" ; say "    $g $b MISSING" ; continue
    }
    set ss [get_sites -quiet -of_objects $q]
    set cls NOSITE ; set det ""
    if {[llength $ss] == 0} {
        incr nNOSITE ; lappend nositeL "$g/$b"
    } else {
        set isgt 0 ; set parts {}
        foreach s $ss {
            set ty [get_property SITE_TYPE $s]
            set bk "?" ; catch { set bk [get_property BANK $s] }
            lappend parts "$ty(bk$bk)"
            if {[string match *GTP* $ty]} { set isgt 1 }
        }
        set det [join $parts ,]
        if {$isgt} { set cls GTP ; incr nGTP ; lappend gtpL "$g/$b" } else { set cls IO ; incr nIO }
    }
    say "    $g $b $cls $det"
}
say "J4 SUMMARY: IO=$nIO GTP=$nGTP NOSITE=$nNOSITE MISSING=$nMISS"
say "J4 MISSING list: $missL"
say "J4 NOSITE list (GND/VCC/NC/dedicated-cfg candidates): $nositeL"
say "J4 GTP-touch list: $gtpL"
say "J6 duplicate-ball count: (see DUP lines above; 0 expected)"

# J5: CC 能力主张旁证 (06 册主张 J19=MRCC/B17=SRCC/K18,K19=Bank15 MRCC/Y18,R4=MRCC)
say "J5 report_property dumps (CC-capability evidence, judge from dump):"
foreach b {J19 B17 K18 K19 Y18 R4} {
    set q [get_package_pins -quiet $b]
    if {[llength $q] == 0} { say "J5 $b MISSING" ; continue }
    say "J5 --- $b ---"
    say [report_property -return_string $q]
}

close_design

# ---------------- pass B: xc7a50tffg484 (V10 板·同图性 diff 对照面) ----------------
set partsB [get_parts -quiet -filter {DEVICE == 7a50t && PACKAGE == ffg484}]
say "J7 parts(7a50t/ffg484) count=[llength $partsB]"
if {[llength $partsB] > 0} {
    if {[lsearch -exact $partsB xc7a50tffg484-1] >= 0} { set PARTB xc7a50tffg484-1 } else { set PARTB [lindex [lsort $partsB] 0] }
    if {[catch {link_design -part $PARTB} err]} {
        say "link_design FAIL partB: $err"
    } else {
        say "J7 using part B = $PARTB (A50T as-fabbed V10 对照)"
        set gtsitesB [get_sites -quiet -filter {SITE_TYPE =~ *GTP*}]
        say "J7 A50T GTP-site count = [llength $gtsitesB]"
        foreach s $gtsitesB {
            set bk "?" ; catch { set bk [get_property BANK $s] }
            say "    site $s type=[get_property SITE_TYPE $s] bank=$bk"
        }
        set gtb {}
        foreach p [lsort [get_package_pins]] {
            set ss [get_sites -quiet -of_objects $p]
            foreach s $ss {
                if {[string match *GTP* [get_property SITE_TYPE $s]]} { lappend gtb $p ; say "    $p -> $ss" ; break }
            }
        }
        say "J7 A50T GTP-related ball count = [llength $gtb] balls=$gtb"
        close_design
    }
} else {
    say "J7 SKIP: no 7a50t ffg484 part installed"
}

say "=== DONE (facts only; pass/fail adjudication by FPGA-IMPL on log return) ==="
close $outfile
