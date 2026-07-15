<html>

<body>
    <h1>IAM Protected Application</h1>
    <% java.util.Enumeration<String> headerNames = request.getHeaderNames();
        while(headerNames.hasMoreElements()) {
        String headerName = headerNames.nextElement();
        out.print("<br><b>" + headerName + ":</b> " + request.getHeader(headerName));
        }
        %>


</body>

</html>