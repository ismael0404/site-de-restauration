<?php
require_once 'config/database.php';

try {
    $db = getDB();
    // Allow null for user_id
    $db->exec("ALTER TABLE reservations MODIFY user_id INT(11) NULL");
    
    // Drop foreign key
    $db->exec("ALTER TABLE reservations DROP FOREIGN KEY reservations_ibfk_1");
    
    // Add new constraint with ON DELETE SET NULL
    $db->exec("ALTER TABLE reservations ADD CONSTRAINT reservations_ibfk_1 FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL");
    
    echo "Database updated successfully.";
} catch (Exception $e) {
    echo "Error: " . $e->getMessage();
}
