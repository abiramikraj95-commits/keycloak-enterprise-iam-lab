<%@ page import="java.util.Base64" %>
<%@ page import="java.nio.charset.StandardCharsets" %>
<%@ page import="java.util.regex.Matcher" %>
<%@ page import="java.util.regex.Pattern" %>
<%@ page import="java.net.URL" %>
<%@ page import="java.net.HttpURLConnection" %>
<%@ page import="java.io.BufferedReader" %>
<%@ page import="java.io.InputStreamReader" %>
<%@ page import="java.math.BigInteger" %>
<%@ page import="java.security.KeyFactory" %>
<%@ page import="java.security.PublicKey" %>
<%@ page import="java.security.Signature" %>
<%@ page import="java.security.spec.RSAPublicKeySpec" %>
<%@ page import="java.util.Date" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%!
    /* Clean regex utilities to parse claims from raw JSON payloads */
    private String getJsonStringClaim(String json, String claimName) {
        Pattern p = Pattern.compile("\"" + claimName + "\"\\s*:\\s*\"([^\"]+)\"");
        Matcher m = p.matcher(json);
        return m.find() ? m.group(1) : null;
    }

    private Long getJsonNumericClaim(String json, String claimName) {
        Pattern p = Pattern.compile("\"" + claimName + "\"\\s*:\\s*([0-9]+)");
        Matcher m = p.matcher(json);
        try {
            return m.find() ? Long.parseLong(m.group(1)) : null;
        } catch (Exception e) {
            return null;
        }
    }
