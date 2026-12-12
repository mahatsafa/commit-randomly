<?php

require_once __DIR__ . '/TeletextPacketParser.php';
require_once __DIR__ . '/MosaicRenderer.php';

/**
 * Background worker for automated teletext page carousel.
 * Cycles through given page numbers, rendering them in terminal.
 */
class TeletextCarouselWorker
{
    /** @var array<int, array> */
    private array $pages;
    /** @var int[] */
    private array $pageOrder;
    /** @var int seconds between page switches */
    private int $interval;

    /**
     * @param array $pages [page_no => [[cell,...],...]]
     * @param int[] $pageOrder
     * @param int $interval
     */
    public function __construct(array $pages, array $pageOrder, int $interval = 3)
    {
        $this->pages = $pages;
        $this->pageOrder = $pageOrder;
        $this->interval = $interval;
    }

    /**
     * Run the carousel loop. Ctrl-C to exit.
     */
    public function run(): void
    {
        $pageCount = count($this->pageOrder);
        $idx = 0;
        while (true) {
            $pageNo = $this->pageOrder[$idx % $pageCount];
            if (!isset($this->pages[$pageNo])) {
                // Skip missing pages
                $idx++;
                continue;
            }
            $matrix = $this->pages[$pageNo];
            $this->clearScreen();
            $this->renderHeader($pageNo);
            echo MosaicRenderer::render($matrix);
            $idx++;
            sleep($this->interval);
        }
    }

    private function clearScreen(): void
    {
        echo "\033[2J\033[H";
    }

    private function renderHeader(int $pageNo): void
    {
        $time = date('H:i:s');
        echo "\033[1mOrbital Teletext Market Feed | PAGE $pageNo | $time\033[0m\n";
        echo str_repeat("-", 50) . "\n";
    }
}
