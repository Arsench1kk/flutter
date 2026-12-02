# Practice 15 notes

## Project used for the portfolio

The public course repository contains the released Flutter Users app under `practice14/`. I used that app for the portfolio because a separate Mobile Development Lab 2 repository was unconfirmed. The release's title, `Users 1.0.1+2`, matches the version in [pubspec.yaml](../practice14/pubspec.yaml). The signed ARM64 APK is attached to the [v1.0.1 release](https://github.com/Arsench1kk/flutter/releases/tag/v1.0.1). The upload key and `key.properties` are absent from the Git history check. The repository is a course collection, so its existing name and links are retained.

The two screenshots show the installed production APK on Android 12. The online list loaded from JSONPlaceholder. For the second screenshot, I turned on airplane mode and restarted the app to verify that it read the last list from disk and displayed the stale-data banner. [Online list](docs/list.png) · [Offline list](docs/offline.png)

## Public profile review

**Arsench1kk, 2 December 2026.** The unauthenticated browser pass covered profile and repository in 22 seconds within the 90-second limit. The public profile had a first name and an avatar, and its six pins included BIRGE, birge-architecture, birge-ios, IOS-Fall, Mohjang, and worldplay-host. It did not have a bio, and the Flutter coursework was not among the pins. The profile reported 477 contributions in the last year. The Flutter repository itself had commits on nine dates from October through 1 December, including the separate Practice 13 moves, so a reviewer who opens its history sees work across the semester.

Before the README update, the first heading was **Flutter Practices**, and the About sidebar had no description or topics. The release was available in Releases, with the working APK there. The public repository now describes the Users app and has the topics flutter, dart, and provider. A reasonable first question for the project is «Как приложение выбирает между сервером и офлайн-кэшем, где это видно в коде и каким тестом проверяется?». Adding a Flutter pin requires choosing an existing pin to replace. Profile name, photo, bio, and pins are awaiting the account owner's choice.

**Classmate profile** is pending a classmate's public link. For the review, open it unauthenticated and stop after 90 seconds. Summarize what the pin shows, cite a file or release, and ask one question about it. Peer feedback has yet to be sent.

## CV and feedback

The one-page CV is available locally at `docs/cv.pdf`. Its name, city, email and education dates were taken from the existing local CVs. The new project description and skills reference files and tests in this repository. LinkedIn is omitted pending a confirmed link. The personal PDF stays in the local workspace and is ignored by Git.

| Reviewer | First question they would ask |
| --- | --- |
| Someone who hires developers | Pending personal feedback |
| Someone outside hiring | Pending personal feedback |

Ask each person «Какой вопрос вы бы задали мне первым после просмотра этого CV?».

## Interview rehearsal

The lecture's question bank and slides were unavailable. [INTERVIEW.md](INTERVIEW.md) reconstructs twenty questions from Practices 6–14 and keeps the two supplied question numbers. The initial stars indicate difficult topics chosen from the code. Pair timings, slide comparison, and any stars earned during a spoken rehearsal are pending.

| Exercise | Record after practice |
| --- | --- |
| Pair practice | Ten questions each. Note the question numbers over 40 seconds or starting with «зависит». |
| Five answers recorded on a phone | Listen once and record two concrete changes. |
| One story told to the group | Record the story chosen and elapsed time. Target under 90 seconds. |

## Live-coding checkpoints

The reference projects were scaffolded and verified with assistance. These are elapsed times from each empty scaffold to a passing automated test. They include tool time and the parallel verification runs. The commits record the working references, while the individual spoken twenty-minute attempts still need to be practised.

| Exercise | Elapsed for reference | Verified checkpoint | What to say at minute 18 |
| --- | ---: | --- | --- |
| [Counter](warmups/counter/) | 1m 48s | Both routes read the same count and each updates it. Test verifies navigation and the count on return. | «Один ChangeNotifier расположен над MaterialApp. Покажу, что изменение на втором экране видно и на первом». |
| [Users states](warmups/users/) | 1m 48s | Loading, data, injected error, Retry and empty all pass a widget test. | «Фейк делает сбой воспроизводимым. Сначала покажу Retry, потом объясню, как модель получает репозиторий». |
| [Form](warmups/form/) | 1m 46s | Two controllers live in State and are disposed. The plain email validator passes its unit test. | «Форма проверяет оба поля. Отдельный тест уже проверяет email без запуска интерфейса». |

**Personal warm-up 2 attempt 1** is pending. **Blind attempt 2, two days later** is pending. The time difference is available after both timed attempts.
