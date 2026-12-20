import 'dart:convert';
import 'package:http/http.dart' as http;

class XtreamApi {
  final String server;
  final String username;
  final String password;

  XtreamApi(this.server, this.username, this.password);

  String get _base {
    var s = server.trim();
    if (s.endsWith('/')) s = s.substring(0, s.length - 1);
    return s;
  }

  Future<dynamic> _get(String action) async {
    final url = '$_base/player_api.php?username=$username&password=$password&action=$action';
    final res = await http.get(Uri.parse(url));
    if (res.statusCode != 200) {
      throw Exception('Server error ${res.statusCode}');
    }
    return jsonDecode(res.body);
  }

  Future<bool> login() async {
    final url = '$_base/player_api.php?username=$username&password=$password';
    final res = await http.get(Uri.parse(url));
    if (res.statusCode != 200) return false;
    final data = jsonDecode(res.body);
    return data['user_info'] != null && data['user_info']['auth'] == 1;
  }

  Future<List<dynamic>> liveStreams() async =>
      (await _get('get_live_streams')) as List<dynamic>;

  Future<List<dynamic>> movies() async =>
      (await _get('get_vod_streams')) as List<dynamic>;

  Future<List<dynamic>> series() async =>
      (await _get('get_series')) as List<dynamic>;

  String liveUrl(dynamic id) => '$_base/live/$username/$password/$id.m3u8';

  String movieUrl(dynamic id, String ext) =>
      '$_base/movie/$username/$password/$id.$ext';
}
