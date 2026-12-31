#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let lead=15.6pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:false),leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(width:100%,above:lead,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure:set block(above:7pt,below:7pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set footnote(numbering:"1")
  let end-count=counter("jps-endnote")
  show footnote:f=>if f.numbering!="1"{f}else{context{
    end-count.step()
    context{
      let n=end-count.get().first()
      [#link(label("jps-endnote-"+str(n)),super(str(n)))#metadata((n:n,body:f.body))<jps-endnote>]
    }
  }}
  show footnote.entry:e=>if e.note.numbering!="1"{e}
  let notes()=context{
    let rows=query(<jps-endnote>).map(m=>m.value)
    if rows.len()>0 or present("endnotes"){
      pagebreak(weak:true)
      heading[Notes]
      for row in rows{
        [#block(width:100%,[#str(row.n). #row.body])#label("jps-endnote-"+str(row.n))]
      }
      s("endnotes")
    }
  }
  let section(t,k)=if present(k){heading(t);s(k);parbreak()}
  let safe(k)=if named{k}else{k+"-blind"}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,align(center,strong(meta.title)))}
  let identity()=if named{
    set par(first-line-indent:0pt)
    for p in people{
      block(width:100%,align(center,p.name))
      let affiliations=p.affiliation_list.map(x=>x.at("name",default:"")).filter(has).dedup()
      for v in affiliations{block(width:100%,align(center,v))}
      let contact=(p.at("email",default:""),p.at("orcid",default:""),p.at("present_address",default:"")).filter(has)
      if contact.len()>0{block(width:100%,align(center,contact.join("; ")))}
    }
  }
  let front()={
    title()
    identity()
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let statements()={
    if named{
      section("Acknowledgments","acknowledgements")
      section("Funding","funding")
      section("Author contributions","author-contributions")
      section("Notes on contributors","author-biography")
      section("Author note","author-note")
    }
    section("Disclosure statement",safe("conflicts"))
    section("Ethics",safe("ethics"))
    section("Data availability",safe("data-availability"))
    section("AI declaration",safe("ai-declaration"))
  }
  let append()=if present("appendix"){{
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:"Appendix")
    show heading.where(level:1):it=>block(width:100%,[Appendix #counter(heading).display("A") #it.body])
    s("appendix")
  }}
  let refs()={
    let mode-style=g("style")
    let alternate=has(mode-style) and mode-style!="chicago-notes-bibliography"
    if (alternate or mode=="complete") and present("bibliography"){
      heading[References]
      render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)
    }else if present("bib_manual"){
      heading[Additional source notes]
      s("bib_manual")
    }
  }
  if mode=="title"{title();identity();statements();notes()}
  else{
    front()
    s("body")
    s("figures")
    s("tables")
    append()
    if present("supplement"){section("Supplementary material","supplement")}
    statements()
    notes()
    refs()
  }
}
