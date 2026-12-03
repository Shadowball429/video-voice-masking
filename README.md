# video-voice-masking

Demucsを使ってゲーム動画からボイスチャット音声を除去するツールです。
Composeプロジェクト・サービス・イメージ・コンテナの名称は `video-voice-masking` です。

## 実行環境のセットアップ

### メモリ設定（Demucs実行前に必須）

- `docker-compose.yml` で `video-voice-masking` サービスに `mem_limit: 12g` を設定済みです。
- Docker Desktop を利用している場合、アプリ全体のメモリ上限が低いとコンテナ内で `rc=-9`（OOM Kill）が発生します。
- Docker Desktop -> Settings -> Resources -> Memory を `8GB以上（推奨12GB）` に設定してください。
- Rancher Desktop の場合は、ホストで `rdctl set --virtual-machine.memory-in-gb 12` を実行します。設定反映時にバックエンドが再起動し、他のコンテナも一時停止します。
- `mem_limit` はコンテナの上限であり、Docker VM のメモリ割り当てを増やす設定ではありません。VM・他のコンテナの使用分も考慮してください。
- ホストで `docker info --format '{{.MemTotal}}'` を実行すると、Docker が利用できるメモリ量（バイト）を確認できます。

### 依存パッケージのビルド

- PyTorch と TorchAudio 2.2.2 に合わせ、対応する Python は 3.12 系に限定しています。
- `sphn` が内包する Opus のビルド設定と CMake 4 の非互換を避けるため、`pyproject.toml` のビルド依存を `cmake<4` に制限しています。
- PyTorch と TorchAudio は互換性のある `2.2.2` に揃えています。片方だけを更新すると共有ライブラリの読み込みに失敗する場合があります。
- Docker ビルドは `uv sync --locked` でロックファイルに従います。依存を変更したら、先にプロジェクトのルートで `uv lock` を実行して `uv.lock` も更新してください。

### 起動と処理

1. コンテナの起動

    ```bash
    docker-compose up -d --build
    ```

    起動後、コンテナは待機状態になります。以下の手順で `opt/input/*.mp4` を手動で処理します。

1. 作られたイメージの確認

    ```bash
    docker image ls
    ```

    docker-compose.ymlで設定された名称のイメージが生成されていたら成功。

1. 作られたコンテナの確認

    ```bash
    docker container ls
    ```

    docker-compose.ymlで設定された名称のコンテナが生成されていたら成功。

1. コンテナへの接続

    ```bash
    docker-compose exec video-voice-masking bash
    ```

1. 実行環境の確認

    ```bash
    uv --version
    uv run python --version
    ```

1. 動作確認

    - ボイス除去ツール

        1) 入力動画を `opt/input/*.mp4` に配置する。
        1) コンテナを起動する。

        ```bash
        docker-compose up -d --build
        ```

        1) ボイス除去処理を実行する（再実行も同じコマンド）。

        ```bash
        docker-compose exec video-voice-masking uv run python -m opt.cli
        ```

        `rc=-9` が出る場合は、次を実行してコンテナを再作成してから再実行してください。

        ```bash
        docker-compose down
        docker-compose up -d --build
        docker-compose exec video-voice-masking uv run python -m opt.cli
        ```

        補足:
        - 依存追加後（`pyproject.toml` 更新後）は `docker-compose up -d --build` で再ビルドが必須です。

        1) 動作確認（Demucs経由の出力ファイルを確認）

        ```bash
        ls -1 opt/output/*_demucs_no_vocals.mp4 opt/output/*_estimated_no_vocals.wav
        ```

        出力例:
        - `opt/output/<元ファイル名>_demucs_no_vocals.mp4`（Demucs推定の非ボイス音声で置換した動画）
        - `opt/output/<元ファイル名>_estimated_no_vocals.wav`（Demucs推定の非ボイス）

1. 実行環境から戻る

    ```bash
    exit
    ```

## 編集済み録画のコピー

初回はリポジトリ直下の `.env` に、既存のコピー先ディレクトリの絶対パスを次の形式で記入します。
空白を含むパスも引用符を付けずに記入してください。`.env` は Git の管理対象と Docker のビルドコンテキストから除外します。

```dotenv
VIDEO_COPY_DEST=/path/to/destination
```

編集が正常終了したら、Mac のターミナルでリポジトリ直下から実行します。

```sh
./scripts/copy-output
```

`opt/output/` 直下の MP4 を同じ名前でコピーします。同名で内容が異なる場合は、
一時ファイルへのコピーが完了した時点で自動上書きします。内容が同じファイルはスキップします。
元の録画と WAV はそのまま残ります。対象が 0 件なら正常終了し、設定が空かコピー先が存在しない場合はエラーになります。

## 実行環境の削除

1. Dockerコンテナの終了と削除

    ```bash
    docker-compose down
    ```

    以下のコマンドを実行して表示されるコンテナがなければ成功。

    ```bash
    docker container ls
    ```

    - 再度コンテナを実行したい場合
    イメージは作成されている状態なので--buildオプションが不要

        ```bash
        docker-compose up -d
        ```

1. イメージの削除

    ```bash
    docker image rm video-voice-masking
    ```

    以下のコマンドを実行して表示されるイメージがなければ成功。

    ```bash
    docker image ls
    ```

## 参考文献

1. DockerでPython実行環境を作ってみる: <https://qiita.com/jhorikawa_err/items/fb9c03c0982c29c5b6d5>

1. Markdown記法/書き方（見出し・表・リンク・画像・文字色など）: <https://notepm.jp/help/how-to-markdown>

1. コマンド ラインを使って外部の Git リポジトリをインポートする: <https://docs.github.com/ja/migrations/importing-source-code/using-the-command-line-to-import-source-code/bashimporting-an-external-git-repository-using-the-command-line>
