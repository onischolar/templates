#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(quote-inset:(left:.5in,right:0pt))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:2):set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:3):set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:1):set par(first-line-indent:0pt)
  show heading.where(level:2):set par(first-line-indent:0pt)
  show heading.where(level:3):set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>[#strong[#it.body.]#h(0.3em)]
  show heading.where(level:5):it=>[#strong[#emph[#it.body.]]#h(0.3em)]
  set figure(gap:6pt)
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:c=>if c.kind in (image,table){
    block(width:100%,align(left)[
      #strong[#c.supplement #c.counter.display(c.numbering)]
      #linebreak()
      #emph(c.body)
    ])
  }else{c}
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set footnote(numbering:"1")
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  let section(t,k)=if present(k){heading(t);s(k);parbreak()}
  let safe(k)=if named{k}else{k+"-blind"}
  let front()={
    if has(meta.title){block(width:100%,below:lead,sticky:true,align(center,strong(meta.title)))}
    if authors.len()>0{
      block(width:100%,align(center,{
        set par(first-line-indent:0pt)
        authors.map(a=>a.name).join(", ")
        for a in authors{
          let values=(a.affiliation_list.map(x=>x.at("name",default:"")).join("; "),a.at("email",default:""),a.at("orcid",default:""),a.at("present_address",default:"")).filter(has)
          if values.len()>0{block([#a.name: #values.join(", ")])}
        }
      }))
    }
  }
  let abstract()=if present("abstract") or meta.keywords_list.len()>0{
    if present("abstract"){heading[Abstract];block({set par(first-line-indent:0pt);s("abstract")})}
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let statements()={
    if named{section("Author Note","author-note");section("Acknowledgments","acknowledgements");section("Funding","funding");section("Author Contributions","author-contributions")}
    section("Conflicts of Interest",safe("conflicts"))
    section("Ethics",safe("ethics"))
    section("Data Availability",safe("data-availability"))
  }
  let appendix()=if present("appendix"){{
    let material=s("appendix")
    let kids=material.at("children",default:(material,))
    let count=kids.filter(x=>x.func()==heading and x.at("depth",default:1)==1).len()
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:"Appendix")
    set figure(numbering:n=>[#numbering("A",calc.max(1,counter(heading).get().first()))#n])
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level:1):h=>context {
      if count>1{pagebreak(weak:true)}
      block(width:100%,above:lead,below:lead,align(center,[
        *Appendix#if count>1{[ #counter(heading).display("A")]}*
        #linebreak()
        #strong(h.body)
      ]))
    }
    pagebreak(weak:true)
    if count==0{block(width:100%,align(center,strong([Appendix])))}
    oni-run-in-headings(material)
  }}
  front()
  if mode=="title"{statements()}
  else{
    abstract()
    if present("body"){pagebreak(weak:true);oni-run-in-headings(s("body"))}
    s("figures")
    s("tables")
    statements()
    if present("bibliography") or present("bib_manual"){
      pagebreak(weak:true)
      heading[References]
      if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}
      else{s("bib_manual")}
    }
    appendix()
    if present("supplement"){pagebreak(weak:true);heading[Supplementary Material];s("supplement")}
  }
}
