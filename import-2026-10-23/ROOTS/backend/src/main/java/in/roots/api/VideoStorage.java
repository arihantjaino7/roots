package in.roots.api;

import java.io.IOException;
import java.nio.ByteBuffer;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.util.List;
import java.util.concurrent.Semaphore;
import java.util.concurrent.TimeUnit;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.FileSystemResource;
import org.springframework.stereotype.Component;
import org.springframework.web.multipart.MultipartFile;

import static in.roots.api.RootsApi.fail;
import static org.springframework.http.HttpStatus.*;

@Component
class VideoStorage {
 private static final long MAX_BYTES = 25L * 1024 * 1024;
 private static final double MAX_SECONDS = 60;
 private static final String FORMAT_ERROR = "Choose a valid MP4, MOV or WebM video.";
 private final Path directory;
 private final String ffmpeg;
 private final String ffprobe;
 private final ObjectMapper json;
 private final Semaphore slots = new Semaphore(2);

 VideoStorage(ObjectMapper json, @Value("${roots.video.directory}") String directory,
     @Value("${roots.video.ffmpeg}") String ffmpeg, @Value("${roots.video.ffprobe}") String ffprobe) {
  this.json = json;
  this.directory = Path.of(directory).toAbsolutePath().normalize();
  this.ffmpeg = ffmpeg;
  this.ffprobe = ffprobe;
 }

 String store(MultipartFile video) {
  if (video.isEmpty()) throw fail(BAD_REQUEST, FORMAT_ERROR);
  if (video.getSize() > MAX_BYTES) throw fail(PAYLOAD_TOO_LARGE, "Video must be 25 MB or smaller.");
  if (!slots.tryAcquire()) throw fail(TOO_MANY_REQUESTS, "Video processing is busy. Try again shortly.");
  Path input = null, output = null, metadata = null;
  try {
   Files.createDirectories(directory);
   input = Files.createTempFile(directory, "input-", ".tmp");
   output = Files.createTempFile(directory, "encoded-", ".tmp");
   metadata = Files.createTempFile(directory, "probe-", ".tmp");
   try (var source = video.getInputStream()) {
    Files.copy(source, input, StandardCopyOption.REPLACE_EXISTING);
   }
   String format = detect(input);
   checkDuration(input, format, metadata);
   // Normalize uploads for browsers and Android, including MOV and WebM sources.
   if (!run(List.of(ffmpeg, "-nostdin", "-v", "error", "-xerror", "-y",
       "-protocol_whitelist", "file,pipe", "-threads", "2", "-f", format, "-i", input.toString(),
       "-map", "0:V:0", "-map", "0:a:0?", "-map_metadata", "-1", "-map_chapters", "-1",
       "-filter_threads", "1", "-vf", "scale=w='min(iw,1280)':h='min(ih,720)':force_original_aspect_ratio=decrease:force_divisible_by=2",
       "-c:v", "libx264", "-threads", "2", "-preset", "veryfast", "-pix_fmt", "yuv420p",
       "-fpsmax", "30", "-crf", "24", "-maxrate", "2M", "-bufsize", "4M",
       "-c:a", "aac", "-b:a", "96k", "-t", "61", "-movflags", "+faststart",
       "-f", "mp4", output.toString()), null, 75)) {
    throw fail(BAD_REQUEST, "This video could not be processed. Try another clip.");
   }
   checkDuration(output, "mov", metadata);
   String fileName = RootsApi.id() + ".mp4";
   Files.move(output, directory.resolve(fileName), StandardCopyOption.ATOMIC_MOVE);
   return fileName;
  } catch (InterruptedException ex) {
   Thread.currentThread().interrupt();
   throw fail(SERVICE_UNAVAILABLE, "Video processing was interrupted. Try again.");
  } catch (IOException ex) {
   LoggerFactory.getLogger(VideoStorage.class).warn("Video processing unavailable", ex);
   throw fail(SERVICE_UNAVAILABLE, "Video processing is unavailable. Try again later.");
  } finally {
   delete(input);
   delete(output);
   delete(metadata);
   slots.release();
  }
 }