%>
<%
    /* === CONFIGURATION POLICIES === */
    String JWKS_URL = "https://keycloak:8443/realms/MyLab/protocol/openid-connect/certs";
    String EXPECTED_ISSUER = "https://keycloak:8443/realms/MyLab";
    String EXPECTED_AUDIENCE = "apache-client";
    long CLOCK_SKEW_SECONDS = 60;
    
    /* CACHE TTL POLICY: 24 Hours in milliseconds */
    long JWKS_CACHE_TTL_MS = 24 * 60 * 60 * 1000L; 

    String apacheUser = request.getHeader("oidc_claim_preferred_username");
    if (apacheUser == null) apacheUser = request.getHeader("OIDC_CLAIM_preferred_username");
    if (apacheUser == null) apacheUser = "NOT_PROVIDED_BY_APACHE";

    String jwtToken = request.getHeader("oidc_access_token");
    String tokenUser = "NOT_FOUND_IN_TOKEN";
    String payloadJson = "No valid bearer token header available.";
    
    boolean signatureVerified = false;
    boolean tokenNotExpired = false;
    boolean issuerMatches = false;
    boolean audienceMatches = false;
    boolean identitiesMatch = false;
    String failureReason = "None";
    String cacheStatus = "FETCHED_FROM_CACHE";

    String formattedIssuedAt = "N/A";
    String formattedExpiresAt = "N/A";
    long timeRemainingSeconds = 0;
    String tokenEmail = "N/A";
    String tokenFullName = "N/A";

    if (jwtToken != null && !jwtToken.trim().isEmpty()) {
        if (jwtToken.startsWith("Bearer ")) {
            jwtToken = jwtToken.substring(7);
        }
        
        String[] parts = jwtToken.split("\\.");
        if (parts.length == 3) {
            String headerAndPayload = parts[0] + "." + parts[1];
            
            try {
                byte[] headerBytes = Base64.getUrlDecoder().decode(parts[0]);
                String headerJson = new String(headerBytes, StandardCharsets.UTF_8);
                String jwtKid = getJsonStringClaim(headerJson, "kid");

                // Retrieve Key and its associated Timestamp from application scope
                PublicKey publicKey = (PublicKey) application.getAttribute("JWK_KEY_" + jwtKid);
                Long cacheTimestamp = (Long) application.getAttribute("JWK_TIME_" + jwtKid);
                long currentTime = System.currentTimeMillis();

                // Evaluate Cache Eviction: Trigger re-fetch if missing OR if TTL has expired
                boolean cacheExpired = (cacheTimestamp != null) && ((currentTime - cacheTimestamp) > JWKS_CACHE_TTL_MS);
                
                if (publicKey == null || cacheExpired || jwtKid == null) {
                    if (cacheExpired) {
                        cacheStatus = "CACHE_EXPIRED (TTL Outdated) - RE-FETCHING LIVE";
                    } else {
                        cacheStatus = "CACHE_MISS - FETCHED_LIVE_FROM_KEYCLOAK";
                    }
                    
                    // Lab Override: Trust local development certs securely within internal network
                    javax.net.ssl.TrustManager[] trustAllCerts = new javax.net.ssl.TrustManager[]{
                        new javax.net.ssl.X509TrustManager() {
                            public java.security.cert.X509Certificate[] getAcceptedIssuers() { return null; }
                            public void checkClientTrusted(java.security.cert.X509Certificate[] certs, String authType) {}
                            public void checkServerTrusted(java.security.cert.X509Certificate[] certs, String authType) {}
                        }
                    };
                    javax.net.ssl.SSLContext sc = javax.net.ssl.SSLContext.getInstance("SSL");
                    sc.init(null, trustAllCerts, new java.security.SecureRandom());
                    javax.net.ssl.HttpsURLConnection.setDefaultSSLSocketFactory(sc.getSocketFactory());
                    javax.net.ssl.HttpsURLConnection.setDefaultHostnameVerifier((hostname, sslSession) -> true);

                    URL url = new URL(JWKS_URL);
                    HttpURLConnection conn = (HttpURLConnection) url.openConnection();
                    conn.setConnectTimeout(3000);
                    conn.setReadTimeout(3000);
                    
                    BufferedReader rd = new BufferedReader(new InputStreamReader(conn.getInputStream(), StandardCharsets.UTF_8));
                    StringBuilder sb = new StringBuilder();
                    String line;
                    while ((line = rd.readLine()) != null) { sb.append(line); }
                    rd.close();
                    String jwksJson = sb.toString();

                    Pattern keyBlockPattern = Pattern.compile("\\{[^\\{]*\"kid\"\\s*:\\s*\"" + jwtKid + "\"[^\\}]*\\}");
                    Matcher keyBlockMatcher = keyBlockPattern.matcher(jwksJson);
                    if (keyBlockMatcher.find()) {
                        String matchedKeyBlock = keyBlockMatcher.group();
                        String nStr = getJsonStringClaim(matchedKeyBlock, "n");
                        String eStr = getJsonStringClaim(matchedKeyBlock, "e");
                        
                        if (nStr != null && eStr != null) {
                            byte[] modulusBytes = Base64.getUrlDecoder().decode(nStr);
                            byte[] exponentBytes = Base64.getUrlDecoder().decode(eStr);
                            RSAPublicKeySpec rsaSpec = new RSAPublicKeySpec(new BigInteger(1, modulusBytes), new BigInteger(1, exponentBytes));
                            publicKey = KeyFactory.getInstance("RSA").generatePublic(rsaSpec);
                            
                            // Save both the key and the timestamp to the application scope
                            application.setAttribute("JWK_KEY_" + jwtKid, publicKey);
                            application.setAttribute("JWK_TIME_" + jwtKid, currentTime);
                        }
                    }
                }

                if (publicKey != null) {
                    byte[] signatureBytes = Base64.getUrlDecoder().decode(parts[2]);
                    Signature sign = Signature.getInstance("SHA256withRSA");
                    sign.initVerify(publicKey);
                    sign.update(headerAndPayload.getBytes(StandardCharsets.UTF_8));
                    signatureVerified = sign.verify(signatureBytes);

                    if (signatureVerified) {
                        byte[] decodedBytes = Base64.getUrlDecoder().decode(parts[1]);
                        payloadJson = new String(decodedBytes, StandardCharsets.UTF_8);
                        
                        tokenUser = getJsonStringClaim(payloadJson, "preferred_username");
                        tokenEmail = getJsonStringClaim(payloadJson, "email");
                        tokenFullName = getJsonStringClaim(payloadJson, "name");
                        String tokenIssuer = getJsonStringClaim(payloadJson, "iss");
                        String tokenAudience = getJsonStringClaim(payloadJson, "azp");
                        Long tokenExp = getJsonNumericClaim(payloadJson, "exp");
                        Long tokenIat = getJsonNumericClaim(payloadJson, "iat");
                        
                        SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss z");
                        long currentUnixTime = System.currentTimeMillis() / 1000L;
                        
                        if (tokenIat != null) {
                            formattedIssuedAt = sdf.format(new Date(tokenIat * 1000L));
                        }
                        if (tokenExp != null) {
                            formattedExpiresAt = sdf.format(new Date(tokenExp * 1000L));
                            timeRemainingSeconds = tokenExp - currentUnixTime;
                        }

                        if (tokenExp != null && (tokenExp + CLOCK_SKEW_SECONDS) > currentUnixTime) {
                            tokenNotExpired = true;
                        } else {
                            failureReason = "Token has expired.";
                        }
                        
                        if (EXPECTED_ISSUER.equals(tokenIssuer)) {
                            issuerMatches = true;
                        } else if (failureReason.equals("None")) {
                            failureReason = "Issuer mismatch.";
                        }
                        
                        if (EXPECTED_AUDIENCE.equals(tokenAudience) || (payloadJson.contains("\"aud\":\"" + EXPECTED_AUDIENCE + "\""))) {
                            audienceMatches = true;
                        } else if (failureReason.equals("None")) {
                            failureReason = "Audience mismatch.";
                        }
                    } else {
                        failureReason = "Cryptographic signature validation failed.";
                    }
                } else {
                    failureReason = "Unable to resolve verification keys.";
                }
            } catch (Exception e) {
                failureReason = "System Crypto Exception: " + e.getMessage();
            }
        }
    }

    if (signatureVerified && tokenNotExpired && issuerMatches && audienceMatches 
        && !"NOT_PROVIDED_BY_APACHE".equals(apacheUser) && apacheUser.equals(tokenUser)) {
        identitiesMatch = true;
    } else {
        response.setStatus(HttpServletResponse.SC_FORBIDDEN);
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Production Zero-Trust Gate Panel</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 30px; background-color: #fafafa; color: #333; }
        .header-container { display: flex; justify-content: space-between; align-items: center; border-bottom: 2px solid #ddd; padding-bottom: 15px; margin-bottom: 20px;}
        .box { background: #fff; padding: 20px; border-radius: 5px; box-shadow: 0 2px 5px rgba(0,0,0,0.1); margin-bottom: 20px; }
        .flex-container { display: flex; gap: 20px; }
        .flex-child { flex: 1; min-width: 0; }
        .success { color: #155724; background-color: #d4edda; border: 1px solid #c3e6cb; padding: 15px; border-radius: 4px; font-weight: bold; margin-bottom: 20px; }
        .danger { color: #721c24; background-color: #f8d7da; border: 1px solid #f5c6cb; padding: 15px; border-radius: 4px; font-weight: bold; margin-bottom: 20px; }
        .badge { display: inline-block; padding: 4px 8px; font-size: 11px; font-weight: bold; border-radius: 3px; }
        .badge-ok { background-color: #28a745; color: white; }
        .badge-fail { background-color: #dc3545; color: white; }
        .btn-logout { background-color: #dc3545; color: white; border: none; padding: 10px 20px; font-size: 14px; font-weight: bold; border-radius: 4px; cursor: pointer; text-decoration: none; }
        .btn-logout:hover { background-color: #c82333; }
        pre { background: #272822; color: #f8f8f2; padding: 15px; border-radius: 5px; overflow-x: auto; font-family: Consolas, monospace; white-space: pre-wrap; word-wrap: break-word; }
        table { width: 100%; border-collapse: collapse; }
        td { padding: 10px; border-bottom: 1px solid #eee; font-size: 14px; }
        .label { font-weight: bold; width: 35%; color: #555; }
    </style>
</head>
<body>

    <div class="header-container">
        <h2>Production Tomcat Lab - Zero Trust Gate</h2>
        <a href="https://localhost:9443/redirect_uri?logout=https%3A%2F%2Flocalhost%3A9443%2Fapp2%2F" class="btn-logout">Secure Logout</a>
    </div>

    <% if (identitiesMatch) { %>
        <div class="success">✔ ACCESS GRANTED: Cryptographic payload validation and gateway edge checks verified successfully.</div>
    <% } else { %>
        <div class="danger">❌ ACCESS DENIED: Security verification failed. Reason: <%= failureReason %></div>
    <% } %>

    <div class="flex-container">
        <div class="box flex-child">
            <h3>Security Controls Assessment Matrix</h3>
            <table>
                <tr>
                    <td class="label">Edge Identity Linkage</td>
                    <td>User: <strong><%= apacheUser %></strong></td>
                    <td><span class="badge <%= (apacheUser.equals(tokenUser)) ? "badge-ok" : "badge-fail" %>">MATCHED</span></td>
                </tr>
                <tr>
                    <td class="label">Cryptographic Signature</td>
                    <td>Local RSA Verification</td>
                    <td><span class="badge <%= signatureVerified ? "badge-ok" : "badge-fail" %>"><%= signatureVerified ? "VERIFIED" : "FAILED" %></span></td>
                </tr>
                <tr>
                    <td class="label">Temporal Lifetime Scope</td>
                    <td>Expiration Bound Evaluation</td>
                    <td><span class="badge <%= tokenNotExpired ? "badge-ok" : "badge-fail" %>"><%= tokenNotExpired ? "ACTIVE" : "EXPIRED" %></span></td>
                </tr>
                <tr>
                    <td class="label">Authority Context (`iss`)</td>
                    <td>Realm Verification Match</td>
                    <td><span class="badge <%= issuerMatches ? "badge-ok" : "badge-fail" %>"><%= issuerMatches ? "TRUSTED" : "UNTRUSTED" %></span></td>
                </tr>
                <tr>
                    <td class="label">Audience Scope (`aud`)</td>
                    <td>Client System Access Match</td>
                    <td><span class="badge <%= audienceMatches ? "badge-ok" : "badge-fail" %>"><%= audienceMatches ? "AUTHORIZED" : "UNAUTHORIZED" %></span></td>
                </tr>
            </table>
            <p style="font-size:12px; color:#777; margin-top:15px;">Key cache tracking: <code><%= cacheStatus %></code></p>
        </div>

        <div class="box flex-child">
            <h3>Decoded Token Parameters</h3>
            <table>
                <tr>
                    <td class="label">Full Name</td>
                    <td><%= tokenFullName %></td>
                </tr>
                <tr>
                    <td class="label">Email Address</td>
                    <td><%= tokenEmail %></td>
                </tr>
                <tr>
                    <td class="label">Token Issued At</td>
                    <td><small><%= formattedIssuedAt %></small></td>
                </tr>
                <tr>
                    <td class="label">Token Expires At</td>
                    <td><small><%= formattedExpiresAt %></small></td>
                </tr>
                <tr>
                    <td class="label">Time Remaining</td>
                    <td>
                        <strong><%= (timeRemainingSeconds > 0) ? (timeRemainingSeconds / 60) + "m " + (timeRemainingSeconds % 60) + "s" : "0s" %></strong>
                    </td>
                </tr>
            </table>
        </div>
    </div>

    <div class="box">
        <h3>Cryptographic Token Claims Payload JSON</h3>
        <pre><%= payloadJson %></pre>
    </div>

</body>
</html>