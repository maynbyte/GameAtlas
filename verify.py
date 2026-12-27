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
    def tap(code):
        p.locator('[data-p="'+code+'"]').first.click()
    js=(Path(__file__).parent/'assets'/'atlas.js').read_text()
    report=p.evaluate("() => {"+js[js.index('const hub='):js.index('window.goBack=')]+"""
      let bad=[],n=0;
      const check=(a,f)=>{try{
       let html=f();n++;
       if(/undefined|NaN|#Rejected#|�|\\{[a-z]+\\}/.test(html))bad.push([a,html.match(/.{0,45}(undefined|NaN|#Rejected#|�|\\{[a-z]+\\}).{0,45}/)[0]])
      }catch(e){bad.push([a,String(e)])}};
      for(let g of ids){
        check(g,()=>gameview(g));
        for(let i in book(g))check(g+i,()=>chapter(g,+i));
        if(hasSide(g))for(let i in side(g))check(g+'-s'+i,()=>task(g,+i));
        for(let dex of GAMES[g].decks){
          state.dex=dex;state.count=2000;
          check(g+'_dex'+dex,()=>dexView(g));
          for(let i of PK.d[dex])check([g,i],()=>speciesView(g,i))
        }
      }
      for(let i of mons){
        check(i,()=>speciesView('',i));
        for(let f in (PK.p[i].f||{})){state.form=f;check([i,f],()=>speciesView('',i));delete state.form}
      }
      return [n,bad.length,bad.slice(0,12),mons.length,ids.length,side('la').length,side('za').length];
    }""")
    print(report,flush=True)
    assert not report[1],report
    p.set_viewport_size({'width':320,'height':640})
    def fits():
        assert p.evaluate('document.body.scrollWidth<=innerWidth'),p.inner_text('body')[:200]
    fits()
    tap('catalog')
    fits()
    tap('filter:Classics')
    assert p.locator('#output .row').count()==6
    tap('filter:Spin-offs')
    assert p.locator('#output .row').count()==10
    tap('filter:Adventure')
    assert p.locator('#output .row').count()==12
    tap('game:sc')
    fits()
    tap('chapter:sc:1')
    assert 'Teddiursa' in p.inner_text('#hub')
    fits()
    tap('back')
    tap('dex:sc')
    p.select_option('[data-choice=dex]','32')
    p.select_option('[data-choice=type]','12')
    fits()
    tap('library')
    tap('types')
    p.select_option('[data-choice=one]','10')
    p.select_option('[data-choice=two]','3')
    assert '4×' in p.inner_text('#hub') and 'Rock' in p.inner_text('#hub')
    fits()
    tap('library')
    p.fill('#query','Katy')
    tap('chapter:sc:1')
    tap('library')
    p.set_viewport_size({'width':390,'height':844})
    tap('catalog')
    tap('game:sw')
    tap('chapter:sw:0')
    tap('pin')
    tap('mark:story')
    tap('back')
    tap('dex:sw')
    p.fill('#query','Pikachu')
    tap('species:sw:25')
    tap('pin')
    tap('mark:caught')
    tap('back')
    tap('filter:Caught')
    assert p.locator('#output .row').count()==1
    p.select_option('[data-choice=edition]', 'sh')
    tap('filter:Caught')
    assert p.locator('#output .row').count()==0
    tap('library')
    tap('catalog')
    tap('game:sh')
    assert '0 / 15' in p.inner_text('#hub')
    tap('back')
    tap('game:la')
    tap('sides:la')
    tap('task:la:0')
    tap('mark:side')
    tap('pin')
    p.reload()
    tap('saved')
    assert p.locator('#hub .row').count()==3
    tap('library')
    p.fill('#query','rathian ruby')
    tap('rise:i'+p.evaluate("items.find(k=>name(k)==='Rathian Ruby').slice(1)"))
    assert 'Monster drops' in p.inner_text('#page')
    p.evaluate('goBack()')
    p.evaluate('goBack()')
    assert p.input_value('#query')=='rathian ruby'
    p.fill('#query','')
    tap('rise')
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
    tap('rise')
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
