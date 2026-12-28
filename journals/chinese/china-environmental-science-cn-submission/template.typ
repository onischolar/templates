#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show:oni-academic-defaults
  show: oni-caption-en-above
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],(),"")
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let allunits=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=allunits.dedup(key:u=>u.name)
  let enunit(u)=allunits.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let names(en:false)=authors.filter(a=>not en or has(a.at("name_en",default:""))).map(a=>{
    let ids=a.affiliation_list.filter(u=>has(u.name)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
    [#if en {a.name_en}else{a.name}#if (units.len()>1 and ids.len()>0) or a.at("corresponding",default:false) {
      super([#if units.len()>1 and ids.len()>0 {ids.join(",")}#if a.at("corresponding",default:false) {"*"}])
    }]
  }).join(if en {[, ]}else{[，]})
  let addresses(en:false)=units.enumerate().filter(((i,u))=>not en or enunit(u)!=none).map(((i,u))=>[
    #if units.len()>1 { [#(i+1). ] }#if en {enunit(u).name_en}else{u.name}
  ]).join(if en {[; ]}else{[；]})
  let row(c,size:10.5pt,font:zh-serif,pos:left,above:2pt,below:2pt,bold:false,inset:0pt)=block(
    width:100%,above:above,below:below,inset:(x:inset),{
      set par(first-line-indent:0pt,leading:calc.max(3pt,14pt-size),justify:pos==left)
      align(pos,text(c,font:font,size:size,weight:if bold {"bold"}else{"regular"},top-edge:size,bottom-edge:0pt))
    }
  )
  set document(title:meta.title,author:authors.map(a=>a.name))
  let frame=(paper:"a4",margin:(left:56.7pt,right:54pt,top:65pt,bottom:57pt),
    numbering:"1",number-align:center+bottom,footer-descent:10pt,
    header:context {
      if counter(page).get().first()>1 and has(g("short_title")) {
        align(left,text(g("short_title"),font:zh-serif,size:9pt))
      }
    })
  set page(..frame,columns:2)
  set columns(gutter:16pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6.5pt,spacing:6.5pt,justify:true)
  show footnote.entry:set text(size:7.5pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set footnote.entry(indent:0pt,clearance:12pt,gap:3pt)
  let notes=if named {
    let corr=authors.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:""))).map(a=>[#a.name，#a.email])
    (
      if has(g("received_date")) {[收稿日期：#g("received_date")]}else{none},
      if has(g("funding")) {[基金项目：#g("funding")]}else{none},
      if has(g("corresponding_details")) {[\* 责任作者：#g("corresponding_details")]}
      else if corr.len()>0 {[\* 责任作者：#corr.join([；])]}else{none},
    ).filter(has)
  }else{()}
  let front=block(width:100%,{
    row(meta.title,font:zh-strong,size:18pt,bold:true,above:6pt,below:10pt)
    if authors.len()>0 {row(names(),size:10.5pt,below:4pt)}
    if units.len()>0 {row(addresses(),size:9pt,below:10pt)}
    if has(s("abstract")) {row([#strong[摘要：]#s("abstract")],size:7.5pt)}
    if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")],size:7.5pt)}
    let code=g("document_code")
    if has(g("classification")) or has(code) or has(g("article_number")) {
      row([#if has(g("classification")) {[#strong[中图分类号：]#g("classification")　]}
        #if has(code) {[#strong[文献标识码：]#code　]}
        #if has(g("article_number")) {[#strong[文章编号：]#g("article_number")]}],size:7.5pt)
    }
    if has(g("title_en")) {row(g("title_en"),font:latin-serif,size:9pt,bold:true,above:7pt,below:3pt)}
    if authors.any(a=>has(a.at("name_en",default:""))) {row(names(en:true),font:latin-serif,size:9pt)}
    if units.any(u=>enunit(u)!=none) {row(addresses(en:true),font:latin-serif,size:9pt)}
    if has(s("abstract-en")) {row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,size:9pt)}
    if meta.keywords_en_list.len()>0 {row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt)}
  })
  context {
    if measure(front,width:484pt).height>600pt {set page(..frame,columns:1);front}
    else {place(top,scope:"parent",float:true,clearance:8pt,front)}
  }
  if notes.len()>0 {footnote(numbering:_=>"",notes.join(linebreak()));counter(footnote).update(0)}
  set heading(numbering:"1.1")
  show heading:it=>block(width:100%,sticky:true,above:if it.level==1 {8pt}else{5pt},below:6.5pt,{
    set par(first-line-indent:0pt,leading:6.5pt,spacing:6.5pt,justify:true)
    let mark=if it.numbering!=none {context [#counter(heading).display(it.numbering)#h(.6em)]}else{[]}
    text(font:if it.level==1 {zh-strong}else{zh-serif},size:10.5pt,weight:if it.level==1 {"bold"}else{"regular"},[#mark#it.body])
  })
  show figure:set block(above:6pt,below:6pt)
  show figure.where(scope:"parent"):f=>{f;place.flush()}
  set figure(gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:7.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:3pt,y:2pt))
  show table:set text(size:7.5pt)
  show table:set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt)
  set math.equation(numbering:"(1)",supplement:[式])
  if has(s("body")) {
    show heading.where(level:1):h=>context {
      let first=query(heading.where(level:1)).first(default:none)
      if h.body==[引言] and first!=none and h.location()==first.location() {counter(heading).update(0)}else{h}
    }
    slots.body
  }
  if has(s("appendix")) {render-appendix(s("appendix"))}
  if named and has(s("acknowledgements")) {heading(numbering:none)[致谢];s("acknowledgements")}
  if has(s("bibliography")) {
    heading(numbering:none)[参考文献]
    let tr=g("reference_translation").split("\n").map(l=>l.split("｜")).filter(x=>x.len()==2 and has(x.last()))
    let overrides=g("reference_text").split("\n").map(l=>l.split("｜")).filter(x=>x.len()==2 and has(x.last()))
    if (tr.len()>0 or overrides.len()>0) and slots.bib_entries.len()>0 {
      let entries=slots.bib_entries.map(e=>{
        let o=overrides.find(x=>x.first()==e.key)
        let v=tr.find(x=>x.first()==e.key)
        if o!=none {e.insert("body",if e.label==none {[#text("["+str(e.index)+"] ")#text(o.last())]}else{text(o.last())})}
        if e.lang=="zh" and v!=none {e.insert("body",[#e.body#linebreak()#text(v.last(),font:latin-serif)])}
        e
      })
      set text(size:7.5pt)
      render-bib(s("bib_manual"),size:7.5pt,leading:5.5pt)
      oni-bib-default(entries:entries,leading:5.5pt)
    }else{render-bib(s("bibliography"),size:7.5pt,leading:5.5pt)}
  }
  if named and has(g("author_bio")) {row([#strong[作者简介：]#g("author_bio")],size:7.5pt,above:6pt)}
  if has(s("other")) {s("other")}
}
