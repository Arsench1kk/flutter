# Practice 15 — вопросы и истории для собеседования

Двадцать тренировочных вопросов составлены по темам курса и по коду проекта. Формулировки №10 и №14 заданы в Practice 15. У каждого ответа три предложения: определение, место в проекте и техническая деталь. ★ отмечает приоритет для первой репетиции. После устного прогона добавь ★ к ответам длиннее 40 секунд и к тем, которые начались с «зависит».

### 1. Чем StatelessWidget отличается от StatefulWidget?

У `StatelessWidget` нет собственного объекта `State`, а у `StatefulWidget` он хранит данные между перестроениями. В Users экран списка — `StatelessWidget`, а экран входа — `StatefulWidget` с контроллерами и флагом отправки формы. Статический по типу виджет всё равно перестраивается, когда меняется зависимость, на которую он подписался через Provider. [UsersScreen](../practice14/lib/features/users/users_screen.dart) · [LoginScreen](../practice14/lib/features/auth/login_screen.dart)

### 2. Что делает setState?

`setState()` выполняет изменение состояния и помечает виджет для перестроения. В форме создания пользователя он меняет `_saving`, чтобы кнопка показала индикатор и временно отключилась. После асинхронной операции форма проверяет `mounted` перед изменением состояния. [Форма](../practice14/lib/features/users/new_user_screen.dart)

### 3. Что такое BuildContext?

`BuildContext` указывает на положение виджета в дереве Flutter и позволяет найти доступных ему предков. Экран пользователей использует контекст для чтения `UsersModel` и открытия новой страницы через `Navigator`. С новой страницы доступ к модели зависит от того, где расположен Provider, поэтому экран настроек получает имеющийся объект через `ChangeNotifierProvider.value`. [UsersScreen](../practice14/lib/features/users/users_screen.dart)

### 4. Что делают Navigator.push и Navigator.pop?

`push()` добавляет маршрут в стек, а `pop()` закрывает верхний маршрут. В Users нажатие на строку открывает детали с уже загруженным объектом, а успешное сохранение закрывает форму. Возвращаемый `push()` объект `Future` завершается, когда маршрут закрывают, поэтому можно дождаться результата навигации. [Список](../practice14/lib/features/users/users_screen.dart) · [Форма](../practice14/lib/features/users/new_user_screen.dart)

### 5. Как Flutter проверяет форму?

`FormState.validate()` запускает валидаторы полей и сообщает, прошли ли они проверку. В `NewUserScreen` ключ `GlobalKey<FormState>` даёт обработчику Save доступ к форме, а валидаторы проверяют имя, username и email. Контроллеры создаются один раз в объекте `State` и освобождаются в `dispose()`. [NewUserScreen](../practice14/lib/features/users/new_user_screen.dart)

### 6. Что такое Future и что делает await?

`Future` представляет будущий результат или ошибку, а `await` приостанавливает продолжение текущей асинхронной функции. В `UsersModel.load()` модель ждёт результат `getAll()`, пока UI может показать загрузку. Асинхронное ожидание сетевого ответа позволяет обрабатывать события интерфейса, а вычисления в продолжении функции выполняются в том же isolate. [UsersModel](../practice14/lib/features/users/users_model.dart)

### 7. Чем FutureBuilder отличается от StreamBuilder?

`FutureBuilder` строит UI по состоянию одного будущего результата, а `StreamBuilder` получает последовательность событий. В Practice 10 первый показывает результат загрузки студентов, а второй — значения обратного отсчёта. Future хранится в поле экрана, поэтому перестроение из-за переключателя Compact сохраняет тот же запрос. [FutureBuilder](../practice10/lib/students_future_screen.dart) · [StreamBuilder](../practice10/lib/countdown_screen.dart)

### 8. Зачем нужны mounted и dispose?

`mounted` показывает, связан ли объект состояния с деревом, а `dispose()` вызывается при окончательном удалении состояния. После ожидания фото `ProfileScreen` проверяет `mounted`, а `LoginScreen` освобождает контроллеры в `dispose()`. У `ChangeNotifier` есть свой жизненный цикл, и `UsersModel` использует флаг `_disposed` перед уведомлением слушателей после запроса. [Профиль](../practice14/lib/features/profile/profile_screen.dart) · [Вход](../practice14/lib/features/auth/login_screen.dart) · [Модель](../practice14/lib/features/users/users_model.dart)

### 9. Как работают Provider и ChangeNotifier?

Provider делает объект доступным через дерево виджетов, а `ChangeNotifier` сообщает слушателям об изменениях. В Users список подписывается на `UsersModel`, которая после загрузки записывает результат и вызывает `notifyListeners()`. Объект модели создаётся в ветке после входа через `ChangeNotifierProvider.create`, поэтому Provider освобождает его, когда удаляется соответствующая часть дерева. [App](../practice14/lib/app.dart) · [UsersModel](../practice14/lib/features/users/users_model.dart)

