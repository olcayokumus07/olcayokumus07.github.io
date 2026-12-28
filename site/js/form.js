// Iletisim formu: alanlari denetler, hatayi alanin altinda gosterir.
const form = document.querySelector('.form');
const sonuc = form.querySelector('.form__sonuc');
const gonder = form.querySelector('[type="submit"]');
const alanlar = [...form.querySelectorAll('input, select, textarea')];

function hataBul(alan) {
  const deger = alan.value.trim();
  if (!deger) return alan.name === 'konu' ? form.dataset.konu : form.dataset.bos;
  if (alan.name === 'eposta' && !/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(deger)) return form.dataset.eposta;
  if (alan.name === 'mesaj' && deger.length < alan.minLength) return form.dataset.kisa;
  return '';
}

function denetle(alan) {
  const hata = hataBul(alan);
  document.getElementById(`${alan.id}-hata`).textContent = hata;
  alan.setAttribute('aria-invalid', String(Boolean(hata)));
  return !hata;
}

alanlar.forEach((alan) => {
  alan.addEventListener('blur', () => { if (alan.value) denetle(alan); });
  alan.addEventListener('input', () => {
    if (alan.getAttribute('aria-invalid') === 'true') denetle(alan);
    gonder.disabled = false;
    sonuc.textContent = '';
  });
});

form.addEventListener('submit', (olay) => {
  olay.preventDefault();
  const hatalilar = alanlar.filter((alan) => !denetle(alan));
  sonuc.classList.toggle('form__sonuc--hata', hatalilar.length > 0);
  if (hatalilar.length) {
    sonuc.textContent = form.dataset.hatali;
    hatalilar[0].focus();
    return;
  }
  // Yuva hayali bir marka oldugu icin mesaj hicbir yere gonderilmez.
  form.reset();
  alanlar.forEach((alan) => alan.removeAttribute('aria-invalid'));
  sonuc.textContent = form.dataset.tamam;
  gonder.disabled = true;
});