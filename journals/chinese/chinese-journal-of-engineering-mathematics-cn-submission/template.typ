#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let unit(a)=a.affiliation_list.map(u=>u.name).filter(has)
  let units=authors.map(unit).flatten().dedup()
  let ids(a)=unit(a).map(n=>str(units.position(x=>x==n)+1)).dedup()
  let cor(a)=has(get("corresponding_index")) and str(authors.position(x=>x==a)+1)==str(get("corresponding_index"))
  let notes=()
  if not meta.is_blind{
    if has(get("funding")){notes.push([基金项目：#get("funding")])}
    if has(get("author_bio")){notes.push([作者简介：#get("author_bio")])}
    if has(get("corresponding")){notes.push([通讯作者：#get("corresponding")])}
    if has(get("contact")){notes.push([联系方式：#get("contact")])}
    for a in authors{
      if has(a.at("email",default:none)){notes.push([#a.name：#a.email])}
    }
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:30mm,y:27mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set footnote.entry(gap:3pt,clearance:9pt,separator:line(length:35%,stroke:.5pt))
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let row(c,fs:12pt,face:zh-serif,weight:"regular",where:left)=block(width:100%,{
    set text(font:face,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:where==left)
    align(where,c)
  })
  row([#meta.title#if notes.len()>0{footnote(numbering:"*",notes.join(linebreak()))}],fs:20pt,face:zh-strong,weight:"bold",where:center)
  set footnote(numbering:n=>str(n - if notes.len()>0{1}else{0}))
  if authors.len()>0{
    row(authors.map(a=>[#a.name#if units.len()>1{super(ids(a).join(","))}#if cor(a){super[\*]}]).join([，]),face:zh-kai,fs:14pt,where:center)
    if units.len()>0{row([（#units.enumerate().map(((i,u))=>if units.len()>1{[#(i+1). #u]}else{u}).join([；])）],fs:11pt,where:center)}
  }
  if has(slot("abstract")){row([#strong[摘　要：]#slot("abstract")],fs:11pt)}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],fs:11pt)}
  if has(get("classification")) or has(get("ams")){
    row([
      #if has(get("classification")){[中图分类号：#get("classification")]}
      #if has(get("ams")){[　AMS(2010)分类号：#get("ams")]}
    ],fs:11pt)
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt,top-edge:14pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading:h=>align(left,h)
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)")
  slot("body")
  if has(slot("appendix")){
    let app-label = [附录]
    let app = slot("appendix")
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
  if not meta.is_blind and has(slot("acknowledgements")){row([致谢：#slot("acknowledgements")],fs:11pt)}
  if has(slot("bib_manual")) or has(slot("bibliography")){
    heading(numbering:none)[参考文献：]
    if has(slot("bib_manual")) and slots.at("bib_entries",default:()).len()==0{slot("bib_manual")}
    else{render-bib(slot("bibliography"),size:10.5pt,leading:5pt,hanging-indent:2em)}
  }
  if has(get("title_en")){row(get("title_en"),face:latin-serif,fs:16pt,weight:"bold",where:center)}
  let ea=authors.filter(a=>has(a.at("name_en",default:"")))
  if ea.len()>0{
    row(ea.map(a=>[#a.name_en#if units.len()>1{super(ids(a).join(","))}#if cor(a){super[\*]}]).join([, ]),face:latin-serif,where:center)
  }
  let eus=units.enumerate().map(((i,u))=>{
    let v=authors.map(a=>a.affiliation_list).flatten().find(x=>x.name==u and has(x.at("name_en",default:"")))
    if v!=none{if units.len()>1{[#(i+1). #v.name_en]}else{v.name_en}}
  }).filter(has)
  if eus.len()>0{row([(#eus.join([; ]))],face:latin-serif,fs:11pt,where:center)}
  if has(slot("abstract-en")){row([#strong[Abstract:] #slot("abstract-en")],face:latin-serif,fs:11pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],face:latin-serif,fs:11pt)}
  if has(get("ams")){row([#strong[AMS(2010) Subject Classification:] #get("ams")],face:latin-serif,fs:11pt)}
  if not meta.is_blind and has(get("funding_en")){row([#strong[Foundation item:] #get("funding_en")],face:latin-serif,fs:10pt)}
}
