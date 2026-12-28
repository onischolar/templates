#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, d: "") = meta.at(k, default: d)
  let at(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let name = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let work = ("body","abstract","dedication","acknowledgements","appendix","bibliography","bib_manual","abbreviations","endnotes").any(k => has(at(k)))
  set document(title: meta.title, author: if has(name) { (name,) } else { () })
  let sz=if get("font_size")=="10"{10pt}else if get("font_size")=="11"{11pt}else{12pt}
  let font=if get("font")=="arial"{("Arial",)+latin-sans}else{("Times New Roman",)+latin-serif}
  set text(font:font,lang:"en",size:sz,top-edge:1em,bottom-edge:0pt)
  set par(leading:sz,spacing:sz,first-line-indent:(amount:.5in,all:true),justify:false)
  show heading:set text(size:sz,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:2*sz,below:sz,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular")
  set figure(gap:6pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:4pt)
  let front(t,b,listed:true)={
    pagebreak(weak:true)
    heading(level:1,numbering:none,outlined:listed,t)
    b
  }
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1in,bottom:1in),numbering:none)
  show figure.where(kind:table):set figure(numbering:"I",supplement:[TABLE])
  show figure.caption.where(kind:table):it=>context block(width:100%,sticky:true,upper([#it.supplement #it.counter.display(it.numbering): #it.body]))
  align(left,block(width:100% - .5in,align(center,{
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    strong(upper(meta.title))
    if has(get("subtitle")){parbreak();get("subtitle")}
    v(24pt)
    [A Thesis Presented to]
    parbreak()
    if has(get("department")){[the Faculty of the Department of #get("department")];parbreak()}
    [Northeastern Illinois University]
    v(1fr)
    [In Partial Fulfillment]
    parbreak()
    [of the Requirements for the Degree]
    if has(get("degree")){parbreak();get("degree")}
    if has(get("program")){parbreak();[In #get("program")]}
    v(2fr)
    if has(name){[By #name]}
    if has(get("date")){parbreak();[Date #get("date")]}
    v(.8fr)
  })))
  if work{
    pagebreak(weak:true)
    counter(page).update(2)
    set page(numbering:"i",footer:context align(center,counter(page).display("i")))
    if has(at("abstract")){front([ABSTRACT],at("abstract"))}
    if has(at("dedication")){pagebreak(weak:true);align(center,at("dedication"))}
    if has(at("acknowledgements")){front([ACKNOWLEDGMENTS],at("acknowledgements"))}
    context{
      if query(heading.where(outlined:true)).len()>0{
        front([TABLE OF CONTENTS],{
          set par(first-line-indent:0pt,leading:3pt,spacing:6pt)
          outline(title:none,depth:5,indent:.35in)
        })
      }
      for (t,k) in (([LIST OF TABLES],table),([LIST OF FIGURES],image)){
        if query(figure.where(kind:k)).len()>0{
          front(t,{
            set par(first-line-indent:0pt,leading:3pt,spacing:6pt)
            if k==table{show outline.entry:e=>link(e.element.location(),e.indented(none,[#upper(e.prefix()+[ ]+e.body()) #box(width:1fr,e.fill) #e.page()]));outline(title:none,target:figure.where(kind:k))}else{outline(title:none,target:figure.where(kind:k))}
          })
        }
      }
    }
    pagebreak(weak:true)
    counter(page).update(1)
    set page(numbering:"1",header:context align(right,counter(page).display("1")),footer:none)
    counter(heading).update(0)
    set heading(numbering:"1.1",outlined:true)
    show heading.where(level:1):set heading(numbering:n=>[CHAPTER #n:],supplement:[Chapter])
    show heading.where(level:1):h=>{
      pagebreak(weak:true)
      show text: upper
      h
    }
    at("body")
    if has(at("bibliography")) or has(at("bib_manual")){
      front(upper(if has(get("reference_title")){get("reference_title")}else{[BIBLIOGRAPHY]}),{
        if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:.5in,leading:sz,entry-spacing:sz)}else{at("bib_manual")}
      })
    }
    if has(at("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1")
      show heading.where(level:1):set heading(numbering:n=>[APPENDIX #numbering("A",n):],supplement:[Appendix])
      at("appendix")
    }
  }
}
