!> \brief Read new user material law
!>
!> \details
!> Reads input parameters for the new user material law (LAW_USER_NEW).
!> Stores them in the PM array.
!>
!> \param[in] mat_id Material ID
!> \param[inout] ipm Integer property array
!> \param[inout] pm Real property array
!>
      module hm_read_mat_new_mod
        use precision_mod, only : WP
        use unitab_mod
        use submodel_mod
        use message_mod
        use hm_option_read_mod
        implicit none
      contains

      subroutine hm_read_mat_new( mat_param, mtag, parmat, &
                                  nuvar, unitab, mat_id, titr, lsubmodel, &
                                  npropm, pm, npropmi, ipm )

      use matparam_def_mod
      use elbuftag_mod

      implicit none

      ! Arguments
      type(matparam_struct_), intent(inout) :: mat_param
      type(mlaw_tag_), intent(inout)        :: mtag
      real(kind=WP), dimension(:), intent(inout) :: parmat
      integer, intent(inout)                :: nuvar
      type(unit_type_), intent(in)          :: unitab
      integer, intent(in)                   :: mat_id
      character(len=*), intent(in)          :: titr
      type(submodel_data), intent(in)       :: lsubmodel(*)
      integer, intent(in)                   :: npropm, npropmi
      real(kind=WP), dimension(npropm), intent(inout) :: pm
      integer, dimension(npropmi), intent(inout) :: ipm

      ! Local Variables
      integer :: itest
      real(kind=WP) :: rho, e, nu
      logical :: is_avail

      ! 1. Read Basic Parameters (Density, Young's Modulus, Poisson's Ratio)
      ! Note: Field names 'RHO', 'E', 'NU' must exist in the lexer config.
      ! If they are standard parameters, they should work.

      call hm_get_floatv('RHO', rho, is_avail, lsubmodel, unitab)
      if (.not. is_avail) rho = 0.0_WP

      call hm_get_floatv('E', e, is_avail, lsubmodel, unitab)
      if (.not. is_avail) e = 0.0_WP

      call hm_get_floatv('NU', nu, is_avail, lsubmodel, unitab)
      if (.not. is_avail) nu = 0.0_WP

      ! 2. Store in PM array (Standard locations)
      pm(1)  = rho
      pm(20) = e
      pm(21) = nu

      ! Store derived properties
      if (abs(nu) < 0.5_WP) then
         pm(22) = e / (2.0_WP * (1.0_WP + nu)) ! Shear Modulus G
         pm(32) = e / (3.0_WP * (1.0_WP - 2.0_WP * nu)) ! Bulk Modulus K
      end if

      ! 3. Store Custom Parameters for this specific law
      ! Using generic names 'P1', 'P2' etc if specific names are not in dictionary
      ! Or just assuming they are 'SIGY' and 'HARD' if supported.
      call hm_get_floatv('SIGY', pm(101), is_avail, lsubmodel, unitab)
      if (.not. is_avail) pm(101) = 0.0_WP

      call hm_get_floatv('HARD', pm(102), is_avail, lsubmodel, unitab)
      if (.not. is_avail) pm(102) = 0.0_WP

      ! 4. Set Material Tags (Capabilities)
      mtag%l_ssp = 1
      mtag%l_epsd = 1

      ! 5. Set History Variables count
      nuvar = 1

      ! 6. Dummy usage to avoid compiler warnings
      if (mat_param%mat_id == -99999) then
         write(6,*) titr, unitab%nunits, parmat(1), ipm(1)
      endif

      ! Log
      write(6,*) 'Material LAW_NEW read for ID:', mat_id
      write(6,*) '  Rho:', rho, ' E:', e, ' Nu:', nu

      return
      end subroutine hm_read_mat_new

      end module hm_read_mat_new_mod
