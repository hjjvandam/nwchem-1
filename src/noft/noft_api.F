!> \ingroup noft_api
!> @{
!>
!> \file noft_api.F
!> Implements the NOFT module API
!>
!>----------------------------------------------------------------------
!>
!> \brief Read the input
!>
!> Read the input for the NOFT calculations
!>
      subroutine noft_input(rtdb)
      use noft
      implicit none
#include "errquit.fh"
#include "inp.fh"
#include "mafdecls.fh"
#include "noft_constants.fh"
#include "noft_functional_options.fh"
#include "noft_restricted_options.fh"
#include "noft_solver_options.fh"
#include "rtdb.fh"
      integer, intent(inout) :: rtdb !> [Input] The runtime database
!
      character(len=255) :: test
      character(len=16)  :: xc
      integer :: maxiter
      integer :: nfield, ifield
      real(kind=dp) :: threshold
      real(kind=dp) :: levelshift_orbitals
      real(kind=dp) :: levelshift_tildefuncs
      real(kind=dp) :: c_aa
      real(kind=dp) :: c_ab
      real(kind=dp) :: c_dft
      real(kind=dp) :: c_ddft
      real(kind=dp) :: c_ls
      real(kind=dp) :: c_ols
      real(kind=dp) :: c_noft
      real(kind=dp) :: p_aa
      real(kind=dp) :: p_ab
      real(kind=dp) :: p_ddft
      real(kind=dp) :: p_ddft_d
      real(kind=dp) :: p_ls
      real(kind=dp) :: p_ols
      real(kind=dp) :: p_noft
      real(kind=dp) :: p_enoft
      real(kind=dp) :: temperature
      integer       :: nindep ! Number of linearly independ vectors
      real(kind=dp) :: cindep ! Cutoff to determine independ vectors
      integer       :: itype
      integer       :: nopen
      integer       :: ncore
      integer       :: nvirtual
      integer       :: functional
      integer       :: s_ls
      logical       :: symmetrize
      logical       :: no_keyword_processed
!
!     Fix the SCF type for the atomic guess
!
      if (.not. rtdb_get(rtdb, "bgj:scf_type", mt_int, 1, itype)) then
!       bgj:scf_type is not set, so set it to something, i.e. hf
        if (.not. rtdb_put(rtdb, "bgj:scf_type", mt_int, 1, 1))
     &    call errquit("bgj:scf_type: error writing rtdb", 5, RTDB_ERR)
      endif
!
!     Set the integrals to "direct" for the atomic guess
!
      if (.not. rtdb_put(rtdb,'int2e:filesize', mt_int, 1, -1))
     &  call errquit('noft_input: failed to store filesize',0, RTDB_ERR)
      if (.not. rtdb_put(rtdb,'int2e:memsize', mt_int, 1, -1))
     &  call errquit('noft_input: failed to store memsize',0, RTDB_ERR)
!
      no_keyword_processed = .true.
      do while (inp_read())
        if (.not. inp_a(test))
     &    call errquit("noft_input: keyword read failed", 0,
     &                 INPUT_ERR)
!
!       Maxiter
!
        if (inp_compare(.false.,test(1:inp_strlen(test)),"maxiter"))
     &  then
          no_keyword_processed = .false.
          if (.not. inp_i(maxiter))
     &      call errquit("noft_input: read maxiter failed", 0,
     &                   INPUT_ERR)
          if (.not. rtdb_put(rtdb, "noft:maxiter", mt_int, 1, maxiter))
     &      call errquit("noft_input: rtdb_put failed", 10, RTDB_ERR)
!
!       Nopen
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),"nopen"))
     &  then
          no_keyword_processed = .false.
          if (.not. inp_i(nopen))
     &      call errquit("noft_input: read nopen failed", 0,
     &                   INPUT_ERR)
          if (.not. rtdb_put(rtdb, "noft:nopen", mt_int, 1, nopen))
     &      call errquit("noft_input: rtdb_put failed", 15, RTDB_ERR)