 private static String detect(Path file) throws IOException {
  byte[] header;
  try (var input = Files.newInputStream(file)) { header = input.readNBytes(4096); }
  if (header.length >= 16 && new String(header, 4, 4, StandardCharsets.US_ASCII).equals("ftyp")) {
   String brand = new String(header, 8, 4, StandardCharsets.US_ASCII);
   if (brand.matches("qt  |isom|iso[2-9]|mp4[12]|avc1|M4V |MSNV|dash")) return "mov";
  }
  if (isWebm(header)) return "matroska";
  throw fail(BAD_REQUEST, FORMAT_ERROR);
 }

 private static boolean isWebm(byte[] header) {
  // WebM identifies itself with the EBML DocType element, distinct from other Matroska files.
  var buffer = ByteBuffer.wrap(header);
  if (buffer.remaining() < 5 || buffer.getInt() != 0x1a45dfa3) return false;
  int size = ebmlInteger(buffer, false);
  if (size < 1 || size > buffer.remaining()) return false;
  buffer.limit(buffer.position() + size);
  while (buffer.hasRemaining()) {
   int id = ebmlInteger(buffer, true);
   int length = ebmlInteger(buffer, false);
   if (id < 0 || length < 0 || length > buffer.remaining()) return false;
   if (id == 0x4282) return length == 4 && buffer.getInt() == 0x7765626d;
   buffer.position(buffer.position() + length);
  }
  return false;
 }

 private static int ebmlInteger(ByteBuffer buffer, boolean retainMarker) {
  if (!buffer.hasRemaining()) return -1;
  int first = Byte.toUnsignedInt(buffer.get());
  int marker = Integer.highestOneBit(first);
  if (marker < 16) return -1;
  int extra = 7 - Integer.numberOfTrailingZeros(marker);
  if (extra > buffer.remaining()) return -1;
  int result = retainMarker ? first : first ^ marker;
  for (int i = 0; i < extra; i++) result = (result << 8) | Byte.toUnsignedInt(buffer.get());
  return result;
 }

 private void checkDuration(Path file, String format, Path metadata) throws IOException, InterruptedException {
  if (!run(List.of(ffprobe, "-v", "error", "-protocol_whitelist", "file,pipe", "-f", format,
      "-select_streams", "V:0", "-show_entries", "stream=width,height:format=duration",
      "-of", "json", file.toString()), metadata, 8)) throw fail(BAD_REQUEST, FORMAT_ERROR);
  var result = json.readTree(metadata.toFile());
  var stream = result.path("streams").path(0);
  double duration = result.path("format").path("duration").asDouble(Double.NaN);
  if (!Double.isFinite(duration) || duration <= 0 || !stream.path("width").isIntegralNumber()) {
   throw fail(BAD_REQUEST, FORMAT_ERROR);
  }
  if (duration > MAX_SECONDS) throw fail(BAD_REQUEST, "Video must be 60 seconds or shorter.");
 }

 private static boolean run(List<String> command, Path output, int seconds) throws IOException, InterruptedException {
  var process = new ProcessBuilder(command).redirectError(ProcessBuilder.Redirect.DISCARD)
      .redirectOutput(output == null ? ProcessBuilder.Redirect.DISCARD : ProcessBuilder.Redirect.to(output.toFile()))
      .start();
  try {
   return process.waitFor(seconds, TimeUnit.SECONDS) && process.exitValue() == 0;
  } finally {
   if (process.isAlive()) process.destroyForcibly();
  }
 }

 FileSystemResource resource(String fileName) { return new FileSystemResource(directory.resolve(fileName)); }

 void discard(String fileName) { if (fileName != null) delete(directory.resolve(fileName)); }

 private static void delete(Path file) {
  if (file == null) return;
  try {
   Files.deleteIfExists(file);
  } catch (IOException ex) {
   LoggerFactory.getLogger(VideoStorage.class).warn("Could not remove a video processing file", ex);
  }
 }
}
