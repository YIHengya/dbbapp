import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'DataManager.dart';
import 'EventBus.dart';
import 'EventData.dart';

class HttpService {
  // 私有构造函数
  HttpService._();

  // 公共访问实例的静态属性
  static final HttpService instance = HttpService._();
  static const String HOST = 'http://124.223.181.243:8079/';

  // 通用的 HTTP 客户端
  final http.Client _client = http.Client();

  // POST 请求方法
  Future<http.Response> post(String url, {Map<String, String>? headers, Object? body}) async {
    final encodedBody = body != null ? jsonEncode(body) : null;
    return await _client.post(Uri.parse(url), headers: headers, body: encodedBody);
  }

  // 获取语音
  Future<Map<String, dynamic>> getAudio (String token) async {
    const url = '${HOST}v1/task/getTask';
    final headers = {
      "Content-type": "application/json",
      "accept": "application/json",
      "Authorization": token
    };
    const body = '{}';
    final response = await http.post(
      Uri.parse(url),
      headers: headers,
      body: body,
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      return {};
    }
  }

  // 获取下一条语音
  void getNextAudio() async {
    // 发起语音请求
    if (DataManager.instance.token.isNotEmpty) {
      Map<String, dynamic> json = await HttpService.instance.getAudio(DataManager.instance.token);
      if (json.isNotEmpty) {
        String audioUrl = HttpService.HOST + json['data'];
        String text = json['text'];
        DataManager.instance.audioData = {
          'audioUrl': audioUrl,
          'subTitle':text,
          "attachment": {
            "welcomeGif": "http://124.223.181.243:8079/resource/nixiongwo.gif",
            "welcomeVideo": "http://124.223.181.243:8079/resource/44_1682303536.mp4",
          }
        };
        eventBus.fire(EventData(type: EventType.PLAYAUDIO));
      } else {
        // 重新获取
        getNextAudio();
      }
    } else {
      debugPrint('token不存在，是不是没有登录...');
    }
  }


}