!
!       Ncore
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),"ncore"))
     &  then
          no_keyword_processed = .false.
          if (.not. inp_i(ncore))
     &      call errquit("noft_input: read ncore failed", 0,
     &                   INPUT_ERR)
          if (.not. rtdb_put(rtdb, "noft:ncore", mt_int, 1, ncore))
     &      call errquit("noft_input: rtdb_put failed", 16, RTDB_ERR)
!
!       Nvirtual
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),
     &                       "nvirtual"))
     &  then
          no_keyword_processed = .false.
          if (.not. inp_i(nvirtual))
     &      call errquit("noft_input: read nvirtual failed", 0,
     &                   INPUT_ERR)
          if (.not. rtdb_put(rtdb, "noft:nvirtual",mt_int, 1, nvirtual))
     &      call errquit("noft_input: rtdb_put failed", 17, RTDB_ERR)
!
!       Threshold
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),
     &                       "threshold")) then
          no_keyword_processed = .false.
          if (.not. inp_f(threshold))
     &      call errquit("noft_input: read threshold failed", 0,
     &                   INPUT_ERR)
          if (.not. rtdb_put(rtdb, "noft:threshold", mt_dbl, 1,
     &                       threshold))
     &      call errquit("noft_input: rtdb_put failed", 20, RTDB_ERR)
!
!       Levelshift
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),
     &                       "levelshift")) then
          no_keyword_processed = .false.
          if (.not. inp_f(levelshift_orbitals))
     &      call errquit("noft_input: read levelshift orbitals failed",
     &                   0, INPUT_ERR)
          if (.not. inp_f(levelshift_tildefuncs))
     &      call errquit("noft_input: read levelshift tilde failed", 0,
     &                   INPUT_ERR)
          if (.not. rtdb_put(rtdb, "noft:levelshift_orbitals", mt_dbl,
     &                       1, levelshift_orbitals))
     &      call errquit("noft_input: rtdb_put failed", 30, RTDB_ERR)
          if (.not. rtdb_put(rtdb, "noft:levelshift_tildefuncs",
     &                       mt_dbl, 1, levelshift_tildefuncs))
     &      call errquit("noft_input: rtdb_put failed", 35, RTDB_ERR)
!
!       Vectors
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),
     &                       "vectors")) then
          no_keyword_processed = .false.
          call vectors_input(rtdb,'noft')
!
!       C_aa (note C_aa refers to same spin interactions,
!             hence conceptually C_bb = C_aa)
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),"c_aa"))
     &  then
          no_keyword_processed = .false.
          if (.not. inp_f(c_aa))
     &      call errquit("noft_input: read c_aa failed", 0, INPUT_ERR)
          if (.not. rtdb_put(rtdb, "noft:c_aa", mt_dbl, 1, c_aa))
     &      call errquit("noft_input: rtdb_put failed", 40, RTDB_ERR)
!
!       C_ab
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),"c_ab"))
     &  then
          no_keyword_processed = .false.
          if (.not. inp_f(c_ab))
     &      call errquit("noft_input: read c_ab failed", 0, INPUT_ERR)
          if (.not. rtdb_put(rtdb, "noft:c_ab", mt_dbl, 1, c_ab))
     &      call errquit("noft_input: rtdb_put failed", 50, RTDB_ERR)
!
!       C_ddft
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),"c_ddft"))
     &  then
          no_keyword_processed = .false.
          if (.not. inp_f(c_ddft))
     &      call errquit("noft_input: read c_ddft failed", 0, INPUT_ERR)
          if (.not. rtdb_put(rtdb, "noft:c_ddft", mt_dbl, 1, c_ddft))
     &      call errquit("noft_input: rtdb_put failed", 55, RTDB_ERR)