### 10. ★ В чём разница между watch, read и select?

`watch` подписывает виджет на изменения объекта, `read` получает его для вызова метода, а `select` подписывает на значение, выбранное из объекта. В `users_screen.dart` список использует `watch`, форма сохранения использует `read`, а в `app.dart` тема берётся через `select`. Когда в модели настроек меняется город, подписка App на поле `dark` видит прежнее значение и сама по себе перестроение не вызывает. [Экран](../practice14/lib/features/users/users_screen.dart) · [Форма](../practice14/lib/features/users/new_user_screen.dart) · [App](../practice14/lib/app.dart)

### 11. ★ Чем ApiClient отличается от UserRepository?

API-клиент выполняет HTTP-операции, а репозиторий выдаёт приложению данные в терминах функции. В `api_client.dart` отправляется запрос, проверяется статус и декодируется JSON, а `http_user_repository.dart` создаёт объекты `User` и управляет кэшем. Модель получает интерфейс `UserRepository`, поэтому состав кода экрана одинаков для живого API и двух демонстрационных пользователей. [ApiClient](../practice14/lib/core/api/api_client.dart) · [Репозиторий](../practice14/lib/features/users/http_user_repository.dart) · [Точка сборки](../practice14/lib/main.dart)

### 12. Что такое GET, POST, статус и заголовок HTTP?

GET читает ресурс, POST посылает данные для обработки, статус описывает результат, а заголовки передают служебные сведения. В Users репозиторий использует GET для списка и POST для создания пользователя, а клиент добавляет токен в `Authorization`. Клиент проверяет ожидаемые 200 и 201 до декодирования тела, поэтому ответ с 404 остаётся ошибкой «ресурс отсутствует» даже при JSON в теле. [ApiClient](../practice14/lib/core/api/api_client.dart) · [Репозиторий](../practice14/lib/features/users/http_user_repository.dart)

### 13. Чем jsonDecode отличается от fromJson и чем toJson отличается от jsonEncode?

`jsonDecode()` читает JSON-текст в структуры Dart, а `fromJson()` преобразует полученную карту в типизированный объект. При чтении Users API-клиент декодирует ответ, и репозиторий передаёт каждый элемент в `User.fromJson()`. При записи кэша модель сначала отдаёт карту через `toJson()`, затем `jsonEncode()` превращает список карт в текст для файла. [ApiClient](../practice14/lib/core/api/api_client.dart) · [User](../practice14/lib/features/users/user.dart) · [UsersCache](../practice14/lib/features/users/users_cache.dart)

### 14. ★ Что делать, если число в JSON оказалось int, double или строкой?

В Dart `int` и `double` — подтипы `num`, а JSON-строка с цифрами после декодирования остаётся `String`. В Users идентификатор в `user.dart` ожидает `int`, а координаты в `geo.dart` приходят строками и преобразуются в `double`. Если контракт разрешает оба числовых типа, можно привести `num` через `toDouble()`, а в нашем контракте числовой `lat` считается неверным ответом и превращается в `BadResponseException`. [User](../practice14/lib/features/users/user.dart) · [Geo](../practice14/lib/features/users/geo.dart) · [Регрессионный тест](../practice14/test/features/users/user_repository_test.dart)

### 15. ★ Как приложение обрабатывает таймаут и серверные ошибки?

Таймаут ограничивает ожидание ответа, а HTTP-ошибка обозначает, что сервер прислал ответ с ошибочным статусом. В `api_client.dart` ожидание ограничено десятью секундами, таймаут становится `NoConnectionException`, а HTTP 500 — `ServerException`. Кэш подставляется при `NoConnectionException`, а для 500 экран отображает серверную ошибку с Retry. [ApiClient](../practice14/lib/core/api/api_client.dart) · [Репозиторий](../practice14/lib/features/users/http_user_repository.dart) · [Отображение ошибки](../practice14/lib/features/users/widgets/users_error_view.dart)

### 16. ★ Зачем приложению три хранилища?

Настройки, секреты сессии и файлы сохраняются в хранилищах с разными свойствами. В Users `shared_preferences` хранит тему, город и путь к фото, `SecureStore` хранит токен, а папка Documents содержит кэш и изображение. `main()` читает настройки до `runApp()`, поэтому первый Flutter-кадр использует сохранённую тему. [Запуск](../practice14/lib/main.dart) · [Хранилище токена](../practice14/lib/core/storage/secure_store.dart) · [Хранилище фото](../practice14/lib/features/profile/avatar_store.dart)

