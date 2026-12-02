package in.roots.api;

import java.util.*;
import org.springframework.stereotype.Component;

/** In-memory sliding-window limits. One API instance only; move to a shared store before scaling out. */
@Component
class RateLimiter {
 static final long MAX_WINDOW = 3600000L;
 private final Map<String, ArrayDeque<Long>> hits = new HashMap<>();
 synchronized boolean allow(String key, int max, long windowMs) {
  long now = System.currentTimeMillis();
  var times = hits.computeIfAbsent(key, k -> new ArrayDeque<>());
  while (!times.isEmpty() && times.peekFirst() <= now - windowMs) times.pollFirst();
  if (times.size() >= max) return false;
  times.addLast(now);
  return true;
 }
 synchronized void purge() {
  long cutoff = System.currentTimeMillis() - MAX_WINDOW;
  hits.values().removeIf(times -> times.isEmpty() || times.peekLast() <= cutoff);
 }
}
