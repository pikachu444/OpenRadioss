!> \brief Stress calculation for LAW_NEW
!>
!> \details
!> Computes the stress tensor based on strain increments.
!> Example: Linear Elastic-Plastic with Hardening.
!>
!> \param[in]     nel Number of elements
!> \param[in]     dt Time step
!> \param[in]     pm Material properties
!> \param[in]     dxx, dyy, dzz, dxy, dyz, dzx Strain rate components
!> \param[inout]  sig Stress tensor (voigt notation)
!> \param[inout]  eps_p Plastic strain (history var 1)
!>
      subroutine sigeps_new( nel, dt, pm, &
                             dxx, dyy, dzz, dxy, dyz, dzx, &
                             sig, eps_p, eint )
      use precision_mod, only : WP
      implicit none

      ! Arguments
      integer, intent(in) :: nel
      real(kind=WP), intent(in) :: dt
      real(kind=WP), dimension(*), intent(in) :: pm ! Property Array
      real(kind=WP), dimension(nel), intent(in) :: dxx, dyy, dzz, dxy, dyz, dzx
      real(kind=WP), dimension(nel, 6), intent(inout) :: sig ! xx, yy, zz, xy, yz, zx
      real(kind=WP), dimension(nel), intent(inout) :: eps_p
      real(kind=WP), dimension(nel), intent(inout) :: eint

      ! Local Variables
      integer :: i
      real(kind=WP) :: young, nu, sig_y, harden
      real(kind=WP) :: g_mod, k_mod, two_g
      real(kind=WP) :: de_vol, de_dev_xx, de_dev_yy, de_dev_zz, de_dev_xy, de_dev_yz, de_dev_zx
      real(kind=WP) :: sig_tr_xx, sig_tr_yy, sig_tr_zz, sig_tr_xy, sig_tr_yz, sig_tr_zx
      real(kind=WP) :: pressure_tr, von_mises
      real(kind=WP) :: flow_stress, ratio, d_lambda

      ! Load properties (Assuming order from Reader)
      ! 1: Rho (unused here), 20: Young, 21: Nu, 22: G, 32: K
      ! 101: SigY, 102: H
      young = pm(20)
      nu    = pm(21)
      g_mod = pm(22)
      k_mod = pm(32)
      sig_y = pm(101)
      harden= pm(102)

      two_g = 2.0_WP * g_mod

      ! Element Loop
      do i = 1, nel
         ! 1. Strain Increments (Rate * dt)
         de_vol = (dxx(i) + dyy(i) + dzz(i)) * dt

         ! Deviatoric Strain Increments
         ! dev(de) = de - tr(de)/3 * I
         de_dev_xx = dxx(i)*dt - de_vol/3.0_WP
         de_dev_yy = dyy(i)*dt - de_vol/3.0_WP
         de_dev_zz = dzz(i)*dt - de_vol/3.0_WP

         de_dev_xy = dxy(i) * dt ! Shear strains
         de_dev_yz = dyz(i) * dt
         de_dev_zx = dzx(i) * dt

         ! 2. Trial Stress (Elastic Predictor)
         ! Let's decompose input stress first (Mean stress tension positive)
         pressure_tr = (sig(i,1) + sig(i,2) + sig(i,3))/3.0_WP

         ! Current Deviatoric Stress + Elastic Increment
         sig_tr_xx = (sig(i,1) - pressure_tr) + two_g * de_dev_xx
         sig_tr_yy = (sig(i,2) - pressure_tr) + two_g * de_dev_yy
         sig_tr_zz = (sig(i,3) - pressure_tr) + two_g * de_dev_zz
         sig_tr_xy = sig(i,4) + g_mod * de_dev_xy
         sig_tr_yz = sig(i,5) + g_mod * de_dev_yz
         sig_tr_zx = sig(i,6) + g_mod * de_dev_zx

         ! Update Mean Stress (Elastic Bulk)
         pressure_tr = pressure_tr + k_mod * de_vol

         ! 3. Von Mises Stress (on Deviators)
         von_mises = sqrt(1.5_WP * (sig_tr_xx**2 + sig_tr_yy**2 + sig_tr_zz**2 + &
                                    2.0_WP*(sig_tr_xy**2 + sig_tr_yz**2 + sig_tr_zx**2)))

         ! 4. Yield Check
         flow_stress = sig_y + harden * eps_p(i)

         if (von_mises > flow_stress) then
            ! Plastic Correction (Radial Return)
            d_lambda = (von_mises - flow_stress) / (3.0_WP * g_mod + harden)

            ! Update Plastic Strain
            eps_p(i) = eps_p(i) + d_lambda

            ! Scale Deviatoric Stresses
            ratio = 1.0_WP - (3.0_WP * g_mod * d_lambda) / von_mises

            sig_tr_xx = sig_tr_xx * ratio
            sig_tr_yy = sig_tr_yy * ratio
            sig_tr_zz = sig_tr_zz * ratio
            sig_tr_xy = sig_tr_xy * ratio
            sig_tr_yz = sig_tr_yz * ratio
            sig_tr_zx = sig_tr_zx * ratio
         end if

         ! 5. Final Stress = Deviator + Mean Stress
         sig(i, 1) = sig_tr_xx + pressure_tr
         sig(i, 2) = sig_tr_yy + pressure_tr
         sig(i, 3) = sig_tr_zz + pressure_tr
         sig(i, 4) = sig_tr_xy
         sig(i, 5) = sig_tr_yz
         sig(i, 6) = sig_tr_zx

         ! 6. Internal Energy
         ! Approximate integration
         eint(i) = eint(i) + (sig(i,1)*dxx(i) + sig(i,2)*dyy(i) + sig(i,3)*dzz(i) + &
                              2.0_WP*(sig(i,4)*dxy(i) + sig(i,5)*dyz(i) + sig(i,6)*dzx(i))) * dt / pm(1)

      end do

      end subroutine sigeps_new
