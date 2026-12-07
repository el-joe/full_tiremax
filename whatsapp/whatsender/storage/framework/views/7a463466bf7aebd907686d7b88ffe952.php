<?php $__env->startSection('content'); ?>
<?php echo $__env->make('frontend.layouts.header-1', array_diff_key(get_defined_vars(), ['__data' => 1, '__path' => 1]))->render(); ?>
<!-- tp-offcanvus-area-start -->
<div class="body-overlay"></div>
<main>
      <?php echo $__env->make('frontend.sections.hero-1', array_diff_key(get_defined_vars(), ['__data' => 1, '__path' => 1]))->render(); ?>

      <?php if($features_area == 'active'): ?>
       <!-- tp-feature-area-start -->
       <div id="feature-area" class="tp-feature__area pt-60 pb-100">
         <div class="container">
            <div class="row">
               <div class="col-12">
                  <div class="tp-feature__section-box text-center mb-70">
                     <h3 class="tp-section-title wow tpfadeUp" data-wow-duration=".7s" data-wow-delay=".3s"><?php echo e($home->features->title ?? ''); ?></h3>
                  </div>
               </div>
            </div>
            <div class="row">
               <?php echo $__env->make('frontend.sections.features',['limit'=> 6], array_diff_key(get_defined_vars(), ['__data' => 1, '__path' => 1]))->render(); ?>
            </div>
         </div>
      </div>
      <!-- tp-feature-area-end -->
      <?php endif; ?>

      <!-- tp-appliction-area-start -->
       <?php echo $__env->make('frontend.sections.top-area', array_diff_key(get_defined_vars(), ['__data' => 1, '__path' => 1]))->render(); ?>
      <!-- tp-appliction-area-end -->


      <!-- tp-faq-area-end -->
      <?php echo $__env->make('frontend.sections.top-faq', array_diff_key(get_defined_vars(), ['__data' => 1, '__path' => 1]))->render(); ?>
      <!-- tp-faq-area-end -->


      <!-- tp-Integration-area-start -->
      <?php echo $__env->make('frontend.sections.top-integration', array_diff_key(get_defined_vars(), ['__data' => 1, '__path' => 1]))->render(); ?>
      <!-- tp-Integration-area-end -->
      <?php echo $__env->make('frontend.pricings', array_diff_key(get_defined_vars(), ['__data' => 1, '__path' => 1]))->render(); ?>
      <!-- tp-testimonial-area-start -->
      <?php echo $__env->make('frontend.sections.feedback-1', array_diff_key(get_defined_vars(), ['__data' => 1, '__path' => 1]))->render(); ?>
      <!-- tp-testimonial-area-end -->

      <!-- tp-choose-area-start -->
       <?php echo $__env->make('frontend.whychoose', array_diff_key(get_defined_vars(), ['__data' => 1, '__path' => 1]))->render(); ?>
      <!-- tp-choose-area-end -->


      <!-- tp-support-area-start -->
      <?php echo $__env->make('frontend.sections.faq', array_diff_key(get_defined_vars(), ['__data' => 1, '__path' => 1]))->render(); ?>
      <!-- tp-support-area-end -->


   </main>
<?php $__env->stopSection(); ?>

<?php echo $__env->make('frontend.layouts.main', array_diff_key(get_defined_vars(), ['__data' => 1, '__path' => 1]))->render(); ?><?php /**PATH /var/www/full_tiremax/whatsapp/whatsender/resources/views/frontend/index.blade.php ENDPATH**/ ?>