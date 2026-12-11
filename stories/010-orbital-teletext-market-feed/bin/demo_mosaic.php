<?php

require_once __DIR__ . '/../src/MosaicRenderer.php';

// Create a fake 40x24 matrix with color and mosaic patterns.
function buildDemoMatrix(): array
{
    $rows = 24;
    $cols = 40;
    $matrix = [];

    for ($y = 0; $y < $rows; $y++) {
        $matrix[$y] = [];
        for ($x = 0; $x < $cols; $x++) {
            if ($y >= 2 && $y < 8 && $x >= 2 && $x < 14) {
                // Draw a colored checker mosaic block
                $bits = (($x + $y) % 2 == 0) ? 0x2F : 0x15;
                $color = ($x - 2) % 7 + 1; // cycle colors
                $matrix[$y][$x] = [
                    'code' => $bits,
                    'attr' => [
                        'type' => 'mosaic',
                        'color_index' => $color
                    ]
                ];
            } elseif ($y === 12 && $x > 8 && $x < 31) {
                // Write "ORBITAL TELE" with different colors
                $text = "ORBITAL TELETEXT MARKET FEED";
                $ch = ($x - 9 < strlen($text)) ? ord($text[$x - 9]) : 32;
                $matrix[$y][$x] = [
                    'code' => $ch,
                    'attr' => [
                        'color_index' => 6
                    ]
                ];
            } else {
                // Blank cell
                $matrix[$y][$x] = [
                    'code' => 32, // space
                    'attr' => []
                ];
            }
        }
    }
    return $matrix;
}

function runMosaicDemo(): void
{
    echo "Orbital Teletext Mosaic Demo\n";
    echo "----------------------------\n";
    $matrix = buildDemoMatrix();
    $ansi = MosaicRenderer::render($matrix);
    echo $ansi;
}

runMosaicDemo();
