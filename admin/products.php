<?php
if (headers_sent($file, $line)) {
    die("Headers déjà envoyés dans $file à la ligne $line");
}
ob_start();

/**
 * HOLY SAVEUR - Admin Gestion des Plats
 */

$pageTitle = 'Gestion des Plats';

require_once 'includes/config.php';
require_once 'includes/functions.php';

$db = getDB();
$action = $_GET['action'] ?? 'list';
$id = (int)($_GET['id'] ?? 0);


//TRAITEMENT FORMULAIRE
if ($_SERVER['REQUEST_METHOD'] === 'POST') {

    $nom = clean($_POST['nom']);
    $description = clean($_POST['description'] ?? '');
    $prix = (float)$_POST['prix'];
    $prix_promo = !empty($_POST['prix_promo']) ? (float)$_POST['prix_promo'] : null;
    $category_id = (int)$_POST['category_id'];
    $disponible = isset($_POST['disponible']) ? 1 : 0;
    $populaire = isset($_POST['populaire']) ? 1 : 0;
    $temps = (int)($_POST['temps_preparation'] ?? 30);

    $image = $_POST['current_image'] ?? 'default-food.png';

    if (!empty($_FILES['image']['name'])) {
        $result = uploadImage($_FILES['image'], 'products');
        if ($result['success']) {
            $image = $result['filename'];
        }
    }

    if (isset($_POST['edit_id']) && $_POST['edit_id'] > 0) {

        $stmt = $db->prepare("
            UPDATE products SET
            nom=?, description=?, prix=?, prix_promo=?, image=?, 
            category_id=?, disponible=?, populaire=?, temps_preparation=?
            WHERE id=?
        ");

        $stmt->execute([
            $nom,$description,$prix,$prix_promo,$image,
            $category_id,$disponible,$populaire,$temps,
            $_POST['edit_id']
        ]);

        setFlash('success','Plat modifié avec succès !');

    } else {

        $stmt = $db->prepare("
            INSERT INTO products
            (nom,description,prix,prix_promo,image,category_id,disponible,populaire,temps_preparation)
            VALUES (?,?,?,?,?,?,?,?,?)
        ");

        $stmt->execute([
            $nom,$description,$prix,$prix_promo,$image,
            $category_id,$disponible,$populaire,$temps
        ]);

        setFlash('success','Plat ajouté avec succès !');
    }

    header('Location: '.BASE_URL.'/admin/products.php');
    exit;
}


//SUPPRESSION
if ($action === 'delete' && $id > 0) {

    $db->prepare("DELETE FROM products WHERE id=?")->execute([$id]);

    setFlash('success','Plat supprimé.');

    header('Location: '.BASE_URL.'/admin/products.php');
    exit;
}


//AFFICHAGE (IMPORTANT)

require_once 'includes/admin-header.php';


//DONNÉES PAGE
$categories = $db->query("
SELECT * FROM categories
WHERE statut='actif'
ORDER BY nom
")->fetchAll();

$editProduct = null;

if ($action === 'edit' && $id > 0) {
    $stmt = $db->prepare("SELECT * FROM products WHERE id=?");
    $stmt->execute([$id]);
    $editProduct = $stmt->fetch();
}

$page = max(1,(int)($_GET['page'] ?? 1));
$perPage = 12;

$totalItems = $db->query("SELECT COUNT(*) FROM products")->fetchColumn();

$pagination = paginate($totalItems,$page,$perPage);

$products = $db->query("
SELECT p.*, c.nom AS categorie_nom
FROM products p
LEFT JOIN categories c ON p.category_id=c.id
ORDER BY p.created_at DESC
LIMIT {$pagination['per_page']}
OFFSET {$pagination['offset']}
")->fetchAll();
?>

<!-- HEADER TABLE -->
<div class="table-header">
<h3><i class="fas fa-hamburger" style="color:var(--primary);"></i>
Plats (<?= $totalItems ?>)</h3>

<div style="display:flex;gap:12px;">
<div class="table-search">
<i class="fas fa-search"></i>
<input type="text" id="adminSearch" placeholder="Rechercher un plat...">
</div>

<button class="btn btn-primary btn-sm" onclick="openModal('productModal')">
<i class="fas fa-plus"></i> Ajouter
</button>
</div>
</div>

<!-- TABLE -->
<div class="table-container">
<table class="data-table">
<thead>
<tr>
<th>Image</th>
<th>Nom</th>
<th>Catégorie</th>
<th>Prix</th>
<th>Promo</th>
<th>Statut</th>
<th>Actions</th>
</tr>
</thead>

<tbody>
<?php foreach ($products as $p): ?>
<tr>

<td>
<img src="<?= BASE_URL ?>/assets/uploads/products/<?= $p['image'] ?>"
style="width:50px;height:50px;border-radius:8px;object-fit:cover;">
</td>

<td>
<strong><?= clean($p['nom']) ?></strong>
<?php if ($p['populaire']): ?>
<span class="badge badge-warning">⭐</span>
<?php endif; ?>
</td>

<td>
<span class="badge badge-primary">
<?= clean($p['categorie_nom'] ?? 'N/A') ?>
</span>
</td>

<td><strong><?= formatPrice($p['prix']) ?></strong></td>

<td>
<?= $p['prix_promo']
? '<strong style="color:var(--danger);">'.formatPrice($p['prix_promo']).'</strong>'
: '-' ?>
</td>

<td>
<?= $p['disponible']
? '<span class="badge badge-success">Dispo</span>'
: '<span class="badge badge-danger">Indispo</span>' ?>
</td>

<td>
<div class="actions">

<a href="<?= BASE_URL ?>/admin/products.php?action=edit&id=<?= $p['id'] ?>" class="action-btn">
<i class="fas fa-edit"></i>
</a>

<a href="<?= BASE_URL ?>/admin/products.php?action=delete&id=<?= $p['id'] ?>"
class="action-btn danger"
onclick="return confirmDelete()">
<i class="fas fa-trash"></i>
</a>

</div>
</td>

</tr>
<?php endforeach; ?>
</tbody>
</table>
</div>

<?= renderPagination($pagination, BASE_URL.'/admin/products.php') ?>

<?php require_once 'includes/admin-footer.php'; ?>

<?php ob_end_flush(); ?>