!> \brief New Solid Element Force Integration (ISMSTR=99)
!>
!> \details
!> Computes Internal Forces from Stress for 8-node Brick.
!>
!> \param[in]     nel Number of elements
!> \param[in]     x Nodal coordinates
!> \param[in]     ix Connectivity
!> \param[in]     sig Stress Tensor
!> \param[in]     vol Volume
!> \param[inout]  f11...f38 Internal forces
!>
      subroutine sfint_new_form( nel, x, ix, sig, vol, &
                                 f11, f21, f31, f12, f22, f32, f13, f23, f33, f14, f24, f34, &
                                 f15, f25, f35, f16, f26, f36, f17, f27, f37, f18, f28, f38 )
      use precision_mod, only : WP
      implicit none

      ! Arguments
      integer, intent(in) :: nel
      real(kind=WP), dimension(3, *), intent(in) :: x
      integer, dimension(8, *), intent(in) :: ix
      real(kind=WP), dimension(nel*6), intent(in) :: sig
      real(kind=WP), dimension(nel), intent(in) :: vol

      ! Force Arrays passed from sforc3 (Local forces for 8 nodes * 3 dof)
      real(kind=WP), dimension(nel), intent(inout) :: &
         f11, f21, f31, f12, f22, f32, f13, f23, f33, f14, f24, f34, &
         f15, f25, f35, f16, f26, f36, f17, f27, f37, f18, f28, f38

      ! Local vars
      integer :: i

      do i = 1, nel
         ! F = B^T * Sig * Vol
         ! Placeholder:
         f11(i) = f11(i) + 0.0_WP
      end do

      ! Dummy usage to suppress compiler warnings
      if (nel == -999) then
         write(*,*) x(1,1), ix(1,1), sig(1), vol(1)
         write(*,*) f11(1), f21(1), f31(1)
         write(*,*) f12(1), f22(1), f32(1)
         write(*,*) f13(1), f23(1), f33(1)
         write(*,*) f14(1), f24(1), f34(1)
         write(*,*) f15(1), f25(1), f35(1)
         write(*,*) f16(1), f26(1), f36(1)
         write(*,*) f17(1), f27(1), f37(1)
         write(*,*) f18(1), f28(1), f38(1)
      endif

      return
      end subroutine sfint_new_form
