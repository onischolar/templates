#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"",())
  let g(k,d:"")=meta.at(k,default:d)
  let ag=g("journal_layout",d:"compositio")=="algebraic-geometry"
  let safe(k)=if named{s(k)}else{s(k+"-blind")}
  let head(label,v)={if has(v){heading(numbering:none,label);v}}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:30mm,numbering:"1",number-align:bottom+center,header:context{
    let n=counter(page).get().first()
    if n>1 {pdf.artifact(align(center,text(size:9pt,if calc.rem(n,2)==1{if has(g("short_title")){g("short_title")}else{meta.title}}else if named{if has(g("short_authors")){g("short_authors")}else{authors.map(a=>a.name).join(", ")}}else{[]}))) }
  })
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set page(width:210mm,height:280mm,margin:(inside:26.5mm,outside:22.6mm,top:27.2mm,bottom:28.5mm),numbering:none,header-ascent:15pt,footer-descent:29pt,header:context{
    let n=counter(page).get().first()
    if n>1{pdf.artifact(align(center,text(size:11pt,smallcaps(if calc.odd(n){if has(g("short_title")){g("short_title")}else{meta.title}}else if named{if has(g("short_authors")){g("short_authors")}else{authors.map(a=>a.name).join(", ",last:" and ")}}else{""}))))}
  },footer:context{if counter(page).get().first()>1{pdf.artifact(align(center,text(size:11pt,str(counter(page).get().first()))))}}) if ag
  set text(font:("Latin Modern Roman",)+latin-serif,size:11pt) if ag
  set par(leading:3pt,spacing:3pt,first-line-indent:1em,justify:true)
  set par(leading:2.6pt,spacing:2.8pt,first-line-indent:16.4pt) if ag
  set heading(numbering:if ag{"1.1."}else{"1.1"})
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(above:10pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading:set text(size:11pt) if ag
  show heading.where(level:1):set text(size:11pt) if ag
  show heading.where(numbering:none):set align(left) if ag
  show heading.where(numbering:none):set text(weight:"regular") if ag
  set math.equation(numbering:"(1)")
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.supplement==auto{link(r.target,[Equation #numbering(e.numbering,..counter(math.equation).at(e.location()))])}else{r}
  }
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.caption:set align(center)
  show figure.caption:set text(size:9pt)
  show figure.caption:set text(size:11pt) if ag
  set table(inset:3pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show raw.where(block:true):set block(above:7pt,below:7pt)
  show regex("[!-~]{48,}"):x=>x.text.clusters().chunks(9).map(v=>v.join("")).join(sym.zws)
  show footnote.entry:set text(size:9pt) if ag
  let title-block()={
    align(center,block(above:0pt,below:14pt,strong(text(size:17pt,meta.title))))
  }
  if ag{v(45pt)}
  title-block()
  if named{
    set par(first-line-indent:0pt,justify:false)
    align(center,block(above:4pt,text(weight:if ag{"regular"}else{"bold"},size:if ag{14pt}else{12pt},authors.map(a=>a.name).join(", ",last:" and "))))
    if has(g("dedication")){align(center,emph(g("dedication")))}
  }
  {
    if ag{
      if has(s("abstract")){
        align(center,block(width:90%,above:12pt,below:9pt,{set par(first-line-indent:12pt,leading:2.6pt,spacing:2.8pt,justify:true);align(center,smallcaps[Abstract]);align(left,s("abstract"))}))
      }
    }else{head([Abstract],s("abstract"))}
    if has(g("msc_primary")) or has(g("msc_secondary")) or meta.keywords_list.len()>0 or (named and has(s("funding"))){
      footnote(numbering:n=>[])[
        #if has(g("msc_primary")) or has(g("msc_secondary")){block([*Mathematics Subject Classification 2020:* #g("msc_primary") #g("msc_secondary")])}
        #if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
        #if named and has(s("funding")){s("funding")}
      ]
      counter(footnote).update(0)
    }
    slots.body
    s("tables");s("figures")
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      set figure(numbering:n=>numbering("A1",calc.max(1,counter(heading).get().first()),n))
      set math.equation(numbering:n=>numbering("(A1)",calc.max(1,counter(heading).get().first()),n))
      show heading.where(level:1):h=>context{
        let n=counter(heading).at(h.location())
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        block(sticky:true,above:10pt,below:6pt,strong([Appendix #numbering("A",n.first()). #h.body]))
      }
      s("appendix")
    }
    if named{
      head([Acknowledgements],s("acknowledgements"))
      head([Author contributions],s("author-contributions"))
    }
    head([Data availability statement],safe("data-availability"))
    head([Conflict of interest],safe("competing-interests"))
    head([AI declaration],s("ai-declaration"))
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none)[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:2pt,entry-spacing:2pt)}else{s("bib_manual")}
    }
    head([Supplementary material],s("supplementary"))
  }
  if named {
    for a in authors{
      block(above:5pt,text(size:if ag{11pt}else{10pt},[#a.name
        #if has(units(a)){[, #units(a).join("; ")]}
        #if a.at("corresponding",default:false){[ (corresponding author)]}
        #for v in (a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("present_address",default:""),a.at("note",default:"")){if has(v){linebreak();v}}
      ]))
    }
    s("author-note")
  }
}
