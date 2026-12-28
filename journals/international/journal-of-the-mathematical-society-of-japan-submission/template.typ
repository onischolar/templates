#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  set document(title:if has(meta.title){meta.title}else{none},author:authors.map(a=>a.name))
  show: oni-academic-defaults
  set page(paper:"a4",margin:(left:106.3pt,right:106.3pt,top:120pt,bottom:144pt),header:context {
    set text(size:8pt)
    let n=counter(page).get().first()
    if n==1{
      [Submitted to]
      linebreak()
      emph[Journal of the Mathematical Society of Japan]
    } else {
      grid(columns:(20pt,1fr,20pt),
        if calc.even(n){str(n)}else{[]},
        align(center,if calc.even(n){if named and has(g("running_author")){g("running_author")}}else{g("running_title")}),
        if calc.odd(n){align(right,str(n))}else{[]}
      )
    }
  },header-ascent:10pt)
  set text(font:latin-serif,size:10pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:2.8pt,spacing:2.8pt,justify:true,first-line-indent:(amount:20pt,all:true))
  set heading(numbering:"1.1.")
  show heading:set text(size:10pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading:set block(width:100%,above:7pt,below:7pt,sticky:true,inset:(left:20pt))
  show heading.where(level:3):set text(size:10pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:10pt,weight:"regular",style:"italic")
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:9pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2.5pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt,justify:false)
  let title-notes=has(g("msc_primary")) or has(g("msc_secondary")) or meta.keywords_list.len()>0 or (named and has(s("funding")))
  if has(meta.title){
    block(width:100%,above:16pt,below:14pt,align(center,text(size:12pt,weight:"bold",meta.title)))
  }
  if authors.len()>0{
    block(width:100%,above:0pt,below:14pt,align(center,{
      set par(justify:false,first-line-indent:0pt)
      [By #authors.map(a=>if a.name.len() < 35{box(a.name)}else{a.name}).join([, ],last:[ and ])]
    }))
  }
  if has(g("received_date")){
    block(width:100%,below:12pt,align(center,text(size:8pt,[(Received #g("received_date"))])))
  }
  if title-notes{
    footnote(numbering:n=>[],{
      if has(g("msc_primary")) or has(g("msc_secondary")){
        [#emph[2020 Mathematics Subject Classification.] #if has(g("msc_primary")){[Primary #g("msc_primary")]}#if has(g("msc_secondary")){[; Secondary #g("msc_secondary")]}.]
        parbreak()
      }
      if meta.keywords_list.len()>0{[#emph[Key Words and Phrases.] #meta.keywords_list.join(", ").];parbreak()}
      if named and has(s("funding")){s("funding")}
    })
    counter(footnote).update(0)
  }
  if has(s("abstract")){
    align(center,block(width:75%,above:10pt,below:10pt,{
      set align(left)
      set text(size:8pt)
      set par(leading:2pt,spacing:2pt,justify:true,first-line-indent:(amount:16pt,all:true))
      [#strong[Abstract.] #s("abstract")]
    }))
  }
  if has(s("body")){s("body");parbreak()}
  if has(s("appendix")){
    let c=s("appendix")
    let children=c.fields().at("children",default:(c,))
    if not children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1){heading(numbering:none)[Appendix]}
    counter(heading).update(0)
    set heading(numbering:"A.1.",supplement:[Appendix])
    c
    parbreak()
  }
  if named and has(s("acknowledgements")){heading(numbering:none)[Acknowledgements];s("acknowledgements");parbreak()}
  if has(s("supporting-information")){heading(numbering:none)[Supplementary material];s("supporting-information");parbreak()}
  let b=s("bibliography")
  let manual=s("bib_manual")
  if has(b) or has(manual){
    {
      show heading:set block(inset:0pt)
      heading(numbering:none,outlined:false)[#align(center)[References]]
    }
    if has(b){render-bib(b,size:8pt,leading:2.5pt,entry-spacing:2.5pt,hanging-indent:23pt)}else{manual}
  }
  if authors.len()>0{
    block(width:100%,above:12pt,{
      let info(a)=block(width:100%,breakable:true,{
        set par(justify:false,first-line-indent:0pt)
        a.name
        for u in units(a){parbreak();text(size:8pt,u)}
        if has(a.at("email",default:"")){parbreak();text(size:8pt,[E-mail: #a.email])}
      })
      for i in range(0,authors.len(),step:2){
        grid(columns:(1fr,1fr),column-gutter:18pt,info(authors.at(i)),if i + 1 < authors.len(){info(authors.at(i+1))})
        parbreak()
      }
    })
  }
}
