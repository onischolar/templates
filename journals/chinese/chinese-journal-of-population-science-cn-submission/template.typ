#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let size=12pt
  let pitch=18.4pt
  let lead=pitch - size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:216mm,height:291mm,margin:(x:32.8mm,top:43mm,bottom:37mm),numbering:"1",number-align:center)
  set text(font:zh-serif,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let nfmt(..n)={
    let p=n.pos()
    let i=p.last()
    if p.len()==1{[#numbering("一",i)、]}
    else if p.len()==2{[（#numbering("一",i)）]}
    else if p.len()==3{[#i. ]}
    else{[(#i)]}
  }
  set heading(numbering:nfmt)
  show heading:h=>context{
    let n=if h.numbering==none{[]}else if h.numbering==nfmt{nfmt(..counter(heading).at(h.location()))}else{[#numbering(h.numbering,..counter(heading).at(h.location())) ]}
    block(width:100%,sticky:true,above:if h.level==1{pitch}else{lead},below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      align(if h.level==1{center}else{left},pad(left:if h.level==1{0pt}else{2em},text(font:if h.level<=2{zh-sans}else{zh-serif},weight:"bold",size:if h.level==1{14pt}else{size},[#n#h.body])))
    })
  }
  let foot=counter(footnote)
  set footnote.entry(separator:line(length:30%,stroke:.4pt),gap:4pt,clearance:10pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let centered(c,font:zh-serif,size:size,weight:"regular",gap:lead)=block(width:100%,sticky:true,above:gap,below:gap,align(center,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:calc.max(4pt,pitch - size),spacing:lead,justify:false)
    c
  }))
  let field(label,value)=if value not in ("",none,[]){
    block(width:100%,above:lead,below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      [#strong(label)#value]
    })
  }
  let title={
    meta.title
    if not meta.is_blind and g("funding")!=""{
      footnote(numbering:"*")[#g("funding")]
    }
  }
  centered(title,size:29pt,gap:pitch)
  if g("subtitle")!=""{centered([——#g("subtitle")],size:15.5pt)}
  if authors.len()>0{centered(authors.map(a=>a.name).join("　"),size:12pt,gap:lead)}
  if has("abstract") or meta.keywords_list.len()>0 or authors.len()>0 or (not meta.is_blind and g("author_bio")!=""){
    block(width:100%,above:pitch,below:pitch,pad(x:20pt,{
      set text(font:zh-serif,size:11pt,top-edge:11pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6.5pt,spacing:6.5pt)
      if has("abstract"){[#text(font:zh-sans,weight:"bold")[【摘　要】]#h(.6em)#s("abstract")];parbreak()}
      if meta.keywords_list.len()>0{[#text(font:zh-sans,weight:"bold")[【关键词】]#h(.6em)#meta.keywords_list.join("；")];parbreak()}
      if not meta.is_blind and (authors.len()>0 or g("author_bio")!=""){
        set par(justify:false)
        let info=authors.map(a=>[
          #a.name#if g("corresponding_author")==a.name{[（通讯作者）]}
          #if a.affiliation_list.len()>0{[　#a.affiliation_list.map(u=>u.name).dedup().join("、")]}
        ]).join("；")
        [#text(font:zh-sans,weight:"bold")[【作　者】]#h(.6em)#if g("author_bio")!=""{[#g("author_bio")#if g("corresponding_author")!=""{[；通讯作者：#g("corresponding_author")] }]}else{info}]
      }
    }))
  }
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.8em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:pitch,below:pitch)
  show figure:f=>{
    show block.where(above:.35em):set block(width:100%)
    f
  }
  show figure.caption:set text(size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table.cell:set text(size:10pt)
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
    block(width:100%,sticky:true,above:pitch,below:lead,text(font:zh-sans,size:11pt,weight:"bold")[参考文献：])
    render-bib(s("bibliography"),size:9.4pt,leading:6.3pt,hanging-indent:1.6em)
  }
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
    if g("title_en")!=""{centered(g("title_en"),font:latin-serif,size:12pt,weight:"bold",gap:pitch)}
    if authors.len()>0{
      let names=authors.map(a=>a.at("name_en",default:"")).filter(n=>n not in (none,""))
      if g("author_names_en")!=""{centered(g("author_names_en"),font:latin-serif,size:10.5pt)}
      else if names.len()>0{centered(names.join("　"),font:latin-serif,size:10.5pt)}
    }
    set text(font:latin-serif,size:10pt,top-edge:10pt,bottom-edge:0pt)
    if has("abstract-en"){field([Abstract: ],s("abstract-en"))}
    if meta.keywords_en_list.len()>0{field([Keywords: ],meta.keywords_en_list.join("; "))}
  }
  if not meta.is_blind and has("acknowledgements"){field([致谢：],s("acknowledgements"))}
}
