<?php
// Functional tests: call into every extension instead of trusting php -m.
declare(strict_types=1);

error_reporting(E_ALL);
set_error_handler(function (int $no, string $msg, string $file, int $line): bool {
    if ($no === E_DEPRECATED) { // e.g. mb_ereg() since 8.6
        return true;
    }
    throw new ErrorException($msg, 0, $no, $file, $line);
});

function same(mixed $expected, mixed $actual): void
{
    if ($expected !== $actual) {
        throw new RuntimeException('expected ' . var_export($expected, true) . ', got ' . var_export($actual, true));
    }
}

function db(string $dsn, string $user): void
{
    for ($try = 1; ; $try++) {
        try {
            $pdo = new PDO($dsn, $user, 'test', [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]);
            break;
        } catch (PDOException $e) { // the server may still be starting
            if ($try === 60) {
                throw $e;
            }
            sleep(1);
        }
    }
    $pdo->exec('CREATE TABLE t (v VARCHAR(50))');
    $pdo->prepare('INSERT INTO t VALUES (?)')->execute(['žluťoučký']);
    same('žluťoučký', $pdo->query('SELECT v FROM t')->fetchColumn());
}

$image = function (string $save, string $load): void {
    $im = imagecreatetruecolor(20, 20);
    imagefill($im, 0, 0, imagecolorallocate($im, 255, 0, 0));
    $file = tempnam('/tmp', 'gd');
    same(true, $save($im, $file));
    $rgb = imagecolorsforindex($copy = $load($file), imagecolorat($copy, 10, 10));
    same(true, $rgb['red'] > 240 && $rgb['green'] < 15);
};

