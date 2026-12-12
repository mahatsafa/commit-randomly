<?php

require_once __DIR__ . '/../src/TeletextDecoder.php';

function runDemo(): void
{
    $sampleStream = [
        0x81, // Red text (odd parity ok)
        0x41, // 'A' with even parity (should fail parity check)
        0x8D, // Double height control code (odd parity ok)
        0x23  // '#' character (odd parity ok)
    ];

    echo "Orbital Teletext Stream Decoder Demo\n";
    echo "-----------------------------------\n";

    foreach ($sampleStream as $index => $byte) {
        $hex = sprintf("0x%02X", $byte);
        $validParity = TeletextDecoder::hasValidParity($byte);

        if (!$validParity) {
            echo "Byte {$index} [{$hex}]: Parity Error Detected\n";
            continue;
        }

        $cleanByte = TeletextDecoder::stripParity($byte);

        if (TeletextDecoder::isControlCode($byte)) {
            $attr = TeletextDecoder::parseAttribute($byte);
            echo "Byte {$index} [{$hex}]: Control Code -> " . json_encode($attr) . "\n";
        } else {
            $char = chr($cleanByte);
            echo "Byte {$index} [{$hex}]: Displayable Character -> '{$char}'\n";
        }
    }
}

runDemo();