!
!       C_dft
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),"c_dft"))
     &  then
          no_keyword_processed = .false.
          if (.not. inp_f(c_dft))
     &      call errquit("noft_input: read c_dft failed", 0, INPUT_ERR)
          if (.not. rtdb_put(rtdb, "noft:c_dft", mt_dbl, 1, c_dft))
     &      call errquit("noft_input: rtdb_put failed", 57, RTDB_ERR)
!
!       C_ls
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),"c_ls"))
     &  then
          no_keyword_processed = .false.
          if (.not. inp_f(c_ls))
     &      call errquit("noft_input: read c_ls failed", 0, INPUT_ERR)
          if (.not. rtdb_put(rtdb, "noft:c_ls", mt_dbl, 1, c_ls))
     &      call errquit("noft_input: rtdb_put failed", 56, RTDB_ERR)
!
!       C_ols
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),"c_ols"))
     &  then
          no_keyword_processed = .false.
          if (.not. inp_f(c_ols))
     &      call errquit("noft_input: read c_ols failed", 0, INPUT_ERR)
          if (.not. rtdb_put(rtdb, "noft:c_ols", mt_dbl, 1, c_ols))
     &      call errquit("noft_input: rtdb_put failed", 57, RTDB_ERR)
!
!       C_noft
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),"c_noft"))
     &  then
          no_keyword_processed = .false.
          if (.not. inp_f(c_noft))
     &      call errquit("noft_input: read c_noft failed", 0, INPUT_ERR)
          if (.not. rtdb_put(rtdb, "noft:c_noft", mt_dbl, 1, c_noft))
     &      call errquit("noft_input: rtdb_put failed", 58, RTDB_ERR)
!
!       P_aa
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),"p_aa"))
     &  then
          no_keyword_processed = .false.
          if (.not. inp_f(p_aa))
     &      call errquit("noft_input: read p_aa failed", 0, INPUT_ERR)
          if (.not. rtdb_put(rtdb, "noft:p_aa", mt_dbl, 1, p_aa))
     &      call errquit("noft_input: rtdb_put failed", 60, RTDB_ERR)
!
!       P_ab
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),"p_ab"))
     &  then
          no_keyword_processed = .false.
          if (.not. inp_f(p_ab))
     &      call errquit("noft_input: read p_ab failed", 0, INPUT_ERR)
          if (.not. rtdb_put(rtdb, "noft:p_ab", mt_dbl, 1, p_ab))
     &      call errquit("noft_input: rtdb_put failed", 70, RTDB_ERR)
!
!       P_ddft
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),"p_ddft"))
     &  then
          no_keyword_processed = .false.
          if (.not. inp_f(p_ddft))
     &      call errquit("noft_input: read p_ddft failed", 0, INPUT_ERR)
          if (.not. rtdb_put(rtdb, "noft:p_ddft", mt_dbl, 1, p_ddft))
     &      call errquit("noft_input: rtdb_put failed", 75, RTDB_ERR)
!
!       P_ddft_d
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),
     &                       "p_ddft_d"))
     &  then
          no_keyword_processed = .false.
          if (.not. inp_f(p_ddft_d))
     &      call errquit("noft_input: read p_ddft_d failed", 0,
     &                   INPUT_ERR)
          if (.not. rtdb_put(rtdb, "noft:p_ddft_d", mt_dbl, 1,
     &                       p_ddft_d))
     &      call errquit("noft_input: rtdb_put failed", 75, RTDB_ERR)
!
!       P_ls
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),"p_ls"))
     &  then
          no_keyword_processed = .false.
          if (.not. inp_f(p_ls))
     &      call errquit("noft_input: read p_ls failed", 0, INPUT_ERR)
          if (.not. rtdb_put(rtdb, "noft:p_ls", mt_dbl, 1, p_ls))
     &      call errquit("noft_input: rtdb_put failed", 76, RTDB_ERR)
!
!       P_ols
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),"p_ols"))
     &  then
          no_keyword_processed = .false.
          if (.not. inp_f(p_ols))
     &      call errquit("noft_input: read p_ols failed", 0, INPUT_ERR)
          if (.not. rtdb_put(rtdb, "noft:p_ols", mt_dbl, 1, p_ols))
     &      call errquit("noft_input: rtdb_put failed", 77, RTDB_ERR)
