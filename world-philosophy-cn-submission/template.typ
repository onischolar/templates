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
  set page(width:210mm,height:291mm,margin:(top:26mm,bottom:29mm,x:27.5mm),
    numbering:"1",number-align:center+bottom,footer-descent:25%)
  set text(font:zh-serif,size:11.74pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:5.46pt,spacing:5.46pt)
  let row(c,fs:11.74pt,pitch:17.2pt,font:zh-serif,weight:"regular",where:left)=block(width:100%,{
    set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:where==left)
    align(where,c)
  })
  if has(g("section")){row(g("section"),fs:13.68pt,font:zh-strong)}
  v(10pt)
  let star=if named and has(g("funding")){super("*")}else{[]}
  row([#meta.title#if not has(g("subtitle")){star}],fs:19.7pt,pitch:25pt,
    font:zh-serif,where:right)
  if has(g("subtitle")){
    row([——#g("subtitle")#star],fs:13.97pt,pitch:20pt,where:right)
  }
  if authors.len()>0{
    v(8pt)
    row([#authors.map(a=>a.name).join("　") / 文],
      fs:13.68pt,pitch:19pt,font:zh-kai,where:right)
  }
  v(12pt)
  block(width:100%,inset:(x:8.4mm),{
    if has(s("abstract")){
      row([#text(font:zh-strong)[提　要：]#s("abstract")],font:zh-kai)
    }
    if meta.keywords_list.len()>0{
      row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],font:zh-kai)
    }
    if has(g("classification")) or has(g("document_code")){
      row([#if has(g("classification")){[中图分类号：#g("classification")]}
        #if has(g("document_code")){[　　文献标识码：#g("document_code")]}],
        font:zh-strong)
    }
  })
  if has(g("translated_source")){row([译文出处：#g("translated_source")],fs:10.5pt)}
  if named and has(g("funding")){
    place(bottom,float:true,clearance:14pt,block(width:100%,{
      line(length:100%,stroke:.4pt)
      row([#text("*")　#g("funding")],fs:9pt,pitch:13pt,font:zh-fangsong)
    }))
  }
  v(12pt)
  let hnum(..ns)={
    let a=ns.pos()
    let n=a.last()
    if a.len()==1{[#numbering("一",n)、]}
    else if a.len()==2{[（#numbering("一",n)）]}
    else if a.len()==3{[#n. ]}
    else{[（#n）]}
  }
  set heading(numbering:hnum,supplement:none)
  show heading:set text(font:zh-serif,size:12pt)
  show heading.where(level:1):set text(font:zh-strong,size:11.84pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:6pt,below:6pt)
  show heading:set par(first-line-indent:0pt,justify:false)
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
  set footnote.entry(clearance:12pt,gap:3pt,indent:0pt,separator:line(length:35%,stroke:.5pt))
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
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  notes(s("body"))
  if has(s("appendix")){heading(numbering:none)[附录];notes(s("appendix"))}
  if named and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  // Sources are native footnotes. Do not duplicate the generated bibliography.
  if has(s("bib_manual")){
    heading(numbering:none)[补充文献]
    s("bib_manual")
  }
  if named and units.len()>0{
    row([（作者单位：#authors.filter(a=>a.affiliation_list.map(u=>u.name).any(has)).map(a=>[#a.name，#a.affiliation_list.map(u=>u.name).filter(has).dedup().join("；")]).join("；")）],where:left)
  }
  if named and has(g("author_bio")){row([作者简介：#g("author_bio")],fs:10.5pt)}
  if named{
    let contact=if has(g("contact")){g("contact")}else{
      authors.filter(a=>has(a.at("email",default:none))).map(a=>[#a.name：#a.email]).join("；")
    }
    if has(contact){row([联系方式：#contact],fs:10.5pt)}
  }
  if has(g("title_en")) or has(s("abstract-en")){
    v(14pt)
    if has(g("title_en")){
      row(g("title_en"),font:latin-serif,fs:14pt,pitch:20pt,weight:"bold",where:center)
    }
    let english-names=authors.filter(a=>has(a.at("name_en",default:none)))
    if english-names.len()>0{
      row(english-names.map(a=>a.name_en).join(", "),font:latin-serif,where:center)
    }
    if has(s("abstract-en")){
      row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,fs:11pt)
    }
    if meta.keywords_en_list.len()>0{
      row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif,fs:11pt)
    }
  }

}
