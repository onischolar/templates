#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Same-language abstract aliases share one section; keep both distinct texts.
  let same-abstract-key = if meta.at("lang_code",default:"de")=="de" or meta.at("thesis_language",default:"")=="de" { "abstract-de" } else { "abstract-en" }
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
  let filled(k)=val(k) not in ("",none)
  let de=meta.at("lang_code",default:"de")=="de" or val("thesis_language")=="de"
  let tr(a,b)=if de{a}else{b}
  let diploma=val("degree")=="diploma"
  let degree=if diploma{tr([Diplomarbeit],[Diploma Thesis])}else{tr([Masterarbeit],[Master's Thesis])}
  let programme=if diploma{tr([im Diplomstudium],[in the Diploma Program])}else{tr([im Masterstudium],[in the Master's Program])}
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name).filter(n=>n!="")}else{()}
  let title=meta.title
  let university=tr([JOHANNES KEPLER UNIVERSITÄT LINZ],[JOHANNES KEPLER UNIVERSITY LINZ])
  let font=("Arial",)+latin-sans
  let lead=4pt
  let hnum(..n)={
    let ns=n.pos()
    if ns.len()==5{[#numbering("1.1.1.1.a",..ns)]}
    else{[#numbering("1.",..ns)]}
  }
  let art(k)={show figure:set figure(numbering:none,outlined:false);show figure.caption:_=>none;s(k)}
  show:oni-academic-defaults
  show:oni-figures
  set document(title:if title in (none,[], ""){degree}else{title},author:names)
  set page(paper:"a4",margin:(left:69.3pt,right:39.7pt,top:37pt,bottom:23pt),numbering:none)
  set text(font:font,lang:tr("de","en"),size:11pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead+15pt,justify:true)
  show link:set text(fill:black)
  {
    set par(leading:3pt,spacing:3pt,justify:false)
    let field(label,value)=if value not in (none,[], ""){
      text(size:9pt,label)
      linebreak()
      text(size:9pt,weight:"bold",value)
      parbreak()
      v(8pt)
    }
    place(top+right,dx:0pt,dy:0pt,block(width:132pt,align(left,if named and has("cover-logo"){art("cover-logo")}else{[ #text(size:10pt,weight:"bold",university) ]})))
    grid(columns:(1fr,111pt),column-gutter:16pt,align:(left+top,left+top),
      {
        v(284pt)
        if title not in (none,[], ""){block(text(font:("Arial Black",)+latin-sans,size:24pt,weight:"bold",title))}
        if filled("subtitle"){block(text(size:14pt,val("subtitle")))}
        if named and has("cover-mark"){block(width:110pt,art("cover-mark"))}
        else{v(40pt)}
        v(12pt)
        text(size:14pt,degree)
        if filled("academic_degree"){
          linebreak()
          text(size:11pt,tr([zur Erlangung des akademischen Grades],[to confer the academic degree of]))
          linebreak()
          text(size:14pt,val("academic_degree"))
        }
        if filled("programme"){
          linebreak()
          text(size:11pt,programme)
          linebreak()
          text(size:14pt,val("programme"))
        }
      },
      {
        v(113pt)
        if names.len()>0{field(tr([Eingereicht von],[Author]),names.join(", "))}
        if filled("institute"){field(tr([Angefertigt am],[Submission]),val("institute"))}
        if named and filled("supervisor"){field(tr([Betreuer*in],[Thesis Supervisor]),val("supervisor"))}
        if named and filled("cosupervisor"){field(tr([Mitbetreuung],[Assistant Thesis Supervisor]),val("cosupervisor"))}
        if filled("date"){text(size:9pt,val("date"))}
      }
    )
    place(bottom+right,dy:-6.5pt,block(width:111pt,align(left,text(size:8pt)[
      #text(weight:"bold",university)
      #linebreak()
      Altenberger Straße 69
      #linebreak()
      #tr([4040 Linz, Österreich],[4040 Linz, Austria])
      #linebreak()
      jku.at
    ])))
  }
  if ("abstract","abstract-de","abstract-en","acknowledgements","body","bibliography","appendix").any(has){
    pagebreak(weak:true)
    set page(margin:(top:82.2pt,bottom:51.2pt,left:85.05pt,right:39.7pt),numbering:"1",header:align(right,text(size:8pt,weight:"bold",university)),header-ascent:35pt,footer:context align(right,text(size:7pt,counter(page).display("1"))),footer-descent:6pt)
    counter(page).update(1)
    set heading(numbering:none)
    show heading:set text(size:16pt,weight:"bold")
    show heading:set block(above:12pt,below:18pt,sticky:true)
    let prelim(k,heading-title)=if has(k){heading(level:1,numbering:none,outlined:false,heading-title);s(k);pagebreak(weak:true)}
    prelim("abstract",tr([ZUSAMMENFASSUNG],[ABSTRACT]))
    prelim("abstract-de",[ZUSAMMENFASSUNG])
    prelim("abstract-en",[ABSTRACT])
    if named{prelim("acknowledgements",tr([DANKSAGUNG],[ACKNOWLEDGEMENTS]))}
    context if query(heading.where(outlined:true)).len()>0{
      heading(level:1,numbering:none,outlined:false,tr([Inhaltsverzeichnis],[Table of Contents]))
      {
        set par(leading:4pt,spacing:9pt,justify:false)
        outline(title:none,depth:5,indent:21pt)
      }
      if val("lists")=="both"{
        heading(level:1,numbering:none,outlined:false,tr([Abbildungsverzeichnis],[List of Figures]))
        outline(title:none,target:figure.where(kind:image,outlined:true))
        heading(level:1,numbering:none,outlined:false,tr([Tabellenverzeichnis],[List of Tables]))
        outline(title:none,target:figure.where(kind:table,outlined:true))
      }
      pagebreak(weak:true)
    }
    counter(heading).update(0)
    set heading(numbering:hnum,supplement:tr([Kapitel],[Chapter]))
    show heading:set text(size:11pt,weight:"bold")
    show heading:set block(above:6pt,below:6pt,sticky:true)
    show heading.where(level:1):set text(size:13pt)
    show heading.where(level:2):set text(size:13pt)
    show heading.where(level:1):set block(above:12pt,below:12pt,sticky:true)
    show heading.where(level:2):set block(above:12pt,below:12pt,sticky:true)
    show heading.where(level:2):it=>pad(left:21pt,it)
    show heading.where(level:3):it=>pad(left:42pt,it)
    show heading.where(level:4):it=>pad(left:63pt,it)
    show heading.where(level:5):it=>pad(left:84pt,it)
    set figure(numbering:"1",gap:5pt)
    show figure.caption:set text(size:9pt)
    show figure.caption:set par(leading:3pt,spacing:3pt)
    show figure.caption:set align(center)
    show figure.where(kind:table):set figure.caption(position:bottom)
    show figure.where(kind:table):set figure(supplement:tr([Tabelle],[Table]))
    show figure.where(kind:image):set figure(supplement:tr([Abbildung],[Figure]))
    set table(align:left+top,inset:3pt,stroke:.4pt,fill:(x,y)=>if y==0{rgb("bcbec0")})
    show table.cell:set text(size:10pt)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set text(size:9pt)
    show footnote.entry:set par(leading:3pt,spacing:3pt)
    set math.equation(numbering:"(1)")
    if has("body"){s("body")}
    if has("bibliography"){
      pagebreak(weak:true)
      heading(level:1,numbering:none,tr([Literaturverzeichnis],[References]))
      render-bib(s("bibliography"),size:11pt,leading:lead,entry-spacing:lead+10pt,hanging-indent:14pt)
    }
    if has("appendix"){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:tr([Anhang],[Appendix]))
      s("appendix")
    }
  }
}
