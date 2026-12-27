"""Prepares site/ for publishing: copies the web build to site/play and writes site/data.js. A download button appears only when its file is really published: python tools/site.py [release-base-url]"""
import os, sys, json, gzip, shutil, hashlib
os.chdir(os.path.join(os.path.dirname(__file__), '..')); base = sys.argv[1].rstrip('/') if len(sys.argv) > 1 else ''
os.makedirs('site/play', exist_ok=True); tot = 0
for f in os.listdir('export/web'):
    b = open('export/web/' + f, 'rb').read(); open('site/play/' + f, 'wb').write(b)
    if f not in ('index.icon.png', 'index.png'): tot += len(gzip.compress(b, 6))
get = [dict(name='المتصفّح', text='على الكمبيوتر والهاتف. ما تنزّل شي، والحفظ يقعد في متصفّحك.', url='play/', button='العب الآن', main=True)]
z = 'export/windows/BlackChechia-Windows.zip'; w = dict(name='Windows')
if base: w.update(text='Windows 10 و11، %d MB. فكّ الضغط وشغّل BlackChechia.exe. الملفّ بلا توقيع رقميّ، فـSmart App Control يمنعو إذا كان شاعل.' % round(os.path.getsize(z) / 1e6), short='Windows 10 و11، %d MB' % round(os.path.getsize(z) / 1e6), after='فكّ الضغط وشغّل BlackChechia.exe. إذا Smart App Control شاعل، يمنعها: العبها في المتصفّح.', url=base + '/BlackChechia-Windows.zip', button='نزّل نسخة Windows', sha=hashlib.sha256(open(z, 'rb').read()).hexdigest())
else: w.update(text='النسخة حاضرة وما تنشرتش بعد. في الأثناء العبها في المتصفّح.')
get.append(w); a = 'export/android/BlackChechia.apk'
if base and os.path.exists(a): get.append(dict(name='Android', text='Android 7 وما فوق، %d MB. ثبّتها من ملفّ APK، والهاتف يطلب منّك تسمح بالتثبيت من برّا المتجر.' % round(os.path.getsize(a) / 1e6), short='Android 7 وما فوق، %d MB' % round(os.path.getsize(a) / 1e6), after='حلّ ملفّ BlackChechia.apk على هاتفك، واسمح بالتثبيت كي يطلب منّك.', url=base + '/BlackChechia.apk', button='نزّل APK', sha=hashlib.sha256(open(a, 'rb').read()).hexdigest()))
else: get.append(dict(name='Android', text='ملفّ APK ما هوش حاضر بعد. توّا تنجّم تلعبها في Chrome على الهاتف.'))
log = [dict(version='1.1.0', date='ديسمبر 2026', items=['شاشة بداية جديدة، وشاشة تحميل فيها النسبة.', 'كلّ فصل يبدا بصورة ونصيحة.', 'نسخة Android (APK).']), dict(version='1.0.0', date='ديسمبر 2026', items=['أوّل نسخة: 6 فصول وثلاثة نهايات.', 'تخصيص شكل ياسين.', 'أربعة لغات: الدارجة، الفصحى، الفرنسيّة والإنجليزيّة.'])]
open('site/data.js', 'w', encoding='utf8', newline='\n').write('const GAME = ' + json.dumps(dict(webSize='%d MB' % round(tot / 1e6), crouch='C', get=get, log=log), ensure_ascii=False, indent=1) + ';\n'); print('web', round(tot / 1e6, 1), 'MB gz')
