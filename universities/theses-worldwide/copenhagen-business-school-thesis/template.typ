#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:), slots:(:))={
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let val(k)=meta.at(k,default:"")
  let filled(k)=val(k) not in ("",none)
  let da=meta.at("lang_code",default:"en")=="da" or val("thesis_language")=="da"
  let tr(a,b)=if da{a}else{b}
  let degree=if val("degree")=="bachelor"{tr([Bachelorprojekt],[Bachelor project])}else if val("degree")=="executive"{tr([Masterprojekt],[Executive master project])}else{tr([Kandidatafhandling],[Master thesis])}
  let title=meta.title
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name).filter(n=>n!="")}else{()}
  let lead=10.5pt
  show: oni-academic-defaults
  show: oni-figures
  set document(title:if title not in (none,[], ""){title}else{degree},author:names)
  set page(paper:"a4",margin:(top:30mm,bottom:30mm,left:35mm,right:35mm),numbering:none)
  set text(font:latin-serif,lang:tr("da","en"),size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead+7pt,justify:false,first-line-indent:0pt)
  show link:set text(fill:black)
  {
    set par(leading:7pt,spacing:8pt)
    align(center)[
      #text(size:15pt,weight:"bold")[Copenhagen Business School]
      #v(5mm)
      #text(size:11pt)[Handelshøjskolen]
      #v(24mm)
      #if title not in (none,[], ""){block(text(size:22pt,weight:"bold",title))}
      #if filled("subtitle"){block(text(size:15pt,style:"italic",val("subtitle")))}
      #v(10mm)
      #text(size:14pt,degree)
      #if filled("programme"){block(val("programme"))}
      #if names.len()>0{v(9mm);block(names.join(", "))}
      #if named and filled("student_numbers"){block([#tr([Studienumre],[Student IDs]): #val("student_numbers")])}
      #v(1fr)
      #if named and filled("supervisor"){block([#tr([Vejleder],[Supervisor]): #val("supervisor")])}
      #if filled("date"){block([#tr([Afleveringsdato],[Submission date]): #val("date")])}
      #if filled("characters"){block([#tr([Antal anslag inkl. mellemrum],[Characters incl. spaces]): #val("characters")])}
      #if filled("standard_pages"){block([#tr([Antal normalsider],[Standard pages]): #val("standard_pages")])}
      #if filled("physical_pages"){block([#tr([Antal sider],[Pages]): #val("physical_pages")])}
    ]
  }
  if ("abstract","abstract-da","acknowledgements","ai-statement","body","bibliography","appendix").any(has){
    pagebreak(weak:true)
    set page(numbering:"1",footer:context align(right,text(size:11pt,counter(page).display("1"))),footer-descent:8pt)
    counter(page).update(1)
    set heading(numbering:none)
    show heading:set text(size:14pt,weight:"bold")
    show heading:set block(above:16pt,below:10.5pt,sticky:true)
    let prelim(k,t)=if has(k){heading(level:1,numbering:none,outlined:false,t);s(k);pagebreak(weak:true)}
    prelim("abstract",[Abstract])
    prelim("abstract-da",[Resumé])
    if named{prelim("acknowledgements",tr([Forord],[Acknowledgements]));prelim("ai-statement",tr([Erklæring om brug af generativ AI],[Declaration of generative AI use]))}
    context if query(heading.where(outlined:true)).len()>0{
      heading(level:1,numbering:none,outlined:false,tr([Indholdsfortegnelse],[Contents]))
      {
        set par(leading:5pt,spacing:5pt)
        outline(title:none,depth:3,indent:12pt)
      }
      if val("lists")=="both"{
        heading(level:1,numbering:none,outlined:false,tr([Figurliste],[List of figures]))
        outline(title:none,target:figure.where(kind:image,outlined:true))
        heading(level:1,numbering:none,outlined:false,tr([Tabelliste],[List of tables]))
        outline(title:none,target:figure.where(kind:table,outlined:true))
      }
      pagebreak(weak:true)
    }
    counter(heading).update(0)
    set heading(numbering:if val("heading_style")=="plain"{none}else{"1.1"},supplement:tr([Afsnit],[Section]))
    show heading.where(level:1):set text(size:16pt)
    show heading.where(level:2):set text(size:14pt)
    show heading.where(level:3):set text(size:12pt)
    show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:12pt,style:"italic")
    show heading:set block(above:18pt,below:10.5pt,sticky:true)
    set figure(numbering:"1",gap:6pt)
    show figure.caption:set text(size:11pt)
    show figure.caption:set block(width:100%,sticky:true)
    show figure.caption:set align(left)
    show figure.where(kind:table):set figure(supplement:tr([Tabel],[Table]))
    show figure.where(kind:image):set figure(supplement:tr([Figur],[Figure]))
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:set par(leading:4pt,spacing:4pt)
    set table(align:left+top,inset:3pt)
    show table.cell:set text(size:11pt)
    show table.cell:set par(leading:3pt,spacing:3pt)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(leading:3pt,spacing:4pt)
    set math.equation(numbering:"(1)")
    if has("body"){s("body")}
    if has("bibliography"){
      pagebreak(weak:true)
      heading(level:1,numbering:none,tr([Litteraturliste],[References]))
      render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead+7pt,hanging-indent:14pt)
    }
    if has("appendix"){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:tr([Bilag],[Appendix]))
      s("appendix")
    }
  }
}
