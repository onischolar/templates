#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [], [ ])
  let val(k) = {
    let x = meta.at(k, default: "")
    if x == none { "" } else { str(x) }
  }
  let names = if meta.is_blind { () } else { meta.authors.map(a => a.name).filter(n => n not in (none, "")) }
  let title = meta.at("title", default: "")
  let local = val("language") == "sv"
  let tr(a,b) = if local { b } else { a }
  let mode = val("original_type")
  let work = ("body","abstract","abstract-en","abstract-sv","acknowledgements","bibliography","appendix","ai_statement","original_publications","contribution","article-title-pages","abbreviations","summary","dedication").any(has)
  show: oni-academic-defaults
  set document(title: if title in (none,"",[]) { [Thesis] } else { title }, author:names)

  let arial=("Arial",)+latin-sans
  let tnr=("Times New Roman",)+latin-serif
  let school=tr([Kristianstad University],[Högskolan Kristianstad])
  set page(paper:"a4",margin:(top:25mm,bottom:35mm,left:40mm,right:30mm),numbering:none)
  set text(font:tnr,size:12pt,lang:tr("en","sv"),top-edge:0.9em,bottom-edge:-0.15em)
  set par(justify:false,leading:6pt,spacing:18pt,first-line-indent:0pt)
  set heading(numbering:"1.1",supplement:tr([Section],[Avsnitt]))
  show heading:set text(font:arial,size:12pt,weight:"bold")
  show heading:set par(justify:false,leading:3pt,first-line-indent:0pt)
  show heading:set block(width:100%,above:24pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:18pt)
  show heading.where(level:2):set text(size:16pt)
  set table(align:left+top)
  show figure.caption:set text(size:11pt)
  show figure.caption:set align(left)
  show figure.caption:set par(justify:false,leading:2pt,spacing:2pt)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figur]))
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tabell]))
  show figure.where(kind:table):set figure.caption(position:top)
  show footnote.entry:set text(size:9pt)
  set math.equation(numbering:"(1)")
  {
    set par(justify:false,leading:2pt,spacing:2pt)
    text(font:arial,size:19pt,weight:"bold",fill:rgb("#519d00"),school)
    v(6pt)
    block(width:100%,text(size:10pt,[#school \ SE-291 88 Kristianstad \ +46 44-250 30 00 \ www.hkr.se]))
    v(30pt)
    block(width:100%,[#tr([Independent project (degree project)],[Självständigt arbete (examensarbete)]) #if val("credits")!="" {[#val("credits") #tr([credits],[hp])]}])
    if val("degree")!="" {block(width:100%,val("degree"))}
    if val("term")!="" {block(width:100%,val("term"))}
    v(22pt)
    block(width:100%,text(font:arial,size:28pt,title))
    if val("subtitle")!="" {block(width:100%,text(font:arial,size:18pt,val("subtitle")))}
    if names.len()>0 {v(18pt);block(width:100%,text(font:arial,size:24pt,names.join(linebreak())))}
  }
  if work {
    pagebreak(weak:true)
    let ab(k,alt:none,english:false)=if has(k) or (alt!=none and has(alt)) {
      {
        set par(justify:false,leading:3pt,spacing:5pt)
        let label(l,v)=if v not in (none,"",[],[ ]) {
          block(width:100%,above:7pt,below:3pt,text(font:arial,size:12pt,weight:"bold",l))
          block(width:100%,v)
        }
        if not meta.is_blind {label(tr([Author],[Författare]),names.join([, ]))}
        label(tr([Title],[Titel]),title)
        if local and val("title_en")!="" {label([English title],val("title_en"))}
        if not meta.is_blind {
          label(tr([Supervisor],[Handledare]),val("supervisor"))
          label(tr([Assessing teacher],[Bedömande lärare]),val("assessing_teacher"))
          label(tr([Examiner],[Examinator]),val("examiner"))
        }
        heading(numbering:none,outlined:false,if english {[Abstract]}else{[Sammanfattning]})
        if alt!=none and has(alt) and has(k) {
          s(alt)
          if s(alt)!=s(k){parbreak();s(k)}
        }else if has(k){s(k)}else{s(alt)}
        if english and val("keywords_en")!="" {label([Keywords],val("keywords_en"))} else if meta.keywords not in (none,"",[],[ ]) {label(if english {[Keywords]}else{[Nyckelord]},meta.keywords)}
      }
      pagebreak(weak:true)
    }
    if local {
      ab("abstract-sv",alt:"abstract")
      ab("abstract-en",english:true)
    }else{
      ab("abstract-en",alt:"abstract",english:true)
      ab("abstract-sv")
    }
    context if query(heading.where(outlined:true)).len()>0 {
      heading(numbering:none,outlined:false,tr([Content],[Innehåll]))
      show outline.entry:set text(size:12pt)
      outline(title:none,depth:3,indent:12pt)
      pagebreak(weak:true)
    }
    set page(header:context align(right,text(size:12pt,[#counter(page).display("1") (#counter(page).final().first())])),header-ascent:50%)
    if has("body") {s("body")}
    if has("acknowledgements") and not meta.is_blind {heading(numbering:none,tr([Acknowledgements],[Tack]));s("acknowledgements")}
    if has("bibliography") {
      pagebreak(weak:true)
      heading(numbering:none,tr([References],[Referenser]))
      render-bib(s("bibliography"),size:12pt,leading:6pt,entry-spacing:6pt,hanging-indent:12mm)
    }
    if has("appendix") {
      pagebreak(weak:true)
      heading(numbering:none,tr([Appendices],[Bilagor]))
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:tr([Appendix],[Bilaga]))
      s("appendix")
    }
  }
}
