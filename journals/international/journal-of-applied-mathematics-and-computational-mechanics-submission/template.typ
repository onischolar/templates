#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let sec(t,k)=if has(s(k)){heading(numbering:none,t);s(k)}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let affs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:(top:36mm,bottom:64mm,x:40mm),header:context{
    let n=counter(page).get().first()
    let r=if n==1{[Journal of Applied Mathematics and Computational Mechanics]}else if calc.rem(n,2)==0{if named{if has(g("short_authors")){g("short_authors")}else{authors.map(a=>a.name).join(", ")}}else{""}}else{if has(g("short_title")){g("short_title")}else{meta.title}}
    pdf.artifact({
      if n==1{align(center,text(size:9pt,r))}
      else if calc.rem(n,2)==0{grid(columns:(20pt,1fr),text(size:10pt,str(n)),align(center,text(size:8pt,r)))}
      else{grid(columns:(1fr,20pt),align(center,text(size:8pt,r)),align(right,text(size:10pt,str(n))))}
    })
  })
  set text(font:latin-serif,size:11pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:2.55pt,spacing:2.55pt,first-line-indent:(amount:5mm,all:true),justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(size:11pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:24pt,below:12pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:1):set block(above:22pt,below:12pt,sticky:true)
  show heading.where(level:1):h=>context{if counter(heading).at(h.location()).first()==1{block(above:36pt,below:12pt,h)}else{h}}
  set math.equation(numbering:"(1)",number-align:right)
  show math.equation.where(block:true):set block(above:9pt,below:9pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set align(center)
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.35pt,justify:false)
  show figure.caption.where(position:bottom):set block(below:14pt)
  set table(inset:2pt,align:center+horizon,stroke:.5pt)
  show table:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.35pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.35pt)
  let title()=block(width:100%,above:12pt,below:36pt,align(center,text(size:12pt,weight:"bold",style:"italic",meta.title)))
  if mode in ("reviewers","response"){
    set page(header:none,margin:25mm)
    title()
    if named{if mode=="reviewers"{sec([Suggested reviewers],"reviewer-suggestions")}else{sec([Response to reviewers],"response-letter")}}
    return
  }
  title()
  if named and authors.len()>0{
    block(width:100%,above:0pt,below:6pt,align(center,text(size:10pt,weight:"bold",style:"italic",{
      for (i,a) in authors.enumerate(){
        if i>0{[, ]}
        a.name
        let idx=units(a).map(u=>affs.position(v=>v==u)+1)
        if idx.len()>0{super(idx.map(str).join(","))}
        if a.at("corresponding",default:false){super("*")}
      }
    })))
    block(width:100%,above:6pt,below:20pt,align(center,text(size:9pt,style:"italic",{
      for (i,u) in affs.enumerate(){super(str(i+1));u;linebreak()}
      for a in authors{
        let values=(a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("present_address",default:""),a.at("note",default:"")).filter(v=>has(v) and v not in affs)
        if values.len()>0{[ #a.name: #values.join("; ") ];linebreak()}
      }
    })))
    s("author-note")
  }
  if has(s("abstract")){block(width:100%,above:8pt,below:8pt,{set par(first-line-indent:0pt);text(size:10pt,[#strong[Abstract.] #s("abstract")])})}
  if has(g("msc")){block([#strong[MSC:] #g("msc")])}
  if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join(", ")])}
  s("body")
  if has(s("conclusions")){heading[Conclusions];s("conclusions")}
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context{block(above:12pt,below:6pt,sticky:true,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body]))}
    s("appendix")
  }
  if named{sec([Acknowledgements],"acknowledgements");sec([Funding],"funding")}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:1.35pt,entry-spacing:2pt)}else{s("bib_manual")}
  }
  if has(s("supplementary")){sec([Supplementary material],"supplementary")}
  if named and mode=="complete"{
    if has(s("reviewer-suggestions")){pagebreak(weak:true);sec([Suggested reviewers],"reviewer-suggestions")}
    if has(s("response-letter")){pagebreak(weak:true);sec([Response to reviewers],"response-letter")}
  }else if named{
    if has(s("reviewer-suggestions")){block([Reviewer suggestions are supplied separately.])}
    if has(s("response-letter")){block([Response to reviewers is supplied separately.])}
  }
}