!
!       P_noft
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),"p_noft"))
     &  then
          no_keyword_processed = .false.
          if (.not. inp_f(p_noft))
     &      call errquit("noft_input: read p_noft failed", 0, INPUT_ERR)
          if (.not. rtdb_put(rtdb, "noft:p_noft", mt_dbl, 1, p_noft))
     &      call errquit("noft_input: rtdb_put failed", 78, RTDB_ERR)
!
!       P_enoft
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),
     &           "p_enoft")) then
          no_keyword_processed = .false.
          if (.not. inp_f(p_enoft))
     &      call errquit("noft_input: read p_enoft failed",
     &                   0, INPUT_ERR)
          if (.not. rtdb_put(rtdb, "noft:p_enoft", mt_dbl, 1, p_enoft))
     &      call errquit("noft_input: rtdb_put failed", 79, RTDB_ERR)
!
!       "Temperature"
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),
     &                       "temperature"))
     &  then
          no_keyword_processed = .false.
          if (.not. inp_f(temperature))
     &      call errquit("noft_input: read temperature failed",
     &                   0, INPUT_ERR)
          temperature = temperature * Kelvin2Hartree
          if (.not. rtdb_put(rtdb, "noft:temperature", mt_dbl, 1,
     &                       temperature))
     &      call errquit("noft_input: rtdb_put failed", 80, RTDB_ERR)
!
!       Lindep [ off | nvec <integer num> | cutoff <real val> ]
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),"lindep"))
     &  then
          no_keyword_processed = .false.
          nindep = -2
          cindep = -2.0d0
          nfield = inp_n_field()
          ifield = inp_cur_field()
          do while (ifield.lt.nfield)
            if (.not. inp_a(test))
     &        call errquit("noft_input: invalid lindep directive",
     &                     0, INPUT_ERR)
              if (inp_compare(.false.,test(1:inp_strlen(test)),"nvec"))
     &        then
                if (.not. inp_i(nindep))
     &            call errquit("noft_input: read nindep failed",
     &                         0, INPUT_ERR)
                if (nindep.lt.1) then
                  call errquit("noft_input: invalid nindep value",
     &                         0, INPUT_ERR)
                endif
              else if (inp_compare(.false.,test(1:inp_strlen(test)),
     &                             "cutoff"))
     &        then
                if (.not. inp_f(cindep))
     &            call errquit("noft_input: read cindep failed",
     &                         0, INPUT_ERR)
                if (cindep.lt.0.0d0) then
                  call errquit("noft_input: invalid cindep value",
     &                         0, INPUT_ERR)
                endif
              if (inp_compare(.false.,test(1:inp_strlen(test)),"off"))
     &        then
                nindep = -1
                cindep = -1.0d0
              endif
            endif
          enddo
          if (nindep.gt.-2) then
            if (.not. rtdb_put(rtdb, "noft:nindep", mt_int, 1, nindep))
     &        call errquit("noft_input: rtdb_put failed", 90, RTDB_ERR)
          endif
          if (cindep.gt.-2.0d0) then
            if (.not. rtdb_put(rtdb, "noft:cindep", mt_dbl, 1, cindep))
     &        call errquit("noft_input: rtdb_put failed", 92, RTDB_ERR)
          endif
!
!       Restricted
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),
     &                       "restricted"))
     &  then
          no_keyword_processed = .false.
          if (.not. rtdb_put(rtdb, "noft:restricted", mt_int, 1,
     &                       restricted))
     &      call errquit("noft_input: rtdb_put failed", 100, RTDB_ERR)
!
!       Halfrestricted
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),
     &                       "halfrestricted"))
     &  then
          no_keyword_processed = .false.
          if (.not. rtdb_put(rtdb, "noft:restricted", mt_int, 1,
     &                       halfrestricted))
     &      call errquit("noft_input: rtdb_put failed", 105, RTDB_ERR)
