#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let ok(x)=x not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(ok).dedup()
  let translation(u)=all.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let num(u)=str(units.position(x=>x==u)+1)
  let names(en:false)=authors.map(a=>{
    let name=a.at(if en{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or translation(u)!=none)).dedup().map(num)
    if ok(name){[#name#if units.len()>1 and ids.len()>0{super(ids.join(","))}]}
  }).filter(ok).join(if en{", "}else{"　"})
  let addresses(en:false)={
    let items=units.filter(u=>not en or translation(u)!=none).map(u=>[
      #if units.len()>1{[#num(u). ]}#if en{translation(u).name_en}else{u}
    ])
    if items.len()>0{[(#items.join(if en{[; ]}else{[；]}))]}
  }
  let row(c,size:12pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:0pt,sticky:false)=if ok(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:18pt-size,spacing:6pt,justify:pos==left)
      align(pos,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set footnote.entry(separator:line(length:30%,stroke:.5pt),gap:4pt,clearance:10pt)
  show footnote.entry:set text(font:zh-serif,size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  row(meta.title,size:18pt,font:zh-strong,weight:"bold",pos:center,above:8pt,below:12pt,sticky:true)
  if authors.len()>0{
    row(names(),pos:center,sticky:true)
    row(addresses(),size:11pt,pos:center,below:6pt)
    if ok(g("funding")){row([基金项目：#g("funding")],size:10.5pt)}
    if ok(g("contact")){row([联系方式：#g("contact")],size:10.5pt)}
  }
  if ok(s("abstract")){row([#strong[摘要：]#s("abstract")],size:11pt)}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],size:11pt)}
  if ok(g("clc")){row([#strong[中图分类号：]#g("clc")],size:11pt)}
  let hnum(..ns)={
    let a=ns.pos();let n=a.last()
    if a.len()==1{[#numbering("一",n)、]}
    else if a.len()==2{[（#numbering("一",n)）]}
    else if a.len()==3{[#n、]}
    else{[（#n）]}
  }
  set heading(numbering:hnum)
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(gap:5pt,placement:none)
  show figure:set block(above:12pt,below:12pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table:set text(size:11pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  if ok(s("body")){s("body")}
  if ok(s("appendix")){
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
  if not meta.is_blind and ok(s("acknowledgements")){row([致谢：#s("acknowledgements")])}
  let entries=slots.at("bib_entries",default:())
  let manual=slots.at("bib_manual",default:none)
  if entries.len()>0 or ok(manual){
    row([参考文献],font:zh-strong,weight:"bold",above:12pt,sticky:true)
    set text(size:11pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:true)
    let numbered=meta.at("style",default:none) not in (none,"","gb-t-7714-2015-author-date") and entries.any(e=>e.label!=none)
    let sorted=if numbered {entries}else{entries.filter(e=>e.lang=="zh").sorted(key:e=>e.order)+entries.filter(e=>e.lang!="zh").sorted(key:e=>e.order)}
    let corrections=g("reference_text").split("\n").map(l=>l.split("｜")).filter(x=>x.len()==2 and ok(x.last()))
    let items=sorted.enumerate().map(((i,e))=>{
      let exact=corrections.find(x=>x.first()==e.key)
      if not numbered {e.insert("label",[#(i+1).])}
      if exact!=none{e.insert("body",text(exact.last()))}
      e
    })
    if items.len()>0{oni-bib-default(mode:"hanging",entries:items,leading:6pt)}
    if ok(manual){render-bib(manual,size:11pt,leading:6pt)}
  }
  row(g("title_en"),size:14pt,font:latin-serif,weight:"bold",pos:center,above:14pt,sticky:true)
  if authors.len()>0{
    row(names(en:true),font:latin-serif,pos:center,sticky:true)
    row(addresses(en:true),size:11pt,font:latin-serif,pos:center)
  }
  if ok(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],size:11pt,font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],size:11pt,font:latin-serif)}
  if ok(g("jel")){row([#strong[JEL Classification:] #g("jel")],size:11pt,font:latin-serif)}
}
