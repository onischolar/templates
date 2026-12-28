#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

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
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:p=>{
    let cap=block(width:100%,sticky:p.above,align(center,p.captions))
    let note=if p.note!=none { block(width:100%,above:2pt,align(left,text(size:7.5pt,p.note))) }
    if p.above { p.words; cap; p.body; note } else { p.body; note; cap }
    p.footnotes
  })
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let raw-units=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=raw-units.dedup(key:u=>u.name)
  let ids(a)=a.affiliation_list.filter(u=>has(u.name)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
  let en-unit(u)=raw-units.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let names(en:false)=authors.filter(a=>not en or has(a.at("name_en",default:""))).map(a=>[
    #if en and has(a.at("name_en",default:"")){a.name_en}else{a.name}#if ids(a).len()>0{super(ids(a).join(","))}
  ]).join(if en{[, ]}else{[　]})
  let addresses(en:false)=units.enumerate().filter(((i,u))=>not en or en-unit(u)!=none).map(((i,u))=>[
    #(i+1). #if en{en-unit(u).name_en}else{u.name}
  ]).join(if en{[; ]}else{[；]})
  let notes=()
  if authors.len()>0{
    for (key,label) in (("received","收稿日期"),("revised","改回日期"),("funding","基金项目"),("author_bio","第一作者"),("corresponding","通信作者")){
      if has(get(key)){notes.push([#label：#get(key)])}
    }
    for a in authors{
      if has(a.at("email",default:"")){notes.push([#a.name　E-mail: #a.email])}
    }
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:16.5mm,y:23.5mm),numbering:"1")
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.1pt,spacing:5.1pt,justify:true)
  set footnote.entry(separator:line(length:35%,stroke:.5pt),clearance:6pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(size:7.5pt,top-edge:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  let row(c,fs:9pt,face:zh-serif,where:left,gap:4pt,weight:"regular",inset:0pt,indent:0pt)=block(width:100%,above:gap,below:gap,inset:(x:inset),{
    set text(font:face,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:(amount:indent,all:true),leading:calc.max(15.6pt-fs,3pt),spacing:calc.max(15.6pt-fs,3pt),justify:where==left)
    align(where,c)
  })
  row([#meta.title#if notes.len()>0{footnote(numbering:_=>"",notes.join(linebreak()))}],fs:22pt,face:zh-strong,where:center,gap:8pt)
  if notes.len()>0{counter(footnote).update(0)}
  if authors.len()>0{row(names(),fs:14pt,face:zh-kai,where:center)}
  if units.len()>0{row([（#addresses()）],fs:9pt,where:center)}
  if has(slot("abstract")){row([#text(font:zh-strong)[摘　要：]#slot("abstract")],fs:10.5pt,inset:9pt)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],fs:10.5pt,inset:9pt)}
  if has(get("classification")) or has(get("document_code")) or has(get("article_number")){
    row([
      #if has(get("classification")){[#strong[中图分类号：]#get("classification")　]}
      #if has(get("document_code")){[#strong[文献标识码：]#get("document_code")　]}
      #if has(get("article_number")){[#strong[文章编号：]#get("article_number")]}
    ],fs:10.5pt,inset:9pt)
  }
  if has(get("title_en")){row(get("title_en"),fs:14pt,face:latin-serif,where:center,weight:"regular",gap:7pt)}
  if authors.any(a=>has(a.at("name_en",default:""))){row(names(en:true),fs:9pt,face:latin-serif,where:center)}
  if units.any(u=>en-unit(u)!=none){row([(#addresses(en:true))],fs:9pt,face:latin-serif,where:center)}
  if has(slot("abstract-en")){row([#strong[Abstract:] #slot("abstract-en")],face:latin-serif,fs:10.5pt,inset:9pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],face:latin-serif,fs:10.5pt,inset:9pt)}
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(size:14pt,top-edge:14pt)
  show heading.where(level:2):set text(size:12pt,top-edge:12pt)
  show heading.where(level:3):set text(font:zh-kai,size:10.5pt,top-edge:10.5pt)
  show heading:set par(first-line-indent:0pt,leading:2.1pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:1): h => {
    if h.body in ([引言],[引 言],[引　言]) {
      counter(heading).update(0)
    } else { h }
  }
  set figure(numbering:"1",gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt,top-edge:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
  show figure:set block(above:4pt,below:4pt)
  set table(align:center+top)
  show table.cell:set text(size:7.5pt,font:zh-serif,weight:"regular")
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  slot("body")
  if has(slot("appendix")){render-appendix(slot("appendix"))}
  if not meta.is_blind and has(slot("acknowledgements")){row([#strong[致谢：]#slot("acknowledgements")])}
  if has(slot("bib_manual")) or has(slot("bibliography")){
    block(sticky:true,above:6pt,below:4pt,align(left,text(font:zh-strong,size:14pt)[参考文献]))
    if has(slot("bib_manual")) and slots.at("bib_entries",default:()).len()==0{
      set text(size:7.5pt,top-edge:7.5pt)
      set par(first-line-indent:0pt,hanging-indent:14pt,leading:1.5pt,spacing:1.5pt,justify:false)
      slot("bib_manual")
    }else{render-bib(slot("bibliography"),size:7.5pt,leading:3pt,hanging-indent:14pt)}
  }
}
