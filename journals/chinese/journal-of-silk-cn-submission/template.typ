#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show: oni-caption-en-above
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,[],(),"")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let all=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=all.dedup(key:u=>u.name)
  let labels=g("unit_labels").split("\n").map(l=>l.split("｜")).filter(l=>l.len()==2 and has(l.last()))
  let label(u)={
    let m=labels.find(a=>a.first()==u.name)
    if m!=none{m.last()}else{str(units.position(x=>x.name==u.name)+1)}
  }
  let enunit(u)=all.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let names(en:false)=authors.filter(a=>not en or has(a.at("name_en",default:""))).map(a=>{
    let idx=a.affiliation_list.filter(u=>has(u.name)).map(label).dedup()
    [#if en{a.name_en}else{a.name}#if (units.len()>1 or labels.len()>0) and idx.len()>0{super(idx.join(","))}]
  }).join(if en{[, ]}else{[，]})
  let addresses(en:false)=units.filter(u=>not en or enunit(u)!=none).map(u=>[
    #if units.len()>1 or labels.len()>0{[#label(u). ]}#if en{enunit(u).name_en}else{u.name}
  ]).join(if en{[; ]}else{[；]})
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",above:0pt,below:4pt,pos:left,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(2pt,15.6pt - size),spacing:2.5pt,justify:pos==left)
      align(pos,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:30mm,bottom:20mm,left:17mm,right:20mm),numbering:"1",
    number-align:center+bottom,footer-descent:7pt,header-ascent:12.5pt,
    header:block(width:100%,{
      set par(first-line-indent:0pt,leading:2pt,spacing:0pt)
      align(center,[#text(font:zh-strong,size:11pt,weight:"bold")[丝绸] #linebreak()
        #text(font:latin-serif,size:9pt)[Journal of Silk]])
      v(2pt)
      line(length:100%,stroke:.5pt)
    }))
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.1pt,spacing:5.1pt,justify:true)
  show footnote.entry:set text(size:9pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt,justify:false)
  set footnote.entry(indent:0pt,clearance:12pt,gap:3pt)
  v(15.4pt)
  row(meta.title,size:18pt,font:zh-strong,weight:"bold",pos:center,below:10pt,sticky:true)
  if has(g("title_en")){row(g("title_en"),font:latin-serif,size:12pt,weight:"bold",pos:center,below:8pt,sticky:true)}
  if authors.len()>0{row(names(),font:zh-strong,size:12pt,pos:center,below:6pt,sticky:true)}
  if units.len()>0{row([（#addresses()）],pos:center,below:8pt,sticky:true)}
  if has(s("abstract")){row([#strong[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],size:9pt)}
  if has(g("classification")) or has(g("document_code")) or has(g("article_number")){
    row([#if has(g("classification")){[#strong[中图分类号：]#g("classification")　]}
      #if has(g("document_code")){[#strong[文献标志码：]#g("document_code")　]}
      #if has(g("article_number")){[#strong[文章编号：]#g("article_number")]}],size:9pt)
  }
  if has(g("received_date")) or has(g("revised_date")){
    row([#if has(g("received_date")){[#strong[收稿日期：]#g("received_date")　]}
      #if has(g("revised_date")){[#strong[修回日期：]#g("revised_date")]}],size:9pt)
  }
  if named{
    if has(g("funding")){row([#strong[基金项目：]#g("funding")],size:9pt)}
    let corr=authors.filter(a=>a.at("corresponding",default:false)).map(a=>[
      #a.name#if has(a.at("email",default:"")){[，#a.email]}
    ])
    if has(g("author_bio")) or has(g("corresponding")) or corr.len()>0{
      row([#if has(g("author_bio")){[#strong[作者简介：]#g("author_bio")。]}
        #if has(g("corresponding")){[#strong[通信作者：]#g("corresponding")]}else if corr.len()>0{[#strong[通信作者：]#corr.join("；")]}],size:9pt,below:8pt)
    }
  }
  set heading(numbering:"1.1")
  show heading:set text(size:10.5pt,font:zh-serif,weight:"regular")
  show heading.where(level:1):set text(font:zh-strong,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:false)
  show heading:set block(sticky:true,above:5.1pt,below:5.1pt)
  show figure:set block(above:5pt,below:5pt)
  set figure(gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:3pt,y:2pt))
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt)
  set math.equation(numbering:"(1)",supplement:[式])
  if has(s("body")){
    show heading.where(level:1):h=>context{
      let first=query(heading.where(level:1)).first(default:none)
      if h.body in ([引言],[前言]) and first!=none and h.location()==first.location(){counter(heading).update(0)}else{h}
    }
    s("body")
  }
  if has(s("appendix")){
    let app-label = [附录]
    let app = s("appendix")
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
  }
  if named and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  if has(s("bibliography")){
    heading(numbering:none)[参考文献：]
    let tr=g("reference_translation").split("\n").map(l=>l.split("｜")).filter(l=>l.len()==2 and has(l.last()))
    let ov=g("reference_text").split("\n").map(l=>l.split("｜")).filter(l=>l.len()==2 and has(l.last()))
    if (tr.len()>0 or ov.len()>0) and slots.bib_entries.len()>0{
      let entries=slots.bib_entries.map(e=>{
        let v=tr.find(l=>l.first()==e.key)
        let o=ov.find(l=>l.first()==e.key)
        if o!=none{e.insert("body",if e.label==none{[#text("["+str(e.index)+"] ")#text(o.last())]}else{text(o.last())})}
        if e.lang=="zh" and v!=none{e.insert("body",[#e.body#linebreak()#text(v.last(),font:latin-serif)])}
        e
      })
      set text(size:9pt)
      render-bib(s("bib_manual"),size:9pt,leading:1.8pt)
      oni-bib-default(entries:entries,leading:1.8pt)
    }else{render-bib(s("bibliography"),size:9pt,leading:1.8pt)}
  }
  if has(s("abstract-en")) or meta.keywords_en_list.len()>0 {
    if has(g("title_en")){row(g("title_en"),font:latin-serif,size:12pt,weight:"bold",pos:center,above:12pt,sticky:true)}
    if authors.any(a=>has(a.at("name_en",default:""))){row(names(en:true),font:latin-serif,pos:center,sticky:true)}
    if units.any(u=>enunit(u)!=none){row([(#addresses(en:true))],font:latin-serif,pos:center,size:10.5pt,sticky:true)}
    if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  if has(s("other")){s("other")}
}
