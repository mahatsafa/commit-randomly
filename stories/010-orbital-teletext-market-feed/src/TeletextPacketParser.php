<?php

require_once __DIR__ . '/TeletextDecoder.php';

class TeletextPacketParser
{
    // Each teletext memory page: 40 cols x 24 rows
    const PAGE_COLS = 40;
    const PAGE_ROWS = 24;
    const PAGE_SIZE = self::PAGE_COLS * self::PAGE_ROWS;

    /**
     * Unpacks binary teletext page packets into a memory-mapped buffer.
     * Format: [page][packet][header][body]
     * Here, we expect a naive frame: 1B page_no, 960B cell bytes (40x24)
     * @param string $binaryStream
     * @return array [page_no => [[cell,...],...]]
     */
    public static function unpackPages(string $binaryStream): array
    {
        $pages = [];
        $pos = 0;
        $total = strlen($binaryStream);

        while ($pos + 1 + self::PAGE_SIZE <= $total) {
            $pageNo = ord($binaryStream[$pos]);
            $cells = [];
            $cellData = substr($binaryStream, $pos + 1, self::PAGE_SIZE);
            for ($y = 0; $y < self::PAGE_ROWS; $y++) {
                $cells[$y] = [];
                for ($x = 0; $x < self::PAGE_COLS; $x++) {
                    $cellByte = ord($cellData[$y * self::PAGE_COLS + $x]);
                    // Minimal: assume only display code, no attributes yet
                    $cells[$y][$x] = [
                        'code' => TeletextDecoder::stripParity($cellByte),
                        'attr' => []
                    ];
                }
            }
            $pages[$pageNo] = $cells;
            $pos += 1 + self::PAGE_SIZE;
        }
        return $pages;
    }
}
