# RURAL LIFE, прототип 0.1 (Godot 4.8, Mobile / Compatibility)

## Запуск на ПК (Windows 32-bit)
Завантажте Godot 4.8 Windows x86_32 (Standard), Import → project.godot → F5.
Якщо редактор не запускається чи екран чорний: `Godot.exe --rendering-method gl_compatibility -e --path .`

Керування: WASD/стрілки, E сісти/вийти, F узяти/покласти тюк.

## APK
Збирається в GitHub Actions (push у main або Run workflow): спочатку тест механік, потім APK і EXE.

## Своя модель трактора
Покладіть assets/tractor.glb: перед у -Z, початок на землі, колеса wheel_fl, wheel_fr, wheel_rl, wheel_rr.

## Google Play (пізніше)
Потрібні AAB, arm64 та актуальний target API (Gradle-збірка). На вашому ПК це ризиковано, тому плануйте хмарну збірку.

## Камера
ПК: права кнопка миші — обертання, колесо — зум, середня кнопка або I J K L — переміщення, R — стандартне положення.
Android: один палець — обертання, два пальці — зум і переміщення.
Шрифт fonts/DejaVuSans.ttf — ліцензія DejaVu (вільна).
