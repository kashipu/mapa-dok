<?php
/**
 * WordPress Configuration
 */

// ** Database settings ** //
define('DB_NAME', getenv('WORDPRESS_DB_NAME'));
define('DB_USER', getenv('WORDPRESS_DB_USER'));
define('DB_PASSWORD', getenv('WORDPRESS_DB_PASSWORD'));
define('DB_HOST', getenv('WORDPRESS_DB_HOST'));
define('DB_CHARSET', 'utf8mb4');
define('DB_COLLATE', '');

// ** Table prefix ** //
$table_prefix = getenv('WORDPRESS_TABLE_PREFIX') ?: 'wp_';

// ** Security Keys - Genera en https://api.wordpress.org/secret-key/1.1/salt/ ** //
define('AUTH_KEY',         'icbg##dM7.)X,w8TV/s!CFCdQbj+*L]gN]xk`|FJxeh8e#Z72=-)q+` ioa|Y5~}');
define('SECURE_AUTH_KEY',  '_/s24pG3kYt4=$&D@@+*KGWl>0RynS,d=t?x<xGR21K-_`&5>WWt-kY~qj,1&laf');
define('LOGGED_IN_KEY',    '_t|9qh6~;7>YY/^h.L>L&TyJl](t(D?3H122|4JAkZ%&rOnV>8@#,dQ!,(#.^x}L');
define('NONCE_KEY',        '-U)(V}r-Yv(?Z-WzAH%5ax+3`ylga1Qr`7%VU>1KoIQqeR`kx-MJW;BjljjKt+|~');
define('AUTH_SALT',        '7.C}<rf^[+rhi,|#fs|u5>2p7QUBC%qT*;[k+]rW;:A0g2v<;p(o<+zHsA t3Ro;');
define('SECURE_AUTH_SALT', ')f+?TNo`W1}gzHC3)$1Xj4mUx6>]izjtBK<R)?miEt6yB!w-t*lb2Hgo{`EeY(Hn');
define('LOGGED_IN_SALT',   'vj{(tUeKk`ZcI)~Lz+6|1np,nR/X2V1;{eS(s32xW} _/Ne|)RMqUQ[a<$_bbux4');
define('NONCE_SALT',       'ANHmq-_vMu%Fz/[7bCScy 6{4 Qs8;G%XK1NZ:nnD,fd|}CEy6MYwJE)1s$P-Ub_');

// ** Debug settings ** //
$env = getenv('WP_ENV') ?: 'production';
define('WP_DEBUG', $env === 'development');
define('WP_DEBUG_LOG', $env === 'development');
define('WP_DEBUG_DISPLAY', false);
define('SCRIPT_DEBUG', $env === 'development');

/* That's all, stop editing! Happy publishing. */

/** Absolute path to the WordPress directory. */
if (!defined('ABSPATH')) {
    define('ABSPATH', __DIR__ . '/');
}

/** Sets up WordPress vars and included files. */
require_once ABSPATH . 'wp-settings.php';