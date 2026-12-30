#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let people=if meta.is_blind{()}else{meta.authors}
  let mode=g("document_part",d:"manuscript")
  let supplement=mode=="supplement"
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:27.6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(weight:"bold",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set figure(gap:8pt)
  show figure:set block(above:15.6pt,below:15.6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(leading:15.6pt,spacing:27.6pt,justify:false)
  set table(inset:(x:4pt,y:4pt),align:left+top)
  show table.cell:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  let section(k,title)=if has(s(k)){heading(numbering:none,title);s(k);parbreak()}
  let safe-section(k,title)=if meta.is_blind{section(k+"-blind",title)}else{section(k,title)}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:27.6pt,hanging-indent:20pt)}
    else{s("bib_manual")}
  }
  let identity()={
    let aff(a)=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
    let units=people.map(aff).flatten().dedup()
    let mark(a)=aff(a).map(u=>str(units.position(x=>x==u)+1)).join(",")
    if people.len()>0{
      block(width:100%,sticky:true,people.map(a=>[#a.name#if has(mark(a)){super(mark(a))}#if a.at("corresponding",default:false){super("*")}]).join([, ]))
      for (i,u) in units.enumerate(){block([#super(str(i+1)) #u])}
      for a in people{
        let details=("department","address","location","email","phone","fax","orcid","present_address","note").map(k=>a.at(k,default:"")).filter(has)
        if a.at("corresponding",default:false) or details.len()>0 {block([#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}#if details.len()>0{[: #details.join("; ")]}])}
      }
      section("contact-details","Contact details")
      section("present-address","Present address")
    }
  }
  if supplement{
    block(width:100%,sticky:true,text(weight:"bold",size:14pt)[Electronic supplementary information])
    if has(meta.title){block(meta.title)}
    identity()
    s("supplement")
    refs()
  }else{
    if has(meta.title){block(width:100%,sticky:true,text(weight:"bold",size:14pt,meta.title))}
    identity()
    section("abstract","Abstract")
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
    s("body")
    s("figures")
    s("tables")
    if not meta.is_blind{
      section("author-contributions","Author contributions")
      section("acknowledgements","Acknowledgments")
      section("funding","Funding")
    }
    safe-section("conflicts","Conflict of interest statement")
    safe-section("data-availability","Data availability")
    safe-section("ethics","Ethical approval")
    safe-section("ai-use","AI use")
    if has(s("appendix")){heading(numbering:none)[Appendix];s("appendix")}
    refs()
    section("figure-legends","Figure legends")
    section("supplement-description","Electronic supplementary information")
    if has(s("supplement")){
      if mode=="complete"{section("supplement","Electronic supplementary information")}
      else{block(text(style:"italic")[Electronic supplementary information is supplied separately.])}
    }
  }
}
