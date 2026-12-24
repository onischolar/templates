#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units=authors.map(a=>a.affiliation_list).flatten()
    .map(u=>u.name).filter(has).dedup()
  let aname(a)={
    let ns=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup()
      .map(u=>str(units.position(x=>x==u)+1))
    [#a.name#if units.len()>1 and ns.len()>0{super(ns.join(","))}]
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:28mm,bottom:25.4mm,x:30mm),
    numbering:"1",number-align:center+bottom,footer-descent:25%)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:5.25pt,spacing:5.25pt)
  let row(c,fs:12pt,pitch:18pt,font:zh-serif,weight:"regular",where:left)=block(width:100%,{
    set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:where==left)
    align(where,c)
  })
  row(meta.title,fs:18pt,pitch:25pt,font:zh-serif,weight:"bold",where:center)
  if has(g("subtitle")){
    row([——#g("subtitle")],fs:14pt,pitch:20pt,font:zh-fangsong,where:center)
  }
  if authors.len()>0{
    v(8pt)
    row(authors.map(aname).join("　"),fs:14pt,pitch:20pt,font:zh-kai,where:center)
  }
  if units.len()>0{
    row([（#units.enumerate().map(((i,u))=>[
      #if units.len()>1{[#(i+1). ]}#u]).join("；")）],fs:9pt,pitch:14pt,where:center)
  }
  v(8pt)
  let front(label,content)=block(width:100%,{
    set text(font:zh-serif,size:9pt)
    set par(first-line-indent:0pt,justify:true,leading:4.5pt,spacing:4.5pt)
    [#h(2em)#strong(label)#content]
  })
  if has(s("abstract")){front("摘要：",s("abstract"))}
  if meta.keywords_list.len()>0{front("关键词：",meta.keywords_list.join("；"))}
  if named and (has(g("funding")) or has(g("author_bio"))){
    place(bottom,float:true,clearance:14pt,block(width:100%,{
      line(length:35%,stroke:.5pt)
      if has(g("funding")){row([基金项目：#g("funding")],fs:9pt,pitch:13.5pt)}
      if has(g("author_bio")){row([作者简介：#g("author_bio")],fs:9pt,pitch:13.5pt)}
    }))
  }
  v(12pt)
  let hnum(..ns)={
    let a=ns.pos()
    let n=a.last()
    if a.len()==1{[#numbering("一",n)、]}
    else if a.len()==2{[#h(2em)（#numbering("一",n)）]}
    else if a.len()==3{[#h(2em)#n. ]}
    else{[（#n）]}
  }
  set heading(numbering:hnum,supplement:none)
  show heading:set block(sticky:true,above:5.25pt,below:5.25pt)
  show heading:set text(font:zh-serif,size:10.5pt)
  show heading.where(level:1):set text(font:zh-serif,size:14pt,weight:"regular")
  show heading.where(level:1):set block(above:15.75pt,below:15.75pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(font:zh-strong,size:10.5pt,weight:"regular")
  show heading.where(level:3):set text(font:zh-fangsong,size:10.5pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show quote.where(block:true):q=>block(width:100%,inset:(left:21pt),{
    set text(font:zh-kai,size:10.5pt)
    set par(first-line-indent:0pt,justify:true,leading:5.25pt,spacing:5.25pt)
    q.body
    if q.attribution!=none{align(right,[— #q.attribution])}
  })
  set math.equation(numbering:"(1)",number-align:end)
  // Page-local circled notes in the native footnote context.
  set footnote(numbering:n=>{
    let all=query(footnote)
    let current=all.at(n - 1,default:none)
    let i=if current==none{n}else{
      all.slice(0,n).filter(f=>f.location().page()==current.location().page()).len()
    }
    if i<=20{str.from-unicode(0x245f+i)}else{str(i)}
  })
  set footnote.entry(clearance:12pt,gap:3pt,indent:18pt,separator:line(length:35%,stroke:.5pt))
  let targets=slots.bib_entries.filter(e=>e.target!=none).map(e=>label(e.target))
  // Note citations link to a bibliography by default. In a note-only journal
  // keep the native note marker and remove only redundant reference-list links.
  let clean(b)={
    if b.func()==footnote{clean(b.body)}
    else if b.func()==link and b.dest in targets{clean(b.body)}
    else if b.func()==[].func(){b.children.map(clean).join()}
    else if b.func()==par{par(clean(b.body))}
    else{b}
  }
  let notes(b)={
    if b.func()==footnote{footnote(clean(b.body))}
    else if b.func()==[].func(){b.children.map(notes).join()}
    else if b.func()==par{par(notes(b.body))}
    else{b}
  }
  show link:l=>if l.dest in targets{l.body}else{l}
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,hanging-indent:1.5em,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:6pt)
  show figure:set block(above:10pt,below:10pt)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show table:set text(size:11pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  notes(s("body"))
  if has(s("appendix")){heading(numbering:none)[附录];notes(s("appendix"))}
  if named and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  // Sources are native footnotes. Do not duplicate the generated bibliography.
  if has(s("bib_manual")){
    heading(numbering:none)[补充文献]
    s("bib_manual")
  }
  if named{
    let contact=if has(g("contact")){g("contact")}else{
      authors.filter(a=>has(a.at("email",default:none))).map(a=>[#a.name：#a.email]).join("；")
    }
    if has(contact){row([联系方式：#contact],fs:10.5pt)}
  }
  if named and has(g("contributions")){
    row([#strong[作者贡献声明：]#g("contributions")],fs:9pt,pitch:13.5pt)
  }
  if has(g("ai_disclosure")){
    row([#strong[AIGC使用声明：]#g("ai_disclosure")],fs:9pt,pitch:13.5pt)
  }
  if has(g("title_en")) or (has(s("abstract-en"))){
    v(14pt)
    if has(g("title_en")){
      row(g("title_en"),font:latin-serif,fs:9pt,pitch:13.5pt,weight:"bold",where:left)
    }
    let english-names=authors.filter(a=>has(a.at("name_en",default:none)))
    if english-names.len()>0{
      row(english-names.map(a=>a.name_en).join(", "),font:latin-serif,fs:9pt,pitch:13.5pt,where:right)
    }
    if has(s("abstract-en")){
      row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,fs:9pt,pitch:13.5pt)
    }
    if meta.keywords_en_list.len()>0{
      row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif,fs:9pt,pitch:13.5pt)
    }
  }

}
