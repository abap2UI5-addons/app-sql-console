# SQL Console browser demo

Choose **Run** to query the local T100 table. Then try `SELECT * FROM T100 WHERE ARBGB = 'ZDEMO'` to see the three sample messages. The browser uses SQLite and supports a subset of ABAP SQL. It has no connection to your SAP database.

The build copies the application into a disposable checkout of the framework
pinned in `pins.json`. Only the browser build includes `fixtures/`. The demo
runs transpiled ABAP in the tab against a temporary SQLite database. OpenUI5
loads from its CDN. Refreshing recreates the sample data.

With Node.js 22 and Git, run these commands from `web/`.

```sh
npm ci
npm run build
npx playwright install chromium
npm test
npm run serve
```

Open [the local demo](http://127.0.0.1:8081/app-sql-console/).
Set `DEMO_URL` to run the same browser test against a deployed site.
GitHub Actions deploys the tested build only from `main`.

Browser bootstrap and webpack configuration adapted from
[abap-business](https://github.com/abap-business/app-pp-shortage-monitor/tree/main/web)
and [app-pdf-form-editor](https://github.com/abap-documents/app-pdf-form-editor)
under the [MIT license](LICENSE).
