#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let lead=15.6pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1.25in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:.5in,leading:lead,spacing:lead,justify:false)
  set heading(numbering:"1.1")
  show heading:set block(width:100%,above:lead,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:12pt)
  show heading.where(level:1):set heading(numbering:"1.")
  show heading.where(level:1):h=>context{
    block(width:100%,above:lead,below:lead,sticky:true,align(center,strong([#if h.numbering!=none{[#numbering(h.numbering,..counter(heading).at(h.location())) ]}#upper(h.body)])))
  }
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set footnote(numbering:"1")
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure:set block(above:lead,below:lead)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set figure(gap:8pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  let safe(k)=if named{s(k)}else{s(k+"-blind")}
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title()={
    if has(meta.title){block(width:100%,below:lead,sticky:true,align(center,strong(meta.title)))}
    let kind=("short-note":[Short note or comment],"software-abstract":[Software abstract],"book-review":[Book review]).at(g("manuscript_type",d:"article"),default:none)
    if kind!=none{block(width:100%,align(center,kind))}
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.name}).filter(has).dedup()
      let details=(units+("department","location","address","email","orcid").map(k=>a.at(k,default:"")).filter(has)).dedup()
      block(width:100%,align(center,[#a.name#if details.len()>0{linebreak();details.join([; ])}]))
    }
  }
  let appendix()=if present("appendix"){
    counter(heading).update(0)
    set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())})
    show heading.where(level:1):set heading(numbering:n=>[Appendix #numbering("A",n)])
    show heading.where(level:1):h=>{
      for k in (image,table){counter(figure.where(kind:k)).update(0)}
      counter(math.equation).update(0)
      context{
        block(width:100%,above:lead,below:lead,sticky:true,align(center,strong([#numbering(h.numbering,..counter(heading).at(h.location())) #h.body])))
      }
    }
    set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    let source=s("appendix")
    let nodes=source.at("children",default:(source,))
    if not nodes.any(x=>x.func()==heading and x.at("depth",default:1)==1){heading[Additional material]}
    source
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  title()
  identity()
  if mode=="title-page"{
    none
  }else if mode=="cover-letter"{
    if named{section("Cover letter","cover-letter")}
  }else if mode=="supplement"{
    heading(numbering:none)[Online Supplement]
    s("supplement")
    refs()
  }else{
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Key Words:] #meta.keywords_list.join("; ")])}
    s("body")
    s("figures")
    s("tables")
    appendix()
    if named{section("Acknowledgments","acknowledgements")}
    if has(safe("funding")){heading(numbering:none)[Funding];safe("funding");parbreak()}
    if has(safe("author-contributions")){heading(numbering:none)[Author contributions];safe("author-contributions");parbreak()}
    if has(safe("competing-interests")){heading(numbering:none)[Disclosure Statement];safe("competing-interests");parbreak()}
    if has(s("body")) or has(safe("data-availability")){heading(numbering:none)[Data Availability Statement];safe("data-availability");parbreak()}
    if has(safe("code-availability")){heading(numbering:none)[Code availability];safe("code-availability");parbreak()}
    refs()
    if mode=="complete"{
      if present("supplement"){pagebreak(weak:true);section("Online Supplement","supplement")}
      if named and present("cover-letter"){pagebreak(weak:true);section("Cover letter","cover-letter")}
    }else{
      if present("supplement"){block[Supplementary material is provided separately.]}
      if named and present("cover-letter"){block[The cover letter is supplied separately.]}
    }
  }
}
