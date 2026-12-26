#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Same-language abstract aliases share one section; keep both distinct texts.
  let same-abstract-key = if meta.at("thesis_language",default:"") == "de" or (meta.at("thesis_language",default:"") not in ("de","en") and meta.at("lang_code",default:"de")=="de") { "abstract-de" } else { "abstract-en" }
  if same-abstract-key != none {
    let primary-abstract = slots.at("abstract", default: none)
    let language-abstract = slots.at(same-abstract-key, default: none)
    if language-abstract not in (none, [], [ ], "") {
      slots.insert("abstract", if primary-abstract in (none, [], [ ], "") or primary-abstract == language-abstract {
        language-abstract
      } else {
        [#primary-abstract #parbreak() #language-abstract]
      })
      slots.insert(same-abstract-key, none)
    }
  }

  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let val(k)=meta.at(k,default:"")
  let filled(k)=val(k) not in (none,"",[])
  let de=if val("thesis_language") in ("de","en"){val("thesis_language")=="de"}else{meta.at("lang_code",default:"de")=="de"}
  let tr(a,b)=if de{a}else{b}
  let kind=val("degree")
  let degree=if kind=="doctoral"{[Dissertation]}else if kind=="bachelor"{tr([Bachelor-Thesis],[Bachelor Thesis])}else if kind=="diploma"{tr([Diplomarbeit],[Diploma Thesis])}else{tr([Masterarbeit],[Master Thesis])}
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name).filter(x=>x not in (none,""))}
  let title=meta.title
  let title-filled=title not in (none,"",[])
  show:oni-academic-defaults
  show:oni-figures
  set document(title:if title-filled{title}else{degree},author:names)
  set page(paper:"a4",margin:(top:25mm,bottom:20mm,x:25mm),numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:tr("de","en"),top-edge:1em,bottom-edge:0pt)
  set par(leading:6pt,spacing:12pt,justify:true)
  show link:set text(fill:black)
  {
    set text(font:("Arial",)+latin-sans,size:16pt)
    set par(leading:5pt,spacing:8pt,justify:false)
    align(center,{
      if title-filled{block(text(size:22pt,title))}
      v(1fr)
      block(text(size:22pt,degree))
      if filled("academic_degree"){v(12pt);tr([Zur Erlangung des Grades],[for the degree of]);linebreak();val("academic_degree")}
      v(12pt)
      if filled("faculty"){tr([an der],[at the]);[ ];val("faculty");linebreak()}
      tr([der Universität Salzburg],[University of Salzburg])
      v(1fr)
      if names.len()>0{tr([Eingereicht von],[submitted by]);linebreak();names.join(", ")}
      v(1fr)
      if not meta.is_blind and filled("supervisor"){tr([Gutachter*in:],[Supervisor:]);[ ];val("supervisor");parbreak()}
      if filled("department"){if not de{[Department: ]};val("department")}
      v(1fr)
      if filled("date"){[Salzburg, #val("date")]}
    })
  }
  if ("abstract","abstract-de","abstract-en","body","bibliography","appendix","acknowledgements").any(has){
    pagebreak(weak:true)
    set page(numbering:"I",number-align:center+bottom)
    counter(page).update(1)
    show heading:set text(size:14pt,weight:"bold")
    show heading:set block(above:16pt,below:6pt,sticky:true)
    let prelim(name,body)=if body not in (none,[],[ ]){heading(level:1,numbering:none,outlined:false,name);body}
    if ("abstract","abstract-de","abstract-en").any(has){
      prelim(tr([Zusammenfassung],[Abstract]),s("abstract"))
      prelim([Zusammenfassung],s("abstract-de"))
      prelim([Abstract],s("abstract-en"))
      pagebreak(weak:true)
    }
    if not meta.is_blind and has("acknowledgements"){
      prelim(tr([Danksagung],[Acknowledgements]),s("acknowledgements"))
      pagebreak(weak:true)
    }
    context if query(heading.where(outlined:true)).len()>0{
      heading(level:1,numbering:none,outlined:false,tr([Inhaltsverzeichnis],[Table of Contents]))
      {
        set par(leading:6pt,spacing:6pt,justify:false)
        outline(title:none,depth:3)
      }
      if query(figure.where(kind:image,outlined:true)).len()>0{
        heading(level:1,numbering:none,outlined:false,tr([Abbildungsverzeichnis],[List of Figures]))
        outline(title:none,target:figure.where(kind:image,outlined:true))
      }
      if query(figure.where(kind:table,outlined:true)).len()>0{
        heading(level:1,numbering:none,outlined:false,tr([Tabellenverzeichnis],[List of Tables]))
        outline(title:none,target:figure.where(kind:table,outlined:true))
      }
    }
    set page(numbering:"1",number-align:center+bottom,header:if title-filled{align(center,text(size:9pt,if filled("running_title"){val("running_title")}else{title}))}else{none})
    counter(page).update(1)
    pagebreak(weak:true)
    set heading(numbering:"1.1",supplement:tr([Kapitel],[Chapter]))
    show heading:set block(above:12pt,below:6pt,sticky:true)
    show heading:set text(size:12pt,weight:"bold")
    show heading.where(level:1):set text(size:14pt)
    show heading.where(level:2):set text(size:13pt)
    show figure.caption:set text(size:10pt)
    show figure.caption:set par(leading:4pt,spacing:4pt)
    show figure.where(kind:table):set figure(supplement:tr([Tabelle],[Table]),gap:5pt)
    show figure.where(kind:image):set figure(supplement:tr([Abbildung],[Figure]),gap:5pt)
    show table.cell:set align(left+top)
    show table.cell:set par(leading:4pt,spacing:4pt,justify:false)
    show table.cell:set text(size:10pt)
    show footnote.entry:set text(size:9pt)
    show footnote.entry:set par(leading:4pt,spacing:4pt)
    set math.equation(numbering:"(1)")
    if has("body"){s("body")}
    if has("bibliography"){
      pagebreak(weak:true)
      heading(level:1,numbering:none,tr([Literaturverzeichnis],[References]))
      render-bib(s("bibliography"),size:12pt,leading:6pt,entry-spacing:12pt,hanging-indent:18pt)
    }
    if has("appendix"){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:tr([Anhang],[Appendix]))
      s("appendix")
    }
  }
}
