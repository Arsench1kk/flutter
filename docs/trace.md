# Defence exercise: numeric cast

A temporary Dart reproduction used the API year `1937` as the input and cast it directly to `double`.

```text
Unhandled exception:
type 'int' is not a subtype of type 'double' in type cast
#0      brokenYear (file:///tmp/lab02-planted-defect.dart:2:36)
#1      main (file:///tmp/lab02-planted-defect.dart:6:3)
#2      _delayEntrypointInvocation.<anonymous closure> (dart:isolate-patch/isolate_patch.dart:313:19)
#3      _RawReceivePort._handleMessage (dart:isolate-patch/isolate_patch.dart:192:12)
```

The message gives the input type and the requested cast. The first application frame is `brokenYear`, file `/tmp/lab02-planted-defect.dart`, line 2, column 36, at `as double`. The caller is frame #1. The remaining frames are Dart runtime entry and receive handlers.

[Book.fromJson](../lib/features/catalogue/book.dart) reads the field as `num?` and converts it using `toInt()`. A bad field type becomes a `BadResponseException` with the resource and field through [HttpCatalogueRepository](../lib/features/catalogue/http_catalogue_repository.dart). The [model test](../test/features/catalogue/book_test.dart) covers the nullable metadata and the numeric JSON representation. The [repository test](../test/features/catalogue/http_catalogue_repository_test.dart) checks the resource and field in the exception.
