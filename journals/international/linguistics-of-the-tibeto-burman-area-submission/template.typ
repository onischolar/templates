#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let names=authors.map(a=>a.name).join(", ")
  let short=if has(g("running_title")){g("running_title")}else{meta.title}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(inside:3cm,outside:1.8cm,top:1.7cm,bottom:1.8cm),header-ascent:11%,footer-descent:33%,
    header:context{
      let n=counter(page).get().first()
      if n>1{
        set text(size:11pt)
        set par(first-line-indent:0pt)
        if calc.odd(n){grid(columns:(1fr,auto),align(center,emph(short)),align(right,str(n)))}
        else{grid(columns:(auto,1fr),str(n),align(center,names))}
      }
    },
    footer:context{if counter(page).get().first()==1{align(center,text(size:11pt,[1]))}})
  set text(font:("Times New Roman",)+latin-serif,size:14pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:2pt,first-line-indent:17.9pt,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(size:14pt,weight:"bold")
  show heading:set block(width:100%,above:15pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"normal")
  show heading.where(level:5):set text(weight:"regular",style:"normal")
  set figure(gap:12pt)
  show figure:set block(above:12pt,below:12pt)
  set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:bottom)
  show figure.caption:set text(size:12pt,style:"italic")
  show figure.caption:set par(first-line-indent:0pt,leading:2pt)
  show figure.caption:set align(center)
  show figure.caption:c=>context{
    let n=if c.numbering==none{none}else{c.counter.display(c.numbering)}
    block(width:100%,align(center,[#c.supplement#if n!=none{[ #n]}. #c.body]))
  }
  set table(align:left+top,inset:3pt,stroke:(x:none,y:0.5pt))
  show table.cell:set text(size:12pt)
  show table.cell:set par(leading:2pt,first-line-indent:0pt)
  set footnote(numbering:"1")
  set footnote.entry(indent:0.3cm,separator:line(length:25%,stroke:.5pt))
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:2pt,spacing:3pt,first-line-indent:0pt)
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let safe(k)=if named{k}else{k+"-blind"}
  let title()=if has(meta.title){block(width:100%,sticky:true,below:6pt,align(center,strong(meta.title)))}
  let ident()=if named{
    let corr=authors.position(a=>a.at("corresponding",default:false))
    if corr==none{corr=authors.position(a=>has(a.at("email",default:"")))}
    for(i,a) in authors.enumerate(){
      block(width:100%,align(center,strong(a.name)))
      let info=(a.affiliation_list.map(u=>u.at("name",default:"")).join("; "),a.at("email",default:""),a.at("orcid",default:""),a.at("present_address",default:"")).filter(has)
      if info.len()>0{block(width:100%,align(center,info.join("; ")))}
    }
    if has(g("translator")){block(width:100%,align(center,emph(g("translator"))))}
    if present("author-note"){s("author-note")}
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    block(width:100%,above:24pt,below:12pt,sticky:true,align(center,strong("REFERENCES")))
    if present("bibliography"){render-bib(s("bibliography"),size:14pt,leading:2pt,entry-spacing:2pt,hanging-indent:17.9pt)}else{s("bib_manual")}
  }
  if mode=="supplement"{title();section("Supplementary material","supplement");refs()}
  else{
    title();ident()
    if present("abstract"){{set text(size:12pt);set par(first-line-indent:0pt,leading:2pt);s("abstract");parbreak()}}
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,below:6pt,text(size:12pt,[#meta.keywords_list.join(", ")]))}
    s("body");s("figures");s("tables")
    section("Abbreviations","abbreviations")
    if named{section("Acknowledgments","acknowledgements");section("Funding","funding")}
    section("Competing interests",safe("conflicts"))
    section("Data availability",safe("data-availability"))
    section("AI declaration",safe("ai-declaration"))
    refs()
    if present("appendix"){{
      set heading(numbering:"A.1.",supplement:"Appendix")
      counter(heading).update(0)
      show heading.where(level:1):set align(center)
      show heading.where(level:1):set block(above:24pt,below:12pt)
      show heading.where(level:1):it=>block(width:100%,align(center,[Appendix #counter(heading).display("A") #it.body]))
      s("appendix")
    }}
    if mode=="complete"{section("Supplementary material","supplement")}
    else if present("supplement"){block([Supplementary material is supplied separately.])}
  }
}
