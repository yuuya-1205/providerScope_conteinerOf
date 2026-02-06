import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

final counterProvider = StateProvider<int>((ref) => 0);

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: HomePage());
  }
}

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(counterProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('モーダル + containerOf')),
      body: Center(child: Text('$count', style: const TextStyle(fontSize: 48))),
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
