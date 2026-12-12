<?php

require_once __DIR__ . '/../src/TeletextPacketParser.php';
require_once __DIR__ . '/../src/MosaicRenderer.php';

// Generate a fake binary stream with 6 pages (100-105) for demo purposes
function makeInteractivePacketStream(): string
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

function promptPageNumber(): ?int
{
    echo "\nEnter 3-digit teletext page (100-105) or Q to quit: ";
    $input = '';
    // Set STDIN to non-blocking for responsive input
    stream_set_blocking(STDIN, false);
    $start = microtime(true);
    while (true) {
        $char = fgetc(STDIN);
        if ($char !== false) {
            if ($char === "\n" || $char === "\r") {
                break;
            }
            if (strtoupper($char) === 'Q') {
                echo "\n";
                return null;
            }
            if (ctype_digit($char) && strlen($input) < 3) {
                $input .= $char;
                echo $char;
            } elseif (ord($char) === 127 || ord($char) === 8) { // Backspace
                if (strlen($input) > 0) {
                    $input = substr($input, 0, -1);
                    echo "\033[D \033[D";
                }
            }
        }
        // Small CPU sleep
        usleep(10000);
        // Timeout if needed (optional), here no timeout
    }
    stream_set_blocking(STDIN, true);
    if ($input === '') {
        return promptPageNumber(); // blank, try again
    }
    return intval($input);
}

function clearScreen(): void
{
    echo "\033[2J\033[H";
}

function renderHeader(int $pageNo): void
{
    $time = date('H:i:s');
    echo "\033[1mOrbital Teletext Market Feed | PAGE $pageNo | $time\033[0m\n";
    echo str_repeat("-", 50) . "\n";
}

function runInteractiveTerminal(): void
{
    $stream = makeInteractivePacketStream();
    $pages = TeletextPacketParser::unpackPages($stream);
    $availablePages = array_keys($pages);

    // Terminal instructions
    clearScreen();
    echo "Orbital Teletext Interactive Terminal\n";
    echo "-------------------------------------\n";
    echo "Type Q to exit anytime.\n";

    $currentPage = $availablePages[0];

    while (true) {
        clearScreen();
        renderHeader($currentPage);
        if (isset($pages[$currentPage])) {
            $ansi = MosaicRenderer::render($pages[$currentPage]);
            echo $ansi;
        } else {
            echo "Page $currentPage not available.\n";
        }

        $input = promptPageNumber();
        if ($input === null) {
            echo "Goodbye.\n";
            break;
        }
        if (!in_array($input, $availablePages, true)) {
            echo "\nPage $input not found. Available: " . implode(", ", $availablePages) . "\n";
            usleep(1200000);
            continue;
        }
        $currentPage = $input;
    }
}

runInteractiveTerminal();
