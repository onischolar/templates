#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:[])
  let has(x) = x not in (none, "", [], [ ])
  let authors = if meta.is_blind {()} else {meta.authors}
  let affiliations(a) = a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup()
  let units=authors.map(affiliations).flatten().dedup()
  let names = authors.map(a=>a.name)
  let contact(a) = a.at("email",default:"")
  set document(title:if has(meta.title){meta.title}else{"Untitled manuscript"},author:names)
  let sec(name,content) = {
    if has(content) {
      heading(level:1,numbering:none,name)
      content
    }
  }
  let bib(size:10pt,leading:2pt,hang:1.5em) = {
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(level:1,numbering:none)[References]
      if has(s("bibliography")) {
        render-bib(s("bibliography"),size:size,leading:leading,entry-spacing:leading,hanging-indent:hang)
      } else { s("bib_manual") }
    }
  }
  let compact(content) = {
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    content
  }

  let mode=g("export_file",d:"proof")
  let refonly=mode=="references"
  let expanded=g("abstract_type",d:"expanded")=="expanded"
  let cols=if refonly or not expanded{1}else{2}
  set page(paper:"us-letter",margin:(top:if refonly{1in}else{1.5in},bottom:1.5in,x:1in),columns:cols,
    header:context if here().page()>1 and not refonly and g("short_title")!=""{text(g("short_title"),size:10pt)})
  set columns(gutter:0.5in)

  set text(font:latin-serif,size:9pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:1.5pt,spacing:3pt,justify:true)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:9pt)
  show heading:set block(above:10pt,below:4pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:8pt)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(inset:(x:2pt,y:3pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)",number-align:right)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)):set text(size:9pt,weight:"regular",style:"italic")

  if refonly {
    bib(size:11pt,leading:3pt)
  }else{
    let front=block(width:100%,{
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
      if has(meta.title){block(width:100%,below:3pt,text(size:11pt,weight:"bold",meta.title))}
      if authors.len()>0{
        block(width:100%,below:12pt,text(size:10pt,style:"italic",authors.map(a=>[#a.name#if a.name==g("speaker"){text("*")}#if affiliations(a).len()>0{[, #affiliations(a).join("; ")]}]).join("; ")))
      }
    })
    if cols==2 {place(top,scope:"parent",float:true,clearance:7pt,front)}else{front}
    sec(if expanded{[Summary]}else{[Abstract]},s("abstract"))
    slots.body
    if not meta.is_blind{sec([Acknowledgments],s("acknowledgements"))}
    // Extra material is not discarded: include author-supplied appendix in the manuscript.
    if has(s("appendix")) {sec([Appendix],s("appendix"))}
    if has(s("bibliography")) or has(s("bib_manual")) {
      if mode=="proof"{
        block(width:100%,above:6pt,text(style:"italic")[Complete review copy — the reference list must be entered separately in the submission portal.])
        bib()
      }else{
        block(width:100%,above:6pt,text(style:"italic")[References not included in the abstract manuscript. Select Separate references or Complete review copy to view them.])
      }
    }
  }
}
