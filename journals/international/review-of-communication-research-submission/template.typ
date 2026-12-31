#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:.5in))
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=m("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","title","complete")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>[#strong(it.body).#h(.3em)]
  show heading.where(level:5):it=>[#strong(emph(it.body)).#h(.3em)]
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.caption:it=>context{
    if it.kind==table{
      align(left)[#it.supplement #it.counter.display(it.numbering)#linebreak()#emph(it.body)]
    }else if it.kind==image{
      align(left)[#emph[#it.supplement #it.counter.display(it.numbering).] #it.body]
    }else{it}
  }
  show figure:set block(above:15.6pt,below:15.6pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:e=>context{if not query(<rcr-table-note>).any(n=>n.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    set par(leading:4pt,spacing:4pt)
    let start=here()
    counter("rcr-table-note").update(0)
    {
      show footnote:f=>{
        counter("rcr-table-note").step()
        context{
          let mark=numbering("a",counter("rcr-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<rcr-table-note>]
        }
      }
      body
    }
    context{
      for n in query(selector(<rcr-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(n.value.mark) #n.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      p.captions
      table-body(p.body)
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  set math.equation(numbering:"(1)")
  let section(t,k)=if has(s(k)){heading(numbering:none,t);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let line(k,v)=if has(v){block(width:100%,[#strong[#k:] #v])}
  let ident()={
    set par(first-line-indent:0pt)
    line("Running head",m("running_head"))
    for a in authors{
      block(width:100%,sticky:true,strong(a.name))
      let affs=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      if affs.len()>0{block(affs.join("; "))}
      for (k,v) in (("Address",a.at("address",default:"")),("Present address",a.at("present_address",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:"")),("Phone",a.at("phone",default:"")),("Degree",a.at("degree",default:"")),("Biography",a.at("biography",default:"")),("Author note",a.at("note",default:""))){line(k,v)}
      if a.at("corresponding",default:false){block[Corresponding author]}
    }
    section("Author degrees and biographies","biography")
    section("Correspondence and institutional address","contact-details")
    section("Acknowledgments","acknowledgements")
    section("Funding","funding")
    section("Competing interests","conflicts")
    section("Author contributions","author-contributions")
    section("Author note","author-note")
    section("Present address","present-address")
    section("Ethics statement","ethics")
    section("Data availability","data-availability")
    section("AI disclosure","ai-declaration")
  }
  let abstract()={
    if has(s("abstract")){align(center,strong[Abstract]);block({set par(first-line-indent:0pt);s("abstract")})}
    if has(m("subfield")){block([#emph[Subfield:] #m("subfield")])}
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
    if has(m("literature_date")){block([State of the literature at #m("literature_date")])}
  }
  let refs()={
    if has(s("bibliography")) or has(s("bib_manual")){
      pagebreak(weak:true)
      heading(numbering:none)[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
      else{s("bib_manual")}
    }
  }
  let manuscript()={
    title()
    if named and mode=="manuscript"{ident()}
    abstract()
    if has(s("body")){oni-run-in-headings(s("body"),levels:(4,5))}
    section("Figures","figures")
    section("Tables","tables")
    section("Abbreviations","abbreviations")
    section("Ethics statement","ethics-blind")
    section("Data availability","data-availability-blind")
    section("AI disclosure","ai-declaration-blind")
    refs()
    if has(s("appendix")){pagebreak(weak:true);section("Appendix","appendix")}
    section("Figure legends","figure-legends")
    section("Table legends","table-legends")
    if mode=="complete"{section("Supplementary material","supplement")}
    else if has(s("supplement")){block[Supplementary material is supplied separately.]}
  }
  if mode=="title"{title();if named{ident()}}
  else if mode=="supplement"{title();section("Supplementary material","supplement");section("Appendix","appendix")}
  else if mode=="cover"{title();if not meta.is_blind{section("Cover letter","cover-letter")}}
  else{
    if mode=="complete" and named{title();ident();pagebreak(weak:true)}
    manuscript()
  }
}
