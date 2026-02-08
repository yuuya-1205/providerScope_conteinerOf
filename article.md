## なぜ `ProviderScope.containerOf(context)` を学習したいと思ったのか？

- 実装で使用したため、仕組みも理解したいと思った。

## どんなことができるのか？

`context` から最も近い `ProviderScope` が持っている `ProviderContainer` を取得する。これにより、`ref`（`WidgetRef`）が手元にない場所でも Riverpod を操作できる。

## `containerOf` メソッドのコードを見てみる

```dart
  /// Read the current [ProviderContainer] for a [BuildContext].

  /// buildContext と listen を引数に取る containerOf 関数である。
  static ProviderContainer containerOf(
    BuildContext context, {
    bool listen = true,
  }) {
    /// ここは理解したい箇所である。
    /// InheritedWidget 系で Widget ツリー上に ProviderContainer を保持している。
    /// これを調べる方法も把握したい。
    _UncontrolledProviderScope? scope;

    if (listen) {
      // Widget ツリー上から _UncontrolledProviderScope を検索して取得する。
      // その依存関係を登録する（listen する）。
      // この context を持つ Widget は rebuild され得るようになる。
      // listen: true は「見つける + 変更を追従する」を意味する。

      // buildContext から最も近い祖先の InheritedWidget を取得しつつ、
      // その InheritedWidget への「依存」を登録する。
      // 対象の InheritedWidget が更新されると、
      // この context を持つ Widget が再ビルドされ、
      // State なら didChangeDependencies も呼ばれる。
      scope = context
          .dependOnInheritedWidgetOfExactType<_UncontrolledProviderScope>();
    } else {
      // これが何をしているのか理解したい。
      scope = context
          .getElementForInheritedWidgetOfExactType<_UncontrolledProviderScope>()
          ?.widget as _UncontrolledProviderScope?;
    }

    if (scope == null) {
      throw StateError('No ProviderScope found');
    }
    return scope.container;
  }

```

## 実際にコードで確かめてみる。

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final counterProvider = StateProvider<int>((ref) => 0);

void main() {
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: HomePage(),
    );
  }
}

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(counterProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('モーダル + containerOf')),
      body: Center(
        child: Text('$count', style: const TextStyle(fontSize: 48)),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await showModalBottomSheet<void>(
            context: context,
            builder: (modalContext) {
              return Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('BottomSheet 内で containerOf を使う例。'),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        final container = ProviderScope.containerOf(
                          modalContext,
                          listen: false,
                        );
                        container.read(counterProvider.notifier).state++;
                      },
                      child: const Text('その場で +1'),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () async {
                        // BottomSheet を閉じると modalContext は無効になり得る。
                        // そのため、先に container を取得して保持する必要がある。
                        final container = ProviderScope.containerOf(
                          modalContext,
                          listen: false,
                        );

                        Navigator.of(modalContext).pop();

                        await Future<void>.delayed(const Duration(seconds: 1));

                        // ここでは modalContext を使わずに更新できる。
                        container.read(counterProvider.notifier).state++;
                      },
                      child: const Text('閉じて 1 秒後に +1'),
                    ),
                  ],
                ),
              );
            },
          );
        },
        child: const Icon(Icons.open_in_new),
      ),
    );
  }
}
```
