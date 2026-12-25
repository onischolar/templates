#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let b=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let review=true
  let authors=if b{()}else{meta.authors}
  let names=authors.map(a=>a.name)
  let aif=if b{[Anonymous Author(s)]}else if g("running_authors")!=""{g("running_authors")}else if names.len()>2{[#names.first() et al.]}else{names.join(", ")}
  let tif=if g("running_title")==""{meta.title}else{g("running_title")}
  let hline=context if here().page()>1{
    set text(font:("Linux Biolinum O",)+latin-sans,size:7pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    grid(columns:(1fr,1fr),align:(left,right),column-gutter:14pt,
      if calc.odd(here().page()){tif}else{g("meeting_line")},
      if calc.odd(here().page()){g("meeting_line")}else{aif})
  }
  let fol=context if review{align(center,text(counter(page).display("1"),size:7pt))}
  let face=("Linux Libertine O",)+latin-serif.slice(3)
  set document(title:meta.title,author:names)
  set page(paper:"us-letter",margin:(inside:73.5pt,outside:110pt,top:94.4pt,bottom:100.5pt),binding:left,
    header:hline,header-ascent:16pt,footer:fol,footer-descent:10pt,numbering:none)
  set text(font:face,size:9pt,lang:"en",hyphenate:true,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:10pt,leading:2pt,spacing:2pt,justify:true)
  set par.line(numbering:n=>text(str(n),size:6pt,fill:red),number-clearance:15pt,numbering-scope:"document")
  set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  text(meta.title,size:12pt,font:("Linux Biolinum O",)+latin-sans,weight:"bold")
  if g("subtitle")!=""{linebreak();text(g("subtitle"),size:11pt,font:("Linux Biolinum O",)+latin-sans)}
  v(15pt)
  if b{text([ANONYMOUS AUTHOR(S)],size:11pt,font:("Linux Biolinum O",)+latin-sans)}
  else{
    for a in authors{
      block({
        set text(size:11pt,font:("Linux Biolinum O",)+latin-sans)
        a.name
        let u=a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup().join("; ")
        if u not in ("",none){[, #u]}
      })
    }
  }
  v(11pt)
  if not b and "teaser" in slots{slots.at("teaser")}
  if b and "teaser-blind" in slots{slots.at("teaser-blind")}
  set par(first-line-indent:10pt,leading:2pt,spacing:2pt,justify:true)
  show table:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show figure.caption:set par.line(numbering:none)
  set heading(numbering:"1.1")
  show heading:set text(font:("Linux Biolinum O",)+latin-sans)
  show heading:x=>context{
    let l=x.level
    let n=if l<=2{10.5pt}else{9pt}
    let lead=if x.numbering==none{[]}else{[#counter(heading).display(x.numbering)#h(1em)]}
    if l>=3{
      [#text([#lead#x.body. ],style:"italic",weight:"regular")]
    }else{
      block(above:7.5pt,below:3pt,sticky:true,{
        set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
        text(size:n,weight:"bold",[#lead#x.body])
      })
    }
  }
  let section(t,x)={heading(t,numbering:none);x}
  if "abstract" in slots{block(above:7pt,below:6pt,{set par(first-line-indent:0pt);slots.abstract})}
  if g("ccs_concepts")!=""{section([CCS Concepts],g("ccs_concepts"))}
  if meta.keywords_list.len()>0{section([Keywords],meta.keywords_list.join(", "))}
  if g("reference_format")!="" and not b{section([ACM Reference Format:],g("reference_format"))}
  if not b and g("publication_footer")!=""{
    block(above:6pt,below:4pt,width:100%,{
      set text(size:7pt)
      set par(first-line-indent:0pt,justify:false,leading:1.5pt,spacing:1.5pt)
      line(length:36pt,stroke:.4pt)
      g("publication_footer")
    })
  }
  show figure.caption:set text(font:("Linux Biolinum O",)+latin-sans,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[: ])
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)")
  show link:x=>{show regex("\S{45,}"):x=>x.text.clusters().chunks(10).map(c=>c.join()).join(sym.zws);x}
  let run(c)={
    let h=false
    for x in c.at("children",default:(c,)){
      if x.func()==heading and x.depth in (3,4){parbreak();x;h=true}
      else if not h or x.func() not in (parbreak,linebreak){x;h=false}
    }
  }
  run(slots.body)
  if not b and "acknowledgements" in slots{section([Acknowledgments],slots.acknowledgements)}
  if slots.bibliography not in (none,[],[ ]){section([References],render-bib(slots.bibliography,size:8pt,leading:2pt,entry-spacing:2pt,hanging-indent:14pt))}
  if "appendix" in slots{
    set heading(numbering:"A.1");counter(heading).update(0)
    slots.appendix
  }
}
