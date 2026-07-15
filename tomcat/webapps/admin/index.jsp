<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

    <!DOCTYPE html>
    <html>

    <head>
        <title>IAM Lab - Admin Portal</title>

        <style>
            body {
                font-family: Arial, sans-serif;
                margin: 40px;
            }

            .container {
                border: 1px solid #ccc;
                padding: 20px;
                width: 600px;
                border-radius: 8px;
            }

            .header {
                color: darkred;
            }

            table {
                border-collapse: collapse;
                width: 100%;
            }

            td {
                border: 1px solid #ddd;
                padding: 8px;
            }

            .success {
                color: green;
                font-weight: bold;
            }
        </style>
    </head>

    <body>

        <div class="container">

            <h1 class="header">IAM Lab - Admin Portal</h1>

            <p class="success">
                Authentication Successful
            </p>

            <table>
                <tr>
                    <td><b>Username</b></td>
                    <td>
                        <%= request.getHeader("X-Forwarded-User") %>
                    </td>
                </tr>

                <tr>
                    <td><b>Email</b></td>
                    <td>
                        <%= request.getHeader("X-Forwarded-Email") %>
                    </td>
                </tr>

                <tr>
                    <td><b>Full Name</b></td>
                    <td>
                        <%= request.getHeader("X-Forwarded-Name") %>
                    </td>
                </tr>

                <tr>
                    <td><b>Remote Address</b></td>
                    <td>
                        <%= request.getRemoteAddr() %>
                    </td>
                </tr>


                <tr>
                    <td><b>Client / App Roles</b></td>
                    <td>
                        <%= request.getHeader("X-Client-Roles") !=null ? request.getHeader("X-Client-Roles") : "None" %>
                    </td>
                </tr>

                <tr>
                    <td><b>Session ID</b></td>
                    <td>
                        <%= session.getId() %>
                    </td>
                </tr>

                <tr>
                    <td><b>Login Time</b></td>
                    <td>
                        <%= new java.util.Date() %>
                    </td>
                </tr>
            </table>

            <br>

            <h3>Admin Functions</h3>

            <ul>
                <li>Create User</li>
                <li>Delete User</li>
                <li>Reset Password</li>
                <li>Assign Roles</li>
                <li>View Audit Logs</li>
            </ul>

            <br>

            <a href="/app">Back to Home</a>

        </div>

    </body>

    </html>