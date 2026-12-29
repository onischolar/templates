#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: [])
  let g(k,d:"") = meta.at(k, default: d)
  let has(v) = v not in (none, "", [], (), [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a)=a.at("affiliation_list", default: ()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has)
  let institutions = authors.map(units).flatten().dedup()
  let mode = g("document_part",d:"main")
  let section(t,v,always:false,outlined:false) = if always or has(v) { heading(numbering:none,outlined:outlined,t); v }
  let private-field(k)=if named{s(k)}else{s(k+"-blind")}
  let refs() = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading(numbering:none)[References]
      if has(s("bibliography")) { render-bib(s("bibliography"),size:11pt,leading:2.6pt,entry-spacing:6pt) }
      else { s("bib_manual") }
    }
  }
  let navy=rgb("#00283f")
  let head-label(t)=box(fill:navy,inset:(x:7pt,y:4pt),text(fill:white,weight:"bold",size:11pt,t))
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:(x:30mm,top:31mm,bottom:18mm),
    header: {
      set par(first-line-indent:0pt)
      head-label([SciPost Physics]);h(1fr);head-label([Submission])
      v(-2pt)
      line(length:100%,stroke:.5pt)
    },header-ascent:6mm,numbering:"1",number-align:bottom+center)
  set text(font:("New Computer Modern",)+latin-serif,size:11pt,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:2.6pt,spacing:5.5pt,first-line-indent:0pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(above:13pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:11pt)
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(size:10pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  let front()={
    set par(first-line-indent:0pt,justify:false,leading:2.6pt,spacing:5pt)
    if has(meta.title){block(width:100%,below:11pt,align(center,text(size:14pt,weight:"bold",meta.title)))}
    if authors.len()>0{
      align(center,{
        authors.map(a=>{
          a.name
          let nums=units(a).map(u=>str(institutions.position(x=>x==u)+1))
          if nums.len()>0 {super(nums.join(","))}
          if a.at("corresponding",default:false) {super("*")}
        }).join(", ",last:" and ")
        if institutions.len()>0 {
          v(9pt)
          for (i,u) in institutions.enumerate() {[#strong(str(i+1)) #u];linebreak()}
        }
        for a in authors.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:""))) {[#text("*") #a.email];linebreak()}
      })
    }
    if named {s("author-note");s("contact-details")}
    if has(g("submission_date")){align(center,g("submission_date"));v(8pt)}
  }
  front()
  if mode=="supplement"{
    section([Supplementary material],s("supplementary"))
    refs()
  } else {
    if has(s("abstract")){heading(outlined:false,numbering:none)[Abstract];block(width:100%,text(weight:"bold",s("abstract")))}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
    if g("contents",d:true){
      v(8pt);line(length:100%,stroke:.8pt)
      heading(outlined:false,numbering:none)[Contents]
      {
        show outline.entry.where(level:1):set text(weight:"bold")
        set outline.entry(fill:none)
        outline(title:none,depth:2,indent:1em)
      }
      line(length:100%,stroke:.8pt);v(12pt)
    }
    s("body")
    section([Figures],s("figures"))
    section([Tables],s("tables"))
    if named{section([Acknowledgements],s("acknowledgements"));section([Author contributions],s("author-contributions"))}
    if named{section([Funding information],s("funding"),always:true)}
    section([Competing interests],private-field("competing-interests"))
    section([Data availability],private-field("data-availability"))
    section([AI use disclosure],private-field("ai-declaration"))
    if has(s("appendix")){
      counter(heading).update(0)
      {
        set heading(supplement:[Appendix],numbering:"A.1")
        s("appendix")
      }
    }
    refs()
    if has(s("supplementary")){
      if mode=="complete"{section([Supplementary material],s("supplementary"))}
      else{[Supplementary material is supplied separately.]}
    }
  }
}
