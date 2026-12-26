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
  let work = ("body","abstract","abstract-en","abstract-de","acknowledgements","bibliography","appendix","declaration","abbreviations","glossary","equations-list").any(has)
  show: oni-academic-defaults
  set document(title: if title in (none,"",[]) { [Thesis] } else { title }, author:names)

  let tnr=("Times New Roman",)+latin-serif
  set page(paper:"a4",margin:(left:40mm,right:20mm,top:35mm,bottom:20mm),numbering:none)
  set text(font:tnr,size:12pt,lang:tr("en","de"),top-edge:.9em,bottom-edge:-.15em)
  set par(justify:true,leading:8.5pt,spacing:20.5pt,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(justify:false,leading:3pt,first-line-indent:0pt)
  show heading:set block(width:100%,above:30pt,below:8pt,sticky:true)
  show heading:upper
  show heading.where(level:1):set text(size:20pt)
  set table(align:left+top)
  show table:set par(justify:false,leading:4pt,spacing:4pt)
  show figure.caption:set text(size:12pt,style:"italic")
  show figure.caption:set align(left)
  show figure.caption:set par(justify:false,leading:3pt,spacing:3pt)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:tr([Fig.],[Abb.]))
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tabelle]))
  show figure.where(kind:table):set figure.caption(position:top)
  show footnote.entry:set text(size:10pt)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
  {
    set align(center)
    set par(justify:false,leading:3pt,spacing:4pt)
    place(top+right,text(size:13pt,weight:"bold",[FH Oberösterreich]))
    v(38mm)
    block(width:100%,text(size:16pt,weight:"bold",smallcaps(if val("degree")=="bachelor" {[Bachelorstudiengang]}else{[Masterstudiengang]})))
    if val("programme")!="" {v(10pt);block(width:100%,text(size:16pt,weight:"bold",val("programme")))}
    v(18mm)
    block(width:100%,text(size:24pt,weight:"bold",title))
    v(15mm)
    block(width:100%,text(size:16pt,weight:"bold",smallcaps(if val("degree")=="bachelor"{[Als Bachelorarbeit eingereicht]}else{[Als Masterarbeit eingereicht]})))
    v(10pt)
    block(width:100%,text(size:14pt,weight:"bold",[zur Erlangung des akademischen Grades]))
    if val("award")!=""{v(10pt);block(width:100%,text(size:14pt,weight:"bold",val("award")))}
    if names.len()>0 {v(10pt);block(width:100%,text(size:14pt,weight:"bold",[von]));v(10pt);block(width:100%,text(size:14pt,weight:"bold",names.join(linebreak())))}
    if val("date")!=""{v(10pt);block(width:100%,text(size:14pt,weight:"bold",val("date")))}
    if val("supervisor")!="" and not meta.is_blind{v(16mm);block(width:100%,text(size:14pt,weight:"bold",[Betreuung der Arbeit durch]));block(width:100%,text(size:14pt,weight:"bold",val("supervisor")))}
  }
  if work{
    pagebreak(weak:true)
    set page(numbering:"I",number-align:right+bottom)
    counter(page).update(2)
    let front(k,l,private:false,listed:true)=if has(k) and (not private or not meta.is_blind){
      heading(numbering:none,outlined:listed,l)
      s(k)
      pagebreak(weak:true)
    }
    front("acknowledgements",tr([Preface/Acknowledgements],[Vorwort/Danksagung]),private:true)
    if has("declaration") and not meta.is_blind{
      heading(numbering:none,outlined:false,[Eidesstattliche Erklärung])
      block(width:100%,above:24pt, inset:(left:25mm),{set par(justify:true,leading:2pt,spacing:10pt);s("declaration")})
      v(25mm)
      if val("declaration_date")!="" {block(width:100%,val("declaration_date"))}
      grid(columns:(1fr,1fr),column-gutter:10mm,row-gutter:4pt,align:left+top,line(length:100%),line(length:100%),[Datum],[Unterschrift])
      pagebreak(weak:true)
    }
    let summary(k,alt,l)=if has(k) or (alt!=none and has(alt)){
      heading(numbering:none,l)
      if alt!=none and has(alt) and has(k){s(alt);if s(alt)!=s(k){parbreak();s(k)}}
      else if has(k){s(k)}else{s(alt)}
      pagebreak(weak:true)
    }
    summary("abstract-de",if local {"abstract"}else{none},[Kurzfassung])
    summary("abstract-en",if not local {"abstract"}else{none},[Abstract])
    context if query(heading.where(outlined:true)).len()>0{
      {
        show outline.entry:set text(size:12pt)
        show outline.entry.where(level:1):set text(size:14pt,weight:"bold")
        show outline.entry.where(level:1):set block(above:10pt,below:3pt)
        heading(numbering:none,outlined:false,tr([Table of Contents],[Inhaltsverzeichnis]))
        outline(title:none,depth:5,indent:12pt)
      }
      pagebreak(weak:true)
    }
    set page(numbering:"1",number-align:right+bottom,header:context {let hs=query(heading.where(level:1)).filter(e=>e.location().page()<=here().page());if hs.len()>0{let last=hs.last();set text(size:10pt);if last.numbering!=none{numbering("1",counter(heading).at(last.location()).first());h(5pt)};last.body;v(2pt);line(length:100%,stroke:.5pt)}},header-ascent:45%)
    counter(page).update(1)
    if has("body"){
      show heading.where(level:1):it=>{
        if it.numbering!=none {pagebreak(weak:true);counter(math.equation).update(0)}
        it
      }
      s("body")
    }
    let chapter(k,l)=if has(k){pagebreak(weak:true);heading(l);s(k)}
    chapter("abbreviations",tr([Abbreviations],[Abkürzungsverzeichnis]))
    chapter("glossary",tr([Glossary],[Fachwortverzeichnis]))
    context if query(figure.where(kind:image)).len()>0{pagebreak(weak:true);heading(tr([List of Figures],[Abbildungsverzeichnis]));outline(title:none,target:figure.where(kind:image))}
    context if query(figure.where(kind:table)).len()>0{pagebreak(weak:true);heading(tr([List of Tables],[Tabellenverzeichnis]));outline(title:none,target:figure.where(kind:table))}
    chapter("equations-list",tr([List of Equations],[Formelverzeichnis]))
    if has("bibliography"){
      pagebreak(weak:true)
      heading(tr([References],[Literaturverzeichnis]))
      render-bib(s("bibliography"),size:12pt,leading:8.5pt,entry-spacing:8.5pt,hanging-indent:10mm)
    }
    if has("appendix"){
      pagebreak(weak:true)
      heading(tr([Appendix],[Anhang]))
      set heading(offset:1,supplement:tr([Appendix],[Anhang]))
      s("appendix")
    }
  }
}
