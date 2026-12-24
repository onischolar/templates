#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let listed(a)=a.affiliation_list.filter(u=>u.name not in (none,""))
  let records=authors.map(listed).flatten()
  let units=records.map(u=>u.name).dedup()
  let names(en:false)=authors.filter(a=>not en or a.at("name_en",default:"") not in (none,"")).map(a=>{
    let name=if en{a.name_en}else{a.name}
    let ix=listed(a).map(u=>str(units.position(n=>n==u.name)+1)).dedup()
    [#name#if units.len()>1 and ix.len()>0{super(ix.join(","))}]
  })
  let unit-line(en:false)=units.enumerate().map(((i,u))=>{
    let ue=records.find(x=>x.name==u and x.at("name_en",default:"") not in (none,""))
    let name=if en{if ue==none{""}else{ue.name_en}}else{u}
    if name!=""{[#if units.len()>1{[#(i+1).]}#name]}
  }).filter(x=>x!=none)
  let size=10.5pt
  let pitch=15.75pt
  let lead=pitch - size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(inside:21mm,outside:14mm,top:22mm,bottom:23mm),
    binding:left,columns:2,numbering:"1",
    footer:context align(if calc.odd(here().page()){right}else{left},
      text(size:10.5pt,str(counter(page).get().first()))))
  set columns(gutter:21pt)
  set text(font:zh-serif,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  set heading(numbering:(..ns)=>{
    let n=ns.pos().last()
    let level=ns.pos().len()
    if level==1{numbering("一、",n)}
    else if level==2{numbering("（一）",n)}
    else if level==3{numbering("1．",n)}
    else{numbering("（1）",n)}
  })
  show heading:hd=>block(width:100%,sticky:true,above:pitch,below:lead,align(if hd.level==1{center}else{left},{
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    text(font:zh-sans,size:if hd.level==1{12pt}else{size},[
      #if hd.numbering!=none{counter(heading).display(hd.numbering)}#hd.body
    ])
  }))
  let foot=counter(footnote)
  set footnote(numbering:n=>context{
    let notes=query(footnote).filter(f=>not repr(f.body).contains("基金项目："))
    let mark=notes.find(f=>foot.at(f.location()).first()==n)
    let p=if mark==none{here().page()}else{mark.location().page()}
    let first=notes.find(f=>f.location().page()==p)
    numbering("①",if first==none{n}else{calc.max(1,n - foot.at(first.location()).first()+1)})
  })
  set footnote.entry(separator:line(length:40%,stroke:.4pt),gap:4pt,clearance:10pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let full(c,font:zh-serif,size:size,weight:"regular",where:center,gap:lead)=block(
    width:100%,above:gap,below:gap,align(where,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(4pt,pitch - size),spacing:lead,justify:where==left)
      c
    })
  )
  let fund=not meta.is_blind and g("funding")!=""
  let front={
    full([#meta.title#if fund{super("*")}],size:21pt,weight:"bold",gap:16pt)
    if authors.len()>0{
      full(names().join("，"),font:zh-kai,size:14pt,gap:10pt)
      let u=unit-line()
      if u.len()>0{full([（#u.join("；"+linebreak())）],font:zh-fangsong,size:10.5pt)}
    }
    block(width:100%,above:pitch,{
      pad(x:21pt,{
        set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
        set par(first-line-indent:(amount:2em,all:true),leading:6.75pt,spacing:6.75pt,justify:true)
        if has("abstract"){[#text(font:zh-sans)[[摘　要]] #s("abstract")];parbreak()}
        if meta.keywords_list.len()>0{[#text(font:zh-sans)[[关键词]] #meta.keywords_list.join("；")];parbreak()}
        if g("classification")!="" or g("document_code")!=""{
          if g("classification")!=""{[#text(font:zh-sans)[[中图分类号]] #g("classification")]};h(1em)
          if g("document_code")!=""{[#text(font:zh-sans)[[文献标志码]] #g("document_code")]};parbreak()
        }
        if not meta.is_blind and g("author_bio")!=""{[#text(font:zh-sans)[[作者简介]] #g("author_bio")];parbreak()}
        if not meta.is_blind and g("corresponding_author")!=""{[#text(font:zh-sans)[[通信作者]] #g("corresponding_author")]}
      })
    })
  }
  let front-note()={
  if fund{
    footnote(numbering:n=>[],[\* 基金项目：#g("funding")])
    counter(footnote).update(0)
  }
  }
  context{
    if query(footnote).len()>(if fund{1}else{0}){
      set page(columns:1)
      front
      front-note()
    }else{
    place(top,scope:"parent",float:true,clearance:pitch,front)
      front-note()
    }
  }
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.8em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:pitch,below:pitch)
  show figure.caption:set text(font:zh-sans,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set table(stroke:.35pt)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  s("body")
  if has("appendix"){heading(numbering:none)[附录];s("appendix")}
  if not meta.is_blind and has("acknowledgements"){full([致谢：#s("acknowledgements")],where:left)}
  if has("bibliography") or g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
    set page(columns:1)
    if has("bibliography"){
      block(width:100%,sticky:true,above:pitch,below:lead,align(center,text(font:zh-sans,size:10.5pt)[[参考文献]]))
      render-bib(s("bibliography"),size:9pt,leading:6.75pt,hanging-indent:2em)
    }
    if g("title_en")!=""{full(g("title_en"),font:latin-sans,size:12pt,gap:pitch)}
    if authors.len()>0{
      let n=names(en:true)
      if n.len()>0{full(n.join(", "),font:latin-serif)}
      let u=unit-line(en:true)
      if u.len()>0{full([(#u.join(";"+linebreak()))],font:latin-serif)}
    }
    pad(x:21pt,{
      set text(font:latin-serif,size:size,top-edge:size,bottom-edge:0pt)
      if has("abstract-en"){[#text(font:latin-sans)[[Abstract]] #s("abstract-en")];parbreak()}
      if meta.keywords_en_list.len()>0{[#text(font:latin-sans)[[Keywords]] #meta.keywords_en_list.join("; ")]}
    })
  }
}
