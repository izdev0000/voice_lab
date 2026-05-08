import 'dart:io';
import 'dart:typed_data';

/// 16-bit PCM mono WAV writer.
///
/// Used for guide tone generation and any future processed-audio export.
/// `record` package writes WAV directly during recording, so this is not
/// invoked on the recording path.
Future<File> writeWavMono16(
  File file, {
  required Int16List samples,
  required int sampleRate,
}) async {
  final dataBytes = samples.buffer.asUint8List(
    samples.offsetInBytes,
    samples.lengthInBytes,
  );
  final dataLen = dataBytes.length;
  final fileLen = 36 + dataLen;

  final header = BytesBuilder();
  void writeAscii(String s) => header.add(s.codeUnits);
  void writeU32(int v) =>
      header.add(Uint8List(4)..buffer.asByteData().setUint32(0, v, Endian.little));
  void writeU16(int v) =>
      header.add(Uint8List(2)..buffer.asByteData().setUint16(0, v, Endian.little));

  writeAscii('RIFF');
  writeU32(fileLen);
  writeAscii('WAVE');
  writeAscii('fmt ');
  writeU32(16); // fmt chunk size
  writeU16(1); // PCM
  writeU16(1); // mono
  writeU32(sampleRate);
  writeU32(sampleRate * 2); // byte rate (sampleRate * channels * bytesPerSample)
  writeU16(2); // block align
  writeU16(16); // bits per sample
  writeAscii('data');
  writeU32(dataLen);

  final out = await file.create(recursive: true);
  await out.writeAsBytes([...header.toBytes(), ...dataBytes], flush: true);
  return file;
}
