(() => {
  const body = document.body;
  const root = document.documentElement;
  const languageButtons = document.querySelectorAll("[data-set-lang]");

  function setLanguage(language) {
    const isFrench = language === "fr";
    const selectedLanguage = isFrench ? "fr" : "ar";
    body.dataset.lang = selectedLanguage;
    root.lang = selectedLanguage;
    root.dir = isFrench ? "ltr" : "rtl";

    languageButtons.forEach((button) => {
      button.setAttribute("aria-pressed", String(button.dataset.setLang === selectedLanguage));
    });
  }

  languageButtons.forEach((button) => {
    button.addEventListener("click", () => {
      if (button.dataset.setLang === body.dataset.lang) return;
      window.location.href = `${button.dataset.languageUrl}${window.location.hash}`;
    });
  });

  document.querySelectorAll(".mobile-nav a").forEach((link) => {
    link.addEventListener("click", () => link.closest("details")?.removeAttribute("open"));
  });

  setLanguage(body.dataset.lang);
})();
