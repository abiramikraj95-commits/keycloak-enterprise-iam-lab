package com.mylab.iam;
import jakarta.servlet.http.HttpServletRequest;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import java.util.Collections;
import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api")
public class DiagnosticController {

    private static final Logger logger = LoggerFactory.getLogger(DiagnosticController.class);

    @GetMapping("/dump-headers")
    public ResponseEntity<Map<String, String>> dumpHeaders(HttpServletRequest request) {
        Map<String, String> headersMap = new HashMap<>();
        
        logger.info("=== INCOMING REQUEST HEADERS ===");
        Collections.list(request.getHeaderNames()).forEach(headerName -> {
            String headerValue = request.getHeader(headerName);
            headersMap.put(headerName, headerValue);
            // Logs out directly to your docker compose logs terminal
            logger.info("{}: {}", headerName, headerValue);
        });
        logger.info("=================================");

        return ResponseEntity.ok(headersMap);
    }
}