#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let slot(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let phd=get("degree",d:"thesis")=="dissertation"
  let doc-type=if phd{"Dissertation"}else{"Thesis"}
  let degree=get("degree_name",d:"")
  let bodyfont=get("body_font",d:"serif")
  let font=if bodyfont=="calibri"{("Calibri",)+latin-sans}else if bodyfont=="helvetica"{("Helvetica",)+latin-sans}else{latin-serif}
  let visible=not meta.is_blind
  let author=if visible and meta.authors.len()>0{meta.authors.first().name}else{""}
  let full= (
    has(slot("body")) or has(slot("abstract")) or has(slot("appendix")) or has(slot("bibliography"))
    or has(slot("preface"))
    or has(slot("abbreviations"))
    or (not meta.is_blind and (has(slot("dedication")) or has(slot("acknowledgements"))))
  )
  set document(title:if has(meta.title){meta.title}else{doc-type},author:if has(author){(author,)}else{()})
  set page(paper:"us-letter",margin:1in,header:none,footer:none)
  set text(font:font,lang:"en",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:false)
  {
    set align(center)
    set par(leading:3.8pt,spacing:3.8pt)
    v(60pt)
    meta.title
    v(32pt)
    if has(author){
      [By]
      v(15.8pt)
      author
    }
    v(46pt)
    [A #doc-type Submitted in Partial Fulfillment of the Requirements for the Degree]
    linebreak()
    [of #if has(degree){degree}else{if phd{[Doctor of Philosophy]}else{[Master’s]}}#if has(get("discipline")){[ in #get("discipline")]}]
    v(46pt)
    [Middle Tennessee State University]
    if has(get("graduation_date")){linebreak();get("graduation_date")}
    if visible and (has(get("committee_chair")) or has(get("committee_members"))){
      v(46pt)
      [#doc-type Committee:]
      v(12pt)
      if has(get("committee_chair")){[#get("committee_chair"), Chair];v(12pt)}
      for member in str(get("committee_members")).split("\n").filter(s=>s!=""){
        member
        v(12pt)
      }
    }
  }
  if full{
    pagebreak(weak:true)
    set page(numbering:"i",footer:context{align(center,counter(page).display("i"))},footer-descent:.5in)
    set heading(numbering:none,outlined:false)
    show heading:set text(weight:"regular",size:12pt)
    show heading:set align(center)
    show heading:set block(above:0pt,below:12pt,sticky:true)
    set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt)
    let front(name,c)={
      pagebreak(weak:true)
      heading(name)
      c
    }
    if visible and has(slot("dedication")){
      pagebreak(weak:true)
      align(center,slot("dedication"))
    }
    if visible and has(slot("acknowledgements")){front([ACKNOWLEDGMENTS],slot("acknowledgements"))}
    if has(slot("abstract")){front([ABSTRACT],slot("abstract"))}
    if has(slot("preface")){front([PREFACE],slot("preface"))}
    context{
      if query(heading.where(outlined:true)).len()>0{
        front([TABLE OF CONTENTS],{
          set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
          outline(title:none,depth:2)
        })
      }
      if query(figure.where(kind:table)).len()>0{
        front([LIST OF TABLES],{
          set par(first-line-indent:0pt)
          outline(title:none,target:figure.where(kind:table))
        })
      }
      if query(figure.where(kind:image)).len()>0{
        front([LIST OF FIGURES],{
          set par(first-line-indent:0pt)
          outline(title:none,target:figure.where(kind:image))
        })
      }
    }
    if has(slot("abbreviations")){front([LIST OF SYMBOLS AND ABBREVIATIONS],slot("abbreviations"))}
    pagebreak(weak:true)
    counter(page).update(1)
  }
  let pn=get("page_number_position",d:"upper-right")
  set page(numbering:if full{"1"}else{none},
    header:if full and pn=="upper-right"{context{align(right,counter(page).display("1"))}}else{none},
    footer:if full and pn!="upper-right"{context{align(if pn=="bottom-center"{center}else{right},counter(page).display("1"))}}else{none},
    header-ascent:.5in,footer-descent:.5in)
  show:oni-academic-defaults
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:.5in,all:true),justify:false)
  set text(font:font,lang:"en",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set heading(numbering:if get("headings",d:"plain")=="numbered"{"1.1"}else{none},outlined:true)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:24pt,below:12pt,sticky:true)
  show heading.where(level:1):h=>{
    pagebreak(weak:true)
    align(center,h)
  }
  show quote.where(block:true):set par(leading:3.8pt,spacing:3.8pt,first-line-indent:0pt)
  show quote.where(block:true):set block(inset:(left:.5in,right:0pt))
  show list:set par(first-line-indent:0pt)
  set figure(gap:8pt,numbering:"1")
  show figure:set block(above:24pt,below:24pt)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:4pt,spacing:4pt,first-line-indent:0pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table:set text(size:12pt)
  show table:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  set table(inset:(x:5pt,top:4pt,bottom:7pt),align:left+top)
  show footnote.entry:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  show footnote.entry:set text(size:10pt)
  counter(heading).update(0)
  slot("body")
  if has(slot("bibliography")){
    heading(numbering:none,text(weight:"regular",get("references_title",d:"REFERENCES")))
    set par(leading:3.8pt,spacing:12pt,first-line-indent:0pt)
    render-bib(slot("bibliography"),hanging-indent:.5in,leading:3.8pt,entry-spacing:12pt)
  }
  if has(slot("appendix")){
    pagebreak(weak:true)
    context{
      let entries=query(heading.where(level:1,supplement:[Appendix]))
      align(center+horizon,heading(numbering:none,outlined:false,if entries.len()>1{[APPENDICES]}else{[APPENDIX]}))
    }
    pagebreak(weak:true)
    counter(heading).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    set figure(numbering:n=>[#counter(heading).display("A")-#n])
    set math.equation(numbering:n=>[(#counter(heading).display("A")-#n)])
    slot("appendix")
  }
}
