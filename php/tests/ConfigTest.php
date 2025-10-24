<?php

declare(strict_types=1);

namespace Contentful\Uploader\Tests;

use Contentful\Uploader\Config;
use PHPUnit\Framework\TestCase;
use Symfony\Component\Console\Input\ArrayInput;

class ConfigTest extends TestCase
{
    public function testParsesOptions(): void
    {
        $input = new ArrayInput([
            '--space' => 'space',
            '--env' => 'env',
            '--token' => 'token',
            '--files' => 'a.txt,b.txt'
        ]);

        $config = Config::fromInput($input);
        $this->assertSame(['a.txt', 'b.txt'], $config->files);
    }
}
