import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

class CounterApp extends StatefulWidget {
  const CounterApp({super.key});

  @override
  State<CounterApp> createState() => _CouterApp();
}

class _CouterApp extends State<CounterApp> with WidgetsBindingObserver {
  int counter = 0;
  AppLifecycleState? _lifecycleState;
  final stateText = TextEditingController();

  //1.createStateの後、一度だけよびだされる
  @override
  void initState() {
    super.initState();
    counter = 0; //初期状態
    print('InitState：初期処理呼び出し counter=$counter');

    WidgetsBinding.instance.addObserver(this);
    print('LifecycleWatcher：initState - WidgetBindingObserver added.');
  }

  //2.initState()の直後と、InheritedWidgetが変更されたときによびだされる
  //今回の例ではInheritedWidgetを使用していないため、InitState()の直後に一度だけ呼び出される
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    print('didChangeDependencies：今回は初期処理後のみ');
  }

  //3.build()メソッド：UIを構築する
  @override
  Widget build(BuildContext context) {
    print('build：UIの構築 counter=$counter');
    return Scaffold(
      appBar: AppBar(title: const Text('Counter App Lifecycle')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text('You have pushed the button this many times:'),
            Text('$counter', style: Theme.of(context).textTheme.headlineMedium),
            Text(
              _lifecycleState?.toString() ?? 'None',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            TextField(controller: stateText),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }

  //setState()ボタン押下時にカウンターを増やすメソッド
  void _incrementCounter() {
    setState(() {
      //状態を変更し、UIの再描画を通知する
      counter++;
      print('setState：UI再描画を通知 counter=$counter');
    });
  }

  //4.画面表示を再利用して、データを置き換える場合（親ウィジェット）
  //この例では親ウィジェットは変更されない
  @override
  void didUpdateWidget(covariant CounterApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    print('didUpdateWidget:画面を再利用して更新 OldWidget:$oldWidget New widget:$widget');
  }

  //5.Stateオブジェクトがツリーから削除されると際に呼び出される
  //(一時的な場合もある)
  @override
  void deactivate() {
    super.deactivate();
    print('deactivate:Stateオブジェクトが一時的に削除される');
  }

  //6.Stateオブジェクトが完全に破棄されるときに呼び出される
  @override
  void dispose() {
    print('dispose:Stateオブジェクトを完全に破棄する');

    WidgetsBinding.instance.removeObserver(this);
    print('LifecycleWatcher：dispose - WidgetsBindingObserver removed.');

    super.dispose();
  }

  //アプリケーションのライフサイクル状態が変更されたときに呼び出し
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    setState(() {
      _lifecycleState = state;
    });
    print('LifecycleWatcher： App lifecycle state changed to: $state');

    switch (state) {
      case AppLifecycleState.inactive:
        print('アプリがバックグラウンドに移動します');
        //UIの更新を一時停止するなどの処理
        break;
      case AppLifecycleState.paused:
        print('アプリがバックグラウンドに移動しました。');
        //バックグラウンドでのデータ同期を一時停止したり、動画を停止したりする
        break;
      case AppLifecycleState.resumed:
        print('アプリがフォアグラウンドに戻りました。');
        stateText.text = 'AppLifecycleState.resumed';
        //中断していたネットワークリクエストを再開したり、GPSを再開したりする
        break;
      case AppLifecycleState.detached:
        print('アプリが終了しました。');
        //すべてのリソースを解放する（通常はOSが処理するが、明示的に行う場合もある）
        break;
      case AppLifecycleState.hidden:
        print('アプリは非表示だけど動いてる');
        //macOS、Windows、Linuxなどデスクトッププラットフォームで特に関連性が高い
        break;
    }
  }
}

void main() {
  runApp(const MaterialApp(home: CounterApp()));
}
