@Entry
@Component
struct Index {
    build() {
        Scroll() {
            Column({ space: 18 }) {
                Text('HeliBoard Harmony').fontSize(30).fontWeight(FontWeight.Bold).fontColor('#a4e5ce')
                Text('Экспериментальный нативный порт · 0.1.0').fontSize(15).fontColor('#c4d0cb')
                Text('1. Откройте настройки HarmonyOS → Система и обновления → Язык и ввод.\n\n' +
                    '2. Включите HeliBoard Harmony и выберите её текущей клавиатурой. ' +
                    'Названия пунктов зависят от прошивки.\n\n' +
                    'В Droidmony используйте настройки системы внутри контейнера.')
                    .fontSize(17).fontColor('#eef4f1')
                Text('RU / EN · ?123 — символы · Shift дважды — Caps Lock. ' +
                    'Удерживайте букву для вариантов (ё, ъ, акценты), ⌫ — для повторного удаления.')
                    .fontSize(16).fontColor('#c4d0cb')
                TextInput({ placeholder: 'Обычный текст / Plain text' }).enterKeyType(EnterKeyType.Next)
                TextInput({ placeholder: 'Поиск / Search' }).enterKeyType(EnterKeyType.Search)
                TextInput({ placeholder: 'Телефон / Phone' }).type(InputType.PhoneNumber)
                TextInput({ placeholder: 'Пароль / Password' }).type(InputType.Password)
                TextArea({ placeholder: 'Многострочный ввод / Multiline' }).height(130)
                Text('Работает офлайн. Вводимый текст не сохраняется и не записывается в журнал.\n\n' +
                    'Словари, подсказки, автокоррекция, свайп, история буфера и настройки Android ' +
                    'пока не перенесены.\n\nИсходный проект: HeliBorg/HeliBoard · GNU GPL v3. ' +
                    'Раскладки и варианты букв взяты из исходников HeliBoard.')
                    .fontSize(14).fontColor('#c4d0cb')
            }.padding(24).width('100%')
        }.width('100%').height('100%').backgroundColor('#182329')
    }
}
