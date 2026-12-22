import 'package:flutter/painting.dart';

ImageProvider<Object> fromPath(String path) => AssetImage(path);

ImageProvider<Object> fromUri(Uri uri) => AssetImage(uri.toString());
