<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>College Login</title>
    <link rel="stylesheet" href="css/styles.css"> 
</head>
<body>
    <div class="login-container">
        <div class="login-tile">
            <div class="logo">
                <img src="Image/ssgmce.png" alt="College Logo">
                <h1>Shri Sant Gajanan Maharaj College of Engineering, Shegaon</h1>
            </div>
            <form action="LoginServlet" method="post">
                <label for="userId">ID:</label>
                <input type="text" id="userId" name="userId" required>

                <label for="password">Password:</label>
                <input type="password" id="password" name="password" required>

                <button type="submit">Login</button>
            </form>

            <!-- Change Password Modal -->
            <div id="changePasswordModal" class="modal" style="display: none;">
                <div class="modal-content">
                    <h2>Change Password</h2>
                    <form action="ChangePasswordServlet" method="post" onsubmit="return validateNewPassword();">
                        <label for="newPassword">New Password:</label>
                        <input type="password" id="newPassword" name="newPassword" required>

                        <label for="confirmPassword">Confirm Password:</label>
                        <input type="password" id="confirmPassword" name="confirmPassword" required>

                        <button type="submit">Update Password</button>
                    </form>
                </div>
            </div>
        </div>
    </div>

    <script>
        // Display the modal if it's the first login
        document.addEventListener("DOMContentLoaded", function() {
            const isFirstLogin = <%= session.getAttribute("isFirstLogin") != null && (boolean) session.getAttribute("isFirstLogin") %>;

            if (isFirstLogin) {
                document.getElementById('changePasswordModal').style.display = 'block';
            }
        });

        // Validate new password during first login password change
        function validateNewPassword() {
            const newPassword = document.getElementById('newPassword').value;
            const confirmPassword = document.getElementById('confirmPassword').value;
            const passwordRegex = /^(?=.*[A-Z])(?=.*[!@#$%^&*])(?=.*\d)[A-Za-z\d!@#$%^&*]{6,15}$/;

            if (!passwordRegex.test(newPassword)) {
                alert('Password must be 6-15 characters long, include at least 1 uppercase letter, 1 special character, and 1 number.');
                return false;
            }

            if (newPassword !== confirmPassword) {
                alert('Passwords do not match!');
                return false;
            }

            return true;
        }
    </script>
</body>
</html>