!
!       Unrestricted
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),
     &                       "unrestricted"))
     &  then
          no_keyword_processed = .false.
          if (.not. rtdb_put(rtdb, "noft:restricted", mt_int, 1,
     &                       unrestricted))
     &      call errquit("noft_input: rtdb_put failed", 110, RTDB_ERR)
!
!       Symmetrize
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),
     &                       "symmetrize"))
     &  then
          no_keyword_processed = .false.
          if (.not.inp_l(symmetrize))
     &      call errquit("noft_input: invalid symmetrize option",
     &                   120, INPUT_ERR)
          if (.not. rtdb_put(rtdb, "noft:symmetrize", mt_log, 1,
     &                       symmetrize))
     &      call errquit("noft_input: rtdb_put failed", 130, RTDB_ERR)
!
!       MonteCarlo
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),
     &                       "montecarlo"))
     &  then
          no_keyword_processed = .false.
          call noft_input_monte_carlo(rtdb)
!
!       PairRotation
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),
     &                       "pairrotation"))
     &  then
          no_keyword_processed = .false.
          if (.not. rtdb_put(rtdb, "noft:solver", mt_int, 1,
     &                       pair_rotation))
     &      call errquit("noft_input: rtdb_put failed", 140, RTDB_ERR)
!
!       Functional
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),
     &                       "functional"))
     &  then
          no_keyword_processed = .false.
          if (.not. inp_a(test))
     &      call errquit("noft_input: failed to read functional",150,
     &                   INPUT_ERR)
          if (inp_compare(.false.,test(1:inp_strlen(test)),"same"))
     &    then
            functional = same
          else if (inp_compare(.false.,test(1:inp_strlen(test)),
     &                         "conjugate"))
     &    then
            functional = conjugate
          else if (inp_compare(.false.,test(1:inp_strlen(test)),"both"))
     &    then
            functional = both
          else if (inp_compare(.false.,test(1:inp_strlen(test)),
     &                         "weakstrong"))
     &    then
            functional = weakstrong
          else if (inp_compare(.false.,test(1:inp_strlen(test)),
     &                         "weakstrong_ii"))
     &    then
            functional = weakstrong_ii
          else if (inp_compare(.false.,test(1:inp_strlen(test)),
     &                         "weakstrong_iii"))
     &    then
            functional = weakstrong_iii
          else if (inp_compare(.false.,test(1:inp_strlen(test)),
     &                         "weakstrong_iv"))
     &    then
            functional = weakstrong_iv
          else if (inp_compare(.false.,test(1:inp_strlen(test)),
     &                         "weakstrong_v"))
     &    then
            functional = weakstrong_v
          else if (inp_compare(.false.,test(1:inp_strlen(test)),
     &                         "average"))
     &    then
            functional = average
          else if (inp_compare(.false.,test(1:inp_strlen(test)),
     &                         "nocorrelation")) then
            functional = nocorrelation
          else if (inp_compare(.false.,test(1:inp_strlen(test)),"ddft"))
     &    then
!
!           ddft xc <exchange-correlation functional specification>
!
!           this module always uses 100% exact exchange so functionals
!           should be selected accordingly
!
!           the density is the deviation density, which is a measure
!           for the "distance" to any single determinant electron
!           density
!
!           "xc" must be present on the input line but xc_input cannot
!           process it so we have to skip it.
!           (Maybe if "xc" is not present we should pick a default
!           functional.)
!
            functional = ddft
            call inp_set_field(inp_cur_field()+1)
            call xc_input(rtdb, 'dft')
          else if (inp_compare(.false.,test(1:inp_strlen(test)),
     &                         "didft"))
     &    then
