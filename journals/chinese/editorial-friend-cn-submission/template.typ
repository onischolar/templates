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
  let size=9.5pt
  let pitch=16.15pt
  let lead=pitch - size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:216mm,height:291mm,margin:(x:23mm,top:27mm,bottom:26mm),
    columns:2,numbering:"1",footer:context align(if calc.odd(here().page()){right}else{left},
      text(font:latin-serif,size:9pt,str(counter(page).get().first()))))
  set columns(gutter:14.1pt)
  set text(font:zh-serif,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let section(..n)={
    let p=n.pos()
    let x=p.last()
    if p.len()==1{[#numbering("一",x)、]}
    else if p.len()==2{[#x. ]}
    else if p.len()==3{[（#x）]}
    else{[#numbering("①",x) ]}
  }
  set heading(numbering:section)
  show heading:h=>context{
    let n=if h.numbering==none{[]}else{if h.supplement==[附录]{[#numbering(h.numbering, ..counter(heading).at(h.location())) ]}else{section(..counter(heading).at(h.location()))}}
    let fs=if h.level==1{12pt}else if h.level==2{10pt}else{size}
    block(width:100%,sticky:true,above:if h.level==1{pitch}else{lead},below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      pad(left:19pt,text(font:zh-sans,size:fs,weight:if h.level==1{"bold"}else{"regular"},
        top-edge:fs,bottom-edge:0pt,[#n#h.body]))
    })
  }
  let full(c,font:zh-serif,fs:size,gap:lead,indent:0pt)=block(width:100%,above:gap,below:gap,sticky:true,{
    set text(font:font,size:fs,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:calc.max(5pt,pitch - fs),spacing:lead,justify:false)
    pad(left:indent,c)
  })
  let field(label,c,font:zh-kai,fs:size)=if c not in (none,"",[]){
    block(width:100%,{
      set text(font:font,size:fs,top-edge:fs,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:15pt - fs,spacing:15pt - fs,justify:true)
      [#text(font:zh-sans,size:8.3pt)[#label]#h(.3em)#c]
    })
  }
  let front={
    full(meta.title,font:zh-sans,fs:30pt,gap:16pt,indent:19pt)
    if authors.len()>0{
      full(names().join("，"),font:zh-kai,fs:14pt,gap:10pt,indent:42pt)
      let u=unit-line()
      if u.len()>0{full([（#u.join("；")）],font:zh-fangsong,fs:9pt,indent:42pt)}
    }
    pad(left:6.6pt,{
      if has("abstract"){field([【摘要】],s("abstract"))}
      field([【关键词】],meta.keywords_list.join("　"))
      if g("classification")!="" or g("document_code")!="" or g("article_number")!=""{
        block(width:100%,{
          set text(font:zh-serif,size:8.3pt)
          set par(first-line-indent:0pt,leading:lead,spacing:lead)
          if g("classification")!=""{[#text(font:zh-sans)[【中图分类号】]#g("classification")#h(1em)]}
          if g("document_code")!=""{[#text(font:zh-sans)[【文献标识码】]#g("document_code")#h(1em)]}
          if g("article_number")!=""{[#text(font:zh-sans)[【文章编号】]#g("article_number")]}
        })
      }
      field([【DOI】],g("doi"),font:zh-serif,fs:8.3pt)
    })
  }
  set footnote(numbering:"①")
  set footnote.entry(separator:line(length:40%,stroke:.4pt),gap:4pt,clearance:9pt)
  show footnote.entry:set text(font:zh-serif,size:8.3pt,top-edge:8.3pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  place(top,scope:"parent",float:true,clearance:pitch,front)
  if authors.len()>0{
    let notes=(
      if g("funding")!=""{[基金项目：#g("funding")]},
      if g("author_bio")!=""{[作者信息：#g("author_bio")]},
    ).filter(n=>n!=none)
    if notes.len()>0{footnote(numbering:n=>[],notes.join(linebreak()));counter(footnote).update(0)}
  }
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:table):set figure(gap:5.5pt)
  set figure.caption(separator:h(.8em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:lead,below:lead)
  show figure.caption:set text(font:zh-kai,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set table(stroke:.35pt,align:(x,y)=>if y==0{center}else{left+top},inset:3pt)
  show table.cell:set text(font:zh-serif,size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  s("body")
  if has("appendix"){render-appendix(s("appendix"))}
  if not meta.is_blind and has("acknowledgements"){field([致谢：],s("acknowledgements"),font:zh-serif)}
  if has("bibliography"){
    block(width:100%,sticky:true,above:pitch,below:lead,text(font:zh-sans,size:9.5pt)[参考文献：])
    render-bib(s("bibliography"),size:8pt,leading:6pt,hanging-indent:17pt)
  }
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
    let tail={
      set text(font:latin-serif,size:10pt,top-edge:10pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:true)
      if g("title_en")!=""{full(g("title_en"),font:latin-serif,fs:16pt,gap:12pt)}
      let a=names(en:true)
      let u=unit-line(en:true)
      if a.len()>0 or u.len()>0{
        full([#a.join("  ")#if u.len()>0{[ (#u.join("; "))]}],font:latin-serif,fs:9.5pt,indent:8.5pt)
      }
      if has("abstract-en"){block(width:100%,[ #strong[Abstract:] #s("abstract-en")])}
      if meta.keywords_en_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_en_list.join("; ")])}
    }
    {set page(columns:1);tail}
  }
}
