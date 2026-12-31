#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=g("document_part",d:"manuscript")
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(justify:false,first-line-indent:(amount:.5in,all:false),leading:15.6pt,spacing:12pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:16pt,below:8pt,sticky:true)
  show heading:set align(left)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:it=>block(width:100%,sticky:it.kind==table,[
    #if it.numbering!=none{strong([#it.supplement #context it.counter.display(it.numbering). ])}#it.body
  ])
  show figure:set block(above:12pt,below:12pt)
  set table(align:left+top,inset:5pt,stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
  show table.cell:set par(first-line-indent:0pt,leading:6pt,spacing:4pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:6pt,spacing:4pt)
  let title()=if has(meta.title){block(width:100%,below:14pt,sticky:true,align(center,text(size:14pt,weight:"bold",meta.title)))}
  let identity()=if named{
    set par(first-line-indent:0pt,justify:false)
    for a in people{
      let fields=a.at("affiliation_list",default:()).map(v=>v.at("name",default:"")).filter(has).dedup()+("position","department","address","location","email","orcid","present_address").map(k=>a.at(k,default:"")).filter(has)
      block(width:100%,sticky:true,[#strong(a.name)#if a.at("corresponding",default:false){[ (Corresponding author)]}#if fields.len()>0{[ — #fields.join("; ")]}])
    }
  }
  let section(label,k)=if present(k){heading(numbering:none,label);s(k);parbreak()}
  let private()=if named{
    section("Acknowledgments","acknowledgements")
    heading(numbering:none)[Data availability statement]
    if present("data-availability"){s("data-availability");parbreak()}
    heading(numbering:none)[Funding statement]
    if present("funding"){s("funding");parbreak()}
    else if g("funding_status")=="none"{[No funding.];parbreak()}
    heading(numbering:none)[Conflict of interest disclosure]
    if present("conflicts"){s("conflicts");parbreak()}
    else if g("conflict_status")=="none"{[The authors declare no competing interests.];parbreak()}
    section("AI declaration","ai-declaration")
    section("Author note","author-note")
  }
  let abstract()={
    if present("abstract"){heading(numbering:none)[Abstract];s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join("; ")])}
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:12pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let appendices()=if present("appendix"){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",..n.pos())]}else{numbering("A.1",..n.pos())})
    s("appendix")
  }
  let supporting()=if present("supplement"){
    pagebreak(weak:true)
    heading(numbering:none)[Supporting Information]
    s("supplement")
  }
  if mode=="title"{title();identity();private()}
  else if mode=="cover-letter"{
    if named{
      title();identity()
      section("Cover letter","cover-letter")
      section("Prior reviews and decisions","prior-reviews")
      section("Changes after prior review","response-to-reviewers")
    }
  }else if mode=="supplement"{
    title();section("Supporting Information","supplement");refs()
  }else{
    if mode=="complete"{title();identity();private();pagebreak(weak:true)}
    title();abstract()
    pagebreak(weak:true)
    if named and mode=="manuscript"{
      identity()
      if ("acknowledgements","funding","conflicts","data-availability","ai-declaration","author-note").any(present) or g("funding_status")=="none" or g("conflict_status")=="none"{
        block([Author information and declarations are supplied in the separate title page.])
      }
    }
    s("body");s("figures");s("tables")
    section("Notes","notes")
    refs();appendices();supporting()
    if named and ("cover-letter","prior-reviews","response-to-reviewers").any(present){
      if mode=="complete"{pagebreak(weak:true);section("Cover letter","cover-letter");section("Prior reviews and decisions","prior-reviews");section("Changes after prior review","response-to-reviewers")}
      else{block([Cover letter and prior-review documents are supplied separately.])}
    }
  }
}
