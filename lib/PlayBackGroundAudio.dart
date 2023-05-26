/*
 * @Author: error: error: git config user.name & please set dead value or install git && error: git config user.email & please set dead value or install git & please set dead value or install git
 * @Date: 2023-05-10 07:59:25
 * @LastEditors: error: error: git config user.name & please set dead value or install git && error: git config user.email & please set dead value or install git & please set dead value or install git
 * @LastEditTime: 2023-05-10 19:07:07
 * @FilePath: /aidytool/lib/PlayBackGroundAudio.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'DataManager.dart';
import 'HttpService.dart';
import 'dart:async';
import 'dart:convert';

// class MyWidget extends StatefulWidget {
//   @override
//   PlayBackGroundAudio createState() => PlayBackGroundAudio();
// }

class PlayBackGroundAudio {
  AudioPlayer audioPlayer = AudioPlayer();

  // @override
  // void initState() {
  //   super.initState();
  //   _initAudioPlayerListener();
  // }

  // 下划线_表示私有变量或私有方法
  void playAudio() async {
    debugPrint('正在播放：--------------------------' +
        DataManager.instance.audioData['audioUrls'].toString());
    var audioUrls =
        DataManager.instance.audioData['audioUrls']; // 列表存储在变量audioUrls中

    if (audioUrls.isNotEmpty) {
      var firstAudioUrl = audioUrls.removeAt(0);
      await audioPlayer.stop();
      // "http://resource.dbbapp.net/voice/user_material/S6/X7/6S/j0YV1TXse6XtYSK.wav?sign=1685092132-MjNkqSA010WFIE5J0y7t-0-6bcedd54e774dc3fc9a793275a2bbbcb"
      await audioPlayer.play(UrlSource(firstAudioUrl));
      print(firstAudioUrl);
    } else {
      print('列表为空');
    }
  }

  void stopAudio() async {
    await audioPlayer.stop();
  }

  void endAudio() async {
    await audioPlayer.stop();
    await audioPlayer.setSourceUrl('');
  }

  // 获取下一条语音
  void getNextAudio() async {
    // debugPrint("请求下一条语音");
    // // 发起语音请求
    // debugPrint(DataManager.instance.token);
    if (DataManager.instance.token.isNotEmpty) {
      // debugPrint("请求声音");
      Map<String, dynamic> json =
          await HttpService.instance.getAudio(DataManager.instance.token);
      if (json.isNotEmpty) {
        // debugPrint("" + jsonEncode(json));
        var audioUrls = [];
        // Check if 'audio_list' is not empty
        if (json['audio_list'].isNotEmpty) {
          audioUrls.add(json['audio_list']);
          playAudio();
          // Iterate through each audio in the list
          // for (var audio in json['audio_list']) {
          //   String audioUrl = audio;
          //   audioUrls.add(audioUrl);
          //   debugPrint('正在播放：--------------------------' +
          //       DataManager.instance.audioData['audioUrls'].toString());
          //   // debugPrint("开始播放声音222222");
          //   playAudio();
          //   // Wait for the audio to finish playing before continuing to the next one
          // }
          DataManager.instance.audioData['audioUrls'].addAll(audioUrls);
        } else {
          // 'audio_list' is empty, so get next audio
          // Wait for a second before requesting the next audio
          // debugPrint("请求下一条消息22222222222222");
          debugPrint(
              '播放列表：' + DataManager.instance.audioData['audioUrls'].toString());
          await Future.delayed(const Duration(seconds: 1), getNextAudio);
        }
      }
    } else {
      debugPrint('token不存在，是不是没有登录...');
    }
  }

  // 监听音频播放器状态
  void initAudioPlayerListener() {
    print('初始化呀');

    // 监听 AudioPlayer 的状态
    audioPlayer.onPlayerStateChanged.listen((PlayerState state) {
      switch (state) {
        case PlayerState.playing:
          print('正在播放');
          break;
        case PlayerState.paused:
          print('已暂停');
          break;
        case PlayerState.stopped:
          print('已停止');
          break;
        case PlayerState.completed:
          print('已完成');
          getNextAudio();
          break;
      }
    });
  }
}
