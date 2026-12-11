<?php

require_once __DIR__ . '/TeletextDecoder.php';

class MosaicRenderer
{
    // ANSI color codes for teletext palette: black, red, green, yellow, blue, magenta, cyan, white
    private static array $ansiColors = [
        30, // Black
        31, // Red
        32, // Green
        33, // Yellow
        34, // Blue
        35, // Magenta
        36, // Cyan
        37, // White
    ];

    // Mosaic bit order: TL, TM, TR, BL, BM, BR (top/bottom, left/mid/right)
    // Unicode block chars for 2x3 grid: use Braille pattern dots-1..6 (0x2800)
    private static function mosaicChar(int $bits): string
    {
        // bits: [TL, TM, TR, BL, BM, BR] -> Braille: dots 1,2,4, 3,5,6
        // Mapping: b5 b4 b3 b2 b1 b0 -> d1 d2 d4 d3 d5 d6
        // bits:   [5] [4] [3] [2] [1] [0]
        // braille: 1,2,4, 3,5,6 (dots)
        $braille =
            (($bits & 0x20) ? 0x01 : 0) | // TL -> dot 1
            (($bits & 0x10) ? 0x02 : 0) | // TM -> dot 2
            (($bits & 0x08) ? 0x08 : 0) | // TR -> dot 4
            (($bits & 0x04) ? 0x40 : 0) | // BL -> dot 7 (can't use, so use dot 3)
            (($bits & 0x02) ? 0x04 : 0) | // BM -> dot 3
            (($bits & 0x01) ? 0x10 : 0);  // BR -> dot 5
        // Note: shift BL to dot 3, BM to dot 5, BR to dot 6
        // Simplified: we can't display exact 2x3 in Unicode, but Braille is close.
        $braille =
            (($bits & 0x20) ? 0x01 : 0) | // TL -> dot 1
            (($bits & 0x10) ? 0x02 : 0) | // TM -> dot 2
            (($bits & 0x08) ? 0x08 : 0) | // TR -> dot 4
            (($bits & 0x04) ? 0x04 : 0) | // BL -> dot 3
            (($bits & 0x02) ? 0x10 : 0) | // BM -> dot 5
            (($bits & 0x01) ? 0x20 : 0);  // BR -> dot 6
        return mb_convert_encoding(pack('n', 0x2800 | $braille), 'UTF-8', 'UTF-16BE');
    }

    /**
     * Render a 40x24 teletext cell matrix to ANSI terminal output.
     * Each cell: ['code'=>int, 'attr'=>['color_index'=>int|null, ...]]
     * @param array $matrix 2D array [row][col] as above
     * @return string ANSI-encoded output
     */
    public static function render(array $matrix): string
    {
        $rows = count($matrix);
        $cols = $rows > 0 ? count($matrix[0]) : 0;
        $output = "";
        $currentColor = null;

        for ($y = 0; $y < $rows; $y++) {
            for ($x = 0; $x < $cols; $x++) {
                $cell = $matrix[$y][$x];
                $code = $cell['code'];
                $attr = $cell['attr'] ?? [];
                $colorIndex = $attr['color_index'] ?? null;

                // If color changes, emit ANSI
                if ($colorIndex !== null && $colorIndex !== $currentColor) {
                    $ansi = self::$ansiColors[$colorIndex % 8];
                    $output .= "\033[" . $ansi . "m";
                    $currentColor = $colorIndex;
                }

                // Is mosaic or char?
                if (isset($attr['type']) && $attr['type'] === 'mosaic' && is_int($code)) {
                    $output .= self::mosaicChar($code);
                } else {
                    // Render normal 7-bit ASCII
                    $output .= is_int($code) && $code >= 32 && $code <= 126
                        ? chr($code)
                        : ' ';
                }
            }
            $output .= "\033[0m\n";
            $currentColor = null;
        }
        return $output;
    }
}
