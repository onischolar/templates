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

  let font=if val("font")=="arial"{("Arial",)+latin-sans}else{("Times New Roman",)+latin-serif}
  let margin=if val("binding")=="hardcopy"{(inside:40mm,outside:24mm,top:24mm,bottom:24mm)}else{24mm}
  set page(paper:"a4",margin:margin,numbering:none)
  set text(font:font,size:12pt,lang:"en",region:"AU",top-edge:.9em,bottom-edge:-.15em)
  set par(justify:false,leading:8.1pt,spacing:18pt,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(justify:false,leading:8.1pt,first-line-indent:0pt)
  show heading:set block(width:100%,above:26pt,below:8pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  show figure.caption:set align(left)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(leading:2pt,spacing:2pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(size:10pt)
  show table:set par(leading:2pt,spacing:2pt)
  set table(align:left+top)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt)
  show quote.where(block:true):set par(leading:2pt)
  set math.equation(numbering:"(1)")
  block(width:100%,height:100%,{
    set par(justify:false,leading:3pt,spacing:6pt)
    set align(center)
    v(1fr)
    block(width:100%,text(size:12pt,upper(title)))
    if val("subtitle")!=""{block(width:100%,val("subtitle"))}
    v(1fr)
    if names.len()>0{block(width:100%,names.join(linebreak()))}
    v(1fr)
    if val("degree")!=""{
      block(width:100%,[Submitted in #if val("form")=="partial" {[partial ]}fulfilment of the requirements for the #val("degree")])
    }
    v(1fr)
    block(width:100%,[The University of Notre Dame Australia])
    v(1fr)
    if val("faculty")!="" or val("campus")!=""{block(width:100%,[#val("faculty") #val("campus")])}
    if val("date")!=""{v(12pt);block(width:100%,val("date"))}
    v(1fr)
  })
  if work {
    set page(numbering:"1",number-align:center+bottom)
    let front(k,l,private:false)=if has(k) and (not private or not meta.is_blind) {
      heading(numbering:none,l)
      s(k)
      pagebreak(weak:true)
    }
    front("declaration",[Declaration],private:true)
    front("abstract",[Abstract])
    front("acknowledgements",[Acknowledgements],private:true)
    context if query(heading.where(outlined:true)).len()>0 {
      heading(numbering:none,outlined:false,[Table of Contents])
      show outline.entry:set text(size:12pt)
      show outline.entry:set block(above:0pt,below:3pt)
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
    if has("body"){s("body")}
    if has("bibliography"){
      pagebreak(weak:true)
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:12pt,leading:8.1pt,entry-spacing:6pt,hanging-indent:12.7mm)
    }
    if has("appendix"){
      pagebreak(weak:true)
      heading(numbering:none,[Appendices])
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      s("appendix")
    }
    if has("coauthor_statements") and not meta.is_blind{
      pagebreak(weak:true)
      heading(numbering:none,[Co-author Statements])
      s("coauthor_statements")
    }
  }
}
