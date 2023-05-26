import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'CameraPage.dart';
import 'DataManager.dart';
import 'EventBus.dart';
import 'EventData.dart';
import 'HttpService.dart';
import 'PlayBackGroundAudio.dart';

class WebPage extends StatefulWidget {
  final String url;
  const WebPage({super.key, required this.url});
  @override
  State<WebPage> createState() => _WebPageState();
}

class _WebPageState extends State<WebPage> {
  PlayBackGroundAudio playBackGroundAudio = PlayBackGroundAudio();

  @override
  Widget build(BuildContext context) {
    playBackGroundAudio.initAudioPlayerListener();

    return InAppWebView(
      key: GlobalKey(),
      initialUrlRequest: URLRequest(url: Uri.parse(widget.url)),
      initialOptions: webViewOptions(),
      onWebViewCreated: (InAppWebViewController controller) {
        registerAdPic(controller);
        registerClickEvent(controller);
        registerGetToken(controller);
      },
    );
  }

  // webView配置参数
  webViewOptions() {
    InAppWebViewGroupOptions options = InAppWebViewGroupOptions(
      crossPlatform: InAppWebViewOptions(
        useShouldOverrideUrlLoading: true,
        useShouldInterceptAjaxRequest: true, useOnLoadResource: true,
        allowFileAccessFromFileURLs: true,
        mediaPlaybackRequiresUserGesture: false,
        supportZoom: false, // 禁止缩放
        // disableVerticalScroll: true,
        disableHorizontalScroll: true,
      ),
      android: AndroidInAppWebViewOptions(
          useHybridComposition: true, useShouldInterceptRequest: true),
      ios: IOSInAppWebViewOptions(allowsInlineMediaPlayback: true),
    );
    return options;
  }

  void daigua(controller) {
    controller.addJavaScriptHandler(
        handlerName: 'click_event',
        callback: (args) async {
          print("hello,daigualaile");
        });
  }

  // click事件
  void registerClickEvent(controller) {
    controller.addJavaScriptHandler(
        handlerName: 'click_event',
        callback: (args) async {
          debugPrint('clickEvent点击事件传递过来了: ${args}');
          if (args[0] == 'start') {
            // // 检查是否需要吊起摄像头
            // if (DataManager.instance.cameraOpened == false) {
            //   await availableCameras().then((value) {
            //     Navigator.push(context,MaterialPageRoute(builder: (_) => CameraPage(cameras: value)));
            //     DataManager.instance.cameraOpened == true;
            //   });
            // }
            // // 发起语音请求
            // HttpService.instance.getNextAudio();

            playBackGroundAudio.getNextAudio();
          } else if (args[0] == 'pause') {
            playBackGroundAudio.stopAudio();
          } else if (args[0] == 'end') {
            playBackGroundAudio.endAudio();
          }
          return {};
        });
  }

  // 获取Token
  void registerGetToken(controller) {
    controller.addJavaScriptHandler(
      handlerName: 'set_Config',
      callback: (args) async {
        debugPrint('set_Configtoken: $args');
        if (args != null && args.length > 0) {
          DataManager.instance.token = args[0]['token'];
          print(DataManager.instance.token);
        } else {
          print('未获取到token');
        }
        return {};
      },
    );
  }

  // 注册广告图片回调
  registerAdPic(controller) {
    controller.addJavaScriptHandler(
        handlerName: 'set_pic',
        callback: (args) async {
          debugPrint('${args.runtimeType}');
          if (args != null) {
            DataManager.instance.pics = args[0]['adUrls'];
            eventBus.fire(EventData(type: EventType.SETPIC));
          }
          return 'registerAdPic';
        });
  }
}
