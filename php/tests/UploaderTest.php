<?php

declare(strict_types=1);

namespace Contentful\Uploader\Tests;

use Contentful\Uploader\Config;
use Contentful\Uploader\Uploader;
use PHPUnit\Framework\TestCase;
use Symfony\Component\Console\Output\BufferedOutput;

class UploaderTest extends TestCase
{
    public function testDryRun(): void
    {
        $dir = sys_get_temp_dir() . '/contentful-uploader-' . uniqid();
        mkdir($dir);
        file_put_contents($dir . '/file.txt', 'data');
        $hiddenDir = $dir . '/.hidden';
        mkdir($hiddenDir);
        file_put_contents($hiddenDir . '/secret.txt', 'secret');

        $config = new Config('space', 'env', 'token', $dir, [], 1, true, false, false, 1);
        $output = new BufferedOutput();
        $uploader = new Uploader($config);
        $summary = $uploader->run($output);

        $this->assertSame(1, $summary['total']);
        $this->assertSame(0, $summary['failed']);

        unlink($dir . '/file.txt');
        unlink($hiddenDir . '/secret.txt');
        rmdir($hiddenDir);
        rmdir($dir);
    }
}
