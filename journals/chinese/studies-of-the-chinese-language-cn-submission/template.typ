#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let fs=10.5pt
  let pitch=(297mm - 2*25mm)/40
  let lead=pitch - fs
  let units=authors.map(a=>a.affiliation_list).flatten().dedup()
  let mark(a)=a.affiliation_list.map(u=>{
    let i=units.position(x=>x==u)
    if i!=none{str(i+1)}
  }).filter(x=>x!=none).dedup().join(",")
  let author-line(en:false)=authors.filter(a=>not en or a.at("name_en",default:"") not in (none,"")).map(a=>[
    #if en{a.at("name_en",default:a.name)}else{a.name}#if units.len()>1 and mark(a)!=""{super(mark(a))}
  ]).join(h(1.4em))
  let unit-line(en:false)=units.enumerate().map(((i,u))=>[
    #if units.len()>1{super(str(i+1))}#if en{u.at("name_en",default:u.name)}else{u.name}
  ]).join(h(1em))
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:(210mm - 40*10.5pt)/2,y:25mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:fs,lang:"zh",top-edge:fs,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let num(..n)={
    let p=n.pos()
    if p.len()==1{[#numbering("一",p.first())　#h(.5em)]}
    else{[#p.map(str).join(".")#h(.5em)]}
  }
  set heading(numbering:num)
  show heading:h=>context{
    let n=if h.numbering==none{[]}else if h.numbering==num {num(..counter(heading).at(h.location()))} else {[#numbering(h.numbering,..counter(heading).at(h.location())) ]}
    block(width:100%,sticky:true,above:if h.level==1{pitch}else{lead},below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      align(if h.level==1{center}else{left},pad(left:if h.level==1{0pt}else{2em},text(font:zh-sans,weight:"bold",size:fs,[#n#h.body])))
    })
  }
  set footnote(numbering:"①")
  set footnote.entry(gap:4pt,clearance:9pt,separator:line(length:10*fs,stroke:.3pt))
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt)
  show footnote.entry:set par(leading:4.5pt,spacing:4.5pt,first-line-indent:0pt)
  set enum(numbering:"①",indent:2em,body-indent:.5em)
  let centered(c,font:zh-serif,size:fs,weight:"regular",gap:lead)=block(width:100%,above:gap,below:gap,align(center,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:calc.max(4pt,pitch - size),spacing:lead)
    c
  }))
  centered([#meta.title#if authors.len()>0 and g("funding")!=""{footnote(numbering:n=>text("*"))[#g("funding")]}],size:22pt,weight:"bold",gap:pitch)
  if g("subtitle")!=""{centered([——#g("subtitle")],font:zh-fangsong,size:16pt,gap:lead)}
  if authors.len()>0 and g("funding")!=""{counter(footnote).update(0)}
  if authors.len()>0{
    centered(author-line(),font:zh-kai,size:14pt,gap:lead)
    if units.len()>0{centered(unit-line(),font:zh-kai,size:10pt,gap:lead)}
  }
  if has("abstract") or meta.keywords_list.len()>0{
    block(width:100%,above:pitch,below:pitch,pad(x:27pt,{
      set text(font:zh-serif,size:9pt,top-edge:9pt)
      set par(leading:7pt,spacing:7pt,first-line-indent:0pt,justify:true)
      if has("abstract"){[#text(font:zh-sans,weight:"bold")[提要]#h(1em)#s("abstract")]}
      if meta.keywords_list.len()>0{parbreak();[#text(font:zh-sans,weight:"bold")[关键词]#h(1em)#meta.keywords_list.join("　")]}
    }))
  }
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.5em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:pitch,below:pitch)
  show figure.caption:set text(font:zh-fangsong,size:9pt)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  s("body")
  if has("appendix"){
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
  if has("bibliography"){
    block(width:100%,sticky:true,above:pitch,below:lead,text(font:zh-sans,size:9pt,weight:"bold")[参考文献])
    set par(hanging-indent:7em)
    render-bib(s("bibliography"),size:9pt,leading:5pt,hanging-indent:7em)
  }
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or (not meta.is_blind and (g("author_bio")!="" or g("contact")!="" or has("acknowledgements"))){
    set text(font:latin-serif,size:10.5pt,top-edge:10.5pt)
    set par(leading:5.5pt,spacing:5.5pt,first-line-indent:(amount:1em,all:true))
    if g("title_en")!=""{centered(g("title_en"),font:latin-serif,size:14pt,weight:"bold",gap:pitch)}
    if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")){centered(author-line(en:true),font:latin-serif,size:11pt)}
    if units.len()>0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))){centered(unit-line(en:true),font:latin-serif,size:10pt)}
    if has("abstract-en"){[#strong[Abstract ]#s("abstract-en")];parbreak()}
    if meta.keywords_en_list.len()>0{[#strong[Keywords ]#meta.keywords_en_list.join(", ")];parbreak()}
    if not meta.is_blind{
      set text(font:zh-serif,size:9.5pt,top-edge:9.5pt)
      if g("author_bio")!=""{block(width:100%,above:pitch,below:lead,sticky:true,strong[作者简介]);g("author_bio");parbreak()}
      if g("contact")!=""{[联系方式：#g("contact")];parbreak()}
      if has("acknowledgements"){[致谢：#s("acknowledgements")]}
    }
  }
}
