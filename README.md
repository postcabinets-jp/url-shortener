<p align="center"><img src="docs/cover.png" alt="URL Shortener: Short links with click analytics and QR codes." width="100%"></p>

# URL Shortener

**Short links with click analytics and QR codes.** Open-source, self-hosted alternative to Bitly.

短縮URLを作り、クリック数の確認やQRコードの作成ができるアプリです。Bitlyの代わりに、自分の環境で動かせるオープンソースです。

[![CI](https://github.com/postcabinets-jp/url-shortener/actions/workflows/ci.yml/badge.svg)](https://github.com/postcabinets-jp/url-shortener/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-111111)](LICENSE)
![TypeScript](https://img.shields.io/badge/TypeScript-111111?logo=typescript&logoColor=white)
![Next.js](https://img.shields.io/badge/Next.js-111111?logo=nextdotjs&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-111111?logo=supabase&logoColor=white)

[English](#english) · [日本語](#日本語)

## English

> **Early stage.** This app has not had a security review. Try it, fork it, and build on it, but don't store real customer data in it yet.

### What it does

- **Short links** — custom slugs, titles, tags and on/off switch for each link
- **Link options** — UTM parameters, expiry date and password protection set at creation
- **Click analytics** — clicks over time, device types and referrers per link
- **QR codes** — generate a QR code for a link and download it as PNG
- **Workspaces and roles** — rename the workspace, change member roles and remove members
- **Sign-in** — email and password or Google

### Not built yet

- **Custom domains** — domains can be added, but DNS verification always fails and redirects use the default domain only
- **API access** — API keys can be created, but there is no API
- **Team invitations** — the action always returns an error
- **Click limits** — not enforced
- **Country analytics** — country is never recorded
- **Password reset** — the email signs you in to settings, but there is no form to set a new password

### Run it locally

You need Node.js 22 and a [Supabase](https://supabase.com) project.

1. Clone and install.

   ```bash
   git clone https://github.com/postcabinets-jp/url-shortener.git
   cd url-shortener
   npm install
   ```

2. Run the migrations in the Supabase SQL editor, in this order.

   - `supabase/migrations/20260701000001_initial_schema.sql`
   - `supabase/migrations/20260805000001_fix_rls_recursion_and_bootstrap.sql`

3. Create `.env.local`.

   ```bash
   NEXT_PUBLIC_SUPABASE_URL=https://your-project.supabase.co
   NEXT_PUBLIC_SUPABASE_ANON_KEY=your-anon-key
   SUPABASE_SERVICE_ROLE_KEY=your-service-role-key

   # optional / 任意
   NEXT_PUBLIC_APP_URL=http://localhost:3000
   ```

4. Start the app and open http://localhost:3000.

   ```bash
   npm run dev
   ```

To use Google sign-in, enable the Google provider in Supabase Auth and add your redirect URLs.

[![Deploy with Vercel](https://vercel.com/button)](https://vercel.com/new/clone?repository-url=https%3A%2F%2Fgithub.com%2Fpostcabinets-jp%2Furl-shortener&env=NEXT_PUBLIC_SUPABASE_URL,NEXT_PUBLIC_SUPABASE_ANON_KEY,SUPABASE_SERVICE_ROLE_KEY&project-name=url-shortener)

### Stack and tests

Next.js 16 · React 19 · TypeScript 5 · Supabase · Tailwind CSS 4 · shadcn/ui · Zod 4 · qrcode · bcryptjs · Vitest 4

`npm test` runs unit tests for input validation. There are no end-to-end tests yet.

## 日本語

> **開発の初期段階です。** セキュリティの専門的な確認は受けていません。試用や改造は自由ですが、実際の顧客データはまだ入れないでください。

### できること

- **短縮リンク**: 任意の文字列、題名、タグ、有効・無効の切替
- **リンク設定**: 作成時にUTM、有効期限、パスワードを指定
- **クリック分析**: 推移、端末の種類、参照元をリンクごとに表示
- **QRコード**: リンクのQRコードを作りPNGで保存
- **ワークスペースと権限**: 名前の変更、役割の変更、メンバー削除
- **ログイン**: メールとパスワード、またはGoogle

### まだできないこと

- **独自ドメイン**: 登録はできるがDNS確認は必ず失敗し、転送は既定ドメインのみ
- **API**: キーは発行できるがAPIがない
- **メンバー招待**: 常にエラーを返す
- **クリック数の上限**: 設定しても効きません
- **国別の分析**: 国を記録していない
- **パスワード再設定**: 設定画面に入るだけで新しいパスワードを決める欄がない

### 手元で動かす

Node.js 22と[Supabase](https://supabase.com)のプロジェクトが必要です。

1. コードを取得して、必要なパッケージを入れます。

   ```bash
   git clone https://github.com/postcabinets-jp/url-shortener.git
   cd url-shortener
   npm install
   ```

2. SupabaseのSQLエディタで、次のファイルを上から順に実行します。

   - `supabase/migrations/20260701000001_initial_schema.sql`
   - `supabase/migrations/20260805000001_fix_rls_recursion_and_bootstrap.sql`

3. 上の英語の手順3と同じ内容で`.env.local`を作ります。

4. `npm run dev`で起動し、http://localhost:3000 を開きます。

Googleログインを使うときは、Supabase AuthでGoogleを有効にし、戻り先のURLを登録します。

`npm test`で入力チェックの単体テストが動きます。画面を通したテストはまだありません。

## License

[MIT](LICENSE)

---

Built by [POSTCABINETS](https://post-cabinets.com) in Osaka, Japan. More projects: [github.com/postcabinets-jp](https://github.com/postcabinets-jp)
