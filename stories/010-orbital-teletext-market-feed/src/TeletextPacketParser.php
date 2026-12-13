<?php

require_once __DIR__ . '/TeletextDecoder.php';
require_once __DIR__ . '/Hamming84.php';

/**
 * Unpacks binary teletext page packets into a memory-mapped buffer.
 * If $useHamming is true, decodes/repairs the header using Hamming(8,4) ECC.
 */
class TeletextPacketParser
{
    // Each teletext memory page: 40 cols x 24 rows
    const PAGE_COLS = 40;
    const PAGE_ROWS = 24;
    const PAGE_SIZE = self::PAGE_COLS * self::PAGE_ROWS;

    /**
     * Unpacks binary teletext page packets into a memory-mapped buffer.
     * Format: [header_hi][header_lo][body (960B)]
     * Header is 2 bytes, each Hamming(8,4) encoded (page_no: 8 bits = 2 nibbles).
     * @param string $binaryStream
     * @param bool $useHamming
     * @return array [page_no => [[cell,...],...]]
     */
    public static function unpackPages(string $binaryStream, bool $useHamming = false): array
    {
        $pages = [];
        $pos = 0;
        $total = strlen($binaryStream);

        $headerBytes = $useHamming ? 2 : 1;
        $packetLen = $headerBytes + self::PAGE_SIZE;

        while ($pos + $packetLen <= $total) {
            if ($useHamming) {
                // Hamming(8,4) ECC: decode two bytes for 8-bit page_no
                $hi = ord($binaryStream[$pos]);
                $lo = ord($binaryStream[$pos + 1]);
                list($hi_nib, $hi_corr, $hi_uncorr) = Hamming84::decodeByte($hi);
                list($lo_nib, $lo_corr, $lo_uncorr) = Hamming84::decodeByte($lo);

                $pageNo = ($hi_nib << 4) | $lo_nib;
                $errorInfo = [
                    'corrected' => ($hi_corr || $lo_corr),
                    'uncorrectable' => ($hi_uncorr || $lo_uncorr),
                ];
                $cellData = substr($binaryStream, $pos + 2, self::PAGE_SIZE);
            } else {
                $pageNo = ord($binaryStream[$pos]);
                $errorInfo = [];
                $cellData = substr($binaryStream, $pos + 1, self::PAGE_SIZE);
            }

            $cells = [];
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
            // Could store $errorInfo per page if needed
            $pos += $packetLen;
        }
        return $pages;
    }

    /**
     * Utility: creates a hamming-encoded packet for a single page.
     * @param int $pageNo
     * @param string $body 960 bytes
     * @return string
     */
    public static function buildHammingPagePacket(int $pageNo, string $body): string
    {
        $hi = ($pageNo >> 4) & 0x0F;
        $lo = $pageNo & 0x0F;
        $hi_enc = Hamming84::encodeNibble($hi);
        $lo_enc = Hamming84::encodeNibble($lo);
        return chr($hi_enc) . chr($lo_enc) . $body;
    }
}
