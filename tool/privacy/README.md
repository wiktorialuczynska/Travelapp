# Polityka prywatności (7 języków)

Treść jest w `content.json`, a `web/privacy.html` powstaje z niej skryptem:

    python3 tool/privacy/build_privacy.py

Dane administratora, e-mail kontaktowy i datę wpisz raz, w polu `owner` na początku `content.json`.
Trafią do wszystkich języków. Nie edytuj `web/privacy.html` ręcznie, bo skrypt go nadpisze.
