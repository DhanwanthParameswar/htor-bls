<?php
// Credentials: config.local.php on a host install, or DB_HOST/DB_USER/DB_PASS env in a container.
if (file_exists(__DIR__ . '/config.local.php')) {
    require_once __DIR__ . '/config.local.php';
}
if (file_exists(__DIR__ . '/config.demo.php')) {
    require_once __DIR__ . '/config.demo.php';
}
require_once __DIR__ . '/book_images.php';

// four variables to connect to the database, you must set username and password in config.local.php
$host = getenv('DB_HOST') ?: "localhost";
$username = getenv('DB_USER') ?: ($username ?? '');
$user_pass = getenv('DB_PASS') ?: ($user_pass ?? '');
#$username = "your_db_username";
#$user_pass = "your_db_password";
$database_in_use = "library";

// create a database connection instance
$mysqli = new mysqli($host, $username, $user_pass, $database_in_use);

if ($mysqli->connect_errno) {
	echo "FATAL ERROR: CONTACT ADMIN - Failed to connect to MySQL Database: (" . $mysqli->connect_errno . ") " . $mysqli->connect_errno;
}

?>