### 17. Как устроен офлайн-режим?

Кэш — это копия последнего успешного ответа, которую можно прочитать при недоступной сети. `HttpUserRepository.getAll()` сохраняет свежий список, а при проблеме с соединением возвращает файл и флаг `fromCache`, по которому UI выводит баннер. Отсутствующий файл возвращает `null` и позволяет показать экран ошибки, тогда как сохранённый пустой массив остаётся успешным результатом. [Репозиторий](../practice14/lib/features/users/http_user_repository.dart) · [Кэш](../practice14/lib/features/users/users_cache.dart) · [Модель](../practice14/lib/features/users/users_model.dart)

### 18. Как работают камера, разрешения и внешние ссылки?

Плагины Flutter делегируют системные действия платформе, поэтому приложение должно обработать отмену, отказ или отсутствие подходящего приложения. В `profile_screen.dart` разрешение запрашивается при нажатии Take photo, а в `user_contact_fields.dart` схемы `mailto:`, `tel:` и `https:` передаются `launchUrl()`. При постоянном отказе камеры приложение предлагает открыть системные настройки, а отсутствие обработчика ссылки приводит к сообщению в интерфейсе. [Камера](../practice14/lib/features/profile/profile_screen.dart) · [Ссылки](../practice14/lib/features/users/widgets/user_contact_fields.dart)

### 19. Чем unit-тест отличается от widget-теста и зачем MockClient?

Unit-тест проверяет отдельное правило, а widget-тест строит дерево Flutter и проверяет его реакцию. В Users `user_repository_test.dart` через `MockClient` проверяет, как HTTP-статусы становятся исключениями, а `users_screen_test.dart` проверяет появление загрузки после Retry. Внедрение клиента через конструктор позволяет тесту создать точный ответ 404 или ошибку сокета без реального сервера. [Тесты репозитория](../practice14/test/features/users/user_repository_test.dart) · [Тесты экрана](../practice14/test/features/users/users_screen_test.dart)

### 20. ★ Что меняется между debug и release и где настраивается окружение?

Debug предназначен для разработки, а release — для установки пользователем и содержит оптимизированную сборку. В Users `env.dart` читает настройки сборки, `main.dart` выбирает реальный или фейковый репозиторий, а About показывает версию установленного пакета. `versionCode` передаётся из Flutter, и при каждом новом выпуске для Play его увеличивают, сохраняя application ID и совместимую подпись. [Env](../practice14/lib/core/env.dart) · [About](../practice14/lib/features/settings/about_screen.dart) · [Gradle](../practice14/android/app/build.gradle.kts)

## История об ошибке

**Симптом.** После повторной установки на симуляторе профиль потерял отображаемое фото, хотя оно показывалось сразу после выбора.

**Первая гипотеза.** Сначала я проверил, сохранил ли выборщик файл.

**Что помогло найти причину.** В Documents обнаружился `avatar.jpg`, а в настройках лежал абсолютный путь с идентификатором старого контейнера приложения.

**Исправление.** Я сохранил относительный путь и при чтении стал вычислять актуальную папку Documents. Добавил тест, который подставляет старый путь и проверяет, что файл находится в новом контейнере.

**Привычка.** Для сохранённых файлов отдельно проверяю содержимое, ссылку на него и восстановление после нового запуска. [Исправление](../practice12/lib/features/profile/avatar_store.dart) · [Тест](../practice12/test/restart_test.dart)

## История об архитектурном решении

Я передаю `http.Client` в `ApiClient` через конструктор. Альтернативой было создавать клиент прямо внутри `ApiClient`, тогда для проверки HTTP-ошибок пришлось бы поднимать тестовый сервер или менять код ради каждого сценария. С внедрением зависимости я передаю `MockClient`, который возвращает конкретный статус или выбрасывает ошибку сокета, и проверяю тот же код обработки. Рабочая сборка по-прежнему использует обычный клиент. [Конструктор](../practice14/lib/core/api/api_client.dart) · [Тест](../practice14/test/features/users/user_repository_test.dart)

## Что я сделал бы по-другому

Я бы начал с интерфейса репозитория и фейка, а затем подключил реальный HTTP-клиент. В Practice 11 интерфейс списка уже работал, но перенос на контракт и тесты с фейком появился только в Practice 13. Если бы контракт появился раньше, можно было бы с первой версии показать загрузку, пустой список, ошибку и повторную попытку с предсказуемыми данными. Первым тестом я бы написал проверку Retry после ошибки соединения. [Интерфейс](../practice14/lib/features/users/user_repository.dart) · [Проверка Retry](../practice14/test/features/users/users_screen_test.dart)
