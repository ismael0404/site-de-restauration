-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Hôte : 127.0.0.1
-- Généré le : dim. 03 mai 2026 à 09:30
-- Version du serveur : 10.4.32-MariaDB
-- Version de PHP : 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de données : `holy_saveur`
--
CREATE DATABASE IF NOT EXISTS `holy_saveur` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `holy_saveur`;

-- --------------------------------------------------------

--
-- Structure de la table `carts`
--

CREATE TABLE `carts` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `cart_items`
--

CREATE TABLE `cart_items` (
  `id` int(11) NOT NULL,
  `cart_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `quantite` int(11) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `categories`
--

CREATE TABLE `categories` (
  `id` int(11) NOT NULL,
  `nom` varchar(100) NOT NULL,
  `description` text DEFAULT NULL,
  `image` varchar(255) DEFAULT NULL,
  `ordre` int(11) DEFAULT 0,
  `statut` enum('actif','inactif') DEFAULT 'actif',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Déchargement des données de la table `categories`
--

INSERT INTO `categories` (`id`, `nom`, `description`, `image`, `ordre`, `statut`, `created_at`, `updated_at`) VALUES
(1, 'Burgers', 'Nos délicieux burgers artisanaux', '69f31a313d0da_1777539633.jpeg', 1, 'actif', '2026-04-29 07:32:25', '2026-04-30 09:00:33'),
(2, 'Pizzas', 'Pizzas cuites au feu de bois', 'pizzas.jpg', 2, 'actif', '2026-04-29 07:32:25', '2026-04-29 07:32:25'),
(3, 'Poulet', 'Poulet grillé et braisé', 'poulet.jpg', 3, 'actif', '2026-04-29 07:32:25', '2026-04-29 07:32:25'),
(4, 'Salades', 'Salades fraîches et healthy', 'salades.jpg', 4, 'actif', '2026-04-29 07:32:25', '2026-04-29 07:32:25'),
(5, 'Desserts', 'Douceurs et pâtisseries', 'desserts.jpg', 5, 'actif', '2026-04-29 07:32:25', '2026-04-29 07:32:25'),
(6, 'Boissons', 'Jus frais et boissons', 'boissons.jpg', 6, 'actif', '2026-04-29 07:32:25', '2026-04-29 07:32:25'),
(7, 'Plats Africains', 'Spécialités africaines authentiques', 'africain.jpg', 7, 'actif', '2026-04-29 07:32:25', '2026-04-29 07:32:25'),
(8, 'Grillades', 'Viandes et poissons grillés', 'grillades.jpg', 8, 'actif', '2026-04-29 07:32:25', '2026-04-29 07:32:25');

-- --------------------------------------------------------

--
-- Structure de la table `favorites`
--

CREATE TABLE `favorites` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `notifications`
--

CREATE TABLE `notifications` (
  `id` int(11) NOT NULL,
  `user_id` int(11) DEFAULT NULL,
  `type` enum('commande','inscription','livraison','systeme','promo') DEFAULT 'systeme',
  `titre` varchar(255) NOT NULL,
  `message` text NOT NULL,
  `lue` tinyint(1) DEFAULT 0,
  `lien` varchar(255) DEFAULT NULL,
  `destinataire` enum('user','admin','tous') DEFAULT 'user',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Déchargement des données de la table `notifications`
--

INSERT INTO `notifications` (`id`, `user_id`, `type`, `titre`, `message`, `lue`, `lien`, `destinataire`, `created_at`) VALUES
(1, NULL, 'systeme', 'Bienvenue sur Holy Saveur !', 'Découvrez nos délicieux plats et profitez de nos offres de lancement.', 0, NULL, 'tous', '2026-04-29 07:32:25'),
(2, 1, 'systeme', 'Nouveau compte admin créé', 'Le compte administrateur a été créé avec succès.', 0, NULL, 'admin', '2026-04-29 07:32:25');

-- --------------------------------------------------------

--
-- Structure de la table `orders`
--

CREATE TABLE `orders` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `numero_commande` varchar(50) NOT NULL,
  `montant_total` decimal(10,2) NOT NULL,
  `frais_livraison` decimal(10,2) DEFAULT 0.00,
  `montant_final` decimal(10,2) NOT NULL,
  `adresse_livraison` text NOT NULL,
  `telephone` varchar(20) DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `statut` enum('en_attente','confirmee','en_preparation','en_livraison','livree','annulee') DEFAULT 'en_attente',
  `methode_paiement` enum('especes','carte','mobile_money') DEFAULT 'especes',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `order_items`
--

CREATE TABLE `order_items` (
  `id` int(11) NOT NULL,
  `order_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `quantite` int(11) NOT NULL,
  `prix_unitaire` decimal(10,2) NOT NULL,
  `sous_total` decimal(10,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `products`
--

CREATE TABLE `products` (
  `id` int(11) NOT NULL,
  `nom` varchar(200) NOT NULL,
  `description` text DEFAULT NULL,
  `prix` decimal(10,2) NOT NULL,
  `prix_promo` decimal(10,2) DEFAULT NULL,
  `image` varchar(255) DEFAULT 'default-food.png',
  `category_id` int(11) NOT NULL,
  `disponible` tinyint(1) DEFAULT 1,
  `populaire` tinyint(1) DEFAULT 0,
  `temps_preparation` int(11) DEFAULT 30 COMMENT 'en minutes',
  `note_moyenne` decimal(3,2) DEFAULT 0.00,
  `nombre_avis` int(11) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Déchargement des données de la table `products`
--

INSERT INTO `products` (`id`, `nom`, `description`, `prix`, `prix_promo`, `image`, `category_id`, `disponible`, `populaire`, `temps_preparation`, `note_moyenne`, `nombre_avis`, `created_at`, `updated_at`) VALUES
(2, 'Cheese Burger Deluxe', 'Double bœuf, double cheddar, bacon, cornichons', 5000.00, 4500.00, '69f31aadb32dd_1777539757.jpeg', 1, 1, 1, 25, 0.00, 0, '2026-04-29 07:32:25', '2026-04-30 09:02:37'),
(3, 'Chicken Burger', 'Poulet croustillant, coleslaw, sauce ranch', 4000.00, NULL, '69f31c6c9f61b_1777540204.jpeg', 1, 1, 0, 20, 0.00, 0, '2026-04-29 07:32:25', '2026-04-30 09:10:04'),
(4, 'Veggie Burger', 'Steak végétal, avocat, roquette, sauce tahini', 3800.00, NULL, 'veggie-burger.jpg', 1, 1, 0, 20, 0.00, 0, '2026-04-29 07:32:25', '2026-04-29 07:32:25'),
(5, 'Margherita', 'Sauce tomate, mozzarella, basilic frais', 4500.00, NULL, 'margherita.jpg', 2, 1, 1, 30, 0.00, 0, '2026-04-29 07:32:25', '2026-04-29 07:32:25'),
(6, 'Pizza Quatre Saison', 'Champignon, Olives, Mozzarella, Charcuterie', 10000.00, 9000.00, '69f31f0ef3afc_1777540878.jpeg', 2, 1, 0, 35, 0.00, 0, '2026-04-29 07:32:25', '2026-04-30 09:21:19'),
(7, 'Pepperoni', 'Sauce tomate, mozzarella, pepperoni', 5500.00, NULL, '69f31c88572ad_1777540232.jpeg', 2, 1, 1, 30, 0.00, 0, '2026-04-29 07:32:25', '2026-04-30 09:10:32'),
(8, 'Pizza Royale', 'Jambon, champignons, poivrons, olives, mozzarella', 6500.00, NULL, '69f31ce135a15_1777540321.jpeg', 2, 1, 0, 35, 0.00, 0, '2026-04-29 07:32:25', '2026-04-30 09:12:01'),
(9, 'Poulet Braisé', 'Poulet entier braisé, sauce piment, attiéké', 5000.00, NULL, '69f31cac14e57_1777540268.jpeg', 3, 1, 1, 45, 0.00, 0, '2026-04-29 07:32:25', '2026-04-30 09:11:08'),
(11, 'Tenders Croustillants', '6 tenders panés, frites, sauce au choix', 4000.00, 3500.00, 'tenders.jpg', 3, 1, 0, 20, 0.00, 0, '2026-04-29 07:32:25', '2026-04-29 07:32:25'),
(12, 'Salade César', 'Poulet grillé, parmesan, croûtons, sauce césar', 3000.00, NULL, '69f31d1dd156c_1777540381.jpeg', 4, 1, 0, 15, 0.00, 0, '2026-04-29 07:32:25', '2026-04-30 09:13:01'),
(13, 'Salade Grecque', 'Feta, olives, concombre, tomate, oignon rouge', 2800.00, NULL, 'salade-grecque.jpg', 4, 1, 0, 15, 0.00, 0, '2026-04-29 07:32:25', '2026-04-29 07:32:25'),
(14, 'Tiramisu', 'Tiramisu italien traditionnel', 2500.00, NULL, 'tiramisu.jpg', 5, 1, 1, 10, 0.00, 0, '2026-04-29 07:32:25', '2026-04-29 07:32:25'),
(15, 'Fondant Chocolat', 'Cœur coulant au chocolat noir', 3000.00, 2700.00, '69f31d4d6737f_1777540429.jpeg', 5, 1, 0, 15, 0.00, 0, '2026-04-29 07:32:25', '2026-04-30 09:15:42'),
(16, 'Crème Brûlée', 'Vanille de Madagascar', 2200.00, NULL, 'creme-brulee.jpg', 5, 1, 0, 10, 0.00, 0, '2026-04-29 07:32:25', '2026-04-29 07:32:25'),
(17, 'Jus de Bissap', 'Jus d\'hibiscus frais maison', 1000.00, NULL, 'bissap.jpg', 6, 1, 1, 5, 0.00, 0, '2026-04-29 07:32:25', '2026-04-29 07:32:25'),
(18, 'Jus de Gingembre', 'Gingembre frais, citron, miel', 1000.00, NULL, 'gingembre.jpg', 6, 1, 0, 5, 0.00, 0, '2026-04-29 07:32:25', '2026-04-29 07:32:25'),
(19, 'Smoothie Mangue', 'Mangue fraîche, yaourt, miel', 1500.00, NULL, 'smoothie-mangue.jpg', 6, 1, 0, 5, 0.00, 0, '2026-04-29 07:32:25', '2026-04-29 07:32:25'),
(20, 'Coca-Cola', 'Coca-Cola 33cl', 800.00, NULL, '69f32158c371b_1777541464.jpeg', 6, 1, 0, 4, 0.00, 0, '2026-04-29 07:32:25', '2026-04-30 09:31:04'),
(21, 'Attiéké Poisson', 'Attiéké, poisson frit, sauce piment, aloco', 4500.00, NULL, '69f3220716332_1777541639.jpeg', 7, 1, 1, 40, 0.00, 0, '2026-04-29 07:32:25', '2026-04-30 09:33:59'),
(22, 'Riz Sauce Graine', 'Riz parfumé, sauce graine de palme, viande', 4000.00, NULL, 'riz-graine.jpg', 7, 1, 0, 45, 0.00, 0, '2026-04-29 07:32:25', '2026-04-29 07:32:25'),
(23, 'Alloco Plantain', 'Banane plantain frite, sauce piment, oeuf', 2000.00, NULL, '69f32236b4784_1777541686.jpeg', 7, 1, 1, 15, 0.00, 0, '2026-04-29 07:32:25', '2026-04-30 09:34:46'),
(24, 'Foutou Sauce Arachide', 'Foutou banane, sauce arachide, viande', 4500.00, NULL, '69f3224f223be_1777541711.jpeg', 7, 1, 0, 50, 0.00, 0, '2026-04-29 07:32:25', '2026-04-30 09:35:11'),
(25, 'Brochettes Bœuf', '4 brochettes de bœuf marinées, riz sauté', 5500.00, 5000.00, 'brochettes-boeuf.jpg', 8, 1, 1, 30, 0.00, 0, '2026-04-29 07:32:25', '2026-04-29 07:32:25'),
(26, 'Côtelettes d\'Agneau', 'Côtelettes grillées, légumes rôtis', 7000.00, NULL, 'cotelettes.jpg', 8, 1, 0, 35, 0.00, 0, '2026-04-29 07:32:25', '2026-04-29 07:32:25'),
(27, 'Poisson frit', 'Poisson entier frit, sauce tomate, igname bouillie,aloco', 6000.00, NULL, '69f32313e94b1_1777541907.jpeg', 8, 1, 1, 40, 0.00, 0, '2026-04-29 07:32:25', '2026-04-30 09:38:27');

-- --------------------------------------------------------

--
-- Structure de la table `reservations`
--

CREATE TABLE `reservations` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NULL,
  `nom_client` varchar(150) NOT NULL,
  `telephone` varchar(20) NOT NULL,
  `email` varchar(255) DEFAULT NULL,
  `date_reservation` date NOT NULL,
  `heure_reservation` time NOT NULL,
  `nombre_personnes` int(11) NOT NULL,
  `table_numero` int(11) DEFAULT NULL,
  `statut` enum('en_attente','confirmee','annulee','terminee') DEFAULT 'en_attente',
  `message` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Structure de la table `reviews`
--

CREATE TABLE `reviews` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `note` int(11) NOT NULL CHECK (`note` between 1 and 5),
  `commentaire` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `nom` varchar(100) NOT NULL,
  `prenom` varchar(100) NOT NULL,
  `email` varchar(255) NOT NULL,
  `telephone` varchar(20) DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `photo` varchar(255) DEFAULT 'default.png',
  `adresse` text DEFAULT NULL,
  `role` enum('user','admin') DEFAULT 'user',
  `statut` enum('actif','inactif') DEFAULT 'actif',
  `reset_token` varchar(255) DEFAULT NULL,
  `reset_expires` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Déchargement des données de la table `users`
--

INSERT INTO `users` (`id`, `nom`, `prenom`, `email`, `telephone`, `password`, `photo`, `adresse`, `role`, `statut`, `reset_token`, `reset_expires`, `created_at`, `updated_at`) VALUES
(1, 'Admin', 'Holy Saveur', 'admin@holysaveur.com', NULL, '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'default.png', NULL, 'admin', 'actif', NULL, NULL, '2026-04-29 07:32:25', '2026-04-29 07:32:25'),
(2, 'Dupont', 'Jean', 'jean@test.com', '+225 07 00 00 01', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'default.png', '123 Rue de la Paix, Abidjan', 'user', 'actif', NULL, NULL, '2026-04-29 07:32:25', '2026-04-29 07:32:25'),
(3, 'Martin', 'Sophie', 'sophie@test.com', '+225 07 00 00 02', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'default.png', '45 Avenue Houphouët, Abidjan', 'user', 'actif', NULL, NULL, '2026-04-29 07:32:25', '2026-04-29 07:32:25');

--
-- Index pour les tables déchargées
--

--
-- Index pour la table `carts`
--
ALTER TABLE `carts`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`);

--
-- Index pour la table `cart_items`
--
ALTER TABLE `cart_items`
  ADD PRIMARY KEY (`id`),
  ADD KEY `product_id` (`product_id`),
  ADD KEY `idx_cart_items_cart` (`cart_id`);

--
-- Index pour la table `categories`
--
ALTER TABLE `categories`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `favorites`
--
ALTER TABLE `favorites`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_favorite` (`user_id`,`product_id`),
  ADD KEY `product_id` (`product_id`);

--
-- Index pour la table `notifications`
--
ALTER TABLE `notifications`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_notifications_user` (`user_id`),
  ADD KEY `idx_notifications_lue` (`lue`);

--
-- Index pour la table `orders`
--
ALTER TABLE `orders`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `numero_commande` (`numero_commande`),
  ADD KEY `idx_orders_user` (`user_id`),
  ADD KEY `idx_orders_statut` (`statut`);

--
-- Index pour la table `order_items`
--
ALTER TABLE `order_items`
  ADD PRIMARY KEY (`id`),
  ADD KEY `order_id` (`order_id`),
  ADD KEY `product_id` (`product_id`);

--
-- Index pour la table `products`
--
ALTER TABLE `products`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_products_category` (`category_id`);

--
-- Index pour la table `reservations`
--
ALTER TABLE `reservations`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_reservations_user` (`user_id`),
  ADD KEY `idx_reservations_date` (`date_reservation`);

--
-- Index pour la table `reviews`
--
ALTER TABLE `reviews`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`),
  ADD KEY `product_id` (`product_id`);

--
-- Index pour la table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`);

--
-- AUTO_INCREMENT pour les tables déchargées
--

--
-- AUTO_INCREMENT pour la table `carts`
--
ALTER TABLE `carts`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `cart_items`
--
ALTER TABLE `cart_items`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `categories`
--
ALTER TABLE `categories`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT pour la table `favorites`
--
ALTER TABLE `favorites`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `notifications`
--
ALTER TABLE `notifications`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT pour la table `orders`
--
ALTER TABLE `orders`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `order_items`
--
ALTER TABLE `order_items`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `products`
--
ALTER TABLE `products`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=28;

--
-- AUTO_INCREMENT pour la table `reservations`
--
ALTER TABLE `reservations`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `reviews`
--
ALTER TABLE `reviews`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- Contraintes pour les tables déchargées
--

--
-- Contraintes pour la table `carts`
--
ALTER TABLE `carts`
  ADD CONSTRAINT `carts_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Contraintes pour la table `cart_items`
--
ALTER TABLE `cart_items`
  ADD CONSTRAINT `cart_items_ibfk_1` FOREIGN KEY (`cart_id`) REFERENCES `carts` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `cart_items_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE;

--
-- Contraintes pour la table `favorites`
--
ALTER TABLE `favorites`
  ADD CONSTRAINT `favorites_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `favorites_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE;

--
-- Contraintes pour la table `notifications`
--
ALTER TABLE `notifications`
  ADD CONSTRAINT `notifications_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Contraintes pour la table `orders`
--
ALTER TABLE `orders`
  ADD CONSTRAINT `orders_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Contraintes pour la table `order_items`
--
ALTER TABLE `order_items`
  ADD CONSTRAINT `order_items_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `order_items_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE;

--
-- Contraintes pour la table `products`
--
ALTER TABLE `products`
  ADD CONSTRAINT `products_ibfk_1` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE CASCADE;

--
-- Contraintes pour la table `reservations`
--
ALTER TABLE `reservations`
  ADD CONSTRAINT `reservations_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Contraintes pour la table `reviews`
--
ALTER TABLE `reviews`
  ADD CONSTRAINT `reviews_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `reviews_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
