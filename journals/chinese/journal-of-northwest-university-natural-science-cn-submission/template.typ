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
  // Both captions are placed together on the journal’s designated side.
  show:oni-figures.with(translated:(image:[Fig.],table:[Tab.]),layout:p=>{
    let cap=block(width:100%,sticky:p.above,below:if p.above{4pt}else{0pt},above:if p.above{0pt}else{4pt},{
      set text(font:zh-serif,size:9pt,top-edge:9pt)
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
      set align(center)
      show figure.caption:set align(center)
      p.captions
    })
    if p.above{p.words;cap;align(center,p.body)}
    else{align(center,p.body);cap}
    if p.note!=none{block(width:100%,above:2pt,align(left,text(size:8.5pt,p.note)))}
    p.footnotes
  })
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let raw=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=raw.dedup(key:u=>u.name)
  let en-unit(u)=raw.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let ids(a,en:false)=a.affiliation_list.filter(u=>has(u.name) and (not en or en-unit(u)!=none)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
  let is-contact(a)=a.at("corresponding",default:false)
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    if has(n){[#n#if units.len()>1 and ids(a,en:en).len()>0{super(ids(a,en:en).join(","))}]}
  }).filter(has).join(if en{[, ]}else{[，]})
  let address(en:false)=units.enumerate().filter(((i,u))=>not en or en-unit(u)!=none).map(((i,u))=>[
    #if units.len()>1{[#(i+1). ]}
    #if en{en-unit(u).name_en}else{u.name}
  ]).join(if en{[; ]}else{[；]})
  let frame=(paper:"a4",margin:(x:25mm,y:24mm),numbering:"1",number-align:center+bottom)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(..frame,columns:if has(slot("body")){2}else{1})
  set columns(gutter:18pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:4.25pt,spacing:4.25pt,justify:true)
  let row(c,fs:9pt,face:zh-serif,where:left,gap:2.5pt,pitch:14.5pt,inset:0pt,weight:"regular")=if has(c){
    block(width:100%,above:gap,below:gap,inset:(x:inset),{
      set text(font:face,size:fs,top-edge:fs,bottom-edge:0pt,weight:weight)
      set par(first-line-indent:0pt,leading:calc.max(1pt,pitch - fs),spacing:calc.max(1pt,pitch - fs),justify:where==left)
      align(where,c)
    })
  }
  let front(note:none)={
    if has(get("article_type")){row([· #get("article_type") ·],fs:10pt,face:zh-serif,where:left,gap:4pt)}
    row([#meta.title#note],fs:18pt,face:zh-strong,where:center,weight:"bold",gap:10pt,pitch:24pt)
    if has(names()){row(names(),fs:12pt,face:zh-kai,where:center,pitch:16pt)}
    if has(address()){row([（#address()）],fs:9.5pt,face:zh-serif,where:center,pitch:14pt)}
    if has(slot("abstract")){row([#strong[摘要]　#slot("abstract")],fs:10pt,pitch:15pt,inset:8pt)}
    if meta.keywords_list.len()>0{row([#strong[关键词]　#meta.keywords_list.join("；")],fs:10pt,pitch:14pt,inset:8pt)}
    if has(get("clc")) or has(get("doi")){
      row([#if has(get("clc")){[#strong[中图分类号：]#get("clc")　]}#if has(get("doi")){[#strong[DOI：]#get("doi")]}],fs:9pt,inset:8pt)
    }
    if has(get("title_en")){row(get("title_en"),fs:14pt,face:latin-serif,where:center,gap:7pt,pitch:18pt,weight:"bold")}
    if has(names(en:true)){row(names(en:true),fs:11pt,face:latin-serif,where:center,pitch:14pt)}
    if has(address(en:true)){row([(#address(en:true))],fs:9pt,face:latin-serif,where:center,pitch:12.5pt)}
    if has(slot("abstract-en")){row([#strong[Abstract]　#slot("abstract-en")],fs:10pt,face:latin-serif,pitch:15pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords]　#meta.keywords_en_list.join("; ")],fs:10pt,face:latin-serif,pitch:14pt)}
  }
  let notes=()
  if not meta.is_blind{
    if has(get("received")){notes.push([#strong[收稿日期：]#get("received")])}
    if has(get("revised")){notes.push([#strong[修回日期：]#get("revised")])}
    if has(get("funding")){notes.push([#strong[基金项目：]#get("funding")])}
    if has(get("author_bio")){notes.push([#strong[第一作者：]#get("author_bio")])}
    let mails=authors.filter(is-contact).map(a=>a.at("email",default:"")).filter(has).dedup()
    let contact=(get("correspondence"),get("contact"),mails.join("; ")).filter(has).join("，")
    if has(contact){notes.push([#strong[通信作者：]#contact])}
  }
  let front-note=if notes.len()>0{
    footnote(numbering:_=>[],{
      set text(font:zh-serif,size:8pt)
      set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
      for n in notes{n;parbreak()}
    })
  }
  context{
    let w=160mm
    if not has(slot("body")){
      front(note:front-note)
      if notes.len()>0{counter(footnote).update(0)}
    }else if measure(front(),width:w).height>620pt{
      set page(..frame,columns:1)
      front(note:front-note)
      if notes.len()>0{counter(footnote).update(0)}
    }else{
      place(top,scope:"parent",float:true,clearance:8pt,front())
      if notes.len()>0{
        front-note
        counter(footnote).update(0)
      }
    }
  }
  set footnote.entry(separator:line(length:30%,stroke:.5pt),clearance:5pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:7.5pt,top-edge:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:10.5pt,top-edge:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt,top-edge:12pt)
  show heading.where(level:2):set text(size:10.5pt,top-edge:10.5pt)
  show heading:set par(first-line-indent:0pt,leading:5.25pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:1):h=>{
    if h.numbering!=none and h.body in ([引言],[前言],[序言]){
      counter(heading).update(0)
    }else{h}
  }
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  if has(slot("body")){slot("body")}
  if not meta.is_blind and has(slot("acknowledgements")){row([#strong[致谢：]#slot("acknowledgements")],fs:9pt,pitch:13.5pt)}
  if has(slot("appendix")){render-appendix(slot("appendix"))}
  if has(slot("bibliography")) or has(slot("bib_manual")){
    block(width:100%,above:6pt,below:4pt,sticky:true,text(font:zh-strong,size:10.5pt)[参考文献])
    let manual=slot("bib_manual")
    render-bib(slot("bibliography"),size:9pt,leading:4.5pt,hanging-indent:1.5em)
  }

}
