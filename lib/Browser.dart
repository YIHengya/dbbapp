// import 'dart:async';
// import 'package:aidytool/HttpService.dart';
// import 'package:camera/camera.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_inappwebview/flutter_inappwebview.dart';
// import 'CameraPage.dart';
// import 'DataManager.dart';
// import 'EventData.dart';
// import 'EventBus.dart';

// class Browser extends StatefulWidget {
//   final String url;
//   const Browser({super.key, required this.url});
//   @override
//   State<Browser> createState() => _BrowserState();
// }

// class _BrowserState extends State<Browser> {
//   late InAppWebViewController _InAppWebViewController;

//   @override
//   void initState() {
//     super.initState();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//         extendBodyBehindAppBar: true,
//         appBar: AppBar(
//           title: const Text('榴莲助手'),
//           actions: [
//             TextButton(
//               onPressed: () {
//                 Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                         builder: (_) => CameraPage(cameras: value)));
//               },
//               child: const Text(
//                 '登录',
//                 style: TextStyle(color: Colors.white),
//               ),
//             ),
//           ],
//         ),
//         body: SafeArea(
//           child: InAppWebView(
//             key: GlobalKey(),
//             initialUrlRequest: URLRequest(url: Uri.parse(widget.url)),
//             initialOptions: webViewOptions(),
//             onWebViewCreated: (InAppWebViewController controller) {
//               _InAppWebViewController = controller;
//               // 注册回调
//               registerOpenCamara(controller);
//               registerAdPic(controller);
//               registerAudioPlay(controller);
//               registerClickEvent(controller);
//               registerGetToken(controller);
//             },
//           ),
//         ));
//   }

//   // webView配置参数
//   webViewOptions() {
//     InAppWebViewGroupOptions options = InAppWebViewGroupOptions(
//       crossPlatform: InAppWebViewOptions(
//           useShouldOverrideUrlLoading: true,
//           useShouldInterceptAjaxRequest: true,
//           useOnLoadResource: true,
//           allowFileAccessFromFileURLs: true,
//           mediaPlaybackRequiresUserGesture: false),
//       android: AndroidInAppWebViewOptions(
//           useHybridComposition: true, useShouldInterceptRequest: true),
//       ios: IOSInAppWebViewOptions(allowsInlineMediaPlayback: true),
//     );
//     return options;
//   }

//   // click事件
//   void registerClickEvent(controller) {
//     controller.addJavaScriptHandler(
//         handlerName: 'click_event',
//         callback: (args) async {
//           debugPrint('clickEvent: ${args}');
//           if (args[0] == 'start') {
//             // 检查是否需要吊起摄像头
//             if (DataManager.instance.cameraOpened == false) {
//               await availableCameras().then((value) {
//                 Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                         builder: (_) => CameraPage(cameras: value)));
//                 DataManager.instance.cameraOpened == true;
//               });
//             }
//             // 发起语音请求
//             HttpService.instance.getNextAudio();
//           }
//           return {};
//         });
//   }

//   // 获取Token
//   void registerGetToken(controller) {
//     controller.addJavaScriptHandler(
//         handlerName: 'set_Config',
//         callback: (args) async {
//           debugPrint('set_Config: ${args}');
//           if (args != null) {
//             DataManager.instance.token = args[0]['token'];
//             print(DataManager.instance.token);
//           }
//           return {};
//         });
//   }

//   // 注册打开摄像头回调
//   registerOpenCamara(controller) {
//     controller.addJavaScriptHandler(
//         handlerName: 'open_camera',
//         callback: (args) async {
//           debugPrint('调用摄像头');
//           await availableCameras().then((value) => Navigator.push(context,
//               MaterialPageRoute(builder: (_) => CameraPage(cameras: value))));
//           return {};
//         });
//   }

//   // 注册广告图片回调
//   registerAdPic(controller) {
//     controller.addJavaScriptHandler(
//         handlerName: 'set_pic',
//         callback: (args) async {
//           debugPrint('${args.runtimeType}');
//           if (args != null) {
//             DataManager.instance.pics = args[0]['adUrls'];
//             eventBus.fire(EventData(type: EventType.SETPIC));
//           }
//           return 'registerAdPic';
//         });
//   }

//   // 注册语言播放回调
//   registerAudioPlay(controller) {
//     controller.addJavaScriptHandler(
//         handlerName: 'play_audio',
//         callback: (args) async {
//           debugPrint('播放：${args}');
//           if (DataManager.instance.cameraOpened == false) {
//             await availableCameras().then((value) {
//               Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                       builder: (_) => CameraPage(cameras: value)));
//               DataManager.instance.cameraOpened == true;
//               if (args != null) {
//                 DataManager.instance.audioData = args[0];
//                 eventBus.fire(EventData(type: EventType.PLAYAUDIO));
//               }
//             });
//           } else {
//             if (args != null) {
//               DataManager.instance.audioData = args[0];
//               eventBus.fire(EventData(type: EventType.PLAYAUDIO));
//             }
//           }
//           return {};
//         });
//   }
// }
