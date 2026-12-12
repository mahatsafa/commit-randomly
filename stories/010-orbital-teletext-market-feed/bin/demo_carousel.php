<?php

require_once __DIR__ . '/../src/TeletextPacketParser.php';
require_once __DIR__ . '/../src/TeletextCarouselWorker.php';
require_once __DIR__ . '/../src/MosaicRenderer.php';

// Generate a fake binary stream with 6 pages (100-105) with synthetic demo data
function makeCarouselPacketStream(): string
{
    $stream = '';
    for ($page = 100; $page <= 105; $page++) {
        $stream .= chr($page);
        for ($i = 0; $i < TeletextPacketParser::PAGE_ROWS; $i++) {
            for ($j = 0; $j < TeletextPacketParser::PAGE_COLS; $j++) {
                $char = 32; // space
                // Title on row 2
                if ($i === 2 && $j > 3 && $j < 34) {
                    $titles = [
                        100 => "WHEAT PRICES",
                        101 => "PLATINUM AUCTION",
                        102 => "WATER CREDITS",
                        103 => "OXYGEN PREMIUMS",
                        104 => "SOLAR POWER RATES",
                        105 => "METAL FUTURES"
                    ];
                    $t = $titles[$page] ?? ("PAGE $page");
                    if ($j - 4 < strlen($t)) {
                        $char = ord($t[$j - 4]);
                    }
                }
                // Demo: decorative border
                if ($i === 0 || $i === TeletextPacketParser::PAGE_ROWS - 1
                    || $j === 0 || $j === TeletextPacketParser::PAGE_COLS - 1) {
                    $char = 0x23; // '#'
                }
                // Fake random "price ticker" in row 12
                if ($i === 12 && $j > 6 && $j < 33) {
                    $label = sprintf("ORB %d: %5.2f", $page, 100 + 3.14 * $page + ($j % 7));
                    if ($j - 7 < strlen($label)) {
                        $char = ord($label[$j - 7]);
                    }
                }
                // Odd parity, 7 bits data, 1 bit parity on MSB
                $parity = (substr_count(decbin($char), '1') % 2) === 0 ? 0x80 : 0x00;
                $byte = $char | $parity;
                $stream .= chr($byte);
            }
        }
    }
    return $stream;
}

function runCarouselDemo(): void
{
    $stream = makeCarouselPacketStream();
    $pages = TeletextPacketParser::unpackPages($stream);
    $pageOrder = [100, 101, 102, 103, 104, 105];
    $interval = 3; // seconds

    $worker = new TeletextCarouselWorker($pages, $pageOrder, $interval);
    echo "Orbital Teletext Carousel Demo (Ctrl-C to quit)\n";
    $worker->run();
}

runCarouselDemo();
