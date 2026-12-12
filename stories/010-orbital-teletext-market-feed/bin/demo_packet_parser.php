<?php

require_once __DIR__ . '/../src/TeletextPacketParser.php';
require_once __DIR__ . '/../src/MosaicRenderer.php';

// Generate a fake binary stream with 2 teletext pages (pages 100, 101)
function makeDemoPacketStream(): string
{
    // Each page: 1 byte page_no + 960 bytes cell
    $stream = '';
    for ($page = 100; $page <= 101; $page++) {
        $stream .= chr($page);
        for ($i = 0; $i < TeletextPacketParser::PAGE_ROWS; $i++) {
            for ($j = 0; $j < TeletextPacketParser::PAGE_COLS; $j++) {
                $char = 32; // space
                // Put a title on row 2
                if ($i === 2 && $j > 5 && $j < 34 && $page === 100) {
                    $text = "ORBITAL TELETEXT PAGE " . $page;
                    $offset = $j - 6;
                    if ($offset < strlen($text)) {
                        $char = ord($text[$offset]);
                    }
                }
                // Demo: fill row 10 with codepoints
                if ($i === 10 && $page === 101) {
                    $char = 0x41 + ($j % 26); // 'A'..'Z'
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

function runPacketParserDemo(): void
{
    $stream = makeDemoPacketStream();
    $pages = TeletextPacketParser::unpackPages($stream);

    echo "Orbital Teletext Packet Parser Demo\n";
    echo "-----------------------------------\n";
    foreach ($pages as $pageNo => $matrix) {
        echo "Decoded Teletext Page $pageNo\n";
        echo "-----------------------------\n";
        $ansi = MosaicRenderer::render($matrix);
        echo $ansi;
    }
}

runPacketParserDemo();