!
!           didft xc <exchange-correlation functional specification>
!
!           this module always uses 100% exact exchange so functionals
!           should be selected accordingly
!
!           the density is the difference density, which is the
!           difference of the density of the nearest single determinant
!           and the actual density. The difference density has both
!           positive and negative lobes (it should integrate to 0 when
!           p_ddft equals 1.0), and therefore requires special treatment
!           of the functionals. Note that contributions from different
!           orbitals might partially negate each other.
!
!           "xc" must be present on the input line but xc_input cannot
!           process it so we have to skip it.
!           (Maybe if "xc" is not present we should pick a default
!           functional.)
!
            functional = didft
            call inp_set_field(inp_cur_field()+1)
            call xc_input(rtdb, 'dft')
          else if (inp_compare(.false.,test(1:inp_strlen(test)),
     &                         "adidft"))
     &    then
!
!           adidft xc <exchange-correlation functional specification>
!
!           this module always uses 100% exact exchange so functionals
!           should be selected accordingly
!
!           the density is the absolute difference density, which is the
!           the density obtained from the absolute values of the
!           difference of the occupation numbers of the correlated state
!           and the nearest single determinant state. Hence the
!           absolute difference density is both non-negative, and
!           additive in the sense that all orbital contributions add up.
!
!           "xc" must be present on the input line but xc_input cannot
!           process it so we have to skip it.
!           (Maybe if "xc" is not present we should pick a default
!           functional.)
!
            functional = adidft
            call inp_set_field(inp_cur_field()+1)
            call xc_input(rtdb, 'dft')
          else if (inp_compare(.false.,test(1:inp_strlen(test)),
     &                         "ddft_ii"))
     &    then
!
!           ddft_ii xc <exchange-correlation functional specification>
!
!           this module always uses 100% exact exchange so functionals
!           should be selected accordingly
!
!           "xc" must be present on the input line but xc_input cannot
!           process it so we have to skip it.
!           (Maybe if "xc" is not present we should pick a default
!           functional.)
!
            functional = ddft_ii
            call inp_set_field(inp_cur_field()+1)
            call xc_input(rtdb, 'dft')
          else if (inp_compare(.false.,test(1:inp_strlen(test)),"dft"))
     &    then
!
!           dft xc <exchange-correlation functional specification>
!
!           this module always uses 100% exact exchange so functionals
!           should be selected accordingly
!
!           "xc" must be present on the input line but xc_input cannot
!           process it so we have to skip it.
!           (Maybe if "xc" is not present we should pick a default
!           functional.)
!
            functional = dft
            call inp_set_field(inp_cur_field()+1)
            call xc_input(rtdb, 'dft')
          else if (inp_compare(.false.,test(1:inp_strlen(test)),
     &                         "noft")) then
            functional = noftf
          else
            call errquit("noft_input: invalid functional: "//test,
     &                   160, INPUT_ERR)
          endif
          if (.not. rtdb_put(rtdb, "noft:functional", mt_int, 1,
     &                       functional))
     &      call errquit("noft_input: rtdb_put failed", 170, RTDB_ERR)
