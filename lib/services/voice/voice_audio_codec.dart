import 'dart:typed_data';

/// 纯 Dart 语音音频编解码工具（PCM16 / Float32 / WAV / 重采样）。
///
/// 供 `sherpa_onnx` 本地 ASR、TTS 与 VAD 运行时在后台 Isolate 中无平台依赖地处理音频流。
class VoiceAudioCodec {
  VoiceAudioCodec._();

  /// 将小端 16-bit signed PCM 字节流归一化为 `[-1.0, 1.0]` Float32 采样数组。
  static Float32List pcm16BytesToFloat32(
    Uint8List pcmBytes, {
    int channels = 1,
  }) {
    if (pcmBytes.length < 2 || channels <= 0) {
      return Float32List(0);
    }
    final byteData = ByteData.sublistView(pcmBytes);
    final totalSamples = pcmBytes.length ~/ 2;
    if (channels == 1) {
      final out = Float32List(totalSamples);
      for (var i = 0; i < totalSamples; i++) {
        out[i] = byteData.getInt16(i * 2, Endian.little) / 32768.0;
      }
      return out;
    }

    // 多声道下混为单声道（取各声道均值）
    final frameCount = totalSamples ~/ channels;
    final out = Float32List(frameCount);
    final invChannels = 1.0 / channels;
    for (var frame = 0; frame < frameCount; frame++) {
      var sum = 0.0;
      final base = frame * channels;
      for (var ch = 0; ch < channels; ch++) {
        sum += byteData.getInt16((base + ch) * 2, Endian.little) / 32768.0;
      }
      out[frame] = sum * invChannels;
    }
    return out;
  }

  /// 将 `[-1.0, 1.0]` Float32 采样编码为小端 16-bit signed PCM 字节。
  static Uint8List float32ToPcm16Bytes(Float32List samples) {
    final out = Uint8List(samples.length * 2);
    final data = ByteData.sublistView(out);
    for (var i = 0; i < samples.length; i++) {
      final clamped = samples[i].clamp(-1.0, 1.0);
      final intVal = (clamped * 32767.0).round().clamp(-32768, 32767);
      data.setInt16(i * 2, intVal, Endian.little);
    }
    return out;
  }

  /// 将单声道 Float32 采样封装为标准 RIFF WAV（PCM16）字节流，可直接交给播放器播放或落盘。
  static Uint8List encodeWavPcm16(
    Float32List samples, {
    required int sampleRate,
  }) {
    final pcmBytes = float32ToPcm16Bytes(samples);
    const numChannels = 1;
    const bitsPerSample = 16;
    final byteRate = sampleRate * numChannels * (bitsPerSample ~/ 8);
    const blockAlign = numChannels * (bitsPerSample ~/ 8);
    final dataSize = pcmBytes.length;

    final out = Uint8List(44 + dataSize);
    final header = ByteData.sublistView(out, 0, 44);

    // "RIFF"
    out[0] = 0x52;
    out[1] = 0x49;
    out[2] = 0x46;
    out[3] = 0x46;
    header.setUint32(4, 36 + dataSize, Endian.little);

    // "WAVE"
    out[8] = 0x57;
    out[9] = 0x41;
    out[10] = 0x56;
    out[11] = 0x45;

    // "fmt "
    out[12] = 0x66;
    out[13] = 0x6D;
    out[14] = 0x74;
    out[15] = 0x20;
    header.setUint32(16, 16, Endian.little); // PCM fmt chunk size
    header.setUint16(20, 1, Endian.little); // PCM format
    header.setUint16(22, numChannels, Endian.little);
    header.setUint32(24, sampleRate, Endian.little);
    header.setUint32(28, byteRate, Endian.little);
    header.setUint16(32, blockAlign, Endian.little);
    header.setUint16(34, bitsPerSample, Endian.little);

    // "data"
    out[36] = 0x64;
    out[37] = 0x61;
    out[38] = 0x74;
    out[39] = 0x61;
    header.setUint32(40, dataSize, Endian.little);
    out.setRange(44, 44 + dataSize, pcmBytes);

    return out;
  }

