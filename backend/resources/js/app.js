import Swiper from 'swiper';
import { FreeMode, Mousewheel, Navigation } from 'swiper/modules';
import 'swiper/css';

// Horizontal tab strips (e.g. admin → Settings): drag / wheel / arrows, no native scrollbar.
window.initTabSwiper = (el) => {
    const active = [...el.querySelectorAll('.swiper-slide')].findIndex((s) => s.dataset.active === '1');
    const swiper = new Swiper(el, {
        modules: [FreeMode, Mousewheel, Navigation],
        slidesPerView: 'auto',
        spaceBetween: 0, // spacing comes from slide padding so Livewire re-renders don't drop inline margins
        freeMode: { enabled: true, momentumRatio: 0.5 },
        mousewheel: { forceToAxis: true },
        navigation: { prevEl: el.parentElement.querySelector('[data-tabs-prev]'), nextEl: el.parentElement.querySelector('[data-tabs-next]') },
        watchOverflow: true,
    });
    if (active > 0) swiper.slideTo(active, 0);
    return swiper;
};

// init on load and after Livewire SPA navigations; skip strips already initialised
const initAll = () => document.querySelectorAll('[data-tab-swiper]:not(.swiper-initialized)').forEach((el) => window.initTabSwiper(el));
document.readyState === 'loading' ? document.addEventListener('DOMContentLoaded', initAll) : initAll();
document.addEventListener('livewire:navigated', initAll);
