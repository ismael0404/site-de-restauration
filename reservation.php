```php
<?php
/**
 * HOLY SAVEUR - Page de réservation
 */

$pageTitle = 'Réservation';

require_once __DIR__ . '/includes/functions.php';

/*══════════════════════════════════════════════════════════
TRAITEMENT AJAX
══════════════════════════════════════════════════════════*/
if ($_SERVER['REQUEST_METHOD'] === 'POST') {

    header('Content-Type: application/json; charset=utf-8');

    $errors = [];

    if (empty($_POST['nom_client'])) {
        $errors[] = 'Le nom est obligatoire.';
    }

    if (
        empty($_POST['telephone']) ||
        !preg_match('/^[\d\s\+\-\(\)]{6,20}$/', $_POST['telephone'])
    ) {
        $errors[] = 'Téléphone invalide.';
    }

    if (
        !empty($_POST['email']) &&
        !filter_var($_POST['email'], FILTER_VALIDATE_EMAIL)
    ) {
        $errors[] = 'Email invalide.';
    }

    if (empty($_POST['date_reservation'])) {
        $errors[] = 'Date obligatoire.';
    }

    if (empty($_POST['heure_reservation'])) {
        $errors[] = 'Heure obligatoire.';
    }

    if (
        empty($_POST['nombre_personnes']) ||
        $_POST['nombre_personnes'] < 1 ||
        $_POST['nombre_personnes'] > 30
    ) {
        $errors[] = 'Nombre de personnes invalide.';
    }

    if (!empty($errors)) {

        echo json_encode([
            'success' => false,
            'errors' => $errors
        ]);

        exit;
    }

    try {

        $db = getDB();

        $stmt = $db->prepare("
            INSERT INTO reservations (
                user_id,
                nom_client,
                telephone,
                email,
                date_reservation,
                heure_reservation,
                nombre_personnes,
                table_numero,
                message,
                statut,
                created_at
            )
            VALUES (
                :user_id,
                :nom_client,
                :telephone,
                :email,
                :date_reservation,
                :heure_reservation,
                :nombre_personnes,
                :table_numero,
                :message,
                'en_attente',
                NOW()
            )
        ");

        $stmt->execute([

            ':user_id' => $_SESSION['user_id'] ?? null,

            ':nom_client' =>
                clean($_POST['nom_client']),

            ':telephone' =>
                clean($_POST['telephone']),

            ':email' =>
                clean($_POST['email'] ?? ''),

            ':date_reservation' =>
                $_POST['date_reservation'],

            ':heure_reservation' =>
                $_POST['heure_reservation'],

            ':nombre_personnes' =>
                (int)$_POST['nombre_personnes'],

            ':table_numero' =>
                !empty($_POST['table_numero'])
                    ? (int)$_POST['table_numero']
                    : null,

            ':message' =>
                clean($_POST['message'] ?? '')
        ]);

        echo json_encode([
            'success' => true,
            'message' =>
                'Votre réservation a été enregistrée avec succès.'
        ]);

    } catch (PDOException $e) {

        echo json_encode([
            'success' => false,
            'errors' => [
                'Erreur serveur. Veuillez réessayer.'
            ]
        ]);

    }

    exit;
}

/*══════════════════════════════════════════════════════════
UTILISATEUR CONNECTÉ
══════════════════════════════════════════════════════════*/
$prefill = [];

if (isLoggedIn()) {

    $db = getDB();

    $stmt = $db->prepare("
        SELECT nom, prenom, telephone, email
        FROM users
        WHERE id = ?
    ");

    $stmt->execute([$_SESSION['user_id']]);

    $user = $stmt->fetch();

    if ($user) {

        $prefill['nom_client'] =
            clean($user['prenom'] . ' ' . $user['nom']);

        $prefill['telephone'] =
            clean($user['telephone'] ?? '');

        $prefill['email'] =
            clean($user['email'] ?? '');
    }
}

require_once 'includes/header.php';
?>

<div class="auth-page">

    <div class="auth-card" style="max-width: 800px;">

<div class="auth-header">

    <!-- LOGO -->
    <div
        style="
            display:flex;
            justify-content:center;
            margin-bottom:25px;
        "
    >

        <img
            src="<?= BASE_URL ?>/assets/images/logo.jpeg"
            alt="Holy Saveur"
            style="
                width:130px;
                max-width:100%;
                object-fit:contain;
                border-radius:px;
                box-shadow:0 10px 20px rgba(0,0,0,0.35);
            "
        >

    </div>

    <h1>
        Réserver une table
    </h1>

    <p>
        Réservez votre table chez Holy Saveur
    </p>
    </div>  
        <form id="reservationForm">

            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); gap: 0 20px;">
            <!-- NOM -->
            <div class="form-group">

                <label class="form-label">
                    Nom complet
                </label>

                <div class="input-icon-wrapper">

                    <i class="fas fa-user input-icon"></i>

                    <input
                        type="text"
                        name="nom_client"
                        id="nom_client"
                        class="form-control"
                        placeholder="Votre nom complet"
                        required
                        value="<?= $prefill['nom_client'] ?? '' ?>"
                    >

                </div>

            </div>

            <!-- EMAIL -->
            <div class="form-group">

                <label class="form-label">
                    Adresse email
                </label>

                <div class="input-icon-wrapper">

                    <i class="fas fa-envelope input-icon"></i>

                    <input
                        type="email"
                        name="email"
                        id="email"
                        class="form-control"
                        placeholder="votre@email.com"
                        value="<?= $prefill['email'] ?? '' ?>"
                    >

                </div>

            </div>

            <!-- TELEPHONE -->
            <div class="form-group">

                <label class="form-label">
                    Téléphone
                </label>

                <div class="input-icon-wrapper">

                    <i class="fas fa-phone input-icon"></i>

                    <input
                        type="tel"
                        name="telephone"
                        id="telephone"
                        class="form-control"
                        placeholder="+225 07 00 00 00"
                        required
                        value="<?= $prefill['telephone'] ?? '' ?>"
                    >

                </div>

            </div>

            <!-- DATE -->
            <div class="form-group">

                <label class="form-label">
                    Date de réservation
                </label>

                <div class="input-icon-wrapper">

                    <i class="fas fa-calendar input-icon"></i>

                    <input
                        type="date"
                        name="date_reservation"
                        id="date_reservation"
                        class="form-control"
                        required
                    >

                </div>

            </div>

            <!-- HEURE -->
            <div class="form-group">

                <label class="form-label">
                    Heure
                </label>

                <div class="input-icon-wrapper">

                    <i class="fas fa-clock input-icon"></i>

                    <input
                        type="time"
                        name="heure_reservation"
                        id="heure_reservation"
                        class="form-control"
                        min="10:00"
                        max="22:30"
                        required
                    >

                </div>

            </div>

            <!-- PERSONNES -->
            <div class="form-group">

                <label class="form-label">
                    Nombre de personnes
                </label>

                <div class="input-icon-wrapper">

                    <i class="fas fa-users input-icon"></i>

                    <input
                        type="number"
                        name="nombre_personnes"
                        id="nombre_personnes"
                        class="form-control"
                        placeholder="2"
                        min="1"
                        max="30"
                        required
                    >

                </div>

            </div>

            <!-- TABLE -->
            <div class="form-group">

                <label class="form-label">
                    Numéro de table
                </label>

                <div class="input-icon-wrapper">

                    <i class="fas fa-chair input-icon"></i>

                    <input
                        type="number"
                        name="table_numero"
                        id="table_numero"
                        class="form-control"
                        placeholder="Optionnel"
                    >

                </div>

            </div>

            </div>

            <!-- MESSAGE -->
            <div class="form-group">

                <label class="form-label">
                    Message / Demande spéciale
                </label>

                <div class="input-icon-wrapper">

                    <i class="fas fa-comment input-icon"></i>

                    <textarea
                        name="message"
                        id="message"
                        class="form-control"
                        placeholder="Votre message..."
                        style="min-height:120px;"
                    ></textarea>

                </div>

            </div>

            <!-- BOUTON -->
            <button
                type="submit"
                class="btn btn-primary btn-block btn-lg"
                id="submitBtn"
            >

                <i class="fas fa-calendar-check"></i>

                Réserver maintenant

            </button>

        </form>

        <div
            id="successBox"
            style="
                display:none;
                margin-top:20px;
                padding:15px;
                border-radius:12px;
                background:rgba(16,185,129,.1);
                color:var(--success);
                border:1px solid rgba(16,185,129,.2);
            "
        >
        </div>

        <div
            id="errorBox"
            style="
                display:none;
                margin-top:20px;
                padding:15px;
                border-radius:12px;
                background:rgba(255,71,87,.1);
                color:var(--danger);
                border:1px solid rgba(255,71,87,.2);
            "
        >
        </div>

        <div class="auth-divider">
            ou
        </div>

        <div class="auth-footer">

            Déjà un compte ?

            <a href="<?= BASE_URL ?>/login.php">
                Se connecter
            </a>

        </div>

    </div>

</div>

<script>
(function () {

    const form = document.getElementById('reservationForm');

    const successBox =
        document.getElementById('successBox');

    const errorBox =
        document.getElementById('errorBox');

    document.getElementById('date_reservation').min =
        new Date().toISOString().split('T')[0];

    form.addEventListener('submit', async function (e) {

        e.preventDefault();

        successBox.style.display = 'none';
        errorBox.style.display = 'none';

        const btn =
            document.getElementById('submitBtn');

        btn.disabled = true;

        btn.innerHTML =
            '<i class="fas fa-spinner fa-spin"></i> Chargement...';

        try {

            const response = await fetch(
                '<?= BASE_URL ?>/reservation.php',
                {
                    method: 'POST',
                    body: new FormData(form)
                }
            );

            const data = await response.json();

            if (data.success) {

                successBox.style.display = 'block';

                successBox.innerHTML =
                    '<strong>Succès :</strong> ' +
                    data.message;

                form.reset();

            } else {

                errorBox.style.display = 'block';

                errorBox.innerHTML =
                    data.errors.join('<br>');

            }

        } catch (error) {

            errorBox.style.display = 'block';

            errorBox.innerHTML =
                'Erreur de connexion serveur.';

        } finally {

            btn.disabled = false;

            btn.innerHTML =
                '<i class="fas fa-calendar-check"></i> Réserver maintenant';

        }

    });

})();
</script>

<?php require_once 'includes/footer.php'; ?>
```
