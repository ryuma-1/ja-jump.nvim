# ja-jump.nvim

`f` / `t` のような1文字のラベルジャンプで、ローマ字から日本語にもジャンプできるようにするプラグインです。ジャンプ本体には [hop.nvim](https://github.com/smoka7/hop.nvim) と [flash.nvim](https://github.com/folke/flash.nvim) のどちらかを選べます。

`f` に割り当てた場合、`fk` と打つと「か・き・く・け・こ」「カ〜コ」、読みが k で始まる漢字、英字の `k` にラベルが付きます。ラベルを押すとそこへジャンプします。IME を切り替える必要はありません。cmigemo などの外部コマンドも不要です。

<!-- TODO: デモ GIF を追加する(例: fk でラベルが表示される様子) -->

## Features

| | hop | flash |
|---|---|---|
| ローマ字で絞り込める長さ | 1文字 | 1文字。kensaku.vim を入れると2文字以上(`tkan` → かんじ・漢字・関数・kanji) |
| 英字の絞り込み | 1文字 | 打ち足すほど絞り込める(`tfun` → `tfunc` → …) |
| ラベル数 | 上限なし(足りなければ `aa` `as` … の2文字ラベル) | 最大52個(小文字26 + 大文字26)。超えた分は遠い候補からラベルが付かない |
| ラベルの位置 | 候補の文字に重ねる | 候補の文字の次の文字に重ねる |
| 大文字小文字 | hop.nvim の `case_insensitive` に従う | Vim の `ignorecase` / `smartcase` に従う |

日本語の文章は1文字あたりの候補が多いので、ラベル数に上限のない hop が向いています。英字のコードや、2文字以上で絞り込みたい場合は flash が向いています。

## Requirements

共通

- Neovim 0.10 以降
- [rhysd/clever-f.vim](https://github.com/rhysd/clever-f.vim)(1文字目の migemo 辞書を使うためだけに読み込みます)

hop を使う場合

- [smoka7/hop.nvim](https://github.com/smoka7/hop.nvim)

flash を使う場合

- [folke/flash.nvim](https://github.com/folke/flash.nvim)
- 2文字以上のローマ字で絞り込む場合(任意)
  - [lambdalisue/kensaku.vim](https://github.com/lambdalisue/kensaku.vim)
  - [vim-denops/denops.vim](https://github.com/vim-denops/denops.vim)
  - [Deno](https://deno.land/)

kensaku.vim がない場合や Deno が使えない場合、2文字目以降は打った文字をそのまま検索します。

## Installation

[lazy.nvim](https://github.com/folke/lazy.nvim) の例です。この設定では hop を使い、`f` / `F` / `t` / `T` に割り当てます。flash を使う場合は [hop と flash の切り替え](#hop-と-flash-の切り替え) を見てください。

このプラグインは、自分ではキーを割り当てません。hop.nvim や flash.nvim と同じく、`keys` で好きなキーに割り当ててください。割り当て方は [キーの割り当て](#キーの割り当て) を見てください。

```lua
{
    'ryuma-1/ja-jump.nvim',
    dependencies = {
        { 'smoka7/hop.nvim', opts = {} },
        {
            'rhysd/clever-f.vim',
            -- clever-f 自身の f/t マッピングは使わない
            init = function() vim.g.clever_f_not_overwrites_standard_mappings = 1 end,
        },
    },
    opts = {
        backend = 'hop',
    },
    keys = {
        { 'f', function() require('ja-jump').jump({ forward = true, current_line_only = true }) end, mode = { 'n', 'x', 'o' }, desc = '行内の後ろへジャンプ' },
        { 'F', function() require('ja-jump').jump({ forward = false, current_line_only = true }) end, mode = { 'n', 'x', 'o' }, desc = '行内の前へジャンプ' },
        { 't', function() require('ja-jump').jump({ forward = true }) end, mode = { 'n', 'x', 'o' }, desc = '画面内の後ろへジャンプ' },
        { 'T', function() require('ja-jump').jump({ forward = false }) end, mode = { 'n', 'x', 'o' }, desc = '画面内の前へジャンプ' },
    },
}
```

## Usage

[Installation](#installation) の例のとおりに割り当てた場合の動きです。

| キー | 範囲 | 動作 |
|---|---|---|
| `f{char}` | カーソル行の、カーソルより後ろ | 候補にラベルを付けてジャンプ |
| `F{char}` | カーソル行の、カーソルより前 | 同上 |
| `t{char}` | 画面内の、カーソルより後ろ | 同上 |
| `T{char}` | 画面内の、カーソルより前 | 同上 |

- `{char}` が英小文字のときは、ローマ字として日本語にもマッチします
  - `fa`: あ・ア・亜・愛 …・a
  - `fs`: さ行(し を含む)・s で始まる読みの漢字・s
- 英小文字以外の文字は、そのまま検索します
- 候補が1つだけのときは、ラベルを押さずにジャンプします
- ノーマル・ビジュアル・オペレータ待機モードで使えます
  - `dfk` や `ctk` のように演算子と組み合わせても、日本語の文字が途中で切れません
  - flash では `F` / `T` は Vim 組み込みと同じく exclusive です(`dFk` でカーソル下の文字を消しません)

### flash での絞り込み

flash では、ラベルを押す代わりに文字を打ち足して候補を絞り込めます。

- `tfun` → `tfunc`: `function` だけに絞り込む
- `tkan` → `tkanj`(kensaku.vim が必要): 「かんじ」「漢字」「kanji」に絞り込む
- `tki`: 候補が「き」1つになれば、そのままジャンプ

打ち足すと候補が残る文字は、絞り込みの入力として扱われ、ラベルには使われません。たとえば `tkak` の `k` は「か + k行」の続きとして扱われます。ラベルは1文字目の時点で決まり、絞り込んでも変わりません。

kensaku.vim の辞書には英単語から日本語への対応もあるので、`func` で「関数」(function)にもマッチします。

## Configuration

`opts`(lazy.nvim を使わない場合は `require('ja-jump').setup()` の引数)で設定します。

| オプション | 値 | デフォルト | 説明 |
|---|---|---|---|
| `backend` | `'hop'` / `'flash'` | `'hop'` | ジャンプ本体に使うプラグイン |

### キーの割り当て

`require('ja-jump').jump(opts)` を好きなキーに割り当てます。hop.nvim の `hint_char1()` や flash.nvim の `jump()` と同じ使い方です。

| `opts` のフィールド | 値 | デフォルト | 説明 |
|---|---|---|---|
| `forward` | `true` / `false` | `true` | `true` でカーソルより後ろ、`false` で前を探す |
| `current_line_only` | `true` / `false` | `false` | `true` でカーソル行だけ、`false` で画面内を探す |

たとえば Vim 標準の `f` / `t` を残したまま、`s` / `S` で画面内にジャンプするには、次のように書きます。

```lua
keys = {
    { 's', function() require('ja-jump').jump({ forward = true }) end, mode = { 'n', 'x', 'o' } },
    { 'S', function() require('ja-jump').jump({ forward = false }) end, mode = { 'n', 'x', 'o' } },
},
```

lazy.nvim を使わない場合は、`vim.keymap.set()` で同じように割り当てられます。

```lua
vim.keymap.set({ 'n', 'x', 'o' }, 'f', function()
    require('ja-jump').jump({ forward = true, current_line_only = true })
end)
```

### hop と flash の切り替え

`opts.backend` で切り替えます。あわせて `dependencies` も、使う方に合わせてください。`keys` はどちらでも同じです。

| 設定 | hop | flash |
|---|---|---|
| `opts.backend` | `'hop'` | `'flash'` |
| `dependencies` | `{ 'smoka7/hop.nvim', opts = {} }` | `{ 'folke/flash.nvim', opts = { modes = { char = { enabled = false } } } }` |
| kensaku.vim | 不要 | 任意 |

hop の設定例は [Installation](#installation) にあります。flash の設定例は次のとおりです。

```lua
{
    'ryuma-1/ja-jump.nvim',
    dependencies = {
        -- flash 標準の f/t 拡張(char モード)を切る。f/t 以外のキーに割り当てるなら不要
        { 'folke/flash.nvim', opts = { modes = { char = { enabled = false } } } },
        {
            'rhysd/clever-f.vim',
            init = function() vim.g.clever_f_not_overwrites_standard_mappings = 1 end,
        },
        -- 2文字以上のローマ字で絞り込む場合(任意)
        { 'lambdalisue/kensaku.vim', dependencies = { 'vim-denops/denops.vim' } },
    },
    opts = {
        backend = 'flash',
    },
    keys = {
        -- Installation と同じ
    },
}
```

## Limitations

共通

- 1文字目の migemo 辞書は clever-f.vim の内部関数 `clever_f#migemo#utf8#load_dict()` から読み込んでいます。公開 API ではないので、clever-f.vim の更新で動かなくなる可能性があります。
- `encoding` が `utf-8` の場合だけを想定しています。

hop

- hop.nvim には、オペレータ待機モードでジャンプ先を1バイト右にずらす処理があり、マルチバイト文字が途中で切れます。このプラグインはジャンプ後にカーソル位置を補正しています。hop.nvim 側の挙動が変わると、二重に補正される可能性があります。
- ローマ字として展開されるのは1文字目だけです。

flash

- ラベルの選び方を変えるため、flash.nvim の内部関数 `Labeler.skip` を上書きしています。flash.nvim の更新で動かなくなる可能性があります。
- 1打鍵ごとに、ラベル候補の文字それぞれについて「打ち足したら画面内に候補が残るか」を調べます。kensaku.vim を使う場合は denops 経由の問い合わせも加わるので、1打鍵あたり0.1〜0.3秒程度かかることがあります。
- ラベルは最大52個です。候補がそれより多いときは、文字を打ち足して絞り込んでください。日本語は kensaku.vim がないと1文字目でしか絞り込めません。
- denops は Neovim の起動後にサーバーを立ち上げます。起動直後に2文字以上を打つと、kensaku.vim の準備を待つあいだ一瞬止まることがあります。

## Development

### ローカルで試す

lazy.nvim では `dir` にリポジトリのパスを指定すると、手元のコードを読み込めます。

```lua
{
    dir = '~/git/ja-jump.nvim',
    -- dependencies・opts・keys は Installation と同じ
}
```

### ディレクトリ構成

```
lua/ja-jump/
├── init.lua     setup() と jump()。backend に合わせて hop.lua か flash.lua を呼ぶ
├── pattern.lua  入力文字を日本語にもマッチする正規表現に変える(clever-f の辞書と kensaku.vim)
├── hop.lua      hop.nvim でのジャンプ
└── flash.lua    flash.nvim でのジャンプ
tests/
└── run.lua      hop と flash の両方で動きを確かめるテスト
```

### テスト

```sh
nvim --headless -u NONE -l tests/run.lua
```

hop.nvim・flash.nvim・clever-f.vim は、lazy.nvim のインストール先(`~/.local/share/nvim/lazy`)から読み込みます。別の場所にある場合は、環境変数 `JA_JUMP_DEPS` にそのディレクトリを指定してください。

### Issue・Pull Request

不具合の報告や改善の提案は Issue でお願いします。Pull Request も歓迎します。

## Acknowledgements

- [hop.nvim](https://github.com/smoka7/hop.nvim): ラベルジャンプ本体
- [flash.nvim](https://github.com/folke/flash.nvim): ラベルジャンプ本体
- [clever-f.vim](https://github.com/rhysd/clever-f.vim): 1文字目の migemo 辞書
- [kensaku.vim](https://github.com/lambdalisue/kensaku.vim): 2文字以上のローマ字の変換
- [migemo](http://0xcc.net/migemo/): 辞書の生成元

## License

MIT
