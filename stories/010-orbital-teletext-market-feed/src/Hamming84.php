<?php

/**
 * Hamming (8,4) encoder/decoder.
 * Encodes a 4-bit nibble into 8 bits (4 data, 4 parity).
 * Detects and corrects any single-bit error.
 */
class Hamming84
{
    /**
     * Encodes a 4-bit nibble into a Hamming(8,4) byte.
     * @param int $nibble 0..15
     * @return int 8-bit encoded byte
     */
    public static function encodeNibble(int $nibble): int
    {
        $d = [
            ($nibble >> 3) & 1, // d3
            ($nibble >> 2) & 1, // d2
            ($nibble >> 1) & 1, // d1
            ($nibble >> 0) & 1, // d0
        ];

        // Parity bits (P0 is overall parity)
        $p1 = $d[0] ^ $d[1] ^ $d[3];
        $p2 = $d[0] ^ $d[2] ^ $d[3];
        $p3 = $d[1] ^ $d[2] ^ $d[3];
        $p0 = $p1 ^ $p2 ^ $d[0] ^ $p3 ^ $d[1] ^ $d[2] ^ $d[3]; // overall parity

        // Assemble: p0 p1 d3 p2 d2 d1 d0 p3 (MSB..LSB)
        $byte =
            ($p0 << 7) |
            ($p1 << 6) |
            ($d[0] << 5) |
            ($p2 << 4) |
            ($d[1] << 3) |
            ($d[2] << 2) |
            ($d[3] << 1) |
            ($p3 << 0);

        return $byte;
    }

    /**
     * Decodes a Hamming(8,4) byte, correcting a single-bit error if present.
     * @param int $byte 0..255
     * @return array [int $nibble, bool $corrected, bool $uncorrectable]
     */
    public static function decodeByte(int $byte): array
    {
        // Extract bits: p0 p1 d3 p2 d2 d1 d0 p3
        $b = [];
        for ($i = 7; $i >= 0; $i--) {
            $b[7 - $i] = ($byte >> $i) & 1;
        }
        // Map to named bits
        $p0 = $b[0]; // MSB
        $p1 = $b[1];
        $d3 = $b[2];
        $p2 = $b[3];
        $d2 = $b[4];
        $d1 = $b[5];
        $d0 = $b[6];
        $p3 = $b[7];

        // Syndrome bits
        $s1 = $p1 ^ $d3 ^ $d2 ^ $d0;
        $s2 = $p2 ^ $d3 ^ $d1 ^ $d0;
        $s3 = $p3 ^ $d2 ^ $d1 ^ $d0;

        $syndrome = ($s1 << 2) | ($s2 << 1) | ($s3 << 0);

        // Overall parity check
        $calc_p0 = $p1 ^ $p2 ^ $d3 ^ $p3 ^ $d2 ^ $d1 ^ $d0;
        $overall_parity_error = $calc_p0 ^ $p0;

        $corrected = false;
        $uncorrectable = false;
        $bits = [$p0, $p1, $d3, $p2, $d2, $d1, $d0, $p3];

        if ($syndrome === 0 && !$overall_parity_error) {
            // No error
        } elseif ($syndrome !== 0 && !$overall_parity_error) {
            // Double-error: uncorrectable
            $uncorrectable = true;
        } elseif ($syndrome !== 0 && $overall_parity_error) {
            // Single-bit error: correct
            $idx = $syndrome; // 1..7 (bits 1-7), 0 is overall parity
            if ($idx >= 1 && $idx <= 7) {
                $bits[$idx] ^= 1;
                $corrected = true;
            } elseif ($idx === 0) {
                $bits[0] ^= 1; // overall parity error
                $corrected = true;
            } else {
                $uncorrectable = true;
            }
        } elseif ($syndrome === 0 && $overall_parity_error) {
            // Error in overall parity bit
            $bits[0] ^= 1;
            $corrected = true;
        }

        // Reconstruct nibble
        $nibble = ($bits[2] << 3) | ($bits[4] << 2) | ($bits[5] << 1) | ($bits[6]);
        return [$nibble, $corrected, $uncorrectable];
    }
}
