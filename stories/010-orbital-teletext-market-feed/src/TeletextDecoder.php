<?php

class TeletextDecoder
{
    const CONTROL_CODE_MIN = 0x00;
    const CONTROL_CODE_MAX = 0x1F;

    public static function hasValidParity(int $byte): bool
    {
        $dataBits = $byte & 0x7F;
        $parityBit = ($byte & 0x80) >> 7;
        $onesCount = substr_count(decbin($dataBits), '1');
        return (($onesCount + $parityBit) % 2) === 1;
    }

    public static function stripParity(int $byte): int
    {
        return $byte & 0x7F;
    }

    public static function isControlCode(int $byte): bool
    {
        $val = self::stripParity($byte);
        return ($val >= self::CONTROL_CODE_MIN && $val <= self::CONTROL_CODE_MAX);
    }

    public static function parseAttribute(int $byte): ?array
    {
        if (!self::isControlCode($byte)) {
            return null;
        }

        $val = self::stripParity($byte);

        if ($val >= 0x00 && $val <= 0x07) {
            return [
                'type' => 'color',
                'color_index' => $val,
            ];
        }

        switch ($val) {
            case 0x08:
                return ['type' => 'flash_on'];
            case 0x09:
                return ['type' => 'flash_off'];
            case 0x0C:
                return ['type' => 'normal_size'];
            case 0x0D:
                return ['type' => 'double_height'];
            case 0x11:
                return ['type' => 'start_mosaic'];
            case 0x12:
                return ['type' => 'end_mosaic'];
            default:
                return ['type' => 'unknown_control', 'code' => $val];
        }
    }
}
