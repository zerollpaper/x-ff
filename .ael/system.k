import ael
import ael.impl
import ael.ref

ael.Component("store") {
    title = "フォロー履歴の保存"
    statement = "取り込んだデータと判定に使う状態をローカルのSQLiteに保存する。"
    forbids = [
        ael.Forbid(ref.component("server")) {
            reason = "履歴の保存と判定をHTTPサーバーに依存させず、CLIやテストでも使えるようにする。"
        }
    ]
}

impl.Bind(ref.component("store")) {
    owns = [impl.glob("src/store.js"), impl.glob("src/followback.js")]
    code = [impl.symbol("Store", file = "src/store.js")]
}

ael.Component("autoimport") {
    title = "JSONの自動取り込み"
    statement = "ダウンロードしたエクスポートを読み込み、フォロー履歴として保存する。"
    preserves = [ref.invariant("remove_after_import")]
}

impl.Bind(ref.component("autoimport")) {
    owns = [impl.glob("src/autoimport.js")]
    code = [impl.symbol("createAutoImporter", file = "src/autoimport.js")]
}

ael.Component("server") {
    title = "ローカルの画面とAPI"
    statement = "HTTPのリクエストを受け、画面表示や保存処理に振り分ける。"
}

impl.Bind(ref.component("server")) {
    owns = [impl.glob("src/server.js")]
    code = [impl.symbol("createApp", file = "src/server.js")]
}

ael.Component("outside_scope") {
    title = "設計ルールの対象外"
    statement = "対象のコンポーネントに指定したファイル以外を、ファイル所有の判定のためにまとめる。"
}

impl.Bind(ref.component("outside_scope")) {
    owns = [impl.glob("**")]
}

ael.Invariant("remove_after_import") {
    title = "取り込み後の元ファイル"
    statement = "自動取り込みは、指定形式のJSONを取り込めた場合か、取り込み済みと判定できた場合だけ元ファイルを消す。"
    category = "safety"
    scope = [ref.component("autoimport")]
}

impl.Bind(ref.invariant("remove_after_import")) {
    verified_by = [impl.file("test/autoimport.test.js", purpose = "新規と重複の削除、読めないファイルの再試行、別アカウントの拒否を確認する。")]
}
