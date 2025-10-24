from click.testing import CliRunner

from contentful_uploader.cli import main


def test_cli_requires_dir_or_files():
    runner = CliRunner()
    result = runner.invoke(
        main,
        [
            '--space', 'space',
            '--env', 'env',
            '--token', 'token',
            '--files', 'a.txt,b.txt',
            '--dry-run'
        ]
    )
    assert result.exit_code == 0


def test_cli_missing_inputs():
    runner = CliRunner()
    result = runner.invoke(main, ['--space', 'space'])
    assert result.exit_code != 0
