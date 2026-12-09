(() => {
  'use strict';
  document.documentElement.classList.add('js');
  document.body.classList.add('page-enter');

  const year = document.querySelector('[data-year]');
  if (year) year.textContent = new Date().getFullYear();

  // Mobile page navigation. Links remain real page links, not in-page scroll controls.
  const menuButton = document.querySelector('.menu-toggle');
  const nav = document.querySelector('.main-nav');
  if (menuButton && nav) {
    const setMenuOpen = open => {
      menuButton.setAttribute('aria-expanded', String(open));
      nav.classList.toggle('open', open);
      menuButton.setAttribute('aria-label', open ? 'Close navigation' : 'Open navigation');
      document.body.classList.toggle('menu-open', open);
    };
    menuButton.addEventListener('click', () => {
      const isOpen = menuButton.getAttribute('aria-expanded') === 'true';
      setMenuOpen(!isOpen);
    });
    nav.querySelectorAll('a').forEach(link => link.addEventListener('click', () => setMenuOpen(false)));
    document.addEventListener('keydown', event => {
      if (event.key === 'Escape' && menuButton.getAttribute('aria-expanded') === 'true') {
        setMenuOpen(false);
        menuButton.focus();
      }
    });
    document.addEventListener('pointerdown', event => {
      if (menuButton.getAttribute('aria-expanded') === 'true' &&
          !nav.contains(event.target) && !menuButton.contains(event.target)) setMenuOpen(false);
    });
  }

  // Image recovery: try the standard project path and common nested extraction paths.
  // The installer also validates every image before launching the site.
  document.querySelectorAll('img').forEach(image => {
    const original = image.getAttribute('src');
    if (!original || original.startsWith('data:') || /^https?:/i.test(original)) return;
    const filename = original.split('/').pop();
    if (!filename) return;
    const candidates = [
      './assets/images/' + filename,
      '../assets/images/' + filename,
      './Baker_Kiryowa_Portfolio_V4/assets/images/' + filename,
      '../Baker_Kiryowa_Portfolio_V4/assets/images/' + filename
    ];
    let next = 0;
    image.addEventListener('error', () => {
      while (next < candidates.length) {
        const candidate = candidates[next++];
        if (image.getAttribute('src') !== candidate) {
          image.setAttribute('src', candidate);
          return;
        }
      }
      image.classList.add('image-unavailable');
      image.setAttribute('title', 'Photograph file could not be found. Run CHECK_BAKER_IMAGES.ps1.');
    });
  });

  // Gentle reveal as each page is explored; content remains visible when JS is unavailable.
  const revealItems = [...document.querySelectorAll('.reveal')];
  if ('IntersectionObserver' in window) {
    const observer = new IntersectionObserver(entries => {
      entries.forEach(entry => {
        if (entry.isIntersecting) {
          entry.target.classList.add('is-visible');
          observer.unobserve(entry.target);
        }
      });
    }, { threshold: 0.08, rootMargin: '0px 0px -25px 0px' });
    revealItems.forEach(item => observer.observe(item));
  } else {
    revealItems.forEach(item => item.classList.add('is-visible'));
  }

  // Subtle 3D tilt on desktop only. Kept deliberately low so photographs stay natural.
  const finePointer = window.matchMedia('(hover: hover) and (pointer: fine)').matches;
  if (finePointer) {
    document.querySelectorAll('.tilt-card').forEach(card => {
      card.addEventListener('pointermove', event => {
        const rect = card.getBoundingClientRect();
        const x = (event.clientX - rect.left) / rect.width - 0.5;
        const y = (event.clientY - rect.top) / rect.height - 0.5;
        card.style.transform = `perspective(1000px) rotateY(${(-x * 3.5).toFixed(2)}deg) rotateX(${(y * 2.8).toFixed(2)}deg) translateY(-3px)`;
      });
      card.addEventListener('pointerleave', () => { card.style.transform = ''; });
    });
  }

  // Portfolio filtering. The gallery is a page of its own; filters only change its grid.
  const gallery = document.querySelector('.gallery-grid');
  if (gallery) {
    const filterButtons = [...document.querySelectorAll('.filter-button')];
    const items = [...gallery.querySelectorAll('.gallery-item')];
    const params = new URLSearchParams(window.location.search);
    const requested = params.get('category');
    const validFilters = ['all', 'portraits', 'events', 'culture', 'landscapes', 'projects', 'behind-the-scenes'];
    const initialFilter = validFilters.includes(requested) ? requested : 'all';
    const applyFilter = filter => {
      filterButtons.forEach(button => {
        const active = button.dataset.filter === filter;
        button.classList.toggle('active', active);
        button.setAttribute('aria-pressed', String(active));
      });
      items.forEach(item => {
        item.hidden = !(filter === 'all' || item.dataset.category === filter);
      });
    };
    filterButtons.forEach(button => button.addEventListener('click', () => applyFilter(button.dataset.filter)));
    applyFilter(initialFilter);

    // Full-screen photo viewer with previous/next controls.
    const lightbox = document.querySelector('.lightbox');
    if (lightbox) {
      const lightboxImage = lightbox.querySelector('img');
      const caption = lightbox.querySelector('figcaption');
      const visibleItems = () => items.filter(item => !item.hidden);
      let activeIndex = 0;
      const showImage = index => {
        const current = visibleItems();
        if (!current.length) return;
        activeIndex = (index + current.length) % current.length;
        const item = current[activeIndex];
        lightboxImage.src = item.dataset.image;
        lightboxImage.alt = item.querySelector('img').alt;
        caption.textContent = `${item.dataset.title} — ${item.dataset.caption}`;
      };
      const close = () => {
        lightbox.classList.remove('open');
        lightbox.setAttribute('aria-hidden', 'true');
        document.body.style.overflow = '';
      };
      items.forEach(item => item.addEventListener('click', () => {
        showImage(visibleItems().indexOf(item));
        lightbox.classList.add('open');
        lightbox.setAttribute('aria-hidden', 'false');
        document.body.style.overflow = 'hidden';
      }));
      lightbox.querySelector('.lightbox-close').addEventListener('click', close);
      lightbox.querySelector('.lightbox-prev').addEventListener('click', () => showImage(activeIndex - 1));
      lightbox.querySelector('.lightbox-next').addEventListener('click', () => showImage(activeIndex + 1));
      lightbox.addEventListener('click', event => { if (event.target === lightbox) close(); });
      document.addEventListener('keydown', event => {
        if (!lightbox.classList.contains('open')) return;
        if (event.key === 'Escape') close();
        if (event.key === 'ArrowLeft') showImage(activeIndex - 1);
        if (event.key === 'ArrowRight') showImage(activeIndex + 1);
      });
    }
  }

  // The demo form prepares an email draft; it does not pretend to send data to a server.
  const form = document.getElementById('contactForm');
  if (form) {
    form.addEventListener('submit', event => {
      event.preventDefault();
      if (!form.reportValidity()) return;
      const data = new FormData(form);
      const subject = encodeURIComponent(`Photography enquiry: ${data.get('service')}`);
      const body = encodeURIComponent(
        `Name: ${data.get('name')}\nEmail: ${data.get('email')}\nService: ${data.get('service')}\n\nProject details:\n${data.get('message')}`
      );
      const note = document.getElementById('formNote');
      if (note) note.textContent = 'Your email application will open with the enquiry prepared.';
      window.location.href = `mailto:kiryowabaker17@gmail.com?subject=${subject}&body=${body}`;
    });
  }
})();
