// Telefon menusu: ac, kapat, Esc ile kapat, odagi menude tut.
const dugme = document.querySelector('.menu-dugme');
const menu = document.querySelector('.menu');
const genisEkran = window.matchMedia('(min-width: 1100px)');

function menuyuAyarla(acik) {
  dugme.setAttribute('aria-expanded', String(acik));
  dugme.setAttribute('aria-label', acik ? dugme.dataset.kapat : dugme.dataset.ac);
  menu.classList.toggle('acik', acik);
  document.body.classList.toggle('menu-acik', acik);
}

const menuAcik = () => dugme.getAttribute('aria-expanded') === 'true';

dugme.addEventListener('click', () => menuyuAyarla(!menuAcik()));
menu.addEventListener('click', (olay) => {
  if (olay.target.closest('a, button')) menuyuAyarla(false);
});
genisEkran.addEventListener('change', () => menuyuAyarla(false));

document.addEventListener('keydown', (olay) => {
  if (!menuAcik()) return;
  if (olay.key === 'Escape') {
    menuyuAyarla(false);
    dugme.focus();
  }
  if (olay.key === 'Tab') {
    const ogeler = [dugme, ...menu.querySelectorAll('a, button')];
    const ilk = ogeler[0];
    const son = ogeler[ogeler.length - 1];
    if (olay.shiftKey && document.activeElement === ilk) {
      olay.preventDefault();
      son.focus();
    } else if (!olay.shiftKey && document.activeElement === son) {
      olay.preventDefault();
      ilk.focus();
    }
  }
});

// "Uygulamayi Indir" bilgi penceresi.
const pencere = document.querySelector('.pencere');
document.querySelectorAll('[data-pencere-ac]').forEach((oge) => {
  oge.addEventListener('click', () => pencere.showModal());
});

// Bolumler kaydirinca yumusakca belirir. Az hareket secildiyse hemen gorunur.
const belirenler = document.querySelectorAll('.belir');
const azHareket = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
if (azHareket || !('IntersectionObserver' in window)) {
  belirenler.forEach((oge) => oge.classList.add('gorundu'));
} else {
  const gozcu = new IntersectionObserver((kayitlar) => {
    kayitlar.forEach((kayit) => {
      if (!kayit.isIntersecting) return;
      kayit.target.classList.add('gorundu');
      gozcu.unobserve(kayit.target);
    });
  }, { rootMargin: '0px 0px -10% 0px' });
  belirenler.forEach((oge) => gozcu.observe(oge));
}