$tests = [
    'version' => fn () => same(getenv('PHP_EXPECTED'), PHP_MAJOR_VERSION . '.' . PHP_MINOR_VERSION),
    'extensions loaded' => fn () => same([], array_values(array_filter([
        'bcmath', 'calendar', 'ctype', 'curl', 'date', 'dom', 'fileinfo', 'filter', 'gd', 'hash', 'iconv', 'intl',
        'json', 'libxml', 'mbstring', 'mysqlnd', 'openssl', 'pcre', 'PDO', 'pdo_mysql', 'pdo_pgsql', 'pdo_sqlite',
        'Phar', 'posix', 'random', 'readline', 'Reflection', 'session', 'SimpleXML', 'soap', 'sockets', 'sodium',
        'SPL', 'sqlite3', 'standard', 'sysvsem', 'tokenizer', 'xml', 'xmlreader', 'xmlwriter', 'Zend OPcache', 'zip', 'zlib',
    ], fn ($e) => !extension_loaded($e)))),
    'no xdebug' => fn () => same(false, extension_loaded('xdebug')),
    'bcmath' => fn () => same('0.3333333333', bcdiv('1', '3', 10)),
    'calendar' => fn () => same('2026-04-05', date('Y-m-d', mktime(0, 0, 0, 3, 21 + easter_days(2026), 2026))),
    'gd png' => fn () => $image('imagepng', 'imagecreatefrompng'),
    'gd jpeg' => fn () => $image('imagejpeg', 'imagecreatefromjpeg'),
    'gd webp' => fn () => $image('imagewebp', 'imagecreatefromwebp'),
    'gd freetype' => fn () => same(true, gd_info()['FreeType Support'] && function_exists('imagettftext')),
    'iconv translit' => fn () => same("zlutouck'y kun", iconv('UTF-8', 'ASCII//TRANSLIT', 'žluťoučký kůň')),
    'iconv ignore' => fn () => same('ab', iconv('UTF-8', 'ASCII//IGNORE', 'ažb')),
    'iconv encodings' => function (): void {
        foreach (['CP1250', 'CP852', 'ISO-8859-2', 'MacCentralEurope'] as $e) {
            same('žluťý', iconv($e, 'UTF-8', iconv('UTF-8', $e, 'žluťý')));
        }
        same('é', iconv('CP437', 'UTF-8', "\x82"));
    },
    'intl date' => fn () => same('1. ledna 1970', (new IntlDateFormatter('cs_CZ', IntlDateFormatter::LONG, IntlDateFormatter::NONE, 'UTC'))->format(0)),
    'intl collator' => function (): void {
        $a = ['ch', 'h', 'c', 'č', 'i'];
        (new Collator('cs_CZ'))->sort($a);
        same(['c', 'č', 'h', 'ch', 'i'], $a);
    },
    'intl number' => fn () => same('1 234,50', str_replace("\u{a0}", ' ', (new NumberFormatter('cs_CZ', NumberFormatter::PATTERN_DECIMAL, '#,##0.00'))->format(1234.5))),
    'intl normalizer' => fn () => same("z\u{30c}", Normalizer::normalize('ž', Normalizer::FORM_D)),
    'intl transliterator' => fn () => same('zlutoucky', transliterator_transliterate('Any-Latin; Latin-ASCII', 'žluťoučký')),
    'mbstring' => fn () => same('ŽLUŤ', mb_strtoupper('žluť')),
    'mbstring regex' => fn () => same(1, (int) mb_ereg('^ž.+ť$', 'žluť')),
    'pdo_mysql' => fn () => db('mysql:host=' . getenv('MYSQL_HOST') . ';dbname=test;charset=utf8mb4', 'root'),
    'pdo_pgsql' => fn () => db('pgsql:host=' . getenv('PGSQL_HOST') . ';dbname=postgres', 'postgres'),
    'pdo_sqlite' => fn () => same('1', (string) (new PDO('sqlite::memory:'))->query('SELECT 1')->fetchColumn()),
    'soap' => function (): void {
        $server = new SoapServer(null, ['uri' => 'urn:t']);
        $server->setObject(new class { public function add(int $a, int $b): int { return $a + $b; } });
        $client = new class(null, ['location' => 'x', 'uri' => 'urn:t']) extends SoapClient {
            public SoapServer $server;
            public function __doRequest(string $request, string $location, string $action, int $version, bool $oneWay = false, ?string $uriParserClass = null): ?string
            {
                ob_start();
                $this->server->handle($request);
                return ob_get_clean();
            }
        };
        $client->server = $server;
        same(5, $client->__soapCall('add', [2, 3]));
    },
    'sockets' => function (): void {
        same(true, socket_create_pair(AF_UNIX, SOCK_STREAM, 0, $pair));
        socket_write($pair[0], 'hi');
        same('hi', socket_read($pair[1], 2));
    },
    'sysvsem' => function (): void {
        $s = sem_get(ftok(__FILE__, 't'));
        same(true, sem_acquire($s) && sem_release($s) && sem_remove($s));
    },
    'zip' => function (): void {
        $z = new ZipArchive();
        same(true, $z->open('/tmp/t.zip', ZipArchive::CREATE));
        $z->addFromString('a.txt', 'hello');
        $z->close();
        same('hello', file_get_contents('zip:///tmp/t.zip#a.txt'));
    },
    'zlib' => fn () => same('hello', gzdecode(gzencode('hello'))),
    'openssl' => fn () => same('x', openssl_decrypt(openssl_encrypt('x', 'aes-256-cbc', str_repeat('k', 32), 0, str_repeat('i', 16)), 'aes-256-cbc', str_repeat('k', 32), 0, str_repeat('i', 16))),
    'sodium' => fn () => same(true, sodium_crypto_pwhash_str_verify(sodium_crypto_pwhash_str('p', 1, 8192), 'p')),
    'argon2' => fn () => same(true, password_verify('p', password_hash('p', PASSWORD_ARGON2ID))),
    'xml' => fn () => same('1', (string) simplexml_load_string('<a><b>1</b></a>')->b),
    'dom' => function (): void {
        $d = new DOMDocument();
        $d->loadHTML('<p>hi</p>');
        same('hi', (new DOMXPath($d))->evaluate('string(//p)'));
    },
    'curl https' => function (): void {
        $c = curl_init('https://repo.packagist.org/packages.json');
        curl_setopt_array($c, [CURLOPT_RETURNTRANSFER => true, CURLOPT_TIMEOUT => 30]);
        same(true, is_string(curl_exec($c)));
        same(200, curl_getinfo($c, CURLINFO_RESPONSE_CODE));
    },
    'fileinfo' => fn () => same('text/x-php', mime_content_type(__FILE__)),
    'opcache' => function (): void {
        $out = shell_exec('php -d opcache.enable_cli=1 -r "echo (int) opcache_get_status()[\'opcache_enabled\'];"');
        same('1', $out);
    },
];

$failed = 0;
foreach ($tests as $name => $test) {
    try {
        $test();
        fwrite(STDOUT, "ok   $name\n"); // not echo: SoapServer needs unsent headers
    } catch (Throwable $e) {
        $failed++;
        fwrite(STDOUT, "FAIL $name: {$e->getMessage()}\n");
    }
}
echo count($tests) - $failed, '/', count($tests), " passed\n";
exit($failed ? 1 : 0);
