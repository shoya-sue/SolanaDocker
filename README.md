# Solana開発環境 Docker

このリポジトリは、Solana CLI、Rust、Anchor CLI、Node.js、Yarnを含む完全なSolana開発環境をDockerで提供します。

## インストールされているツール

以下のバージョンがインストールされています：

- **Rust**: rustc 1.86.0 (05f9846f8 2025-03-31)
- **Solana CLI**: solana-cli 2.2.12 (src:0315eb6a; feat:1522022101, client:Agave)
- **Anchor CLI**: anchor-cli 0.31.1
- **Node.js**: v23.11.0
- **Yarn**: 1.22.1

## 前提条件

- Docker Desktop または Docker Engine がインストールされていること
- Docker Compose がインストールされていること（Docker Desktopには含まれています）

## セットアップ方法

### 1. イメージのビルド

```bash
docker build -t solana-dev:latest .
```

または、Docker Composeを使用する場合：

```bash
docker-compose build
```

**注意**: 初回ビルドには10〜20分程度かかる場合があります。特にAnchor CLIのコンパイルに時間を要します。

### 2. コンテナの起動

#### Docker Composeを使用する場合（推奨）

```bash
docker-compose up -d
```

コンテナに入る：

```bash
docker-compose exec solana-dev bash
```

#### Dockerコマンドを直接使用する場合

```bash
docker run -it --name solana-dev -v $(pwd)/workspace:/home/solana/workspace solana-dev:latest
```

## 使用方法

### バージョン確認

コンテナ内で以下のコマンドを実行して、インストールされているツールのバージョンを確認できます：

```bash
rustc --version
solana --version
anchor --version
node --version
yarn --version
```

### workspace ディレクトリについて

`workspace` ディレクトリはホストマシンとコンテナ間で共有されます。このディレクトリ内で作業することで、コンテナを削除してもファイルが保持されます。

```bash
cd /home/solana/workspace
# ここでSolanaプロジェクトを作成・開発
```

### Solana CLIの基本的な使い方

#### ウォレットの作成

```bash
solana-keygen new
```

#### Solana設定の確認

```bash
solana config get
```

#### ローカルネットの起動（Devnet/Testnet/Mainnetへの接続）

```bash
# Devnetに接続
solana config set --url https://api.devnet.solana.com

# Testnetに接続
solana config set --url https://api.testnet.solana.com

# Mainnetに接続
solana config set --url https://api.mainnet-beta.solana.com
```

#### エアドロップ（Devnet/Testnetのみ）

```bash
solana airdrop 2
```

### Anchorプロジェクトの作成

```bash
cd /home/solana/workspace
anchor init my-project
cd my-project
anchor build
anchor test
```

## ディレクトリ構成

```
.
├── Dockerfile              # Docker イメージの定義
├── docker-compose.yml      # Docker Compose 設定
├── workspace/              # 作業ディレクトリ（ホストと共有）
└── README.md              # このファイル
```

## トラブルシューティング

### プラットフォーム警告について

Apple Silicon (M1/M2/M3) Mac使用時に以下の警告が表示される場合があります：

```
WARNING: The requested image's platform (linux/amd64) does not match the detected host platform (linux/arm64/v8)
```

これは正常な動作です。Solana CLIのバイナリがx86_64アーキテクチャ用にのみ提供されているため、Dockerがエミュレーションを使用して実行します。機能には影響ありません。

### コンテナが起動しない場合

1. Dockerが正常に起動しているか確認：
   ```bash
   docker ps
   ```

2. イメージが正しくビルドされているか確認：
   ```bash
   docker images | grep solana-dev
   ```

3. 古いコンテナやイメージを削除して再ビルド：
   ```bash
   docker-compose down
   docker rmi solana-dev:latest
   docker-compose build --no-cache
   ```

### ビルドが失敗する場合

- インターネット接続を確認してください
- Dockerに割り当てられているメモリが十分か確認してください（推奨: 4GB以上）
- Docker Desktop の設定で、リソース制限を確認してください

## 便利なコマンド

### コンテナの停止

```bash
docker-compose down
```

### コンテナの再起動

```bash
docker-compose restart
```

### コンテナのログ確認

```bash
docker-compose logs solana-dev
```

### コンテナ内でコマンドを実行（コンテナに入らずに）

```bash
docker-compose exec solana-dev solana --version
```

## 開発時の注意事項

1. **ファイルの永続化**: `workspace` ディレクトリ以外のファイルはコンテナ削除時に失われます。重要なファイルは必ず `workspace` ディレクトリ内に保存してください。

2. **環境変数**: コンテナ起動時に環境変数が自動的にロードされます。`.bashrc` に追加の設定を行いたい場合は、Dockerfileを編集して再ビルドしてください。

3. **ポート転送**: Solanaプログラムをローカルでテストする際にポート転送が必要な場合は、`docker-compose.yml` の `ports` セクションを編集してください。

## 参考リンク

- [Solana公式ドキュメント](https://solana.com/ja/docs)
- [Anchor公式ドキュメント](https://www.anchor-lang.com/)
- [Agave (Solana CLIの実装)](https://github.com/anza-xyz/agave)

## ライセンス

このDockerイメージ設定はMITライセンスの下で提供されています。