!
!       Schlenker functions
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),
     &                       "schlenker")) then
          no_keyword_processed = .false.
          if (.not. inp_a(test))
     &      call errquit("noft_input: failed to read schlenker",155,
     &                   INPUT_ERR)
          if (inp_compare(.false.,test(1:inp_strlen(test)),"s1"))
     &    then
            s_ls = s1_ls
          else if (inp_compare(.false.,test(1:inp_strlen(test)),"s2"))
     &    then
            s_ls = s2_ls
          else if (inp_compare(.false.,test(1:inp_strlen(test)),"s3"))
     &    then
            s_ls = s3_ls
          else if (inp_compare(.false.,test(1:inp_strlen(test)),
     &                         "s2-s3"))
     &    then
            s_ls = s2s3_ls
          else if (inp_compare(.false.,test(1:inp_strlen(test)),
     &                         "s3-s2"))
     &    then
            s_ls = s3s2_ls
          else if (inp_compare(.false.,test(1:inp_strlen(test)),"s6"))
     &    then
            s_ls = s6_ls
          else if (inp_compare(.false.,test(1:inp_strlen(test)),"s7"))
     &    then
            s_ls = s7_ls
          else if (inp_compare(.false.,test(1:inp_strlen(test)),"s8"))
     &    then
            s_ls = s8_ls
          else if (inp_compare(.false.,test(1:inp_strlen(test)),"s24"))
     &    then
            s_ls = s24_ls
          else if (inp_compare(.false.,test(1:inp_strlen(test)),"s26"))
     &    then
            s_ls = s26_ls
          else if (inp_compare(.false.,test(1:inp_strlen(test)),"s41"))
     &    then
            s_ls = s41_ls
          else if (inp_compare(.false.,test(1:inp_strlen(test)),"s42"))
     &    then
            s_ls = s42_ls
          else if (inp_compare(.false.,test(1:inp_strlen(test)),"s43"))
     &    then
            s_ls = s43_ls
          else
            call errquit("noft_input: invalid schlenker: "//test,
     &                   165, INPUT_ERR)
          endif
          if (.not. rtdb_put(rtdb, "noft:schlenker", mt_int, 1,
     &                       s_ls))
     &      call errquit("noft_input: rtdb_put failed", 175, RTDB_ERR)
!
!       End
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),"end"))
     &  then
          if (.not.no_keyword_processed) then
            !
            ! If a keyword was processed then the job parameters may
            ! have changed and we should set the converged status
            ! to .false., otherwise we leave the convergence status
            ! as is.
            !
            call noft_save_convergence(rtdb,no_keyword_processed)
          endif
          return
        else
          call errquit("noft_input: unknown directive", 0, INPUT_ERR)
        endif
      enddo
      call errquit("noft_input: inp_read failed", 0, INPUT_ERR)
      end subroutine noft_input
!>
!>----------------------------------------------------------------------
!>
!> \brief Input the Monte Carlo parameters
!>
      subroutine noft_input_monte_carlo(rtdb)
      implicit none
#include "errquit.fh"
#include "rtdb.fh"
#include "inp.fh"
#include "mafdecls.fh"
#include "noft_solver_options.fh"
      integer, intent(inout) :: rtdb !> [Input] The runtime database
!
      integer, parameter :: dp = selected_real_kind(15)
      character(len=255) :: test
      character(len=25), parameter :: pname = "noft_input_monte_carlo: "
      integer :: maxiter
      integer :: fails
      real(kind=dp) :: threshold
      real(kind=dp) :: stepmax
      real(kind=dp) :: scale_a
      real(kind=dp) :: scale_b
      real(kind=dp) :: scale_c
      real(kind=dp) :: scale
!
      do while (inp_read())
        if (.not. inp_a(test))
     &    call errquit("noft_input: keyword read failed", 10,
     &                 INPUT_ERR)
