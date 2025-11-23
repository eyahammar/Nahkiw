import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

/// A widget that displays a MJPEG stream.
class Mjpeg extends StatefulWidget {
  final String stream;
  final BoxFit? fit;
  final double? width;
  final double? height;
  final WidgetBuilder? loading;
  final Widget Function(BuildContext, dynamic)? error;
  final bool isLive;

  const Mjpeg({
    Key? key,
    required this.stream,
    this.isLive = false,
    this.fit,
    this.width,
    this.height,
    this.loading,
    this.error,
  }) : super(key: key);

  @override
  _MjpegState createState() => _MjpegState();
}

class _MjpegState extends State<Mjpeg> {
  http.Client? _client;
  Stream<Uint8List>? _stream;
  bool _isLoaded = false;
  dynamic _error;

  @override
  void initState() {
    super.initState();
    _connect();
  }

  @override
  void dispose() {
    _disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null && widget.error != null) {
      return widget.error!(context, _error);
    }
    if (!_isLoaded && widget.loading != null) {
      return widget.loading!(context);
    }
    if (_stream == null) {
      return widget.loading != null
          ? widget.loading!(context)
          : const Center(child: CircularProgressIndicator());
    }
    return StreamBuilder<Uint8List>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.hasError && widget.error != null) {
          return widget.error!(context, snapshot.error);
        }
        if (!snapshot.hasData) {
          return widget.loading != null
              ? widget.loading!(context)
              : const Center(child: CircularProgressIndicator());
        }
        return Image.memory(
          snapshot.data!,
          width: widget.width,
          height: widget.height,
          gaplessPlayback: true,
          fit: widget.fit,
        );
      },
    );
  }

  void _connect() async {
    if (!widget.isLive) {
      return;
    }
    try {
      _client = http.Client();
      final request = http.Request('GET', Uri.parse(widget.stream));
      final response = await _client!.send(request);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final boundary = RegExp(r'boundary="?([^"]*)"?')
            .firstMatch(response.headers['content-type']!)!
            .group(1)!;
        _stream = response.stream.transform(
          MjpegTransformer(boundary),
        );
        setState(() {
          _isLoaded = true;
          _error = null;
        });
      } else {
        _error = http.ClientException(
            'Stream returned error code ${response.statusCode}');
        setState(() {});
      }
    } catch (e) {
      _error = e;
      setState(() {});
    }
  }

  void _disconnect() {
    _client?.close();
    _client = null;
  }
}

class MjpegTransformer implements StreamTransformer<Uint8List, Uint8List> {
  final Uint8List _byteDelimiter;

  MjpegTransformer(String boundary)
      : _byteDelimiter = utf8.encode('--$boundary');

  @override
  Stream<Uint8List> bind(Stream<Uint8List> stream) {
    final controller = StreamController<Uint8List>();
    var buffer = <int>[];

    stream.listen(
      (data) {
        buffer.addAll(data);
        while (true) {
          final start = _indexOf(buffer, _byteDelimiter);
          if (start == -1) {
            break;
          }
          final end = _indexOf(buffer, _byteDelimiter, start + 1);
          if (end == -1) {
            break;
          }
          final startIndex = _indexOf(buffer, [13, 10, 13, 10], start);
          if (startIndex == -1) {
            break;
          }
          final imageData = buffer.sublist(startIndex + 4, end);
          controller.add(Uint8List.fromList(imageData));
          buffer = buffer.sublist(end);
        }
      },
      onDone: () {
        controller.close();
      },
      onError: (error) {
        controller.addError(error);
      },
    );

    return controller.stream;
  }

  @override
  StreamTransformer<RS, RT> cast<RS, RT>() {
    return StreamTransformer.castFrom(this);
  }

  int _indexOf(List<int> data, List<int> delimiter, [int start = 0]) {
    if (delimiter.isEmpty) {
      return 0;
    }
    for (var i = start; i <= data.length - delimiter.length; i++) {
      var found = true;
      for (var j = 0; j < delimiter.length; j++) {
        if (data[i + j] != delimiter[j]) {
          found = false;
          break;
        }
      }
      if (found) {
        return i;
      }
    }
    return -1;
  }
}
