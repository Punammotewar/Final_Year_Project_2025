<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Logout</title>
    <script>
        function confirmLogout() {
            const userChoice = confirm("Do you really want to exit?");
            if (userChoice) {
                // Redirect to login page
                window.location.href = "login.jsp";
            } else {
                // Redirect back to admin dashboard
                window.location.href = "adminDashboard.jsp";
            }
        }

        // Trigger the confirmation dialog automatically on page load
        window.onload = confirmLogout;
    </script>
</head>
<body>
    <!-- This page relies entirely on the JavaScript confirmation -->
</body>
</html>