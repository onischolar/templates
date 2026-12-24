#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let ok(x)=x not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(ok).dedup()
  let num(u)=str(units.position(x=>x==u)+1)
  let names=authors.map(a=>{
    let idx=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(num)
    [#a.name#if idx.len()>0{super(idx.join(","))}]
  }).join("　")
  let row(c,font:zh-serif,weight:"regular",pos:left,above:0pt,below:0pt,sticky:false)=if ok(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:12pt,weight:weight,top-edge:12pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left)
      align(pos,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set footnote.entry(separator:line(length:30%,stroke:.5pt),gap:4pt,clearance:10pt)
  show footnote.entry:set text(font:zh-serif,size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  let funding=not meta.is_blind and ok(g("funding"))
  row([#meta.title#if funding{footnote(numbering:_=>"*",[基金项目：#g("funding")])}],sticky:true,below:6pt)
  if authors.len()>0{
    row(names,sticky:true)
    for (i,u) in units.enumerate(){row([#(i+1) #u])}
    let emails=authors.map(a=>a.at("email",default:"")).filter(ok).dedup().join("；")
    let contact=if ok(g("corresponding")){g("corresponding")}else{emails}
    if ok(contact){row([通信作者：#contact],below:6pt)}
  }
  let kind=g("article_type")
  if kind!="case" and ok(s("abstract")){row([〖摘要〗#s("abstract")])}
  if kind!="case" and meta.keywords_list.len()>0{row([〖关键词〗#meta.keywords_list.join("；")])}
  if kind not in ("report","case"){
    row(g("title_en"),font:latin-serif,above:6pt,sticky:true)
    if authors.len()>0{
      let en=if ok(g("english_names")){g("english_names")}else{authors.map(a=>a.at("name_en",default:"")).filter(ok).join(", ")}
      row(en,font:latin-serif,sticky:true)
      let first=authors.first().affiliation_list.filter(u=>ok(u.at("name_en",default:none)))
      if first.len()>0{row(first.map(u=>u.name_en).dedup().join("; "),font:latin-serif)}
    }
    if ok(s("abstract-en")){row([〖Abstract〗#s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([〖Key words〗#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  v(6pt)
  set heading(numbering:"1.1")
  show heading:set text(font:zh-serif,size:12pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(gap:6pt,placement:none)
  show figure:set block(above:12pt,below:12pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:12pt,font:zh-serif)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table:set text(size:12pt,font:zh-serif)
  show table:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  let moving(f)=f.kind in (table,image)
  let numf(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let mark=<jasptl-deferred-start>
  let dest=<jasptl-real-figure>
  show ref:r=>context{
    if r.element!=none and r.element.func()==figure and moving(r.element){
      let found=query(dest).find(x=>x.value==r.element.location())
      if found!=none{link(found.location(),[#if r.element.kind==table{[表]}else{[图]} #numf(r.element)])}else{r}
    }else{r}
  }
  // Preserve source reference anchors and order. Only image/table output moves to endmatter.
  {
    show figure:f=>if moving(f){[]}else{f}
    if ok(s("body")){s("body")}
    if ok(s("appendix")){heading(numbering:none)[附录];s("appendix")}
  }
  if not meta.is_blind and ok(s("acknowledgements")){row([志谢：#s("acknowledgements")])}
  let entries=slots.at("bib_entries",default:())
  let manual=slots.at("bib_manual",default:none)
  if entries.len()>0 or ok(manual){
    row([参考文献],sticky:true,above:6pt)
    let corrections=g("reference_text").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2 and ok(x.last()))
    let items=entries.map(e=>{
      let exact=corrections.find(x=>x.first()==e.key)
      if exact!=none{e.insert("body",text(exact.last()))}
      e
    })
    if ok(manual){render-bib(manual,size:12pt,leading:6pt)}
    if items.len()>0{oni-bib-default(entries:items,leading:6pt)}
  }
  {
    show figure:f=>if moving(f){[]}else{f}
    if ok(s("tables")){s("tables")}
    if ok(s("figures")){s("figures")}
  }
  [#metadata(none)#mark]
  context{
    let here-start=query(mark).first().location()
    let deferred=query(selector(figure).before(here-start)).filter(moving)
    if deferred.len()>0{
      pagebreak(weak:true)
      for f in deferred{
        [#metadata(f.location())#dest]
        let ch=f.body.at("children",default:(f.body,))
        let trailing=ch.len()==2 and ch.first().func() in (image,table,grid,align) and ch.last().func()==(context []).func()
        let core=if trailing{ch.first()}else{f.body}
        let tail=if trailing{{set figure.caption(position:top);ch.last()}}else{[]}
        let caption=[#if f.kind==table{[表]}else{[图]}#numf(f)#if f.caption!=none{h(.5em);f.caption.body}]
        if f.kind==table{
          row(caption,pos:center,sticky:true,above:12pt,below:6pt)
          {show block:set block(breakable:true);core}
          tail
        }else{
          block(width:100%,above:12pt,below:6pt,sticky:true,align(center,if core.func()==align{core.body}else{core}))
          row(caption,pos:center)
          tail
        }
      }
    }
  }
}
