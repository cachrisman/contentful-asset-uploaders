from pathlib import Path
from contentful_uploader.config import AppConfig
from contentful_uploader.uploader import run_uploader


def test_run_uploader_dry_run(tmp_path):
    file_path = tmp_path / 'asset.txt'
    file_path.write_text('hello')

    config = AppConfig(
        space_id='space',
        environment_id='env',
        token='token',
        directory=str(tmp_path),
        files=[],
        concurrency=2,
        dry_run=True,
        verbose=False,
        json=False,
        retries=1,
    )

    summary = run_uploader(config)
    assert summary['total'] == 1
    assert summary['failed'] == 0
