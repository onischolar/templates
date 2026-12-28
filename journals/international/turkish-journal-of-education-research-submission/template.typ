#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(layout:p=>{
    let caps={p.words;p.captions}
    if p.above{caps;p.body}else{p.body;caps}
    if p.note!=none{
      block(width:100%,above:4pt,align(left,{
        set text(size:10pt,top-edge:10pt)
        set par(first-line-indent:0pt,leading:13pt,spacing:13pt)
        p.note
      }))
    }
    p.footnotes
  })
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let mode=g("export_part",d:"full")
  let a=if named{meta.authors}else{()}
  let font=("Times New Roman",)+latin-serif
  let short=g("running_title")
  let run=if has(short){short}else{meta.title}
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center,header:align(left,text(font:font,size:10pt,run)))
  set text(font:font,size:11pt,top-edge:11pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:12.7mm,all:true),leading:1.65pt,spacing:8pt,justify:true)
  set heading(numbering:none)
  show heading:set text(size:11pt,top-edge:11pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(width:100%,sticky:true,above:13pt,below:6pt)
  show heading.where(level:2):set align(left)
  show heading.where(level:2):set block(width:100%,sticky:true,above:13pt,below:6pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:3):set block(width:100%,sticky:true,above:13pt,below:6pt)
  show heading.where(level:1):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:2):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:3):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:4):it=>[#strong(it.body).#h(.3em)]
  show heading.where(level:5):it=>[#strong(emph(it.body)).#h(.3em)]
  show quote.where(block:true):it=>block(width:100%,inset:(left:12.7mm),above:12pt,below:12pt,{
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    it.body
    if it.attribution!=none{it.attribution}
  })
  show figure:set block(above:8pt,below:10pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(numbering:"1")
  set math.equation(numbering:"(1)")
  show figure.caption:set text(size:10pt,top-edge:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.5pt,spacing:4pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,below:if c.kind==table{5pt}else{0pt},align(left,{
    strong([#c.supplement #c.counter.display(c.numbering)#if c.kind==image{[.]}])
    parbreak()
    emph(c.body)
  }))
  set table(align:left+top,inset:4pt,fill:none)
  show table.cell:set text(size:10pt,top-edge:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
  let title(v)=align(center,{
    set text(hyphenate:false)
    set par(first-line-indent:0pt,leading:2.4pt,spacing:4pt,justify:false)
    text(size:16pt,top-edge:16pt,weight:"regular",v)
  })
  let namepage()={
    set page(header:none,numbering:none)
    set par(first-line-indent:0pt,leading:1.65pt,spacing:5pt,justify:false)
    title(meta.title)
    if has(run){v(10pt);align(center,text(size:14pt,top-edge:14pt,run))}
    v(18pt)
    for x in a{
      align(center,{
        x.name
        let aff=x.at("affiliation_list",default:()).map(u=>u.name).join("; ")
        let email=x.at("email",default:"")
        if has(aff) or has(email){parbreak();(aff,email).filter(has).join(", ")}
        if has(x.at("orcid",default:"")){parbreak();[ORCID: #x.orcid]}
      })
      v(12pt)
    }
    if has(s("acknowledgements")){
      v(18pt)
      align(left,[#strong[Acknowledgement:] #s("acknowledgements")])
    }
  }
  let abst(c,keys,tr:false)=if has(c) or has(keys){
    block(width:100%,above:8pt,below:8pt,{
      set text(size:10pt,top-edge:10pt,lang:if tr{"tr"}else{"en"})
      set par(first-line-indent:0pt,leading:1.5pt,spacing:4pt,justify:true)
      if has(c){
        block(sticky:true,strong(if tr{[ÖZ]}else{[ABSTRACT]}))
        c
        parbreak()
      }
      if has(keys){[#emph(if tr{[Anahtar Sözcükler:]}else{[Keywords:]}) #keys]}
    })
  }
  if mode=="title-page"{if named{namepage()}else{title(meta.title)}}
  else{
    if mode=="full" and named and (a.len()>0 or has(s("acknowledgements"))){namepage();pagebreak(weak:true);counter(page).update(1)}
    title(meta.title)
    if named and mode=="main" and a.len()>0{
      align(center,a.map(x=>x.name).join(", "))
      for x in a{
        let aff=x.at("affiliation_list",default:()).map(u=>u.name).join("; ")
        if has(aff){align(center,aff)}
      }
    }
    abst(s("abstract"),g("keywords_list",d:()).sorted(key:lower).join(", "))
    if has(g("title_tr")){title(g("title_tr"))}
    abst(s("abstract-tr"),g("keywords_tr").split(",").map(str.trim).filter(has).sorted(key:lower).join(", "),tr:true)
    oni-run-in-headings(s("body"))
    s("figures")
    s("tables")
    let ethics=s(if named{"ethics"}else{"ethics-blind"})
    if has(ethics){heading[Ethics Committee Approval];ethics}
    let ai=s(if named{"ai-disclosure"}else{"ai-disclosure-blind"})
    if has(ai){heading[Generative AI Declaration];ai}
    if has(s("bibliography")) or has(s("bib_manual")){
      heading[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:1.65pt,entry-spacing:8pt,hanging-indent:12.7mm)}else{s("bib_manual")}
    }
    if has(s("data-sources")){heading[Sources of Data];s("data-sources")}
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"1.1",supplement:[Appendix])
      show heading.where(level:1):it=>block(width:100%,sticky:true,context [APPENDIX #counter(heading).display(it.numbering). #it.body])
      set figure(numbering:n=>numbering("1.1",calc.max(counter(heading).get().first(),1),n))
      set math.equation(numbering:n=>[(#numbering("1.1",calc.max(counter(heading).get().first(),1),n))])
      let reset()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
      for el in s("appendix").at("children",default:(s("appendix"),)){
        if el.func()==heading and el.at("depth",default:el.at("level",default:1))==1{reset()}
        el
      }
    }
    if has(s("extended-abstract")){
      pagebreak(weak:true)
      heading[TÜRKÇE GENİŞLETİLMİŞ ÖZET]
      set text(lang:"tr")
      s("extended-abstract")
    }
    if named and mode=="main" and has(s("acknowledgements")){parbreak();emph[Acknowledgement appears in the Title page export.]}
  }
}
