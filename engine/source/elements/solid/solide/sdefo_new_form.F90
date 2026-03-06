!> \brief New Solid Element Kinematics (ISMSTR=99)
!>
!> \details
!> Computes Strain Rate and Volume for 8-node Brick.
!>
!> \param[in]     nel Number of elements
!> \param[in]     x Nodal coordinates
!> \param[in]     v Nodal velocities
!> \param[in]     ix Connectivity
!> \param[out]    dxx, dyy, ... Strain rates
!> \param[out]    vol Volume
!>
      subroutine sdefo_new_form( nel, x, v, ix, &
                                 dxx, dyy, dzz, d4, d5, d6, &
                                 vol, dt )
      use precision_mod, only : WP
      implicit none

      ! Arguments
      integer, intent(in) :: nel
      real(kind=WP), dimension(3, *), intent(in) :: x, v
      integer, dimension(8, *), intent(in) :: ix
      real(kind=WP), dimension(nel), intent(out) :: dxx, dyy, dzz, d4, d5, d6
      real(kind=WP), dimension(nel), intent(out) :: vol
      real(kind=WP), intent(in) :: dt

      ! Local vars
      integer :: i

      ! Very simplified 1-point integration logic skeleton

      do i = 1, nel
         ! ... (Geometry calculations) ...
         vol(i) = 1.0_WP ! Dummy volume

         ! Compute Strain Rate D = B * v
         dxx(i) = 0.0_WP
         dyy(i) = 0.0_WP
         dzz(i) = 0.0_WP
         d4(i)  = 0.0_WP
         d5(i)  = 0.0_WP
         d6(i)  = 0.0_WP
      end do

      ! Dummy usage to prevent compiler warnings
      if (nel == -999) then
        write(*,*) x(1,1), v(1,1), ix(1,1), dt
      endif

      return
      end subroutine sdefo_new_form
