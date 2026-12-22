import 'dart:io';

import 'package:flutter/painting.dart';

ImageProvider<Object> fromPath(String path) => FileImage(File(path));

ImageProvider<Object> fromUri(Uri uri) => FileImage(File.fromUri(uri));