!
!       (Step) Threshold
!
        if (inp_compare(.false.,test(1:inp_strlen(test)),"threshold"))
     &  then
          if (.not. inp_f(threshold))
     &      call errquit(pname//"read threshold failed", 20, INPUT_ERR)
          if (.not. rtdb_put(rtdb, "noft:mc:threshold",MT_DBL,1,
     &                       threshold))
     &      call errquit(pname//"rtdb_put failed", 20, RTDB_ERR)
!
!       (Step) Maximum
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),
     &                       "stepmax"))
     &  then
          if (.not. inp_f(stepmax))
     &      call errquit(pname//"read stepmax failed", 30, INPUT_ERR)
          if (.not. rtdb_put(rtdb, "noft:mc:stepmax",MT_DBL,1,stepmax))
     &      call errquit(pname//"rtdb_put failed", 30, RTDB_ERR)
!
!       Scale_a
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),
     &                       "scale_a"))
     &  then
          if (.not. inp_f(scale_a))
     &      call errquit(pname//"read scale_a failed", 40, INPUT_ERR)
          if (.not. rtdb_put(rtdb, "noft:mc:scale_a",MT_DBL,1,scale_a))
     &      call errquit(pname//"rtdb_put failed", 40, RTDB_ERR)
!
!       Scale_b
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),
     &                       "scale_b"))
     &  then
          if (.not. inp_f(scale_b))
     &      call errquit(pname//"read scale_b failed", 50, INPUT_ERR)
          if (.not. rtdb_put(rtdb, "noft:mc:scale_b",MT_DBL,1,scale_b))
     &      call errquit(pname//"rtdb_put failed", 50, RTDB_ERR)
!
!       Scale_c
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),
     &                       "scale_c"))
     &  then
          if (.not. inp_f(scale_c))
     &      call errquit(pname//"read scale_c failed", 60, INPUT_ERR)
          if (.not. rtdb_put(rtdb, "noft:mc:scale_c",MT_DBL,1,scale_c))
     &      call errquit(pname//"rtdb_put failed", 60, RTDB_ERR)
!
!       Scale
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),"scale"))
     &  then
          if (.not. inp_f(scale))
     &      call errquit(pname//"read scale failed", 70, INPUT_ERR)
          if (.not. rtdb_put(rtdb, "noft:mc:scale",MT_DBL,1,scale))
     &      call errquit(pname//"rtdb_put failed", 70, RTDB_ERR)
!
!       Maxiter
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),
     &                       "maxiter"))
     &  then
          if (.not. inp_i(maxiter))
     &      call errquit(pname//"read maxiter failed", 80, INPUT_ERR)
          if (.not. rtdb_put(rtdb, "noft:mc:maxiter",MT_INT,1,maxiter))
     &      call errquit(pname//"rtdb_put failed", 80, RTDB_ERR)
!
!       Fails
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),"fails"))
     &  then
          if (.not. inp_i(fails))
     &      call errquit(pname//"read fails failed", 90, INPUT_ERR)
          if (.not. rtdb_put(rtdb, "noft:mc:fails",MT_DBL,1,fails))
     &      call errquit(pname//"rtdb_put failed", 90, RTDB_ERR)
!
!       End
!
        else if (inp_compare(.false.,test(1:inp_strlen(test)),"end"))
     &  then
          if (.not. rtdb_put(rtdb, "noft:solver", mt_int, 1,
     &                       monte_carlo))
     &      call errquit("noft_input: rtdb_put failed", 100, RTDB_ERR)
          return
        else
          call errquit("noft_input: unknown directive", 110, INPUT_ERR)
        endif
      enddo
!
      end subroutine noft_input_monte_carlo
!>
!>----------------------------------------------------------------------
!>
!> \brief Optimize the energy
!>
!> This function provides the interface between the NWChem tasks and
!> the NOFT energy solver.
!>
!> If the calculation converged the energy will be stored on the RTDB
!> with the key "noft:energy" and the corresponding wavefunction
!> will be stored in multiple files:
!>   - "*.movecs" the molecular orbitals expressed in terms of AOs.
!>     This can be used by other NWChem modules.
!>   - "*.svecs" the orthogonalizing transformation. A set of
!>     orthonormal vectors expressed in AOs. We call them SOs because
!>     they are eigenfunctions of the overlap matrix S.
!>   - "*.mvecs" the molecular orbitals (MOs) given in terms of SOs.
!>   - "*.tvecs" the tilde functions (TOs) given in terms of the MOs.
!>
!> The SOs, MOs and TOs only make sense in the context of the NOFT
!> code. Only the molecular orbitals as stored in the "*.movecs"
!> file make sense to the rest of NWChem.
!>
!> \return Returns .TRUE. if the calculation converged successfully and
!>         returns .FALSE. otherwise.
!>
!>
      function noft_task_energy(rtdb) result(noft_success)
      use noft
      implicit none
      integer, intent(inout) :: rtdb !> [Input] The runtime database
      logical :: noft_success
      noft_success = noft_task_energy_doit(rtdb)
      end function noft_task_energy
!>
!>----------------------------------------------------------------------
!> @}
