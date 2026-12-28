#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let fs=10.5pt
  let pitch=13.8pt
  let lead=pitch - fs
  let author-cn=authors.map(a=>{
    let name=a.name
    if name.match(regex("^[\\p{Han}]{2}$"))!=none{name.clusters().join("　")}else{name}
  }).join("　")
  let foreign-name(a)={
    let n=a.at("name_en",default:"")
    if n in (none,""){""}
    else if a.name.match(regex("^[\\p{Han}]+$"))!=none{
      let names=n.split(" ")
      upper(names.first()) + if names.len()>1{" " + names.slice(1).join(" ")}else{""}
    }else{n}
  }
  let author-en=authors.map(foreign-name).filter(n=>n!="").join(" and ")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:31mm,top:32mm,bottom:28mm),numbering:none,
    footer:context align(if calc.odd(counter(page).get().first()){right}else{left},counter(page).display("1")))
  set text(font:zh-serif,size:fs,lang:"zh",top-edge:fs,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let num(..n)={
    let p=n.pos()
    if p.len()==1{[#numbering("一",p.first())　]}
    else{[#p.map(str).join(".")#h(.7em)]}
  }
  set heading(numbering:num)
  show heading:h=>context{
    let n=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
    block(width:100%,sticky:true,above:lead,below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      align(if h.level==1{center}else{left},pad(left:if h.level==1{0pt}else{2em},
        text(font:if h.level==1{zh-sans}else{zh-serif},weight:"regular",size:fs,[#n#h.body])))
    })
  }
  set footnote(numbering:"①")
  set footnote.entry(gap:4pt,clearance:8pt,separator:line(length:25%,stroke:.35pt))
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  let centered(c,font:zh-serif,size:fs,weight:"regular",gap:lead)=block(width:100%,above:gap,below:gap,align(center,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:calc.max(4pt,pitch - size),spacing:lead)
    c
  }))
  let notes=not meta.is_blind and (g("funding")!="" or has("acknowledgements"))
  centered([#meta.title#if notes{
    footnote(numbering:n=>text("*"),{
      if g("funding")!=""{g("funding")}
      if has("acknowledgements"){if g("funding")!=""{linebreak()};s("acknowledgements")}
    })
  }],size:16pt,weight:"bold",gap:pitch)
  if notes{counter(footnote).update(0)}
  if authors.len()>0{
    centered(author-cn,font:zh-kai,size:14pt,gap:pitch)
    let bios=authors.map(a=>{
      let units=a.affiliation_list.map(u=>u.name).filter(n=>n not in (none,"")).dedup()
      let em=a.at("email",default:"")
      if units.len()>0 or em not in (none,""){[#a.name#if units.len()>0{[，#units.join("；")]}#if em not in (none,""){[，#em]}]}
    }).filter(x=>x!=none)
    if g("author_bio")!="" or bios.len()>0{
      footnote(numbering:n=>[],{
        [作者简介：#g("author_bio")]
        if bios.len()>0{if g("author_bio")!=""{linebreak()};bios.join("；")}
      })
      counter(footnote).update(0)
    }
  }
  if has("abstract") or meta.keywords_list.len()>0{
    block(width:100%,above:pitch,below:lead,pad(x:15pt,{
      set text(font:zh-kai,size:fs,top-edge:fs)
      set par(leading:lead,spacing:lead,first-line-indent:(amount:2em,all:true),justify:true)
      if has("abstract"){[#text(font:zh-sans)[提要]#h(1em)#s("abstract")];parbreak()}
      if meta.keywords_list.len()>0{[#text(font:zh-sans)[关键词]#h(1em)#meta.keywords_list.join("；")]}
    }))
  }
  set enum(numbering:"（1）",indent:2em,body-indent:.3em)
  show enum:set text(font:zh-kai,size:fs)
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.5em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:pitch,below:pitch)
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  s("body")
  if has("bibliography"){
    block(width:100%,sticky:true,above:pitch,below:lead,text(font:zh-sans,size:9pt)[参考文献])
    set par(hanging-indent:2em)
    render-bib(s("bibliography"),size:9pt,leading:4.8pt,hanging-indent:2em)
  }
  let render-appendix(doc, lab: "附录", formula-label: [式], flow: x => x, heading-style: none) = {
    set text(font: zh-serif, size: 9pt, top-edge: 9pt)
    heading-style([附录])
    counter(heading).update(0)
    set heading(supplement: lab, numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    show heading.where(level: 1): h => if heading-style == none { h } else { context {
      let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
      heading-style(if n == [] { h.body } else { [#n #h.body] })
    }}
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: formula-label)
      flow(content)
    }
    if cuts.len() == 0 {
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let stop = cuts.at(i + 1, default: nodes.len())
        if cuts.len() == 1 {
          show heading.where(level: 1): set heading(numbering: none)
          nodes.at(start)
          counter(heading).update((1,))
        } else { nodes.at(start) }
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
  if has("appendix"){
    render-appendix(s("appendix"),heading-style:v=>block(width:100%,sticky:true,above:pitch,below:lead,text(font:zh-sans,size:9pt,v)))
  }
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
    set text(font:latin-serif,size:fs,top-edge:fs)
    set par(leading:lead,spacing:lead,first-line-indent:(amount:2em,all:true))
    if g("title_en")!=""{centered(g("title_en"),font:latin-serif,size:14pt,gap:pitch)}
    if author-en!=""{centered(author-en,font:latin-serif,size:12pt)}
    if has("abstract-en"){[#strong[Abstract]#h(.8em)#s("abstract-en")];parbreak()}
    if meta.keywords_en_list.len()>0{[#strong[Keywords]#h(.8em)#meta.keywords_en_list.join("; ")];parbreak()}
  }
  if not meta.is_blind and authors.len()>0 and g("contact")!=""{
    align(right,text(font:zh-serif,size:9pt)[（#authors.map(a=>a.name).join("、")　#g("contact")）])
  }
}
