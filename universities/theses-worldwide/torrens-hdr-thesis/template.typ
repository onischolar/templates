#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let val(k)={let x=meta.at(k,default:"");if x==none {""}else{str(x)}}
  let title=meta.at("title",default:"")
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name).filter(x=>x not in (none,""))}
  let work=("abstract","acknowledgements","declaration","access_statement","ethics_statement","body","bibliography","appendix").any(has)
  let font=if val("font")=="calibri"{("Calibri",)+latin-sans}else{("Times New Roman",)+latin-serif}
  let fs=if val("font_size")=="11"{11pt}else{12pt}
  let lg=if val("spacing")=="double"{fs*1.25}else{fs*.675}
  show:oni-academic-defaults
  set document(title:if title in (none,"",[]) {[Thesis]}else{title},author:names)
  set page(paper:"a4",margin:(inside:35mm,outside:20mm,top:25mm,bottom:25mm),numbering:none)
  set text(font:font,size:fs,top-edge:.9em,bottom-edge:-.15em,lang:"en",region:"AU")
  set par(justify:false,leading:lg,spacing:lg+fs,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:fs,weight:"bold")
  show heading:set block(width:100%,above:lg+fs+7pt,below:lg+4pt,sticky:true)
  show heading:set par(justify:false,leading:lg,first-line-indent:0pt)
  show heading.where(level:1):set text(size:fs+3pt)
  show heading.where(level:2):set text(size:fs+1pt)
  set table(align:left+top)
  show table:set par(leading:3pt,spacing:3pt)
  set figure(numbering:"1",gap:5pt)
  show figure.caption:set align(left)
  show figure.caption:set text(size:fs)
  show figure.caption:set par(leading:3pt,spacing:3pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:lg*(10pt/fs),spacing:lg*(10pt/fs))
  set math.equation(numbering:"(1)")
  block(width:100%,height:100%,{
    set align(center)
    set par(justify:false,leading:4pt,spacing:8pt)
    v(1fr)
    block(width:100%,[TORRENS UNIVERSITY AUSTRALIA])
    v(1fr)
    block(width:100%,text(size:fs+2pt,weight:"bold",title))
    if val("subtitle")!=""{block(width:100%,val("subtitle"))}
    v(1fr)
    if names.len()>0{block(width:100%,names.join(linebreak()))}
    v(1fr)
    if val("degree")!=""{block(width:100%,[A thesis to meet the requirements of the #val("degree") at Torrens University Australia])}
    v(1fr)
    if val("date")!=""{block(width:100%,val("date"))}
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
    front("declaration",[Declaration of Originality],private:true)
    front("access_statement",[Authority of Access Statement],private:true)
    if has("ethics_statement") {
      heading(numbering:none,[Ethical Conduct Statement])
      s("ethics_statement")
      if val("hrec")!=""{[HREC number: #val("hrec")]}
      pagebreak(weak:true)
    }
    front("acknowledgements",[Acknowledgements],private:true)
    front("abstract",[Abstract])
    context if query(heading.where(outlined:true)).len()>0 {
      heading(numbering:none,outlined:false,[Table of Contents])
      show outline.entry:set text(size:fs)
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
    set page(numbering:"1",number-align:center+bottom)
    counter(page).update(1)
    if has("body"){
      show heading.where(level:1):it=>{if it.numbering!=none {pagebreak(weak:true)};it}
      s("body")
    }
    if has("bibliography"){
      pagebreak(weak:true)
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:fs,leading:lg,entry-spacing:lg,hanging-indent:12.7mm)
    }
    if has("appendix"){
      pagebreak(weak:true)
      heading(numbering:none,[Appendices])
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      s("appendix")
    }
  }
}
