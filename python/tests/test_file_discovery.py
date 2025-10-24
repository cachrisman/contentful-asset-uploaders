from pathlib import Path

def test_discover_files(tmp_path):
    from contentful_uploader.file_discovery import discover_files

    nested = tmp_path / 'nested'
    hidden = tmp_path / '.hidden'
    nested.mkdir()
    hidden.mkdir()
    file_a = tmp_path / 'a.txt'
    file_b = nested / 'b.txt'
    file_hidden = hidden / 'secret.txt'
    file_a.write_text('a')
    file_b.write_text('b')
    file_hidden.write_text('secret')

    files = discover_files(str(tmp_path), [])
    assert file_a.resolve() in files
    assert file_b.resolve() in files
    assert file_hidden.resolve() not in files
