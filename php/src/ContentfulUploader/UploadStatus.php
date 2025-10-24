<?php

declare(strict_types=1);

namespace ContentfulUploader;

enum UploadStatus: string
{
    case SUCCESS = 'success';
    case FAILED = 'failed';
    case SKIPPED = 'skipped';
}