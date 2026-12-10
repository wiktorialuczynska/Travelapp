# Buduje web/privacy.html z tool/privacy/content.json (7 języków).
# Uruchom z katalogu repo:  python3 tool/privacy/build_privacy.py
# Dane administratora, e-mail i datę wpisz raz, w polu "owner" w content.json.
import json, os
here = os.path.dirname(os.path.abspath(__file__))
L = json.load(open(os.path.join(here, 'content.json'), encoding='utf-8'))
owner = L.pop('owner')
def fill(text):
    for k, v in owner.items():
        text = text.replace('{' + k + '}', v)
    return text
order = ['pl','en','de','es','fr','it','uk']
names = {'pl':'Polski','en':'English','de':'Deutsch','es':'Español','fr':'Français','it':'Italiano','uk':'Українська'}
nav = ' · '.join(f'<a href="#{c}">{names[c]}</a>' for c in order)
out = []
for c in order:
    t = L[c]
    s = [f'<section id="{c}" lang="{c}">', f'<h1>{t["title"]}</h1>', f'<p>{t["effective"]}</p>']
    for h, body in t['sections']:
        s.append(f'<h2>{h}</h2>')
        for part in body:
            if isinstance(part, list):
                s.append('<ul>\n' + '\n'.join(f'  <li>{li}</li>' for li in part) + '\n</ul>')
            else:
                s.append(f'<p>{part}</p>')
    s.append(f'<p class="top"><a href="#top">↑ {t["top"]}</a></p>')
    s.append('</section>')
    out.append('\n'.join(s))
html = f'''<!DOCTYPE html>
<html lang="pl">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Podróżniczy: polityka prywatności / privacy policy</title>
<style>
  /* Kolory jak w lib/theme/app_tokens.dart (wariant A, kontrast WCAG AA). */
  body {{ margin: 0; background: #FFF0EA; color: #23142B; font: 16px/1.6 "Nunito Sans", system-ui, sans-serif; }}
  main {{ max-width: 720px; margin: 0 auto; padding: 24px 20px 64px; }}
  h1, h2 {{ font-family: "Outfit", system-ui, sans-serif; font-weight: 800; line-height: 1.2; }}
  h1 {{ font-size: 30px; color: #CA201C; }}
  h2 {{ font-size: 20px; margin-top: 32px; }}
  a {{ color: #0C7363; }}
  nav {{ font-size: 15px; line-height: 2; }}
  .top {{ font-size: 14px; }}
  section {{ border-top: 1px solid #F2C4B6; margin-top: 40px; }}
  li {{ margin-bottom: 6px; }}
</style>
</head>
<body>
<main>
<nav id="top">{nav}</nav>
''' + '\n\n'.join(out) + '''
</main>
</body>
</html>
'''
open(os.path.join(here, '..', '..', 'web', 'privacy.html'), 'w', encoding='utf-8').write(fill(html))
