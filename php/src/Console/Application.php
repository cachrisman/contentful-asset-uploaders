<?php

declare(strict_types=1);

namespace Contentful\Uploader\Console;

use Contentful\Uploader\Console\Command\UploadCommand;
use Symfony\Component\Console\Application as SymfonyApplication;

class Application extends SymfonyApplication
{
    public function __construct()
    {
        parent::__construct('Contentful Uploader', '1.0.0');
        $this->add(new UploadCommand());
    }
}
