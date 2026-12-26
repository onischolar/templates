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
  let local = val("language") == "de"
  let tr(a,b) = if local { b } else { a }
  let mode = val("original_type")
  let work = ("body","abstract","acknowledgements","bibliography","appendix","declaration","abbreviations","interviews").any(has)
  show: oni-academic-defaults
  set document(title: if title in (none,"",[]) { [Thesis] } else { title }, author:names)

  let name=tr([Lucerne University of Applied Sciences and Arts],[Hochschule Luzern])
  let degree=if val("degree")=="master"{tr([Master’s thesis],[Masterarbeit])}else if val("degree")=="project"{tr([Project paper],[Projektarbeit])}else{tr([Bachelor’s thesis],[Bachelorarbeit])}
  set page(paper:"a4",margin:(top:25mm,bottom:20mm,left:25mm,right:25mm),numbering:none)
  set text(font:latin-serif,size:12pt,lang:tr("en","de"),top-edge:.85em,bottom-edge:-.15em)
  set par(justify:false,leading:3.6pt,spacing:12pt,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:4):set text(style:"italic")
  show heading:set block(width:100%,above:22pt,below:8pt,sticky:true)
  show heading:set par(leading:3.6pt,justify:false)
  set table(align:left+top)
  show table:set par(justify:false,spacing:4pt,leading:3.6pt)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(justify:false)
  show figure.caption:set align(left)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tab.]))
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Abb.]))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show footnote.entry:set text(size:10pt)
  let cover(inner:false)={
    set align(left)
    block(width:100%,text(size:16pt,weight:"bold",name))
    if val("faculty")!=""{block(width:100%,val("faculty"))}
    if val("programme")!=""{block(width:100%,val("programme"))}
    v(14mm)
    block(width:100%,text(size:14pt,degree))
    if val("date")!=""{block(width:100%,val("date"))}
    if val("group")!=""{block(width:100%,val("group"))}
    v(12mm)
    block(width:100%,text(size:24pt,weight:"bold",title))
    if val("subtitle")!=""{text(size:16pt,val("subtitle"))}
    v(1fr)
    if names.len()>0 {block(width:100%,text(size:14pt,names.join(linebreak())))}
    if inner and not meta.is_blind{
      if val("author_contact")!=""{block(width:100%,val("author_contact"))}
      if val("supervisor")!=""{v(10pt);strong(tr([Supervisor],[Betreuung]));linebreak();val("supervisor")}
      if val("supervisor_contact")!=""{block(width:100%,val("supervisor_contact"))}
    }
  }
  cover()
  if work{
    pagebreak(weak:true)
    cover(inner:true)
    pagebreak(weak:true)
    set page(numbering:"1",number-align:right+bottom)
    counter(page).update(3)
    let front(k,l,private:false)=if has(k) and (not private or not meta.is_blind){heading(numbering:none,l);s(k);pagebreak(weak:true)}
    front("abstract",[Management Summary])
    front("acknowledgements",tr([Preface],[Vorwort]),private:true)
    context if query(heading.where(outlined:true)).len()>0{
      heading(numbering:none,outlined:false,tr([Contents],[Inhaltsverzeichnis]))
      show outline.entry.where(level:1):set text(weight:"bold")
      show outline.entry.where(level:1):set block(above:10pt,below:3pt)
      outline(title:none,depth:5)
      pagebreak(weak:true)
    }
    context if query(figure.where(kind:image)).len()>=3{
      heading(numbering:none,tr([List of figures],[Abbildungsverzeichnis]))
      outline(title:none,target:figure.where(kind:image))
      pagebreak(weak:true)
    }
    context if query(figure.where(kind:table)).len()>=3{
      heading(numbering:none,tr([List of tables],[Tabellenverzeichnis]))
      outline(title:none,target:figure.where(kind:table))
      pagebreak(weak:true)
    }
    front("interviews",tr([List of interviews],[Interviewverzeichnis]))
    front("abbreviations",tr([Abbreviations],[Abkürzungsverzeichnis]))
    if has("body"){s("body")}
    if has("bibliography"){
      pagebreak(weak:true)
      heading(numbering:none,tr([References],[Literaturverzeichnis]))
      render-bib(s("bibliography"),size:12pt,leading:3.6pt,entry-spacing:6pt,hanging-indent:12.7mm)
    }
    if has("appendix"){
      pagebreak(weak:true)
      heading(numbering:none,tr([Appendices],[Anhang]))
      set heading(numbering:none,supplement:tr([Appendix],[Anhang]))
      s("appendix")
    }
    if has("declaration") and not meta.is_blind{
      pagebreak(weak:true)
      heading(numbering:none,tr([Declaration of authorship],[Eidesstattliche Erklärung]))
      s("declaration")
      for n in names{
        v(22mm)
        line(length:65mm)
        n
      }
    }
  }
}
