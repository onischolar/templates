#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  // Both captions are placed together on the journal’s designated side.
  show:oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:p=>{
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
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:90pt,y:72pt))
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.1pt,spacing:5.1pt,justify:true)
  let row(c,fs:9pt,face:zh-serif,where:left,above:0pt,below:0pt,pitch:15.6pt,weight:"regular",sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:face,size:fs,top-edge:fs,bottom-edge:0pt,weight:weight)
      set par(first-line-indent:0pt,leading:calc.max(1pt,pitch - fs),spacing:calc.max(1pt,pitch - fs),justify:where==left)
      align(where,c)
    })
  }
  row(meta.title,fs:14pt,face:zh-strong,where:center,weight:"bold",above:15.6pt,below:9pt,pitch:17pt,sticky:true)
  row(names(),fs:10.5pt,where:center,below:8pt)
  if has(address()){row([（#address()）],where:center,below:10pt)}
  if has(slot("abstract")){row([#strong[摘要：]#slot("abstract")],above:7.8pt)}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],above:7.8pt)}
  if not meta.is_blind{
    if has(get("author_bio")){row([#strong[第一作者简介：]#get("author_bio")],above:7.8pt)}
    let mails=authors.filter(is-contact).map(a=>a.at("email",default:"")).filter(has).dedup()
    let contact=(get("correspondence"),get("contact"),mails.join("；")).filter(has).join("；")
    if has(contact){row([#strong[通信作者：]#contact],above:7.8pt)}
    if has(get("funding")){row([#strong[基金项目：]#get("funding")],above:7.8pt)}
    row(get("funding_en"),face:latin-serif,above:7.8pt)
  }
  row(get("title_en"),fs:10.5pt,face:latin-serif,where:center,weight:"bold",above:18pt,below:8pt,sticky:true)
  row(names(en:true),fs:10.5pt,face:latin-serif,where:center,below:8pt)
  if has(address(en:true)){row([(#address(en:true))],face:latin-serif,where:center,below:10pt)}
  if has(slot("abstract-en")){row([#strong[Abstract: ]#slot("abstract-en")],face:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join(", ")],face:latin-serif,above:7.8pt,below:10pt)}
  set footnote.entry(separator:line(length:30%,stroke:.5pt),clearance:5pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:7.5pt,top-edge:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,weight:"regular")
  show heading.where(level:1):set text(size:12pt,top-edge:12pt)
  show heading.where(level:2):set text(font:zh-strong,size:10.5pt,top-edge:10.5pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-kai)
  show heading:set par(first-line-indent:0pt,leading:5.25pt,justify:false)
  show heading:set block(above:5.1pt,below:5.1pt,sticky:true)
  show heading.where(level:1):h=>{
    if h.numbering!=none and h.body in ([引言],[前言],[序言]){
      block(width:100%,sticky:true,[0 #h.body])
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
  if has(slot("bibliography")) or has(slot("bib_manual")){
    block(width:100%,above:6pt,below:4pt,sticky:true,text(font:zh-strong,size:10.5pt)[参考文献])
    let manual=slot("bib_manual")
    render-bib(slot("bibliography"),size:9pt,leading:4.5pt,hanging-indent:1.5em)
  }

}
