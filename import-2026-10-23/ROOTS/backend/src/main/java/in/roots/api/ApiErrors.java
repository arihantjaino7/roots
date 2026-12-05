package in.roots.api;
import java.util.Map;
import org.springframework.http.*;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.server.ResponseStatusException;
import org.springframework.web.multipart.MaxUploadSizeExceededException;
import org.springframework.http.converter.HttpMessageNotReadableException;
@RestControllerAdvice
public class ApiErrors {
 @ExceptionHandler(ResponseStatusException.class)
 ResponseEntity<?> status(ResponseStatusException ex) {
  return ResponseEntity.status(ex.getStatusCode()).body(Map.of("message", ex.getReason() == null ? "Request failed" : ex.getReason()));
 }
 @ExceptionHandler(MethodArgumentNotValidException.class)
 ResponseEntity<?> invalid(MethodArgumentNotValidException ex) {
  var error = ex.getBindingResult().getFieldErrors().getFirst();
  return ResponseEntity.badRequest().body(Map.of("message", error.getField() + ": " + error.getDefaultMessage()));
 }
 @ExceptionHandler(MaxUploadSizeExceededException.class)
 ResponseEntity<?> uploadTooLarge() {
  return ResponseEntity.status(HttpStatus.PAYLOAD_TOO_LARGE)
      .body(Map.of("message", "Video must be 25 MB or smaller."));
 }
 @ExceptionHandler(HttpMessageNotReadableException.class)
 ResponseEntity<?> malformed() { return ResponseEntity.badRequest().body(Map.of("message", "Check the request format.")); }
}
