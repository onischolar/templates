#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let val(k)={let x=meta.at(k,default:"");if x==none {""}else{str(x)}}
  let title=meta.at("title",default:"")
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name).filter(x=>x not in (none,""))}
  let work=("abstract","acknowledgements","declaration","copyright","body","bibliography","appendix","published_work","additional_publications","coauthor_statements","summary").any(has)
  show: oni-academic-defaults
  set document(title:if title in (none,"",[]) {[Thesis]}else{title},author:names)

  let font=if val("font")=="arial" {("Arial",)+latin-sans} else if val("font")=="calibri" {("Calibri",)+latin-sans}else{("Times New Roman",)+latin-serif}
  let fs=if val("font")=="arial" {11pt}else{12pt}
  let linegap=if val("spacing")=="onehalf"{.675*fs}else{1.25*fs}
  let margin=if val("binding")=="duplex" {(inside:31.8mm,outside:25.4mm,top:25.4mm,bottom:25.4mm)}else{(left:31.8mm,right:25.4mm,top:25.4mm,bottom:25.4mm)}
  let form=if val("form")=="exegesis" {[exegesis]}else{[thesis]}
  set page(paper:"a4",margin:margin,numbering:none)
  set text(font:font,size:fs,lang:"en",region:"AU",top-edge:.9em,bottom-edge:-.15em)
  set par(justify:false,leading:linegap,spacing:linegap+fs,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:fs,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt,leading:linegap)
  show heading:set block(width:100%,above:linegap+fs+8pt,below:linegap,sticky:true)
  show heading.where(level:1):set text(size:fs+4pt)
  show heading.where(level:2):set text(size:fs+2pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:3pt)
  set figure(numbering:"1",gap:5pt)
  set table(align:left+top)
  show table:set par(leading:3pt,spacing:3pt)
  show figure.caption:set align(left)
  show figure.caption:set text(size:fs - 1pt)
  show figure.caption:set par(leading:3pt,spacing:3pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set math.equation(numbering:"(1)")
  block(width:100%,height:100%,{
    set par(justify:false,first-line-indent:0pt,leading:5pt,spacing:8pt)
    set align(center)
    v(1fr)
    block(width:100%,text(size:fs+4pt,weight:"bold",title))
    if val("subtitle")!=""{block(width:100%,val("subtitle"))}
    v(12mm)
    if names.len()>0{block(width:100%,names.join(linebreak()))}
    if val("degree")!=""{v(12mm);block(width:100%,[Submitted for the degree of #val("degree")])}
    block(width:100%,[Federation University Australia])
    if val("date")!=""{block(width:100%,val("date"))}
    if not meta.is_blind and val("supervisor")!="" {v(5mm);block(width:100%,[Supervisory panel: #val("supervisor")])}
    v(1fr)
  })
  if work {
    set page(numbering:"i",number-align:center+bottom)
    counter(page).update(1)
    let front(k,l,private:false)=if has(k) and (not private or not meta.is_blind){
      heading(numbering:none,l)
      s(k)
      pagebreak(weak:true)
    }
    front("abstract",[Abstract])
    front("acknowledgements",[Acknowledgements],private:true)
    front("declaration",[Declaration of Authorship and Originality],private:true)
    front("copyright",[Copyright Statement])
    context if query(heading.where(outlined:true)).len()>0 {
      heading(numbering:none,outlined:false,[Table of Contents])
      show outline.entry:set text(size:fs)
      show outline.entry:set block(above:0pt,below:4pt)
      outline(title:none,depth:3,indent:12pt)
      pagebreak(weak:true)
    }
    context if query(figure.where(kind:table)).len()>0 {
      heading(numbering:none,outlined:false,[List of Tables])
      outline(title:none,target:figure.where(kind:table))
      pagebreak(weak:true)
    }
    context if query(figure.where(kind:image)).len()>0 {
      heading(numbering:none,outlined:false,[List of Figures])
      outline(title:none,target:figure.where(kind:image))
      pagebreak(weak:true)
    }
    front("published_work",[Published Work or Work in Progress for Publication Included in the #form])
    front("additional_publications",[Additional Published Work or Work in Progress for Publication, Not Forming Part of the #form])
    set page(numbering:"1",number-align:center+bottom)
    counter(page).update(1)
    if has("body") {
      show heading.where(level:1):it=>{if it.numbering!=none {pagebreak(weak:true)};it}
      s("body")
    }
    if has("bibliography"){
      pagebreak(weak:true)
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:fs,leading:linegap,entry-spacing:linegap,hanging-indent:12.7mm)
    }
    if has("appendix"){
      pagebreak(weak:true)
      heading(numbering:none,[Appendices])
      counter(heading).update(0)
      set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[Appendix #numbering("A",n.first())]}else{numbering("A.1",..n)}},supplement:[Appendix])
      s("appendix")
    }
  }
}
