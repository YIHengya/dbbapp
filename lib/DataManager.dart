class DataManager {
  static final DataManager _instance = DataManager._internal();
  DataManager._internal();
  static DataManager get instance => _instance;

  dynamic audioData = {'audioUrls': []};
  dynamic pics = [];
  bool cameraOpened = false;
  String token = '';
}