  /// 解析标准 RIFF WAV（支持 16-bit PCM 与 32-bit IEEE Float，自动下混单声道）。
  static ({Float32List samples, int sampleRate}) decodeWav(Uint8List wavBytes) {
    if (wavBytes.length < 44) {
      throw const FormatException('WAV data too short');
    }
    final view = ByteData.sublistView(wavBytes);
    final riff = String.fromCharCodes(wavBytes.sublist(0, 4));
    final wave = String.fromCharCodes(wavBytes.sublist(8, 12));
    if (riff != 'RIFF' || wave != 'WAVE') {
      throw const FormatException('Invalid RIFF/WAVE header');
    }

    int? audioFormat;
    int? channels;
    int? sampleRate;
    int? bitsPerSample;
    int? dataOffset;
    int? dataLength;

    var offset = 12;
    while (offset + 8 <= wavBytes.length) {
      final chunkId = String.fromCharCodes(
        wavBytes.sublist(offset, offset + 4),
      );
      final chunkSize = view.getUint32(offset + 4, Endian.little);
      final chunkDataStart = offset + 8;
      if (chunkDataStart + chunkSize > wavBytes.length) {
        // 允许末尾 data 块大小声明略超出实际字节流时按剩余字节截断读取
        if (chunkId == 'data') {
          dataOffset = chunkDataStart;
          dataLength = wavBytes.length - chunkDataStart;
        }
        break;
      }

      if (chunkId == 'fmt ' && chunkSize >= 16) {
        audioFormat = view.getUint16(chunkDataStart, Endian.little);
        channels = view.getUint16(chunkDataStart + 2, Endian.little);
        sampleRate = view.getUint32(chunkDataStart + 4, Endian.little);
        bitsPerSample = view.getUint16(chunkDataStart + 14, Endian.little);
      } else if (chunkId == 'data') {
        dataOffset = chunkDataStart;
        dataLength = chunkSize;
        break;
      }

      // RIFF 规范要求奇数尺寸块末尾补 1 字节对齐
      offset = chunkDataStart + chunkSize + (chunkSize.isOdd ? 1 : 0);
    }

    if (audioFormat == null ||
        channels == null ||
        channels <= 0 ||
        sampleRate == null ||
        sampleRate <= 0 ||
        bitsPerSample == null ||
        dataOffset == null ||
        dataLength == null) {
      throw const FormatException('Missing fmt or data chunk in WAV');
    }

    final payload = Uint8List.sublistView(
      wavBytes,
      dataOffset,
      dataOffset + dataLength,
    );

    if (audioFormat == 1 && bitsPerSample == 16) {
      return (
        samples: pcm16BytesToFloat32(payload, channels: channels),
        sampleRate: sampleRate,
      );
    }

    if (audioFormat == 3 && bitsPerSample == 32) {
      final byteData = ByteData.sublistView(payload);
      final totalFloats = payload.length ~/ 4;
      final frameCount = totalFloats ~/ channels;
      final out = Float32List(frameCount);
      final invChannels = 1.0 / channels;
      for (var f = 0; f < frameCount; f++) {
        var sum = 0.0;
        final base = f * channels;
        for (var c = 0; c < channels; c++) {
          sum += byteData.getFloat32((base + c) * 4, Endian.little);
        }
        out[f] = (sum * invChannels).clamp(-1.0, 1.0);
      }
      return (samples: out, sampleRate: sampleRate);
    }

    throw FormatException(
      'Unsupported WAV format=$audioFormat bitsPerSample=$bitsPerSample',
    );
  }

  /// 线性插值重采样（将 44.1kHz/48kHz 麦克风录音转换为 16kHz 喂给 ASR/VAD）。
  static Float32List resampleMonoFloat32(
    Float32List samples, {
    required int fromSampleRate,
    required int toSampleRate,
  }) {
    if (samples.isEmpty ||
        fromSampleRate <= 0 ||
        toSampleRate <= 0 ||
        fromSampleRate == toSampleRate) {
      return samples;
    }
    final ratio = fromSampleRate / toSampleRate;
    final outLength = (samples.length / ratio).round();
    if (outLength <= 0) return Float32List(0);

    final out = Float32List(outLength);
    final lastIdx = samples.length - 1;
    for (var i = 0; i < outLength; i++) {
      final srcPos = i * ratio;
      final idx0 = srcPos.floor();
      if (idx0 >= lastIdx) {
        out[i] = samples[lastIdx];
      } else {
        final frac = srcPos - idx0;
        out[i] = samples[idx0] * (1.0 - frac) + samples[idx0 + 1] * frac;
      }
    }
    return out;
  }
}
