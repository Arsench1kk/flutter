# Защита Lab 02

## Что показать за минуту

Запусти `flutter run --dart-define=USE_FAKES=true` в папке проекта. Войди как `reader@example.com` с паролем `read1234`. Найди Hobbit, открой книгу и покажи вложенное издание. Добавь запись на полку, измени число прочитанных страниц и удали запись через меню. В About покажи версию, режим сборки, окружение и хост.

Для демонстрации ошибок запусти `flutter run --dart-define-from-file=env/defence.errors.json`. Первый запрос каталога вернёт 503, первый запрос полки имитирует отсутствие сети. После Retry каждый фейк снова вернёт данные.

## Какие файлы держать открытыми

1. [main.dart](../lib/main.dart) — где создаются зависимости и выбираются реализации репозиториев.
2. [api_client.dart](../lib/core/api/api_client.dart) и [api_exception.dart](../lib/core/api/api_exception.dart) — запрос, тайм-аут, токен, HTTP-статусы и ошибки.
3. [http_catalogue_repository.dart](../lib/features/catalogue/http_catalogue_repository.dart) и [book.dart](../lib/features/catalogue/book.dart) — серверный поиск, вложенный JSON и офлайн-ответ.
4. [http_shelf_repository.dart](../lib/features/shelf/http_shelf_repository.dart) и [shelf_state.dart](../lib/features/shelf/shelf_state.dart) — CRUD и обновление списка после ответа сервера.
5. [shelf_form_screen.dart](../lib/features/shelf/shelf_form_screen.dart) — общая форма, валидация, PopScope и возврат результата.
6. [Проверки API](../test/core/api/api_client_test.dart) и [тест Retry](../test/features/catalogue/catalogue_screen_test.dart) — примеры unit- и widget-тестов.

## Как может спросить преподаватель

- **Кто кому приходится, API-клиент и Repository?** Репозиторий пользуется API-клиентом для запросов. Клиент отвечает за HTTP, статусы и декодирование JSON. Репозиторий знает конкретный ресурс и преобразует JSON в модели. У репозитория есть интерфейс, через который с ним работает ChangeNotifier.
- **Где именно парсится ответ?** `ApiClient._decode` преобразует строку JSON в объекты Dart. Затем `Book.fromJson` разбирает поля книги и вызывает `Edition.fromJson` для вложенного объекта. Ошибку поля репозиторий превращает в `BadResponseException`.
- **Что меняется в `USE_FAKES=true`?** `main.dart` передаёт те же интерфейсы с реализациями Fake. Экраны и ChangeNotifier продолжают вызывать прежние методы. Fake работает с детерминированными данными в памяти.
- **Что происходит, когда интернет выключен?** При `NoConnectionException` каталог читает файл в Documents. Совпадающий поиск получает данные с флагом `stale`. Если подходящего файла нет, экран показывает ошибку и Retry. Статус 503 отображается как ошибка сервера.
- **Где создаётся `SharedPreferences` и кто его использует?** `SettingsStore.open()` вызывает `SharedPreferences.getInstance()` до `runApp`. `SettingsState` читает и сохраняет через него тему и поиск по умолчанию. Путь к фото хранится как имя файла, само фото лежит в Documents.
- **Что такое sealed у `ApiException`?** Dart знает все возможные подклассы в этой библиотеке. Общий switch для сообщений обязан обработать каждый тип. Если добавить новый тип для 429, компилятор укажет, где нужно дополнить обработку.
- **Чем `watch` отличается от `read` и `select`?** `watch` подписывает экран на изменения состояния. `read` берёт зависимость для действия в обработчике. `select` подписывает виджет на выбранное значение, например количество записей для значка.
- **Где защищаемся от двойного Save?** Форма выключает кнопку и показывает индикатор, а `ShelfState.save` проверяет `busy` перед вызовом репозитория. Тест с незавершённым первым запросом проверяет, что вызов действительно один.
