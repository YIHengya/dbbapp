enum EventType {
  PLAYAUDIO, // play_audio
  SETPIC, // set_pic
  AUDIOEND // 音频播放结束
}
class EventData {
  final EventType type;
  EventData({required this.type});
}
