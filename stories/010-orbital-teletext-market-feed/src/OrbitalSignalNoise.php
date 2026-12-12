<?php

/**
 * Simulates orbital signal noise by flipping random bits in a byte string.
 * Used to corrupt teletext packet headers for error correction demo.
 */
class OrbitalSignalNoise
{
    /**
     * Flip up to $bitsFlipped bits at random positions in $data.
     * @param string $data
     * @param int $bitsFlipped
     * @return string
     */
    public static function flipBits(string $data, int $bitsFlipped = 1): string
    {
        $len = strlen($data);
        if ($len === 0 || $bitsFlipped <= 0) return $data;

        $dataArr = array_map('ord', str_split($data));
        for ($i = 0; $i < $bitsFlipped; $i++) {
            $byteIdx = random_int(0, $len - 1);
            $bitIdx = random_int(0, 7);
            $dataArr[$byteIdx] ^= (1 << $bitIdx);
        }
        return implode('', array_map('chr', $dataArr));
    }
}
