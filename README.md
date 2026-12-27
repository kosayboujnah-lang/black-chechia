# الشاشية السوداء — The Black Chechia

لعبة رعب نفسيّ ولغز، منظور أوّل، بالدارجة التونسيّة. من تطوير **Kosay Studio**.
A first-person psychological horror mystery set in the medina of Tunis. Tunisian Arabic, with optional Standard Arabic, French and English.

**العب الآن:** https://black-chechia.vercel.app/ · **Windows:** https://github.com/kosayboujnah-lang/black-chechia/releases

- 6 فصول، 3 نهايات، 15 دليلًا، تخصيص شكل اللاعب، حفظ آليّ.
- Godot 4.8 + GDScript، محرّك الرسم Compatibility (WebGL 2 / OpenGL 3.3).
- كلّ النماذج والخامات والموسيقى والمؤثّرات مولَّدة بشيفرة هذا المشروع. الخطّان Cairo وAref Ruqaa برخصة SIL OFL (`game/assets/fonts/OFL-*.txt`).

## التشغيل
افتح `game/project.godot` في Godot 4.8، ثمّ شغّل المشروع.

## البناء
`KEYDIR=<مجلّد المفتاح> tools/android.sh` ينتج APK موقّعًا (JDK 17 وAndroid SDK مضبوطان في إعدادات محرّر Godot).

`tools/build.sh` ينتج `export/web` و`export/windows/BlackChechia-Windows.zip`، ثمّ `python tools/site.py` يجهّز `site/`.

## التحكّم
W A S D أو الأسهم للمشي، Shift للجري، C للهبوط، E أو كليك للتفاعل، F للضوء، Tab للحقيبة، Esc للإيقاف. كلّها قابلة للتغيير. على الهاتف: عصا يسار ونظر يمين وأزرار.

## الوثائق
`GAME_DESIGN.md` التصميم · `STORY.md` القصّة (فيها حرق كامل) · `DEVELOPMENT_PLAN.md` المراحل والمتبقّي · `TEST_REPORT.md` ما اختُبر وما لم يُختبر · `REFERENCES.md` المراجع · `CHANGELOG.md` · `CLAUDE.md` لمن يكمل العمل.
