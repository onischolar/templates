#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E6%94%BF%E6%B2%BB%E7%BB%8F%E6%B5%8E%E5%AD%A6%E8%AF%84%E8%AE%BA/%E6%94%BF%E6%B2%BB%E7%BB%8F%E6%B5%8E%E5%AD%A6%E8%AF%84%E8%AE%BA.csl")
  let emit-auto = other-style and (slots.bib_entries.len() > 0 or slots.at("bib_manual", default: none) not in (none, [], [ ]))
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let records=authors.map(a=>a.affiliation_list).flatten()
  let has(x)=x not in (none,[],(), "")
  let units=records.map(x=>x.name).filter(has).dedup()
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let fs=10.5pt
  let pitch=14.4pt
  let lead=pitch - fs
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"1")
  set text(font:zh-serif,lang:"zh",size:fs,top-edge:fs,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let row(c,size:fs,p:pitch,font:zh-serif,weight:"regular",style:"normal",pos:left,
      above:0pt,below:0pt,indent:0pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,style:style,top-edge:size,bottom-edge:0pt)
      let ld=calc.max(2pt,p - size)
      set par(first-line-indent:0pt,leading:ld,spacing:ld,justify:pos==left)
      align(pos,[#if indent>0pt{h(indent)}#c])
    })
  }
  let names(en:false)=authors.filter(a=>not en or has(a.at("name_en",default:""))).map(a=>{
    let raw=if en{a.name_en}else{a.name}
    let n=if not en and raw.clusters().len()==2 and raw.match(regex("^[\u{4e00}-\u{9fff}]{2}$"))!=none{
      raw.clusters().join("　　")
    }else{raw}
    let ids=a.affiliation_list.map(x=>units.position(u=>u==x.name)).filter(x=>x!=none).dedup()
    [#n#if units.len()>1 and ids.len()>0{super(ids.map(i=>str(i+1)).join(","))}]
  }).join(if en{[　　]}else{[　　]})
  let addresses(en:false)=units.enumerate().map(((i,n))=>{
    let rec=records.find(x=>x.name==n and has(x.at("name_en",default:"")))
    let v=if not en{n}else if rec!=none{rec.name_en}else{""}
    if has(v){[#if units.len()>1{[#(i+1). ]}#v]}
  }).filter(has).join(if en{[; ]}else{[；]})
  // The current editor's rules put citations in page footnotes, not a second bibliography.
  let targets=slots.bib_entries.filter(e=>e.target!=none).map(e=>label(e.target))
  show link:it=>if not other-style and it.dest in targets{it.body}else{it}
  if meta.at("output_part", default: "manuscript") == "reference-list" {
    set par(first-line-indent: 0pt)
    align(center, strong[参考文献核对稿])
    [本稿用于参考文献核对，不属于该刊脚注式投稿正文。自动引注仍按所选样式在正文中排印；如样式提供文末书目，此处一并列出。]
    parbreak()
    if slots.at("bibliography", default: none) not in (none, [], [ ]) { slots.at("bibliography", default: none) }
    else { [本稿未录入独立书目；请在正文查看自动引注。] }
    return
  }
  let star(_)=text("*")
  let blank(_)=text("")
  let circ(n)=if n<=20{str.from-unicode(9311+n)}else if n<=35{str.from-unicode(12860+n)}else if n<=50{str.from-unicode(12941+n)}else{str(n)}
  set footnote.entry(separator:line(length:32%,stroke:.4pt),gap:3pt,clearance:10pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.4pt,spacing:3.4pt,justify:false)
  show footnote.entry:it=>{show super:s=>s.body;pad(left:18pt,it)}
  row(meta.title,size:22pt,p:30pt,font:zh-serif,pos:center,above:7pt,below:7pt,sticky:true)
  if has(g("subtitle")){row([——#g("subtitle")],size:14pt,p:19pt,font:zh-fangsong,pos:center,below:pitch,sticky:true)}
  if authors.len()>0{
    row(names(),size:14pt,p:19pt,font:zh-kai,pos:center,below:4pt)
    if has(addresses()){row([（#addresses()）],size:9pt,p:12.4pt,font:zh-fangsong,pos:center,below:pitch)}
  }
  if has(s("abstract")){row([#text(font:zh-strong)[摘　要：]#s("abstract")],size:9pt,p:12.4pt,indent:18pt)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],size:9pt,p:12.4pt,indent:18pt)}
  let marks=(
    if has(g("classification")){[#text(font:zh-strong)[中图分类号：]#g("classification")]},
    if has(g("document_code")){[#text(font:zh-strong)[文献标识码：]#g("document_code")]},
    if has(g("article_number")){[#text(font:zh-strong)[文章编号：]#g("article_number")]},
  ).filter(has)
  if marks.len()>0{row(marks.join(h(1.5em)),size:9pt,p:12.4pt,indent:18pt)}
  let notes={
    if named{
      for (k,t) in (("received","收稿日期"),("author_bio","作者简介"),("funding","基金项目")){
        if has(g(k)){row([#text(font:zh-strong)[#t：]#text(font:zh-kai,g(k))],size:9pt,p:12.4pt)}
      }
    }
  }
  if has(notes){footnote(numbering:blank,notes)}
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else{numbering("（1）",n.last())}
  })
  show heading:set block(sticky:true,above:pitch/2,below:pitch/2)
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading.where(level:1):set text(font:zh-fangsong,size:14pt,weight:"regular")
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:2):h=>pad(left:2em,h)
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:3):h=>pad(left:2em,h)
  show heading.where(level:4):set text(font:zh-serif,size:10.5pt,weight:"regular")
  set figure(numbering:"1",gap:5pt)
  show figure:set block(above:pitch,below:pitch)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  set table(align:left+top,inset:(x:2pt,y:2pt))
  show table:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  s("body")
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
  if emit-auto{parbreak();slots.at("bibliography",default:none)}
  else if slots.at("bib_manual", default: none) not in (none, [], [ ]) {
    parbreak()
    if meta.at("output_part", default: "complete") == "complete" {
      [手录文献核对（不属于投稿正文；请选「投稿正文」导出正式稿）：]
      parbreak()
      slots.at("bib_manual", default: none)
    } else {
      [本刊采用脚注引文。手录文献未列入投稿正文，请选「完整核对稿」或「参考文献核对稿」查看全文。]
    }
  }
  if named and has(s("acknowledgements")){row([致谢：#s("acknowledgements")],above:pitch/2)}
  if has(g("title_en")){row(g("title_en"),size:14pt,p:19pt,font:latin-serif,weight:"bold",pos:center,above:pitch/2,below:pitch/2,sticky:true)}
  if authors.len()>0 and has(names(en:true)){row(names(en:true),size:12pt,p:16pt,font:latin-serif,pos:center,below:4pt,sticky:true)}
  if authors.len()>0 and has(addresses(en:true)){row([(#addresses(en:true))],size:10.5pt,p:pitch,font:latin-serif,style:"italic",pos:center,below:pitch)}
  if has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
}
