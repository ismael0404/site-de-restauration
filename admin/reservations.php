<?php
/**
 * HOLY SAVEUR - Admin Gestion des Réservations
 */
require_once __DIR__ . '/../includes/functions.php';
requireAdmin();

$db = getDB();
$action = $_GET['action'] ?? 'list';
$id = (int)($_GET['id'] ?? 0);

// Mettre à jour le statut
if ($action === 'status' && $id > 0 && isset($_GET['statut'])) {
    $newStatut = clean($_GET['statut']);
    $allowed = ['en_attente','confirmee','annulee','terminee'];
    if (in_array($newStatut, $allowed)) {
        $stmt = $db->prepare("UPDATE reservations SET statut = ? WHERE id = ?");
        $stmt->execute([$newStatut, $id]);
        
        // Notify user if applicable (user_id is nullable)
        $stmt = $db->prepare("SELECT * FROM reservations WHERE id = ?");
        $stmt->execute([$id]);
        $reservation = $stmt->fetch();
        
        if ($reservation && $reservation['user_id']) {
            $labels = ['en_attente'=>'en attente','confirmee'=>'confirmée','annulee'=>'annulée','terminee'=>'terminée'];
            createNotification($reservation['user_id'], 'systeme',
                'Réservation ' . $labels[$newStatut], 
                "Votre réservation pour le " . formatDate($reservation['date_reservation']) . " est maintenant " . $labels[$newStatut] . ".", 
                'user', 'dashboard.php');
        }
        setFlash('success', 'Statut de réservation mis à jour !');
    }
    header('Location: ' . BASE_URL . '/admin/reservations.php');
    exit;
}

$pageTitle = 'Réservations';
require_once 'includes/admin-header.php';

// Filtres
$statusFilter = $_GET['status'] ?? '';
$where = '';
$params = [];
if ($statusFilter) {
    $where = "WHERE statut = ?";
    $params[] = $statusFilter;
}

$page = max(1, (int)($_GET['page'] ?? 1));
$totalItems = $db->prepare("SELECT COUNT(*) FROM reservations $where");
$totalItems->execute($params);
$totalItems = $totalItems->fetchColumn();
$pagination = paginate($totalItems, $page, 15);

$stmt = $db->prepare("SELECT * FROM reservations $where ORDER BY date_reservation DESC, heure_reservation DESC LIMIT {$pagination['per_page']} OFFSET {$pagination['offset']}");
$stmt->execute($params);
$reservations = $stmt->fetchAll();
?>

<!-- Filtres -->
<div class="table-header">
    <div style="display:flex;gap:8px;flex-wrap:wrap;">
        <a href="<?= BASE_URL ?>/admin/reservations.php" class="btn btn-sm <?= !$statusFilter ? 'btn-primary' : 'btn-secondary' ?>">Toutes</a>
        <a href="?status=en_attente" class="btn btn-sm <?= $statusFilter === 'en_attente' ? 'btn-primary' : 'btn-secondary' ?>">En attente</a>
        <a href="?status=confirmee" class="btn btn-sm <?= $statusFilter === 'confirmee' ? 'btn-primary' : 'btn-secondary' ?>">Confirmées</a>
        <a href="?status=terminee" class="btn btn-sm <?= $statusFilter === 'terminee' ? 'btn-primary' : 'btn-secondary' ?>">Terminées</a>
        <a href="?status=annulee" class="btn btn-sm <?= $statusFilter === 'annulee' ? 'btn-primary' : 'btn-secondary' ?>">Annulées</a>
    </div>
</div>

<div class="table-container">
    <table class="data-table">
        <thead>
            <tr>
                <th>Date & Heure</th>
                <th>Client</th>
                <th>Contact</th>
                <th>Personnes</th>
                <th>Table</th>
                <th>Statut</th>
                <th>Actions</th>
            </tr>
        </thead>
        <tbody>
            <?php foreach ($reservations as $r): ?>
            <tr>
                <td>
                    <strong><?= formatDate($r['date_reservation']) ?></strong><br>
                    <span style="color:var(--text-muted);font-size:0.85rem;"><i class="far fa-clock"></i> <?= substr($r['heure_reservation'], 0, 5) ?></span>
                </td>
                <td><strong><?= clean($r['nom_client']) ?></strong></td>
                <td style="font-size:0.85rem;">
                    <?= clean($r['telephone']) ?><br>
                    <span style="color:var(--text-muted);"><?= clean($r['email']) ?></span>
                </td>
                <td><i class="fas fa-users" style="color:var(--primary);margin-right:5px;"></i> <?= $r['nombre_personnes'] ?></td>
                <td><?= $r['table_numero'] ? 'N° ' . $r['table_numero'] : '-' ?></td>
                <td>
                    <?php 
                    $bClass = ['en_attente'=>'warning', 'confirmee'=>'success', 'terminee'=>'info', 'annulee'=>'danger'];
                    $bLabel = ['en_attente'=>'En attente', 'confirmee'=>'Confirmée', 'terminee'=>'Terminée', 'annulee'=>'Annulée'];
                    echo '<span class="badge badge-'.$bClass[$r['statut']].'">' . $bLabel[$r['statut']] . '</span>';
                    ?>
                </td>
                <td>
                    <div style="display:flex;gap:4px;">
                        <?php if($r['statut'] == 'en_attente'): ?>
                            <a href="?action=status&id=<?= $r['id'] ?>&statut=confirmee" class="action-btn" title="Confirmer" style="color:var(--success);"><i class="fas fa-check"></i></a>
                            <a href="?action=status&id=<?= $r['id'] ?>&statut=annulee" class="action-btn" title="Annuler" style="color:var(--danger);"><i class="fas fa-times"></i></a>
                        <?php endif; ?>
                        <?php if($r['statut'] == 'confirmee'): ?>
                            <a href="?action=status&id=<?= $r['id'] ?>&statut=terminee" class="action-btn" title="Terminer" style="color:var(--info);"><i class="fas fa-flag-checkered"></i></a>
                        <?php endif; ?>
                    </div>
                    <?php if($r['message']): ?>
                        <div style="margin-top:5px;font-size:0.8rem;color:var(--warning);"><i class="fas fa-comment"></i> <?= clean($r['message']) ?></div>
                    <?php endif; ?>
                </td>
            </tr>
            <?php endforeach; ?>
        </tbody>
    </table>
</div>

<?php if (empty($reservations)): ?>
    <div class="empty-state"><i class="fas fa-calendar-times"></i><h3>Aucune réservation</h3></div>
<?php endif; ?>

<?= renderPagination($pagination, BASE_URL . '/admin/reservations.php' . ($statusFilter ? "?status=$statusFilter" : '')) ?>

<?php require_once 'includes/admin-footer.php'; ?>
