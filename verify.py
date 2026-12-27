"""Run using Python 3 with Playwright and Chromium. CHROME can point to a local binary."""
from pathlib import Path
import os
from playwright.sync_api import sync_playwright

with sync_playwright() as pw:
    browser = pw.chromium.launch(executable_path=os.environ.get("CHROME"), args=["--disable-gpu"])
    p = browser.new_page(viewport={"width": 390, "height": 844}, is_mobile=True, has_touch=True)
    errors = []
    p.on("pageerror", lambda exc: errors.append(str(exc)))
    p.context.set_offline(True)
    p.goto((Path(__file__).parent / "assets" / "index.html").resolve().as_uri())
    p.set_default_timeout(3500)
    count, bad = p.evaluate("""() => {
      let bad = [];
      for (let id of keys) {
        v = {id};
        let html = detail(id);
        if (/undefined|NaN|#Rejected#/.test(html)) bad.push([id, 'invalid text']);
        for (let a of html.matchAll(/data-a="go:([^"]*)"/g)) {
          if (!D[a[1]]) bad.push([id,a[1]]);
        }
        if (id[0]==='q' && !html.includes('Walkthrough')) bad.push([id,'missing walkthrough']);
      }
      v = {id:'home'};
      return [keys.length, bad];
    }""")
    assert count == 2705 and not bad, (count, bad[:10])

    def click(key):
        p.locator('[data-a="' + key + '"]').first.click()

    click('go:search')
    p.fill('#find', 'Rathian Ruby')
    p.locator('#page .row').first.click()
    assert 'Monster drops' in p.inner_text('#page')
    click('pick:drop:MR')
    click('save')
    click('nav:quests')
    click('pick:cat:Village')
    p.select_option('[data-filter=game]', 'Rise')
    p.select_option('[data-filter=rank]', 'Village 1★')
    click('go:q000102')
    click('done')
    click('go:i0730')
    assert 'Shrine Ruins' in p.inner_text('#page') and p.locator('.pin.hit').count() > 0
    p.evaluate('goBack()')
    assert 'undo' in p.locator('[data-a=done]').inner_text()
    p.reload()
    click('nav:saved')
    assert 'Rathian Ruby' in p.inner_text('#page')
    click('nav:home')
    assert '1 of 701' in p.inner_text('#page')
    click('go:buddies')
    click('go:gsecret')
    click('go:r108')
    assert 'Lottery Box' in p.inner_text('#page')
    click('nav:items')
    p.fill('#find', 'mega potion')
    click('go:i0007')
    assert all(x in p.inner_text('#page') for x in ('Potion', 'Honey', 'Craft'))
    p.set_viewport_size({'width': 320, 'height': 640})
    too_wide = p.evaluate("""() => {
      let w=[];
      for(let id of ['home','quests','items','monsters','locations','saved','search','gcat','m089_00','i0006','q010706','i0730','r003','p01']){
        v={id};render();if(document.body.scrollWidth>innerWidth)w.push(id);
      }
      return w;
    }""")
    assert not too_wide, too_wide
    assert not errors, errors
    print('Passed offline render checks for', count, 'entries and interaction tests.')
    browser.close()
